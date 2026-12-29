import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/harvest_page.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

import 'schedule_change_test.dart' show changeFixture, tapVisible;

class HarvestRepository extends FeatureRepository {
  final List<JsonMap> requests = [];
  bool fail = false;
  @override
  Future<JsonMap> changeSchedule(JsonMap p) async {
    requests.add(p);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (fail && p['p_confirm'] == true) {
      throw StateError('Failed');
    }
    return {
      'saved': p['p_confirm'],
      'status': 'harvested',
      'revision': 'harvest-revision',
    };
  }
}

JsonMap harvestFixture() {
  final data = changeFixture();
  data['schedule']['planting_date'] = '2026-01-15';
  return data;
}

void main() {
  testWidgets(
    'Tanggal wajib dan hasil negatif ditolak; gagal simpan mempertahankan estimasi',
    (t) async {
      final repo = HarvestRepository()..fail = true;
      await t.pumpWidget(
        MaterialApp(
          home: FeaturePage(
            title: 'Panen',
            child: HarvestForm(
              data: harvestFixture(),
              repository: repo,
              onReload: () async {},
            ),
          ),
        ),
      );
      await tapVisible(t, 'Catat Panen');
      expect(repo.requests, isEmpty);
      await t.enterText(find.byType(TextField).at(0), '2026-05-05');
      await t.enterText(find.byType(TextField).at(1), '-1');
      await tapVisible(t, 'Catat Panen');
      expect(repo.requests, isEmpty);
      await t.enterText(find.byType(TextField).at(1), 'NaN');
      await tapVisible(t, 'Catat Panen');
      expect(repo.requests, isEmpty);
      await t.enterText(find.byType(TextField).at(1), '');
      await tapVisible(t, 'Catat Panen');
      await tapVisible(t, 'Simpan panen');
      expect(repo.requests.last['p_yield'], isNull);
      expect(find.textContaining('Panen belum tersimpan'), findsOneWidget);
      await t.scrollUntilVisible(
        find.textContaining('Estimasi panen:'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('5 Mei 2027'), findsOneWidget);
    },
  );
  for (final weight in ['', '0']) {
    testWidgets(
      'Tanggal saja atau berat $weight berhasil tanpa menimpa estimasi',
      (t) async {
        final repo = HarvestRepository();
        await t.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => FeaturePage(
                        title: 'Panen',
                        child: HarvestForm(
                          data: harvestFixture(),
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
        await t.enterText(find.byType(TextField).at(0), '2026-05-05');
        await t.enterText(find.byType(TextField).at(1), weight);
        await tapVisible(t, 'Catat Panen');
        await tapVisible(t, 'Kembali');
        expect(repo.requests.where((p) => p['p_confirm'] == true), isEmpty);
        await tapVisible(t, 'Catat Panen');
        await tapVisible(t, 'Simpan panen');
        expect(repo.requests.last['p_yield'], weight.isEmpty ? isNull : 0);
        expect(repo.requests.last.containsKey('estimated_harvest_date'), false);
        expect(find.text('Buka'), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
  }
}
