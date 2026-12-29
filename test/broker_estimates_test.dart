import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/tengkulak/presentation/pages/tengkulak_pages.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/estimate_detail_page.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';

import 'schedule_change_test.dart' show tapVisible;

class BrokerRepository extends FeatureRepository {
  List<JsonMap> rows = [
    {
      'land_name': 'Blok A',
      'district': 'Uji',
      'estimate': '2027-05-01',
      'contact': 'RAHASIA',
      'actual_yield': 100,
    },
  ];
  @override
  Future<List<JsonMap>> brokerEstimates() async => rows;
}

void main() {
  testWidgets(
    'Daftar dan detail hanya menampilkan tiga kolom; akses dicabut menghapus detail',
    (t) async {
      final repo = BrokerRepository();
      await t.pumpWidget(
        MaterialApp(
          home: TengkulakEstimateListPage(repository: repo),
          routes: {
            SharedEstimateDetailPage.routeName: (_) =>
                SharedEstimateDetailPage(repository: repo),
          },
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('RAHASIA'), findsNothing);
      expect(find.text('100'), findsNothing);
      await tapVisible(t, 'Blok A');
      expect(find.text('Estimasi panen: 1 Mei 2027'), findsOneWidget);
      repo.rows = [];
      await tapVisible(t, 'Periksa akses terbaru');
      expect(find.text('Blok A'), findsNothing);
      expect(find.textContaining('akses sudah dicabut'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('Blok A'), findsNothing);
      expect(find.textContaining('Belum ada estimasi'), findsOneWidget);
    },
  );
  testWidgets('Siklus berakhir tidak dapat dibuka dari referensi lama', (
    t,
  ) async {
    final repo = BrokerRepository()..rows = [];
    await t.pumpWidget(
      MaterialApp(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          settings: const RouteSettings(
            arguments: EstimateReference('Blok A', 'Uji', '2027-05-01'),
          ),
          builder: (_) => SharedEstimateDetailPage(repository: repo),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Blok A'), findsNothing);
    expect(find.textContaining('siklus berakhir'), findsOneWidget);
  });
}
