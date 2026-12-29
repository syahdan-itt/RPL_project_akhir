import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/manage_access_page.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

import 'schedule_change_test.dart' show tapVisible;

class ManageRepository extends FeatureRepository {
  final List<String> revoked = [];
  bool fail = true;
  @override
  Future<void> updateAccess(
    String id,
    AccessScope scope, {
    bool revoke = false,
  }) async {
    if (fail) {
      throw StateError('No update');
    }
    if (revoke) {
      revoked.add(id);
    }
  }
}

JsonMap permissionFixture({String status = 'active'}) => {
  'permission_id': 'A-owner',
  'land_name': 'Blok A',
  'recipient_name': 'Pemilik uji',
  'recipient_role': 'land_owner',
  'status': status,
  'share_land': true,
  'share_schedule': true,
  'share_estimate': true,
};
void main() {
  testWidgets(
    'Konfirmasi menyebut penerima dan lahan; batal atau gagal tidak mencabut',
    (t) async {
      final repo = ManageRepository();
      await t.pumpWidget(
        MaterialApp(
          home: FeaturePage(
            title: 'Akses',
            child: ManageAccessForm(
              permission: permissionFixture(),
              repository: repo,
              onReload: () async {},
            ),
          ),
        ),
      );
      await tapVisible(t, 'Cabut Akses');
      expect(find.textContaining('Lahan: Blok A'), findsOneWidget);
      expect(find.text('Cabut akses Pemilik uji?'), findsOneWidget);
      await tapVisible(t, 'Kembali');
      expect(repo.revoked, isEmpty);
      await tapVisible(t, 'Cabut Akses');
      await tapVisible(t, 'Cabut akses');
      expect(repo.revoked, isEmpty);
      expect(find.text('Status: Aktif'), findsOneWidget);
      expect(
        find.textContaining('Perubahan izin belum tersimpan'),
        findsOneWidget,
      );
    },
  );
  testWidgets('Keberhasilan mencabut satu ID saja', (t) async {
    final repo = ManageRepository()..fail = false;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                c,
                MaterialPageRoute<void>(
                  builder: (_) => FeaturePage(
                    title: 'Akses',
                    child: ManageAccessForm(
                      permission: permissionFixture(),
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
    await tapVisible(t, 'Cabut Akses');
    await tapVisible(t, 'Cabut akses');
    expect(repo.revoked, ['A-owner']);
    expect(find.text('Buka'), findsOneWidget);
  });
  testWidgets('Izin dicabut hanya bisa dibaca', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: FeaturePage(
          title: 'Akses',
          child: ManageAccessForm(
            permission: permissionFixture(status: 'revoked'),
            repository: ManageRepository(),
            onReload: () async {},
          ),
        ),
      ),
    );
    expect(find.text('Cabut Akses'), findsNothing);
    expect(find.text('Simpan Cakupan'), findsNothing);
  });
}
