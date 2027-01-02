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
    await t.tap(find.text('Masuk'));
    await t.pumpAndSettle();
    expect(repo.calls, 1);
    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
  });
}
