import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/petani_pages.dart';

void main() {
  test('Waktu selesai dan catatan kosong', () {
    expect(
      journalPatch('done', '', DateTime.utc(2027))['completed_at'],
      isNotNull,
    );
    expect(
      journalPatch('postponed', '', DateTime.utc(2027))['completed_at'],
      isNull,
    );
  });
  testWidgets('Batal lalu nol baris mempertahankan catatan', (t) async {
    int calls = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: JournalEditor(
              const {
                'name': 'Uji',
                'status': 'done',
                'planned_date': '2027-01-01',
                'planting_schedules': {
                  'lands': {'name': 'A'},
                  'planting_date': '2027-01-01',
                },
              },
              (row) async {
                calls++;
                expect(row['completed_at'], isNull);
                return false;
              },
            ),
          ),
        ),
      ),
    );
    await t.enterText(find.byType(TextFormField), 'Pagi');
    for (final label in ['Simpan', 'Batal', 'Ditunda', 'Simpan']) {
      await t.tap(find.text(label));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(calls, 1);
    expect(find.text('Pagi'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
  testWidgets('Respons lama tidak mengganti lahan', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JournalList(
            [
              for (final id in ['A', 'B'])
                {
                  'id': id,
                  'lands': {'name': id, 'location': 'Desa'},
                  'planting_date': '2027-01-01',
                },
            ],
            null,
            load: (id) async {
              if (id == 'A') {
                await Future<void>.delayed(const Duration(seconds: 8));
              }
              return [
                {
                  'name': 'Pupuk',
                  'id': id,
                  'schedule_id': id,
                  'status': 'done',
                  'planned_date': '2027-01-02',
                },
              ];
            },
          ),
        ),
      ),
    );
    await t.tap(find.byType(DropdownButton<String>));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.textContaining('B ·').last);
    await t.pump();
    await t.pump(const Duration(seconds: 10));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('B')), findsOneWidget);
    expect(find.byKey(const ValueKey('A')), findsNothing);
  });
}
