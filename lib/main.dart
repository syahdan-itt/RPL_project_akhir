import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/auth_gate.dart';
import 'features/auth/presentation/pages/auth_ui_preview_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/home/presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabasePublishableKey = dotenv.env['SUPABASE_PUBLISHABLE_KEY'];

  if (supabaseUrl == null ||
      supabaseUrl.isEmpty ||
      supabasePublishableKey == null ||
      supabasePublishableKey.isEmpty) {
    throw StateError(
      'Supabase belum dikonfigurasi. Isi SUPABASE_URL dan '
      'SUPABASE_PUBLISHABLE_KEY di file .env.',
    );
  }

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const String initialRoute = AuthUiPreviewPage.routeName;

  static final Map<String, WidgetBuilder> routes = {
    AuthGate.routeName: (context) => const AuthGate(),
    AuthUiPreviewPage.routeName: (context) => const AuthUiPreviewPage(),
    LoginPage.routeName: (context) => const LoginPage(),
    HomePage.routeName: (context) => const HomePage(),
  };

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RPL Flutter',
      theme: AppTheme.light,
      initialRoute: initialRoute,
      routes: routes,
    );
  }
}
