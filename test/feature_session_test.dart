import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/shared/data/feature_session_controller.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_access_guard.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';
import 'package:rpl_flutter/features/pemilik_lahan/presentation/pages/pemilik_lahan_pages.dart';

import 'partner_lands_test.dart' show PartnerRepository;

class SessionTransport implements FeatureSessionTransport {
  final events = StreamController<void>.broadcast();
  String? identity = 'recipient';
  PrivacyStatus privacy = PrivacyStatus.active;
  Completer<PrivacyStatus>? pending;
  int listens = 0;
  int stops = 0;
  void Function(String?)? insert;
  void Function(bool)? connection;
  @override
  String? get userId => identity;
  @override
  Stream<void> get sessionChanges => events.stream;
  @override
  Future<PrivacyStatus> validate() async => pending?.future ?? privacy;
  @override
  Future<void> listen(
    String uid,
    void Function(String?) onInsert,
    void Function(bool) onConnection,
  ) async {
    listens++;
    insert = onInsert;
    connection = onConnection;
  }

  @override
  Future<void> stop() async {
    stops++;
  }
}

Future<void> flush() async => Future<void>.delayed(Duration.zero);
void main() {
  setUp(() {
    FeatureAccess.ready.value = true;
    FeatureAccess.status.value = PrivacyStatus.active;
    FeatureAccess.notificationArrivals.clear();
  });
  tearDown(() {
    FeatureAccess.ready.value = true;
    FeatureAccess.status.value = PrivacyStatus.active;
    FeatureAccess.notificationArrivals.clear();
  });
  test(
    'Tidak ada langganan tanpa sesi; event hanya memicu validasi ulang',
    () async {
      final transport = SessionTransport()..identity = null;
      final controller = FeatureSessionController(transport);
      addTearDown(() async {
        await controller.dispose();
        await transport.events.close();
      });
      await controller.start();
      expect(transport.listens, 0);
      transport.identity = 'recipient';
      transport.events.add(null);
      await flush();
      expect(transport.listens, 1);
      final revision = FeatureAccess.refresh.value;
      transport.insert!('notification-id');
      await flush();
      expect(FeatureAccess.refresh.value, greaterThan(revision));
      expect(FeatureAccess.notificationArrivals['notification-id'], isNotNull);
      transport.privacy = PrivacyStatus.withdrawn;
      await controller.recheck();
      expect(FeatureAccess.status.value, PrivacyStatus.withdrawn);
      expect(transport.stops, greaterThan(1));
    },
  );
  test(
    'Offline, reconnect, ganti sesi, dan keluar membuang state lama',
    () async {
      final transport = SessionTransport();
      final controller = FeatureSessionController(transport);
      addTearDown(() async {
        await controller.dispose();
        await transport.events.close();
      });
      await controller.start();
      final oldInsert = transport.insert!;
      transport.connection!(false);
      expect(FeatureAccess.ready.value, false);
      transport.connection!(true);
      await flush();
      expect(FeatureAccess.ready.value, true);
      await controller.pause();
      oldInsert('should-ignore');
      expect(FeatureAccess.notificationArrivals, isEmpty);
      transport.identity = 'other-recipient';
      await controller.resume();
      oldInsert('old-session');
      expect(FeatureAccess.notificationArrivals, isEmpty);
      transport.insert!('new-session');
      await flush();
      expect(
        FeatureAccess.notificationArrivals.containsKey('new-session'),
        true,
      );
      transport.identity = null;
      transport.events.add(null);
      await flush();
      expect(FeatureAccess.notificationArrivals, isEmpty);
    },
  );
  test(
    'Validasi sesi lama yang terlambat tidak dapat membuka sesi baru',
    () async {
      final transport = SessionTransport()
        ..pending = Completer<PrivacyStatus>();
      final old = transport.pending!;
      final controller = FeatureSessionController(transport);
      addTearDown(() async {
        await controller.dispose();
        await transport.events.close();
      });
      final initial = controller.start();
      await flush();
      transport.identity = 'new-session';
      transport.pending = null;
      transport.privacy = PrivacyStatus.withdrawn;
      transport.events.add(null);
      await flush();
      old.complete(PrivacyStatus.active);
      await initial;
      expect(FeatureAccess.status.value, PrivacyStatus.withdrawn);
      expect(transport.listens, 0);
    },
  );
  testWidgets(
    'Event menghapus data lama; reconnect tidak memulihkan izin dicabut',
    (t) async {
      final repo = PartnerRepository();
      await t.pumpWidget(
        MaterialApp(
          home: FeatureAccessGuard(
            child: PemilikLahanListPage(repository: repo),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Blok A'), findsOneWidget);
      FeatureAccess.ready.value = false;
      FeatureAccess.invalidate();
      await t.pump();
      expect(find.text('Blok A'), findsNothing);
      repo.rows = [];
      FeatureAccess.ready.value = true;
      FeatureAccess.invalidate();
      await t.pumpAndSettle();
      expect(find.text('Blok A'), findsNothing);
      expect(find.textContaining('Belum ada lahan mitra'), findsOneWidget);
    },
  );
  testWidgets('Respons lama tidak mengisi ulang data yang sudah dibersihkan', (
    t,
  ) async {
    final old = Completer<String>();
    int calls = 0;
    await t.pumpWidget(
      MaterialApp(
        home: FeaturePage(
          title: 'Data',
          child: RemoteContent<String>(
            load: () {
              calls++;
              return calls == 1 ? old.future : Future.value('DATA TERBARU');
            },
            builder: (data, _) => Text(data),
          ),
        ),
      ),
    );
    FeatureAccess.invalidate();
    await t.pumpAndSettle();
    expect(find.text('DATA TERBARU'), findsOneWidget);
    old.complete('DATA LAMA DICABUT');
    await t.pumpAndSettle();
    expect(find.text('DATA LAMA DICABUT'), findsNothing);
  });
}
