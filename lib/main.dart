import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/auth_gate.dart';
import 'features/auth/presentation/pages/auth_pages.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/petani/presentation/pages/petani_pages.dart';
import 'features/pemilik_lahan/presentation/pages/pemilik_lahan_pages.dart';
import 'features/tengkulak/presentation/pages/tengkulak_pages.dart';
import 'features/perangkat_desa/presentation/pages/desa_pages.dart';
import 'features/shared/presentation/pages/shared_pages.dart';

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

  static const String initialRoute = AuthGate.routeName;

  static final Map<String, WidgetBuilder> routes = {
    AuthGate.routeName: (context) => const AuthGate(),
    AuthPages.routeName: (context) => const AuthPages(),
    LoginPage.routeName: (context) => const LoginPage(),
    HomePage.routeName: (context) => const HomePage(),
    PetaniHomePage.routeName: (context) => const PetaniHomePage(),
    PetaniLandListPage.routeName: (context) => const PetaniLandListPage(),
    PetaniAddLandPage.routeName: (context) => const PetaniAddLandPage(),
    PetaniLandDetailPage.routeName: (context) => const PetaniLandDetailPage(),
    PetaniScheduleListPage.routeName: (context) =>
        const PetaniScheduleListPage(),
    PetaniScheduleFormPage.routeName: (context) =>
        const PetaniScheduleFormPage(),
    PetaniSchedulePreviewPage.routeName: (context) =>
        const PetaniSchedulePreviewPage(),
    PetaniScheduleDetailPage.routeName: (context) =>
        const PetaniScheduleDetailPage(),
    PetaniScheduleAdjustmentPage.routeName: (context) =>
        const PetaniScheduleAdjustmentPage(),
    PetaniJournalPage.routeName: (context) => const PetaniJournalPage(),
    PetaniActivityDetailPage.routeName: (context) =>
        const PetaniActivityDetailPage(),
    PetaniHarvestPage.routeName: (context) => const PetaniHarvestPage(),
    PetaniShareDataPage.routeName: (context) => const PetaniShareDataPage(),
    PetaniGrantAccessPage.routeName: (context) => const PetaniGrantAccessPage(),
    PetaniManageAccessPage.routeName: (context) =>
        const PetaniManageAccessPage(),
    PetaniNotificationsPage.routeName: (context) =>
        const PetaniNotificationsPage(),
    PetaniProfilePage.routeName: (context) => const PetaniProfilePage(),
    PetaniEditProfilePage.routeName: (context) => const PetaniEditProfilePage(),
    SharedEstimateDetailPage.routeName: (context) =>
        const SharedEstimateDetailPage(),
    SharedChangePasswordPage.routeName: (context) =>
        const SharedChangePasswordPage(),
    SharedPrivacyPage.routeName: (context) => const SharedPrivacyPage(),
    PemilikLahanListPage.routeName: (context) => const PemilikLahanListPage(),
    PemilikLahanDetailPage.routeName: (context) =>
        const PemilikLahanDetailPage(),
    PemilikLahanEstimatePage.routeName: (context) =>
        const SharedEstimateDetailPage(),
    TengkulakEstimateListPage.routeName: (context) =>
        const TengkulakEstimateListPage(),
    DesaHomePage.routeName: (context) => const DesaHomePage(),
    DesaKatamPage.routeName: (context) => const DesaKatamPage(),
    DesaKatamEditPage.routeName: (context) => const DesaKatamEditPage(),
    DesaAcuanPage.routeName: (context) => const DesaAcuanPage(),
    DesaAcuanEditPage.routeName: (context) => const DesaAcuanEditPage(),
    DesaProfilePage.routeName: (context) => const DesaProfilePage(),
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
