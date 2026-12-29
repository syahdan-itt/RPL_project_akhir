import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../presentation/pages/feature_access_guard.dart';
import 'feature_repository.dart';

abstract interface class FeatureSessionTransport {
  String? get userId;
  Stream<void> get sessionChanges;
  Future<PrivacyStatus> validate();
  Future<void> listen(
    String userId,
    void Function(String?) onInsert,
    void Function(bool) onConnection,
  );
  Future<void> stop();
}

class SupabaseFeatureSession implements FeatureSessionTransport {
  SupabaseFeatureSession(this.client);
  final SupabaseClient client;
  RealtimeChannel? channel;
  RealtimeSubscribeStatus? lastStatus;
  @override
  String? get userId {
    final session = client.auth.currentSession;
    return session == null || session.isExpired ? null : session.user.id;
  }

  @override
  Stream<void> get sessionChanges =>
      client.auth.onAuthStateChange.map<void>((_) {});
  @override
  Future<PrivacyStatus> validate() async {
    final uid = userId;
    if (uid == null) {
      throw StateError('Sesi tidak aktif');
    }
    final profile = await client
        .from('profiles')
        .select('id')
        .eq('id', uid)
        .isFilter('deleted_at', null)
        .maybeSingle();
    if (profile == null) {
      return PrivacyStatus.deleted;
    }
    final consent = await FeatureRepository(connection: client).consent();
    return consent['status'] == 'granted'
        ? PrivacyStatus.active
        : PrivacyStatus.withdrawn;
  }

  @override
  Future<void> listen(
    String uid,
    void Function(String?) onInsert,
    void Function(bool) onConnection,
  ) async {
    channel = client
        .channel('ayomacul-notifications-$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: uid,
          ),
          callback: (event) => onInsert(event.newRecord['id'] as String?),
        )
        .subscribe((status, error) {
          lastStatus = status;
          onConnection(status == RealtimeSubscribeStatus.subscribed);
        });
  }

  @override
  Future<void> stop() async {
    final previous = channel;
    channel = null;
    if (previous != null) {
      await client.removeChannel(previous);
    }
  }
}

/// Events invalidate projections; they are never treated as land/permission data.
class FeatureSessionController {
  FeatureSessionController(
    this.transport, {
    this.pollInterval = const Duration(seconds: 45),
  });
  final FeatureSessionTransport transport;
  final Duration pollInterval;
  StreamSubscription<void>? subscription;
  Timer? timer;
  int epoch = 0;
  int validation = 0;
  String? uid;
  bool disposed = false;
  bool paused = false;
  bool updatingPrivacy = false;
  void retry() => unawaited(reconcile());
  Future<void> stopSafely() async {
    try {
      await transport.stop();
    } catch (_) {}
  }

  Future<void> start() async {
    FeatureAccess.retry = retry;
    FeatureAccess.status.addListener(privacyChanged);
    subscription = transport.sessionChanges.listen(
      (_) => unawaited(reconcile()),
    );
    timer = Timer.periodic(pollInterval, (_) => unawaited(recheck()));
    await reconcile();
  }

  void setPrivacy(PrivacyStatus status) {
    updatingPrivacy = true;
    FeatureAccess.status.value = status;
    updatingPrivacy = false;
  }

  void privacyChanged() {
    if (updatingPrivacy ||
        disposed ||
        FeatureAccess.status.value == PrivacyStatus.active) {
      return;
    }
    epoch++;
    FeatureAccess.ready.value = true;
    FeatureAccess.invalidate();
    unawaited(stopSafely());
  }

  Future<void> reconcile() async {
    if (disposed || paused) {
      return;
    }
    final current = ++epoch;
    final nextUid = transport.userId;
    if (nextUid != uid) {
      FeatureAccess.notificationArrivals.clear();
      setPrivacy(PrivacyStatus.active);
    }
    uid = nextUid;
    FeatureAccess.ready.value = false;
    FeatureAccess.invalidate();
    try {
      await stopSafely();
      if (disposed || paused || current != epoch) {
        return;
      }
      if (uid == null) {
        setPrivacy(PrivacyStatus.active);
        FeatureAccess.ready.value = true;
        return;
      }
      final status = await transport.validate();
      if (disposed || paused || current != epoch || uid != transport.userId) {
        return;
      }
      setPrivacy(status);
      FeatureAccess.ready.value = true;
      FeatureAccess.invalidate();
      if (status != PrivacyStatus.active) {
        return;
      }
      await transport.listen(
        uid!,
        (id) {
          if (disposed ||
              paused ||
              current != epoch ||
              uid != transport.userId) {
            return;
          }
          if (id != null) {
            FeatureAccess.notificationArrivals[id] = DateTime.now().toUtc();
          }
          FeatureAccess.invalidate();
          unawaited(recheck());
        },
        (connected) {
          if (disposed || paused || current != epoch) {
            return;
          }
          if (connected) {
            unawaited(recheck(block: true));
          } else {
            FeatureAccess.ready.value = false;
            FeatureAccess.invalidate();
          }
        },
      );
    } catch (_) {
      if (!disposed && current == epoch) {
        FeatureAccess.ready.value = false;
        FeatureAccess.invalidate();
      }
    }
  }

  Future<void> recheck({bool block = false}) async {
    if (disposed || paused) {
      return;
    }
    if (uid != transport.userId || uid == null) {
      await reconcile();
      return;
    }
    final current = epoch;
    final check = ++validation;
    if (block) {
      FeatureAccess.ready.value = false;
      FeatureAccess.invalidate();
    }
    try {
      final status = await transport.validate();
      if (disposed ||
          paused ||
          current != epoch ||
          check != validation ||
          uid != transport.userId) {
        return;
      }
      setPrivacy(status);
      FeatureAccess.ready.value = true;
      FeatureAccess.invalidate();
      if (status != PrivacyStatus.active) {
        epoch++;
        await stopSafely();
      }
    } catch (_) {
      if (!disposed && current == epoch && check == validation) {
        FeatureAccess.ready.value = false;
        FeatureAccess.invalidate();
      }
    }
  }

  Future<void> pause() async {
    if (disposed) {
      return;
    }
    paused = true;
    epoch++;
    FeatureAccess.ready.value = false;
    FeatureAccess.invalidate();
    await stopSafely();
  }

  Future<void> resume() async {
    paused = false;
    await reconcile();
  }

  Future<void> dispose() async {
    disposed = true;
    epoch++;
    timer?.cancel();
    FeatureAccess.status.removeListener(privacyChanged);
    if (FeatureAccess.retry == retry) {
      FeatureAccess.retry = null;
    }
    await subscription?.cancel();
    await stopSafely();
  }
}
