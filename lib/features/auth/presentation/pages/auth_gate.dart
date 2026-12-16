import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../home/presentation/pages/home_page.dart';
import 'login_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  static const String routeName = '/';

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;

    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Gagal memuat sesi: ${snapshot.error}'),
            ),
          );
        }

        final session = snapshot.data?.session ?? auth.currentSession;
        if (session == null) {
          return const LoginPage();
        }

        return HomePage(email: session.user.email);
      },
    );
  }
}
