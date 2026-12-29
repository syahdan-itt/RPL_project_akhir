import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/pemilik_lahan/presentation/pages/pemilik_lahan_pages.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';

import 'schedule_change_test.dart' show tapVisible;

class PartnerRepository extends FeatureRepository {
  List<JsonMap> rows = [
    {'land_id': 'A', 'land_name': 'Blok A', 'district': 'Uji', 'area': 0},
  ];
  @override
  Future<List<JsonMap>> partnerLands() async => rows;
}

void main() {
  testWidgets(
    'Kolom tak dibagikan berbeda dari nol; tidak ada aksi edit/jurnal',
    (t) async {
      await t.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PartnerLandDetails(
                row: {
                  'land_name': 'A',
                  'district': 'Uji',
                  'area': 0,
                  'planting_date': null,
                  'location': null,
                },
              ),
            ),
          ),
        ),
      );
      expect(find.text('Luas (ha): 0'), findsOneWidget);
      expect(
        find.text('Tanggal tanam: Tidak dibagikan atau belum tersedia'),
        findsOneWidget,
      );
      expect(find.text('Jurnal'), findsNothing);
      expect(find.text('Edit'), findsNothing);
    },
  );
  testWidgets('A muncul B tersembunyi; pencabutan menghapus daftar lama', (
    t,
  ) async {
    final repo = PartnerRepository();
    await t.pumpWidget(
      MaterialApp(home: PemilikLahanListPage(repository: repo)),
    );
    await t.pumpAndSettle();
    expect(find.text('Blok A'), findsOneWidget);
    expect(find.text('Blok B'), findsNothing);
    repo.rows = [];
    await tapVisible(t, 'Muat ulang lahan');
    expect(find.text('Blok A'), findsNothing);
    expect(find.textContaining('Belum ada lahan mitra'), findsOneWidget);
  });
}
