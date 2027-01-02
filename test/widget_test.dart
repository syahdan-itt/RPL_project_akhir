import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/auth/presentation/pages/auth_gate.dart';
import 'package:rpl_flutter/features/auth/presentation/pages/auth_pages.dart';
import 'package:rpl_flutter/features/auth/data/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeAuth extends Fake implements AuthRepository {
  int calls = 0;
  @override
  Future<void> signIn({required String email, required String password}) async {
    calls++;
    throw const AuthException('Invalid login credentials');
  }

  @override
  Future<bool> signUp({
    required String fullname,
    required String contact,
    required bool consent,
    required String email,
    required String password,
  }) async {
    calls++;
    expect(consent, true);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    throw Exception();
  }
}

class SuccessfulAuth extends FakeAuth {
  @override
  Future<bool> signUp({
    required String fullname,
    required String contact,
    required bool consent,
    required String email,
    required String password,
  }) async {
    calls++;
    expect(consent, isTrue);
    return true;
  }
}

void main() {
  test('Empat peran terpisah', () {
    for (final r in roleHomes.keys) {
      for (final h in roleHomes.entries) {
        expect(allowed(r, h.value), r == h.key);
      }
    }
    expect(allowed('', '/petani'), false);
  });
  testWidgets('Persetujuan, tolak, ketuk ganda dan kegagalan', (t) async {
    final repo = FakeAuth();
    await t.pumpWidget(MaterialApp(home: AuthPages(repository: repo)));
    Future<void> tap(String label) async {
      final f = find.text(label);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    for (final reject in [true, false]) {
      await tap('Daftar sebagai Petani');
      for (final e in [
        'Uji',
        'uji@example.org',
        '',
        '12345678',
      ].asMap().entries) {
        await t.enterText(find.byType(TextField).at(e.key), e.value);
      }
      await tap('Lanjutkan');
      if (reject) {
        await tap('Tolak dan kembali');
        expect(repo.calls, 0);
        continue;
      }
      final box = find.byType(Checkbox);
      await t.ensureVisible(box);
      await t.pumpAndSettle();
      await t.tap(box);
      await t.pumpAndSettle();
      final b = find.text('Daftar sebagai Petani');
      await t.ensureVisible(b);
      await t.pumpAndSettle();
      await t.tap(b);
      await t.tap(b);
      await t.pumpAndSettle();
      expect(repo.calls, 1);
      expect(find.text('Penggunaan Data'), findsOneWidget);
    }
  });

  testWidgets('Login menampilkan pesan kredensial salah', (t) async {
    final repo = FakeAuth();
    await t.pumpWidget(MaterialApp(home: AuthPages(repository: repo)));
    await t.enterText(find.byType(TextField).at(0), 'uji@example.org');
    await t.enterText(find.byType(TextField).at(1), 'salah');
    final submit = find.widgetWithText(FilledButton, 'Masuk');
    await t.ensureVisible(submit);
    await t.tap(submit);
    await t.pumpAndSettle();
    expect(repo.calls, 1);
    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
  });

  testWidgets('Persetujuan berhasil mengirim sekali dan kembali ke masuk', (
    t,
  ) async {
    final repo = SuccessfulAuth();
    await t.pumpWidget(MaterialApp(home: AuthPages(repository: repo)));
    await t.tap(find.text('Daftar sebagai Petani'));
    await t.enterText(find.byType(TextField).at(0), 'Uji');
    await t.enterText(find.byType(TextField).at(1), 'uji@example.org');
    await t.enterText(find.byType(TextField).at(2), '08123456789');
    await t.enterText(find.byType(TextField).at(3), '12345678');
    final next = find.widgetWithText(FilledButton, 'Lanjutkan');
    await t.enterText(find.byType(TextField).at(0), 'Uji');
    await t.enterText(find.byType(TextField).at(1), 'uji@example.org');
    await t.enterText(find.byType(TextField).at(2), '08123456789');
    await t.enterText(find.byType(TextField).at(3), '12345678');
    await t.ensureVisible(next);
    await t.tap(next);
    await t.pumpAndSettle();
    final consent = find.byType(Checkbox);
    await t.ensureVisible(consent);
    await t.tap(consent);
    await t.pumpAndSettle();
    final submit = find.widgetWithText(FilledButton, 'Daftar sebagai Petani');
    await t.ensureVisible(submit);
    await t.tap(submit);
    await t.tap(submit);
    await t.pumpAndSettle();
    expect(repo.calls, 1);
    expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
    expect(
      find.textContaining('Periksa email untuk verifikasi'),
      findsOneWidget,
    );
  });
}
