import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../auth/data/auth_repository.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.email});

  static const String routeName = '/home';

  final String? email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: [
          IconButton(
            onPressed: () async {
              try {
                await AuthRepository.supabase().signOut();
              } on AuthException catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error.message)),
                );
              } on Exception {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Gagal keluar. Coba lagi.'),
                  ),
                );
              }
            },
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Text(
          email == null ? 'Selamat datang' : 'Selamat datang, $email',
        ),
      ),
    );
  }
}
