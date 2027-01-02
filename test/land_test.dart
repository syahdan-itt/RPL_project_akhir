import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/petani_pages.dart';

void main() {
  test('Koordinat dan luas', () {
    expect(landError('latitude', '', ''), isNull);
    expect(landError('latitude', '', '12'), isNotNull);
    expect(landError('longitude', '181', '12'), isNotNull);
    expect(landError('area', '0', ''), isNotNull);
    expect(landNumber('1,5'), 1.5);
  });
  testWidgets('Form tanpa kecamatan', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: LandEditor({'districts': []})),
        ),
      ),
    );
    expect(find.text('Kecamatan belum tersedia.'), findsOneWidget);
    await t.ensureVisible(find.text('Simpan Lahan'));
    await t.tap(find.text('Simpan Lahan'));
    await t.pump();
    expect(find.text('Pilih kecamatan').last, findsOneWidget);
  });
}
