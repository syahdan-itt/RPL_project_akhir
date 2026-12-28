import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
part 'guide.dart';

const green = Color(0xFF195D3D);
const pale = Color(0xFFE2F4E8);
const muted = Color(0xFF68736D);

Widget card(Widget child) => Container(
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(
    color: Colors.white,
    border: Border.all(color: const Color(0xFFE2E5E0)),
    borderRadius: BorderRadius.circular(18),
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
  fillColor: filled ? pale : Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: Color(0xFFE2E5E0)),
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
    backgroundColor: const Color(0xFFFAFAF6),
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

class DesaHomePage extends StatefulWidget {
  const DesaHomePage({super.key});
  static const routeName = '/desa';
  @override
  State<DesaHomePage> createState() => _DesaHomePageState();
}

class _DesaHomePageState extends State<DesaHomePage> {
  String month = 'Maret 2027';
  @override
  Widget build(BuildContext context) => DesaShell(
    index: 0,
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Beranda Desa',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const Text('Kecamatan Sukamaju', style: TextStyle(color: muted)),
        const SizedBox(height: 18),
        card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Rekap Estimasi Panen',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  DropdownButton<String>(
                    value: month,
                    items: ['Maret 2027', 'April 2027', 'Mei 2027']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => month = v!),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                month == 'Maret 2027' ? '3 lahan' : '0 lahan',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Diperkirakan panen bulan ini.',
                style: TextStyle(color: muted),
              ),
              const Divider(height: 28),
              const Row(
                children: [
                  Expanded(child: Text('Padi IR64')),
                  Text('2 lahan'),
                ],
              ),
              const Divider(height: 28),
              const Row(
                children: [
                  Expanded(child: Text('Padi Ciherang')),
                  Text('1 lahan'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Hanya mencakup data yang dibagikan oleh petani.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 25),
        const Text(
          'Kelola Acuan',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _link(
          context,
          Icons.menu_book_outlined,
          'Pedoman Katam',
          'Atur rekomendasi waktu tanam per kecamatan.',
          DesaKatamPage.routeName,
        ),
        const SizedBox(height: 12),
        _link(
          context,
          Icons.layers_outlined,
          'Acuan Varietas & Pemupukan',
          'Atur umur panen, tahapan, dan dosis pupuk.',
          DesaAcuanPage.routeName,
        ),
      ],
    ),
  );
}

Widget _link(
  BuildContext context,
  IconData icon,
  String title,
  String subtitle,
  String route,
) => InkWell(
  onTap: () => Navigator.pushNamed(context, route),
  child: card(
    Row(
      children: [
        Icon(icon, color: green),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(subtitle, style: const TextStyle(color: muted)),
            ],
          ),
        ),
        const Icon(Icons.chevron_right),
      ],
    ),
  ),
);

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
