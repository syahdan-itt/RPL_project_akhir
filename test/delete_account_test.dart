import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/delete_account_page.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_access_guard.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

import 'schedule_change_test.dart' show tapVisible;

class DeleteRepository extends FeatureRepository {
  int calls = 0;
  int signouts = 0;
  bool fail = false;
  AccountDeletionResult result = AccountDeletionResult.accepted;
  @override
  Future<AccountDeletionResult> deleteAccount(
    String confirmation,
    String password,
  ) async {
    calls++;
    expect(confirmation, 'HAPUS');
    expect(password, isNotEmpty);
    if (fail) {
      throw StateError('Rejected');
    }
    return result;
  }

  @override
  Future<void> signOut() async {
    signouts++;
  }
}

Future<void> fillDelete(WidgetTester t) async {
  final password = find.byType(TextField).at(0);
  await t.ensureVisible(password);
  await t.enterText(password, 'isolated-test-value');
  await t.enterText(find.byType(TextField).at(1), 'HAPUS');
  final check = find.byType(CheckboxListTile);
  await t.ensureVisible(check);
  await t.tap(check);
  await t.pumpAndSettle();
}

void main() {
  tearDown(() => FeatureAccess.status.value = PrivacyStatus.active);
  test('Status diterima berbeda dari penghapusan selesai', () {
    expect(deletionResult(202, {}), AccountDeletionResult.accepted);
    expect(
      deletionResult(200, {'message': 'Deleted'}),
      AccountDeletionResult.deleted,
    );
    expect(
      () => deletionResult(200, {'message': 'Accepted'}),
      throwsStateError,
    );
    expect(() => deletionResult(409, {}), throwsStateError);
  });
  testWidgets('Batal dan kegagalan tidak menghapus akun atau sesi', (t) async {
    final repo = DeleteRepository()..fail = true;
    await t.pumpWidget(
      MaterialApp(
        home: FeaturePage(
          title: 'Hapus',
          child: DeleteAccountForm(repository: repo),
        ),
      ),
    );
    await fillDelete(t);
    await tapVisible(t, 'Hapus Akun');
    await t.tap(find.widgetWithText(TextButton, 'Kembali').last);
    await t.pumpAndSettle();
    expect(repo.calls, 0);
    await t.scrollUntilVisible(
      find.byType(TextField).first,
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.enterText(find.byType(TextField).first, 'isolated-test-value');
    await tapVisible(t, 'Hapus Akun');
    await tapVisible(t, 'Ya, hapus akun');
    expect(repo.signouts, 0);
    expect(FeatureAccess.status.value, PrivacyStatus.active);
    expect(find.textContaining('Permintaan gagal.'), findsOneWidget);
    expect(
      t.widget<TextField>(find.byType(TextField).first).controller!.text,
      isEmpty,
    );
  });
  for (final result in AccountDeletionResult.values) {
    testWidgets('Respons $result ditampilkan sesuai server', (t) async {
      final repo = DeleteRepository()..result = result;
      await t.pumpWidget(
        MaterialApp(
          home: FeaturePage(
            title: 'Hapus',
            child: DeleteAccountForm(repository: repo),
          ),
        ),
      );
      await fillDelete(t);
      await tapVisible(t, 'Hapus Akun');
      await tapVisible(t, 'Ya, hapus akun');
      expect(repo.calls, 1);
      expect(repo.signouts, result == AccountDeletionResult.deleted ? 1 : 0);
      expect(
        FeatureAccess.status.value,
        result == AccountDeletionResult.deleted
            ? PrivacyStatus.deleted
            : PrivacyStatus.active,
      );
      expect(
        find.textContaining(
          result == AccountDeletionResult.deleted
              ? 'Akun telah dihapus sesuai'
              : 'Permintaan penghapusan diterima',
        ),
        findsOneWidget,
      );
    });
  }
}
