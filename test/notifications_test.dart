import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/notifications_page.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

import 'schedule_change_test.dart' show tapVisible;

class NoticeRepository extends FeatureRepository {
  int readCalls = 0;
  bool fail = false;
  NoticeDestination? target = const NoticeDestination('/detail', 'schedule');
  @override
  Future<void> markNotificationRead(String id) async {
    readCalls++;
    if (fail) {
      throw StateError('Offline');
    }
  }

  @override
  Future<NoticeDestination?> notificationDestination(JsonMap row) async =>
      target;
}

JsonMap noticeFixture() => {
  'id': 'notice',
  'title': 'Tanggal Tanam Diubah',
  'message': 'Perubahan jadwal',
  'read_at': null,
  'created_at': '2027-01-01T00:00:00Z',
  'schedule_id': 'schedule',
  'reminder_id': null,
};
void main() {
  test(
    'Selisih absolut 60 detik lulus, 61 gagal, belum dikirim tidak terukur',
    () {
      expect(
        reminderWithinTarget('2027-01-01T00:00:00Z', '2027-01-01T00:01:00Z'),
        true,
      );
      expect(
        reminderWithinTarget('2027-01-01T00:00:00Z', '2026-12-31T23:59:00Z'),
        true,
      );
      expect(
        reminderWithinTarget('2027-01-01T00:00:00Z', '2027-01-01T00:01:01Z'),
        false,
      );
      expect(reminderWithinTarget('2027-01-01T00:00:00Z', null), isNull);
    },
  );
  testWidgets(
    'Notifikasi tanpa reminder membuka jadwal dan menyimpan baca sekali',
    (t) async {
      final repo = NoticeRepository();
      int reloads = 0;
      await t.pumpWidget(
        MaterialApp(
          home: FeaturePage(
            title: 'Notifikasi',
            child: NotificationList(
              rows: [noticeFixture()],
              repository: repo,
              onReload: () async {
                reloads++;
              },
            ),
          ),
          routes: {
            '/detail': (_) => const FeaturePage(
              title: 'Detail',
              child: Text('Detail terbaru'),
            ),
          },
        ),
      );
      await tapVisible(t, 'Tanggal Tanam Diubah');
      expect(repo.readCalls, 1);
      expect(find.text('Detail terbaru'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(reloads, 1);
      expect(find.textContaining('Sudah dibaca'), findsOneWidget);
      await tapVisible(t, 'Tanggal Tanam Diubah');
      expect(repo.readCalls, 1);
    },
  );
  testWidgets(
    'Gagal baca tetap belum dibaca; tujuan dicabut tidak membuka aksi lama',
    (t) async {
      final repo = NoticeRepository()..fail = true;
      await t.pumpWidget(
        MaterialApp(
          home: FeaturePage(
            title: 'Notifikasi',
            child: NotificationList(
              rows: [noticeFixture()],
              repository: repo,
              onReload: () async {},
            ),
          ),
        ),
      );
      await tapVisible(t, 'Tanggal Tanam Diubah');
      expect(find.textContaining('Belum dibaca'), findsOneWidget);
      repo.fail = false;
      repo.target = null;
      await tapVisible(t, 'Tanggal Tanam Diubah');
      expect(find.textContaining('Tidak ada aksi lama'), findsOneWidget);
      expect(find.textContaining('Sudah dibaca'), findsOneWidget);
    },
  );
}
