import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/core/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'district_summary_page.dart';
export 'district_summary_page.dart';
part 'guide.dart';

const green = AppTheme.primary;
const pale = AppTheme.successSurface;
const muted = AppTheme.textSecondary;

Widget card(Widget child) => Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: AppTheme.surface,
    border: Border.all(color: AppTheme.border),
    borderRadius: BorderRadius.circular(16),
  ),
  child: child,
);
InputDecoration desaInput({
  String? hint,
  String? suffix,
  IconData? icon,
  bool filled = false,
}) => InputDecoration(
  hintText: hint,
  suffixText: suffix,
  suffixIcon: icon == null ? null : Icon(icon),
  filled: filled,
  fillColor: filled ? pale : AppTheme.surface,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppTheme.border),
  ),
);
Widget desaLabel(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 8),
  child: Text(
    text,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  ),
);

class DesaShell extends StatelessWidget {
  const DesaShell({super.key, required this.index, required this.child});
  final int index;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.background,
    body: SafeArea(child: child),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (value) {
        if (value == index) return;
        final route = [
          DesaHomePage.routeName,
          DesaKatamPage.routeName,
          DesaAcuanPage.routeName,
          DesaProfilePage.routeName,
        ][value];
        Navigator.pushReplacementNamed(context, route);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          label: 'Beranda',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          label: 'Katam',
        ),
        NavigationDestination(
          icon: Icon(Icons.layers_outlined),
          label: 'Acuan',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Profil',
        ),
      ],
    ),
  );
}

class DesaProfilePage extends StatelessWidget {
  const DesaProfilePage({super.key});
  static const routeName = '/desa/profil';
  @override
  Widget build(BuildContext context) => DesaShell(
    index: 3,
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Profil',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        cardProfile,
      ],
    ),
  );
}

const cardProfile = ListTile(
  leading: Icon(Icons.account_circle_outlined, size: 42),
  title: Text('Perangkat Desa'),
  subtitle: Text('Kecamatan Sukamaju'),
);
