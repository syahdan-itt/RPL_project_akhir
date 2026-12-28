import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rpl_flutter/features/auth/presentation/pages/auth_gate.dart';

// Jalankan secara eksplisit dengan flutter test test_live/supabase_test.dart.
// Kredensial akun uji hanya dari proses lokal, jangan masukkan ke aset .env.
void main() {
  final env = Platform.environment;
  late SupabaseClient db;
  setUpAll(() async {
    dotenv.testLoad(fileInput: await File('.env').readAsString());
    final url = dotenv.get('SUPABASE_URL');
    if (Uri.parse(url).scheme != 'https') throw StateError('Gunakan HTTPS');
    db = SupabaseClient(url, dotenv.get('SUPABASE_PUBLISHABLE_KEY'));
  });
  tearDownAll(() async {
    await db.dispose();
  });
  test('Profil tidak terbaca tanpa sesi', () async {
    try {
      final data = await db.from('profiles').select('id').limit(1);
      expect(data, isEmpty);
    } on PostgrestException catch (e) {
      expect(e.code, '42501');
    }
  });
  test(
    'Masuk, periksa peran dan keluar',
    () async {
      final session = await db.auth.signInWithPassword(
        email: env['AYO_TEST_EMAIL']!,
        password: env['AYO_TEST_PASSWORD']!,
      );
      try {
        expect(await activeRole(db, session.user!.id), env['AYO_TEST_ROLE']);
      } finally {
        await db.auth.signOut(scope: SignOutScope.local);
      }
      expect(db.auth.currentSession, isNull);
    },
    skip: [
      'AYO_TEST_EMAIL',
      'AYO_TEST_PASSWORD',
      'AYO_TEST_ROLE',
    ].any((key) => env[key]?.isNotEmpty != true),
  );
}
