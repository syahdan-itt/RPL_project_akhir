import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/petani_pages.dart';

void main() {
  test('HSS HST dan kebutuhan pupuk', () {
    final plant = DateTime.utc(2027, 1, 15);
    expect(
      estimatedDate('HSS', 120, plant, DateTime.utc(2027)),
      DateTime.utc(2027, 5),
    );
    expect(estimatedDate('HST', 110, plant, null), DateTime.utc(2027, 5, 5));
    expect(estimatedDate('HSS', 120, plant, null), isNull);
    expect(estimatedDate('HSS', 120, plant, DateTime.utc(2027, 2)), isNull);
    expect(fertilizerKg(50, 1.5), 75);
  });
  test('Aksi kelima status', () {
    for (final e in {
      'draft': 2,
      'active': 4,
      'rescheduled': 4,
      'cancelled': 0,
      'harvested': 0,
    }.entries) {
      expect(scheduleActions(e.key), hasLength(e.value));
    }
  });
  testWidgets('Tanpa lahan', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PlantForm({'lands': [], 'versions': [], 'katam': []}, null),
        ),
      ),
    );
    expect(find.textContaining('Tambahkan lahan'), findsOneWidget);
    expect(find.text('Pratinjau'), findsNothing);
  });

  testWidgets('Pratinjau tanpa menulis, konfirmasi ganda dan gagal', (t) async {
    int calls = 0;
    final request = ScheduleRequest(
      {'name': 'Uji', 'area': 1.5},
      {
        'rice_varieties': {'name': 'Padi'},
        'version': 1,
        'basis': 'HST',
        'maturity_days': 110,
      },
      {},
      DateTime.utc(2027, 1, 15),
      null,
      DateTime.utc(2027, 5, 5),
    );
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SchedulePreview(
              request,
              const {'activities': []},
              activate: () async {
                calls++;
                await Future<void>.delayed(const Duration(milliseconds: 300));
                return {'schedule_id': null};
              },
            ),
          ),
        ),
      ),
    );
    expect(calls, 0);
    final button = find.text('Konfirmasi dan aktifkan');
    await t.ensureVisible(button);
    await t.pumpAndSettle();
    await t.tap(button);
    await t.tap(button);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(calls, 1);
    expect(find.textContaining('belum terkonfirmasi'), findsOneWidget);
    expect(find.text('Aktif'), findsNothing);
  });
}
