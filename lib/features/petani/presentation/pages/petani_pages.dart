import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

export 'schedule_change_page.dart';
export 'schedule_cancel_page.dart';
export 'harvest_page.dart';
export 'grant_access_page.dart';
export 'manage_access_page.dart';
import 'manage_access_page.dart';
import 'harvest_page.dart';
import 'schedule_change_page.dart';
import 'schedule_cancel_page.dart';
part 'journal.dart';
part 'land.dart';
part 'plan.dart';

const _green = Color(0xFF195D3D);
const _pale = Color(0xFFE2F4E8);
const _background = Color(0xFFFAFAF6);
const _muted = Color(0xFF68736D);

String _date(DateTime value) {
  const months = [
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
  ];
  return '${value.day} ${months[value.month - 1]} ${value.year}';
}

class PetaniHomePage extends StatefulWidget {
  const PetaniHomePage({super.key});
  static const routeName = '/petani';

  @override
  State<PetaniHomePage> createState() => _PetaniHomePageState();
}

class _PetaniHomePageState extends State<PetaniHomePage> {
  bool _showReminder = true;

  Future<void> _openAddLand() async {
    await Navigator.pushNamed(context, PetaniAddLandPage.routeName);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => _PetaniScaffold(
    selected: 0,
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: ValueListenableBuilder<_Profile>(
                valueListenable: _profile,
                builder: (context, profile, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat pagi, ${profile.name.split(' ').first}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Jumat, 11 Desember 2026',
                      style: TextStyle(color: _muted),
                    ),
                  ],
                ),
              ),
            ),
            IconButton.filledTonal(
              onPressed: () => Navigator.pushNamed(
                context,
                PetaniNotificationsPage.routeName,
              ),
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifikasi',
            ),
          ],
        ),
        if (_showReminder) ...[
          const SizedBox(height: 22),
          _card(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _IconTile(Icons.notifications_none),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pengingat kegiatan',
                        style: TextStyle(color: _muted),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Penyiangan Gulma',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        'Lahan Blok A · 15 Desember 2026',
                        style: TextStyle(color: _muted),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          PetaniJournalPage.routeName,
                        ),
                        child: const Text(
                          'Lihat kegiatan',
                          style: TextStyle(color: _green),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _showReminder = false),
                  icon: const Icon(Icons.close),
                  tooltip: 'Tutup pengingat',
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),
        const _LandSummary(),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _QuickAction(Icons.add, 'Tambah Lahan', _openAddLand),
            _QuickAction(
              Icons.calendar_month_outlined,
              'Buat Jadwal',
              () => Navigator.pushNamed(
                context,
                PetaniScheduleFormPage.routeName,
              ),
            ),
            _QuickAction(
              Icons.check,
              'Catat Kegiatan',
              () => Navigator.pushNamed(context, PetaniJournalPage.routeName),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Kegiatan Hari Ini',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, PetaniJournalPage.routeName),
              child: const Text('Lihat Semua', style: TextStyle(color: _green)),
            ),
          ],
        ),
        _card(
          child: const Column(
            children: [
              _Activity(
                Icons.local_florist_outlined,
                'Pemupukan Tahap 1',
                'Lahan Blok A',
                'Belum',
              ),
              Divider(),
              _Activity(
                Icons.water_drop_outlined,
                'Pemeriksaan Irigasi',
                'Lahan Blok A',
                'Selesai',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Kegiatan Mendatang',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        _card(
          child: const _Activity(
            Icons.grass_outlined,
            'Penyiangan Gulma',
            '15 Desember 2026 · Lahan Blok A',
            '›',
          ),
        ),
      ],
    ),
  );
}

class _PetaniScaffold extends StatelessWidget {
  const _PetaniScaffold({required this.selected, required this.child});
  final int selected;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: child,
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: selected,
      indicatorColor: _pale,
      onDestinationSelected: (index) {
        if (index == selected) return;
        if (index == 0) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            PetaniHomePage.routeName,
            (_) => false,
          );
        } else if (index == 1) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            PetaniLandListPage.routeName,
            (_) => false,
          );
        } else if (index == 2) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            PetaniScheduleListPage.routeName,
            (_) => false,
          );
        } else if (index == 3) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            PetaniJournalPage.routeName,
            (_) => false,
          );
        } else if (index == 4) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            PetaniProfilePage.routeName,
            (_) => false,
          );
        } else {
          _dummy(context);
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          label: 'Beranda',
        ),
        NavigationDestination(
          icon: Icon(Icons.landscape_outlined),
          label: 'Lahan',
        ),
        NavigationDestination(
          icon: Icon(Icons.calendar_month_outlined),
          label: 'Jadwal',
        ),
        NavigationDestination(
          icon: Icon(Icons.list_alt_outlined),
          label: 'Jurnal',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Profil',
        ),
      ],
    ),
  );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Column(
      children: [
        _IconTile(icon),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
      ],
    ),
  );
}

class _IconTile extends StatelessWidget {
  const _IconTile(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: _pale,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: _green),
  );
}

class _Activity extends StatelessWidget {
  const _Activity(this.icon, this.title, this.subtitle, this.status);
  final IconData icon;
  final String title;
  final String subtitle;
  final String status;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _IconTile(icon),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
      ),
      Text(
        status,
        style: TextStyle(
          color: status == 'Selesai' ? _green : _muted,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    ],
  );
}

Widget _card({required Widget child}) => Container(
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(
    color: Colors.white,
    border: Border.all(color: const Color(0xFFE1E4DF)),
    borderRadius: BorderRadius.circular(18),
  ),
  child: child,
);

Widget _greenButton(String label, VoidCallback onPressed) => SizedBox(
  width: double.infinity,
  height: 54,
  child: FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: _green,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    child: Text(
      label,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    ),
  ),
);

InputDecoration _decoration({String? hint, String? suffix}) => InputDecoration(
  hintText: hint,
  suffixText: suffix,
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: Color(0xFFE1E4DF)),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: Color(0xFFE1E4DF)),
  ),
);

void _dummy(BuildContext context) => ScaffoldMessenger.of(context)
    .showSnackBar(const SnackBar(content: Text('Halaman ini belum dibuat.')));

Widget _pageHeader(BuildContext context, String title) => Row(
  children: [
    IconButton(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.arrow_back),
      tooltip: 'Kembali',
    ),
    const SizedBox(width: 8),
    Expanded(
      child: Text(
        title,
        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
      ),
    ),
  ],
);

Widget _detailRow(String label, String value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 9),
  child: Row(
    children: [
      Expanded(
        child: Text(label, style: const TextStyle(color: _muted)),
      ),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  ),
);

Widget _outlineButton(String label, VoidCallback onPressed) => SizedBox(
  width: double.infinity,
  height: 52,
  child: OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: _green,
      side: const BorderSide(color: _green),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
  ),
);

class _Notice {
  _Notice(
    this.title,
    this.subtitle,
    this.time,
    this.route, {
    this.isNew = false,
  });
  final String title;
  final String subtitle;
  final String time;
  final String route;
  bool isNew;
}

final _notices = ValueNotifier<List<_Notice>>([
  _Notice(
    'Pengingat Penyiangan Gulma',
    'Lahan Blok A · Dijadwalkan 15 Desember 2026',
    '14 Desember 2026 · 07.00',
    PetaniJournalPage.routeName,
    isNew: true,
  ),
  _Notice(
    'Tanggal Tanam Diubah',
    'Lahan Blok B · Dari 15 Jan ke 20 Jan 2027',
    '12 Desember 2026 · 09.15',
    PetaniScheduleListPage.routeName,
  ),
]);

class PetaniNotificationsPage extends StatelessWidget {
  const PetaniNotificationsPage({super.key});
  static const routeName = '/petani/notifikasi';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ValueListenableBuilder<List<_Notice>>(
            valueListenable: _notices,
            builder: (context, notices, _) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _pageHeader(context, 'Notifikasi'),
                const SizedBox(height: 26),
                if (notices.isEmpty)
                  _card(child: const Text('Belum ada notifikasi.')),
                for (final notice in notices) ...[
                  _card(
                    child: InkWell(
                      onTap: () {
                        notice.isNew = false;
                        _notices.value = [..._notices.value];
                        Navigator.pushNamed(context, notice.route);
                      },
                      child: Row(
                        children: [
                          const _IconTile(Icons.calendar_today_outlined),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notice.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 17,
                                        ),
                                      ),
                                    ),
                                    if (notice.isNew)
                                      const Chip(
                                        label: Text('Baru'),
                                        backgroundColor: _pale,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  notice.subtitle,
                                  style: const TextStyle(color: _muted),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  notice.time,
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Profile {
  const _Profile(this.name, this.email, this.phone, this.address);
  final String name;
  final String email;
  final String phone;
  final String address;
}

final _profile = ValueNotifier(
  const _Profile(
    'Budi Santoso',
    'budi@example.com',
    '081234567890',
    'Dusun Krajan, Kecamatan Sukamaju',
  ),
);

class PetaniProfilePage extends StatelessWidget {
  const PetaniProfilePage({super.key});
  static const routeName = '/petani/profil';

  @override
  Widget build(BuildContext context) => _PetaniScaffold(
    selected: 4,
    child: ValueListenableBuilder<_Profile>(
      valueListenable: _profile,
      builder: (context, profile, _) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Profil',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 22),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(profile.email, style: const TextStyle(color: _muted)),
                const SizedBox(height: 18),
                _outlineButton(
                  'Edit Data Pribadi',
                  () => Navigator.pushNamed(
                    context,
                    PetaniEditProfilePage.routeName,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _card(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Berbagi Data'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.pushNamed(context, PetaniShareDataPage.routeName),
            ),
          ),
        ],
      ),
    ),
  );
}

class PetaniEditProfilePage extends StatefulWidget {
  const PetaniEditProfilePage({super.key});
  static const routeName = '/petani/edit-data-pribadi';

  @override
  State<PetaniEditProfilePage> createState() => _PetaniEditProfilePageState();
}

class _PetaniEditProfilePageState extends State<PetaniEditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: _profile.value.name);
  final _emailController = TextEditingController(text: _profile.value.email);
  final _phoneController = TextEditingController(text: _profile.value.phone);
  final _addressController = TextEditingController(
    text: _profile.value.address,
  );
  bool _changed = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _profile.value = _Profile(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _phoneController.text.trim(),
      _addressController.text.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data pribadi berhasil diperbarui secara lokal.'),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _pageHeader(context, 'Edit Data Pribadi'),
              const SizedBox(height: 26),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _profileField(
                      'Nama lengkap *',
                      _nameController,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Nama wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    _profileField(
                      'Email *',
                      _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) =>
                          value == null ||
                              !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(value.trim())
                          ? 'Masukkan email yang valid'
                          : null,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Perubahan email memerlukan verifikasi.',
                      style: TextStyle(color: _muted),
                    ),
                    const SizedBox(height: 20),
                    _profileField(
                      'Nomor HP',
                      _phoneController,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 20),
                    _profileField('Alamat', _addressController, maxLines: 3),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: _changed ? _save : null,
                        style: FilledButton.styleFrom(backgroundColor: _green),
                        child: const Text('Simpan Perubahan'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _profileField(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 9),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        onChanged: (_) => setState(() => _changed = true),
        decoration: _decoration(),
      ),
    ],
  );
}
