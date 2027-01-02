import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  AuthRepository(this._client);

  factory AuthRepository.supabase() {
    return AuthRepository(Supabase.instance.client);
  }

  final SupabaseClient _client;

  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  Future<bool> signUp({
    required String fullname,
    required String contact,
    required bool consent,
    required String email,
    required String password,
  }) async {
    if (!consent) throw ArgumentError('Persetujuan wajib');
    final response = await _client.auth.signUp(
      data: {
        'fullname': fullname,
        'contact': contact,
        'consent': consent,
        'policy_version': 'G2-v2',
      },
      email: email,
      password: password,
    );
    return response.session != null;
  }

  Future<void> signOut() => _client.auth.signOut();
}
