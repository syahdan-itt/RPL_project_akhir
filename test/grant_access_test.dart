import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/grant_access_page.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

import 'schedule_change_test.dart' show tapVisible;

class GrantRepository extends FeatureRepository {
  final List<JsonMap> saved = [];
  Completer<List<JsonMap>>? pending;
  @override
  Future<List<JsonMap>> searchRecipient(
    String land,
    String role,
    String query,
  ) async =>
      pending?.future ??
      [
        {'user_id': 'recipient', 'fullname': 'Penerima uji', 'role': role},
      ];
  @override
  Future<void> grantAccess(
    String land,
    JsonMap recipient,
    AccessScope scope,
  ) async {
    saved.add(scope.toJson());
    throw StateError('Rejected');
  }
}

Future<void> choose(WidgetTester t, int field, String label) async {
  final dropdown = find.byKey(
    ValueKey(field == 0 ? 'grant-land' : 'grant-role'),
  );
  if (dropdown.evaluate().isEmpty) {
    await t.scrollUntilVisible(
      dropdown,
      -180,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await t.ensureVisible(dropdown);
  await t.tap(dropdown);
  await t.pumpAndSettle();
  await t.tap(find.text(label).last);
  await t.pumpAndSettle();
}

void main() {
  test('Mask kategori sesuai peran', () {
    const all = AccessScope(land: true, schedule: true, estimate: true);
    expect(all.forRole('broker').toJson(), {
      'share_land': false,
      'share_schedule': false,
      'share_estimate': true,
    });
    expect(all.forRole('village_official').schedule, false);
    expect(all.forRole('farmer').any, false);
  });
  testWidgets(
    'Ganti peran membersihkan penerima dan kategori; gagal simpan bukan sukses',
    (t) async {
      final repo = GrantRepository();
      await t.pumpWidget(
        MaterialApp(
          home: FeaturePage(
            title: 'Akses',
            child: GrantAccessForm(
              lands: const [
                {'id': 'land', 'name': 'A'},
              ],
              repository: repo,
            ),
          ),
        ),
      );
      await choose(t, 0, 'A');
      await t.enterText(find.byType(TextField), 'uji@example.invalid');
      await tapVisible(t, 'Cari penerima');
      await tapVisible(t, 'Penerima uji');
      await tapVisible(t, 'Jadwal tanam');
      await choose(t, 1, 'Tengkulak');
      expect(find.text('Jadwal tanam'), findsNothing);
      expect(find.text('Penerima uji'), findsNothing);
      await tapVisible(t, 'Beri Akses');
      expect(repo.saved, isEmpty);
      await t.scrollUntilVisible(
        find.text('Cari penerima'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tapVisible(t, 'Cari penerima');
      await tapVisible(t, 'Penerima uji');
      await tapVisible(t, 'Estimasi panen');
      await tapVisible(t, 'Beri Akses');
      await tapVisible(t, 'Konfirmasi');
      expect(repo.saved.single, {
        'share_land': false,
        'share_schedule': false,
        'share_estimate': true,
      });
      expect(find.textContaining('Akses belum diberikan'), findsOneWidget);
    },
  );
  testWidgets('Hasil pencarian lama diabaikan setelah peran berubah', (
    t,
  ) async {
    final repo = GrantRepository()..pending = Completer<List<JsonMap>>();
    await t.pumpWidget(
      MaterialApp(
        home: FeaturePage(
          title: 'Akses',
          child: GrantAccessForm(
            lands: const [
              {'id': 'land', 'name': 'A'},
            ],
            repository: repo,
          ),
        ),
      ),
    );
    await choose(t, 0, 'A');
    await t.enterText(find.byType(TextField), 'uji@example.invalid');
    await t.tap(find.text('Cari penerima'));
    await t.pump();
    await choose(t, 1, 'Tengkulak');
    repo.pending!.complete([
      {'user_id': 'old', 'fullname': 'Hasil lama', 'role': 'land_owner'},
    ]);
    await t.pumpAndSettle();
    expect(find.text('Hasil lama'), findsNothing);
    expect(repo.saved, isEmpty);
  });
}
