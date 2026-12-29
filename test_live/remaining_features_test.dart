import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rpl_flutter/features/auth/presentation/pages/auth_gate.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/data/feature_session_controller.dart';

// Run explicitly after provisioning remaining_fixture.sql. Credentials are
// generated at runtime and kept only in the ignored .dart_tool fixture file.
void main() {
  final file = File('.dart_tool/fe_live_fixture.json');
  if (!file.existsSync()) {
    test(
      'Live fixture required',
      () {},
      skip: 'Provision synthetic fixture; never use another user account.',
    );
    return;
  }
  final fixture = jsonDecode(
    file.readAsStringSync().replaceFirst('\ufeff', ''),
  ) as Map<String, dynamic>;
  final accounts = fixture['accounts'] as Map;
  final clients = <String, SupabaseClient>{};
  final repos = <String, FeatureRepository>{};
  final transports = <SupabaseFeatureSession>[];
  final schedules = fixture['schedules'] as Map;
  final lands = fixture['lands'] as Map;
  Future<JsonMap> confirm(FeatureRepository repo, JsonMap parameters) async {
    final preview = await repo.changeSchedule({
      ...parameters,
      'p_confirm': false,
    });
    return repo.changeSchedule({
      ...parameters,
      'p_confirm': true,
      'p_expected_revision': preview['revision'],
    });
  }

  setUpAll(() async {
    dotenv.testLoad(fileInput: await File('.env').readAsString());
    for (final entry in accounts.entries) {
      final client = SupabaseClient(
        dotenv.get('SUPABASE_URL'),
        dotenv.get('SUPABASE_PUBLISHABLE_KEY'),
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      clients[entry.key] = client;
      repos[entry.key] = FeatureRepository(connection: client);
      await client.auth.signInWithPassword(
        email: entry.value['email'],
        password: entry.value['password'],
      );
    }
  });
  tearDownAll(() async {
    for (final transport in transports) {
      await transport.stop();
    }
    for (final client in clients.values) {
      try {
        await client.auth.signOut(scope: SignOutScope.local);
      } catch (_) {}
      await client.dispose();
    }
  });
  test('01 SDK login empat role dan isolasi petani', () async {
    for (final entry in accounts.entries) {
      expect(
        await activeRole(clients[entry.key]!, entry.value['id']),
        entry.value['role'],
      );
    }
    expect((await repos['farmer']!.ownLands()).length, 6);
    await expectLater(
      repos['farmer2']!.schedule(schedules['a']),
      throwsA(isA<PostgrestException>()),
    );
  });
  test(
    '02 RPC HST/HSS, konflik revisi, kegiatan selesai dan pengingat',
    () async {
      final repo = repos['farmer']!;
      final params = <String, dynamic>{
        'p_schedule_id': schedules['a'],
        'p_action': 'reschedule',
        'p_date': '2027-01-20',
        'p_reason': 'Synthetic SDK test',
      };
      final preview = await repo.changeSchedule({
        ...params,
        'p_confirm': false,
      });
      expect(preview['estimated_harvest_date'], '2027-05-10');
      await clients['farmer']!
          .from('activities')
          .update({'journal_note': 'Synthetic concurrent update'})
          .eq('id', fixture['activities']['pending'])
          .select('id')
          .single();
      await expectLater(
        repo.changeSchedule({
          ...params,
          'p_confirm': true,
          'p_expected_revision': preview['revision'],
        }),
        throwsA(isA<PostgrestException>()),
      );
      expect(
        (await repo.schedule(schedules['a']))['schedule']['planting_date'],
        '2027-01-15',
      );
      expect((await confirm(repo, params))['saved'], true);
      final updated = await repo.schedule(schedules['a']);
      expect(
        (updated['activities'] as List).firstWhere(
          (r) => r['id'] == fixture['activities']['pending'],
        )['planned_date'],
        '2027-01-27',
      );
      expect(
        (updated['activities'] as List).firstWhere(
          (r) => r['id'] == fixture['activities']['done'],
        )['planned_date'],
        '2027-01-16',
      );
      final reminder = await clients['farmer']!
          .from('reminders')
          .select('remind_at')
          .eq('activity_id', fixture['activities']['pending'])
          .eq('status', 'pending')
          .single();
      expect(
        DateTime.parse(reminder['remind_at']).toUtc(),
        DateTime.utc(2027, 1, 27),
      );
      final hss = await confirm(repo, {
        'p_schedule_id': schedules['b'],
        'p_action': 'reschedule',
        'p_date': '2027-01-20',
        'p_reason': 'HSS synthetic',
      });
      expect(hss['estimated_harvest_date'], '2027-05-01');
    },
  );
  test(
    '03 Pembatalan draf tanpa panen; panen tanggal saja dan berat nol',
    () async {
      final repo = repos['farmer']!;
      expect(
        (await confirm(repo, {
          'p_schedule_id': schedules['draft'],
          'p_action': 'cancel',
          'p_reason': 'Synthetic cancel',
        }))['status'],
        'cancelled',
      );
      for (final label in ['harvest', 'zero']) {
        expect(
          (await confirm(repo, {
            'p_schedule_id': schedules[label],
            'p_action': 'harvest',
            'p_date': '2026-05-05',
            'p_yield': label == 'zero' ? 0 : null,
          }))['status'],
          'harvested',
        );
        final saved = await repo.schedule(schedules[label]);
        final harvest = harvestOf(saved['schedule'])!;
        expect(harvest['estimated_harvest_date'], '2026-05-05');
        expect(harvest['actual_harvest_date'], '2026-05-05');
        expect(harvest['actual_yield'], label == 'zero' ? 0 : isNull);
      }
    },
  );
  test(
    '04 Pencarian, izin kategori, proyeksi pemilik/tengkulak/desa',
    () async {
      final repo = repos['farmer']!;
      final owner = (await repo.searchRecipient(
        lands['a'],
        'land_owner',
        accounts['owner']['email'],
      )).single;
      await repo.grantAccess(lands['a'], owner, const AccessScope(land: true));
      var shared = await repos['owner']!.partnerLands();
      expect(shared.any((r) => r['land_id'] == lands['a']), true);
      expect(shared.any((r) => r['land_id'] == lands['b']), false);
      expect(shared.single['planting_date'], isNull);
      expect(shared.single['estimate'], isNull);
      await repo.grantAccess(
        lands['b'],
        owner,
        const AccessScope(land: true, schedule: true, estimate: true),
      );
      final broker = (await repo.searchRecipient(
        lands['a'],
        'broker',
        accounts['broker']['email'],
      )).single;
      await repo.grantAccess(
        lands['a'],
        broker,
        const AccessScope(estimate: true),
      );
      final brokerRows = await repos['broker']!.brokerEstimates();
      expect(brokerRows, hasLength(1));
      expect(brokerRows.single.keys.toSet(), {
        'land_name',
        'district',
        'estimate',
      });
      final official = (await repo.searchRecipient(
        lands['a'],
        'village_official',
        accounts['official']['email'],
      )).single;
      await repo.grantAccess(
        lands['a'],
        official,
        const AccessScope(estimate: true),
      );
      final summary = await repos['official']!.districtSummary();
      expect((summary['estimates'] as List).single['land_count'], 1);
      await expectLater(
        repo.grantAccess(
          lands['outside'],
          official,
          const AccessScope(estimate: true),
        ),
        throwsA(isA<PostgrestException>()),
      );
      expect(await repos['owner']!.permissions(), isEmpty);
      expect(await repo.permissions(), hasLength(4));
    },
  );
  test('05 Notifikasi nyata tanpa reminder dan read_at', () async {
    final repo = repos['farmer']!;
    final notices = await repo.notifications();
    final notice = notices.firstWhere(
      (n) =>
          n['schedule_id'] == schedules['a'] && n['event_type'] == 'reschedule',
    );
    expect(notice['reminder_id'], isNull);
    await repo.markNotificationRead(notice['id']);
    final read = (await repo.notifications()).firstWhere(
      (n) => n['id'] == notice['id'],
    );
    expect(read['read_at'], isNotNull);
    final target = await repo.notificationDestination(read);
    expect(target!.arguments, schedules['a']);
    expect(target.route, '/petani/detail-jadwal');
  });
  test('06 Dua sesi: cabut saat online dan offline; validasi ulang setelah reconnect', () async {
    final repo = repos['farmer']!;
    final permissions = await repo.permissions();
    final a = permissions.singleWhere(
      (r) =>
          r['land_id'] == lands['a'] &&
          r['recipient_id'] == accounts['owner']['id'],
    );
    final b = permissions.singleWhere(
      (r) =>
          r['land_id'] == lands['b'] &&
          r['recipient_id'] == accounts['owner']['id'],
    );
    final transport = SupabaseFeatureSession(clients['owner']!);
    transports.add(transport);
    final connected = Completer<void>();
    final arrived = Completer<DateTime>();
    await transport.listen(
      accounts['owner']['id'],
      (_) {
        if (!arrived.isCompleted) {
          arrived.complete(DateTime.now().toUtc());
        }
      },
      (ok) {
        if (ok && !connected.isCompleted) {
          connected.complete();
        }
      },
    );
    await connected.future.timeout(const Duration(seconds: 20));
    await repo.updateAccess(
      a['permission_id'],
      const AccessScope(),
      revoke: true,
    );
    await arrived.future.timeout(const Duration(seconds: 20));
    expect(
      (await repos['owner']!.partnerLands()).any(
        (r) => r['land_id'] == lands['a'],
      ),
      false,
    );
    expect(
      (await repos['owner']!.partnerLands()).any(
        (r) => r['land_id'] == lands['b'],
      ),
      true,
    );
    expect(await repos['broker']!.brokerEstimates(), isNotEmpty);
    await transport.stop();
    await repo.updateAccess(
      b['permission_id'],
      const AccessScope(),
      revoke: true,
    );
    final reconnected = Completer<void>();
    await transport.listen(accounts['owner']['id'], (_) {}, (ok) {
      if (ok && !reconnected.isCompleted) {
        reconnected.complete();
      }
    });
    await reconnected.future.timeout(const Duration(seconds: 20));
    expect(await repos['owner']!.partnerLands(), isEmpty);
    await transport.stop();
  }, timeout: const Timeout(Duration(seconds: 90)));
  test('07 Penarikan seluruh izin mempertahankan akun', () async {
    await repos['farmer']!.withdrawConsent();
    expect((await repos['farmer']!.consent())['status'], 'withdrawn');
    expect(await repos['broker']!.brokerEstimates(), isEmpty);
    expect((await repos['official']!.districtSummary())['estimates'], isEmpty);
    expect(
      await clients['farmer']!
          .from('profiles')
          .select('id')
          .eq('id', accounts['farmer']['id'])
          .single(),
      isNotEmpty,
    );
  });
  test(
    '08 Edge hapus akun: password salah ditolak, selesai baru bersihkan sesi',
    () async {
      final repo = repos['delete']!;
      await expectLater(
        repo.deleteAccount('HAPUS', 'incorrect-synthetic-password'),
        throwsA(isA<FunctionException>()),
      );
      expect((await clients['delete']!.auth.getUser()).user, isNotNull);
      expect(
        await repo.deleteAccount('HAPUS', accounts['delete']['password']),
        AccountDeletionResult.deleted,
      );
      await repo.signOut();
      expect(clients['delete']!.auth.currentSession, isNull);
      await expectLater(
        clients['delete']!.auth.signInWithPassword(
          email: accounts['delete']['email'],
          password: accounts['delete']['password'],
        ),
        throwsA(isA<AuthException>()),
      );
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );
}
