import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/privacy_page.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_access_guard.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

import 'schedule_change_test.dart' show tapVisible;

class ConsentRepository extends FeatureRepository {
  int calls = 0;
  bool fail = true;
  @override
  Future<void> withdrawConsent() async {
    calls++;
    if (fail) {
      throw StateError('Offline');
    }
  }
}

void main() {
  tearDown(() => FeatureAccess.status.value = PrivacyStatus.active);
  testWidgets(
    'Batal tidak mengirim; kegagalan mempertahankan status dan dapat dicoba lagi',
    (t) async {
      final repo = ConsentRepository();
      await t.pumpWidget(
        MaterialApp(
          home: FeaturePage(
            title: 'Privasi',
            child: ConsentPanel(
              consent: const {'status': 'granted', 'policy_version': 'G2-v2'},
              repository: repo,
            ),
          ),
        ),
      );
      await tapVisible(t, 'Tarik Persetujuan');
      await tapVisible(t, 'Kembali');
      expect(repo.calls, 0);
      await tapVisible(t, 'Tarik Persetujuan');
      await tapVisible(t, 'Tarik persetujuan');
      expect(repo.calls, 1);
      expect(find.text('Status: Aktif'), findsOneWidget);
      expect(FeatureAccess.status.value, PrivacyStatus.active);
      repo.fail = false;
      await tapVisible(t, 'Tarik Persetujuan');
      await tapVisible(t, 'Tarik persetujuan');
      expect(FeatureAccess.status.value, PrivacyStatus.withdrawn);
      expect(find.text('Persetujuan ditarik. Akun tetap ada.'), findsOneWidget);
    },
  );
  testWidgets('Penarikan menghapus subtree privat pada rute lama', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: FeatureAccessGuard(child: Scaffold(body: Text('DATA PRIVAT'))),
      ),
    );
    expect(find.text('DATA PRIVAT'), findsOneWidget);
    FeatureAccess.suspend(PrivacyStatus.withdrawn);
    await t.pumpAndSettle();
    expect(find.text('DATA PRIVAT'), findsNothing);
    expect(find.textContaining('Akun Anda tetap ada'), findsOneWidget);
  });
}
