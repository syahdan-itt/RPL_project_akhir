import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/schedule_cancel_page.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

import 'schedule_change_test.dart' show changeFixture, tapVisible;

class CancelRepository extends FeatureRepository {
  final List<JsonMap> requests = [];
  bool fail = false;
  @override
  Future<JsonMap> changeSchedule(JsonMap p) async {
    requests.add(p);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    if (fail && p['p_confirm'] == true) {
      throw StateError('Failure');
    }
    return {
      'saved': p['p_confirm'],
      'status': 'cancelled',
      'revision': 'revision',
    };
  }
}

void main() {
  testWidgets(
    'Alasan spasi, batal dialog dan kegagalan mempertahankan status',
    (t) async {
      final repo = CancelRepository();
      await t.pumpWidget(
        MaterialApp(
          home: FeaturePage(
            title: 'Batal',
            child: CancelScheduleForm(
              data: changeFixture(status: 'draft'),
              repository: repo,
              onReload: () async {},
            ),
          ),
        ),
      );
      await t.enterText(find.byType(TextField), '   ');
      await tapVisible(t, 'Batalkan Jadwal');
      expect(repo.requests, isEmpty);
      await t.enterText(find.byType(TextField), 'Air tidak tersedia');
      await tapVisible(t, 'Batalkan Jadwal');
      await tapVisible(t, 'Kembali');
      expect(repo.requests, hasLength(1));
      expect(repo.requests.single['p_confirm'], false);
      repo.fail = true;
      await tapVisible(t, 'Batalkan Jadwal');
      await tapVisible(t, 'Ya, batalkan');
      expect(find.textContaining('Jadwal belum dibatalkan'), findsOneWidget);
      expect(find.text('Status: Draf'), findsOneWidget);
    },
  );
  for (final status in ['draft', 'active', 'rescheduled']) {
    testWidgets('Pembatalan $status berhasil dan cegah kirim ganda', (t) async {
      final repo = CancelRepository();
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => FeaturePage(
                      title: 'Batal',
                      child: CancelScheduleForm(
                        data: changeFixture(status: status),
                        repository: repo,
                        onReload: () async {},
                      ),
                    ),
                  ),
                ),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      );
      await tapVisible(t, 'Buka');
      await t.enterText(find.byType(TextField), 'Uji pembatalan');
      final button = find.text('Batalkan Jadwal');
      await t.tap(button);
      await t.tap(button);
      await t.pumpAndSettle();
      await tapVisible(t, 'Ya, batalkan');
      expect(repo.requests.where((r) => r['p_confirm'] == true), hasLength(1));
      expect(find.text('Buka'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
