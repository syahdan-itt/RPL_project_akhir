import 'package:material_ui/material_ui.dart';

const green = Color(0xFF195D3D);
const pale = Color(0xFFE2F4E8);
const muted = Color(0xFF68736D);

final katam = ValueNotifier<String>('10–20 Mei 2027');
final acuan = ValueNotifier<List<String>>(['IR64', 'Ciherang']);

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

class DesaKatamPage extends StatefulWidget {
  const DesaKatamPage({super.key});
  static const routeName = '/desa/katam';
  @override
  State<DesaKatamPage> createState() => _DesaKatamPageState();
}

class _DesaKatamPageState extends State<DesaKatamPage> {
  String filter = 'Semua';
  @override
  Widget build(BuildContext context) => DesaShell(
    index: 1,
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Pedoman Katam',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 22),
        ValueListenableBuilder<String>(
          valueListenable: katam,
          builder: (context, value, _) => card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'Kecamatan\nSukamaju',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Chip(
                      backgroundColor: Color(0xFFFFF3C4),
                      label: Text('Belum\ndiverifikasi'),
                    ),
                  ],
                ),
                const Text(
                  'Padi · Musim Tanam 2 (MT 2)',
                  style: TextStyle(color: muted),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Rentang waktu tanam',
                  style: TextStyle(color: muted),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Sumber: Dokumen Katam — contoh (2027)'),
                const Text(
                  'Belum digunakan sebagai rekomendasi tanam.',
                  style: TextStyle(color: muted),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      DesaKatamEditPage.routeName,
                    ),
                    child: const Text('Edit Pedoman'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: green),
            onPressed: () =>
                Navigator.pushNamed(context, DesaKatamEditPage.routeName),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Pedoman'),
          ),
        ),
        const SizedBox(height: 22),
        const Row(
          children: [
            Expanded(
              child: Text('Kecamatan', style: TextStyle(color: muted)),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text('Tahun', style: TextStyle(color: muted)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: 'Sukamaju',
                items: const [
                  DropdownMenuItem(value: 'Sukamaju', child: Text('Sukamaju')),
                ],
                onChanged: (_) {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: '2027',
                items: const [
                  DropdownMenuItem(value: '2027', child: Text('2027')),
                ],
                onChanged: (_) {},
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['Semua', 'Terverifikasi', 'Belum diverifikasi']
                .map(
                  (label) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: filter == label,
                      onSelected: (_) => setState(() => filter = label),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        if (filter == 'Terverifikasi')
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text(
              'Belum ada pedoman terverifikasi.',
              style: TextStyle(color: muted),
            ),
          ),
      ],
    ),
  );
}

class DesaKatamEditPage extends StatefulWidget {
  const DesaKatamEditPage({super.key});
  static const routeName = '/desa/katam/edit';
  @override
  State<DesaKatamEditPage> createState() => _DesaKatamEditPageState();
}

class _DesaKatamEditPageState extends State<DesaKatamEditPage> {
  DateTime start = DateTime(2027, 1, 10), end = DateTime(2027, 1, 20);
  final source = TextEditingController(text: 'Dokumen Katam — contoh');
  final year = TextEditingController(text: '2027');
  @override
  void dispose() {
    source.dispose();
    year.dispose();
    super.dispose();
  }

  Future<void> pick(bool first) async {
    final date = await showDatePicker(
      context: context,
      initialDate: first ? start : end,
      firstDate: DateTime(2026),
      lastDate: DateTime(2035),
    );
    if (date != null)
      setState(() {
        if (first) {
          start = date;
        } else {
          end = date;
        }
      });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: const Color(0xFFFAFAF6),
      title: const Text(
        'Edit Pedoman Katam',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    backgroundColor: const Color(0xFFFAFAF6),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        desaLabel('Kecamatan *'),
        DropdownButtonFormField<String>(
          initialValue: 'Sukamaju',
          decoration: desaInput(),
          items: const [
            DropdownMenuItem(value: 'Sukamaju', child: Text('Sukamaju')),
          ],
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        desaLabel('Komoditas'),
        TextField(
          readOnly: true,
          decoration: desaInput(hint: 'Padi', filled: true),
        ),
        const SizedBox(height: 16),
        desaLabel('Musim tanam *'),
        DropdownButtonFormField<String>(
          initialValue: 'MT 1',
          decoration: desaInput(),
          items: ['MT 1', 'MT 2', 'MT 3']
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text('Musim Tanam ${e.substring(3)} ($e)'),
                ),
              )
              .toList(),
          onChanged: (_) {},
        ),
        const SizedBox(height: 24),
        const Text(
          'Rentang Waktu Tanam',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 18),
        desaLabel('Tanggal mulai *'),
        InkWell(
          onTap: () => pick(true),
          child: InputDecorator(
            decoration: desaInput(icon: Icons.calendar_today_outlined),
            child: Text('${start.day} ${_month(start.month)} ${start.year}'),
          ),
        ),
        const SizedBox(height: 16),
        desaLabel('Tanggal akhir *'),
        InkWell(
          onTap: () => pick(false),
          child: InputDecorator(
            decoration: desaInput(icon: Icons.calendar_today_outlined),
            child: Text('${end.day} ${_month(end.month)} ${end.year}'),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Sumber Pedoman',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        desaLabel('Nama sumber *'),
        TextField(controller: source, decoration: desaInput()),
        const SizedBox(height: 16),
        desaLabel('Tahun sumber *'),
        TextField(
          controller: year,
          keyboardType: TextInputType.number,
          decoration: desaInput(),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () {
            if (source.text.trim().isEmpty ||
                year.text.trim().isEmpty ||
                end.isBefore(start)) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Periksa sumber dan rentang tanggal.'),
                ),
              );
              return;
            }
            katam.value =
                '${start.day}–${end.day} ${_month(start.month)} ${start.year}';
            Navigator.pop(context);
          },
          child: const Text('Simpan Perubahan'),
        ),
      ],
    ),
  );
}

String _month(int n) => [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
][n - 1];

class DesaAcuanPage extends StatefulWidget {
  const DesaAcuanPage({super.key});
  static const routeName = '/desa/acuan';
  @override
  State<DesaAcuanPage> createState() => _DesaAcuanPageState();
}

class _DesaAcuanPageState extends State<DesaAcuanPage> {
  String query = '', filter = 'Semua';
  @override
  Widget build(BuildContext context) => DesaShell(
    index: 2,
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Acuan Varietas & Pemupukan',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: green),
            onPressed: () =>
                Navigator.pushNamed(context, DesaAcuanEditPage.routeName),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Acuan'),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 48,
          child: TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: desaInput(hint: 'Cari varietas padi').copyWith(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              prefixIcon: const Icon(Icons.search, size: 20),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['Semua', 'Terverifikasi', 'Belum diverifikasi']
                .map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(e),
                      selected: filter == e,
                      onSelected: (_) => setState(() => filter = e),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 22),
        ValueListenableBuilder<List<String>>(
          valueListenable: acuan,
          builder: (context, names, _) => Column(
            children: names
                .where(
                  (e) =>
                      e.toLowerCase().contains(query.toLowerCase()) &&
                      (filter == 'Semua' ||
                          (e == 'IR64'
                              ? filter == 'Terverifikasi'
                              : filter == 'Belum diverifikasi')),
                )
                .map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: card(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Padi $e',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Chip(
                                backgroundColor: e == 'IR64'
                                    ? pale
                                    : const Color(0xFFFFF3C4),
                                label: Text(
                                  e == 'IR64'
                                      ? 'Terverifikasi'
                                      : 'Belum diverifikasi',
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 28),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Umur panen',
                                  style: TextStyle(color: muted),
                                ),
                              ),
                              Text(
                                e == 'IR64'
                                    ? '110 hari setelah tanam'
                                    : '116 hari setelah semai',
                              ),
                            ],
                          ),
                          const Divider(height: 28),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Pemupukan',
                                  style: TextStyle(color: muted),
                                ),
                              ),
                              Text(e == 'IR64' ? '2 tahap' : '3 tahap'),
                            ],
                          ),
                          if (e != 'IR64')
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Belum dapat digunakan untuk membuat jadwal.',
                                style: TextStyle(color: muted),
                              ),
                            ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                DesaAcuanEditPage.routeName,
                                arguments: e,
                              ),
                              child: const Text('Edit Acuan'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    ),
  );
}

class DesaAcuanEditPage extends StatefulWidget {
  const DesaAcuanEditPage({super.key});
  static const routeName = '/desa/acuan/edit';
  @override
  State<DesaAcuanEditPage> createState() => _DesaAcuanEditPageState();
}

class _DesaAcuanEditPageState extends State<DesaAcuanEditPage> {
  String variety = 'IR64', since = 'Tanggal tanam (HST)', fertilizer = 'Urea';
  final age = TextEditingController(text: '110'),
      days = TextEditingController(text: '7'),
      dose = TextEditingController(text: '50');
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg == 'Ciherang' && variety != 'Ciherang') {
      variety = 'Ciherang';
      age.text = '116';
      since = 'Tanggal semai (HSS)';
    }
  }

  @override
  void dispose() {
    age.dispose();
    days.dispose();
    dose.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFAFAF6),
    appBar: AppBar(
      backgroundColor: const Color(0xFFFAFAF6),
      title: const Text(
        'Edit Acuan',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        desaLabel('Varietas padi'),
        DropdownButtonFormField<String>(
          initialValue: variety,
          decoration: desaInput(),
          items: [
            'IR64',
            'Ciherang',
          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => variety = v!),
        ),
        const SizedBox(height: 16),
        desaLabel('Umur panen'),
        TextField(
          controller: age,
          keyboardType: TextInputType.number,
          decoration: desaInput(suffix: 'hari'),
        ),
        const SizedBox(height: 16),
        desaLabel('Dihitung sejak'),
        DropdownButtonFormField<String>(
          initialValue: since,
          decoration: desaInput(),
          items: [
            'Tanggal tanam (HST)',
            'Tanggal semai (HSS)',
          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => since = v!),
        ),
        const SizedBox(height: 24),
        const Text(
          'Jadwal Pemupukan',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pemupukan Tahap 1',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 18),
              desaLabel('Hari setelah tanam'),
              TextField(
                controller: days,
                keyboardType: TextInputType.number,
                decoration: desaInput(suffix: 'hari'),
              ),
              const SizedBox(height: 16),
              desaLabel('Jenis pupuk'),
              DropdownButtonFormField<String>(
                initialValue: fertilizer,
                decoration: desaInput(),
                items: ['Urea', 'NPK', 'SP-36']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => fertilizer = v!),
              ),
              const SizedBox(height: 16),
              desaLabel('Dosis'),
              TextField(
                controller: dose,
                keyboardType: TextInputType.number,
                decoration: desaInput(suffix: 'kg/ha'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          height: 52,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: green),
            onPressed: () {
              if ([
                age,
                days,
                dose,
              ].any((c) => double.tryParse(c.text) == null)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Isi angka dengan benar.')),
                );
                return;
              }
              acuan.value = [
                ...acuan.value.where((e) => e != variety),
                variety,
              ];
              Navigator.pop(context);
            },
            child: const Text('Simpan Perubahan'),
          ),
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
