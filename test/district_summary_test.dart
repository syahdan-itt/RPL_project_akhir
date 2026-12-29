import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/perangkat_desa/presentation/pages/district_summary_page.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';

class DistrictRepository extends FeatureRepository {
  bool fail = true;
  @override
  Future<JsonMap> districtSummary() async {
    if (fail) {
      throw StateError('Offline');
    }
    return {'district': 'Uji', 'estimates': []};
  }
}

void main() {
  testWidgets(
    'Subtotal tidak dijumlahkan; perubahan bulan cepat dan bulan kosong',
    (t) async {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DistrictSummaryView(
              initialMonth: DateTime(2027, 1),
              onReload: () async {},
              data: const {
                'district': 'Uji',
                'estimates': [
                  {
                    'harvest_month': '2027-01-01',
                    'variety': 'Inpari 32',
                    'land_count': 1,
                  },
                  {
                    'harvest_month': '2027-01-01',
                    'variety': 'Inpari 33',
                    'land_count': 1,
                  },
                  {
                    'harvest_month': '2027-03-01',
                    'variety': 'Inpari 42',
                    'land_count': 3,
                  },
                ],
              },
            ),
          ),
        ),
      );
      expect(find.text('1 lahan unik'), findsNWidgets(2));
      expect(find.text('2 lahan'), findsNothing);
      await t.tap(find.byTooltip('Bulan berikutnya'));
      await t.tap(find.byTooltip('Bulan berikutnya'));
      await t.pump();
      expect(find.text('Inpari 42'), findsOneWidget);
      expect(find.text('Inpari 32'), findsNothing);
      await t.tap(find.byTooltip('Bulan sebelumnya'));
      await t.pump();
      expect(find.text('Belum ada estimasi untuk bulan ini.'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('Kegagalan dapat dicoba lagi tanpa menampilkan rekap lama', (
    t,
  ) async {
    final repo = DistrictRepository();
    await t.pumpWidget(MaterialApp(home: DesaRecapPage(repository: repo)));
    await t.pumpAndSettle();
    expect(find.textContaining('Data tidak tersedia'), findsOneWidget);
    repo.fail = false;
    await t.tap(find.text('Coba lagi'));
    await t.pumpAndSettle();
    expect(find.text('Kecamatan Uji'), findsOneWidget);
    expect(find.text('Belum ada estimasi untuk bulan ini.'), findsOneWidget);
  });
}
