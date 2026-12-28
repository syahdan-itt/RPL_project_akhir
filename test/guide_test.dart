import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/perangkat_desa/presentation/pages/desa_pages.dart';

void main() {
  test('Validasi musim, rentang dan dosis', () {
    for (final e in {
      'season': '4',
      'end_date': '2026-01-01',
      'maturity_days': '0',
      'days_after_planting': '-1',
      'dose_kg_per_ha': '0',
      'stage_no': '1',
    }.entries) {
      expect(
        guideError(e.key, e.value, {'start_date': '2026-12-01'}, [1]),
        isNotNull,
      );
    }
    expect(guideError('days_after_planting', '7', {}, []), isNull);
    expect(guideError('dose_kg_per_ha', '50', {}, []), isNull);
  });
  testWidgets('Kesalahan di tahap yang sama', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: GuideForm(
              false,
              {
                'officer': {
                  'districts': {'name': 'Uji'},
                },
              },
              'stage',
              {
                'rice_varieties': {'name': 'Uji'},
                'version': 2,
                'fertilization_stages': [
                  {'stage_no': 1},
                ],
              },
            ),
          ),
        ),
      ),
    );
    for (final e in ['1', '7', 'Urea', '50'].asMap().entries) {
      await t.enterText(find.byType(TextFormField).at(e.key), e.value);
    }
    await t.tap(find.text('Simpan'));
    await t.pump();
    expect(find.text('Nomor sudah digunakan'), findsOneWidget);
    expect(find.text('Urea'), findsOneWidget);
  });
}
