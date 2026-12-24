import 'package:material_ui/material_ui.dart';

const _green = Color(0xFF195D3D);
const _pale = Color(0xFFE2F4E8);
const _background = Color(0xFFFAFAF6);
const _muted = Color(0xFF68736D);

class _Land {
  const _Land(this.name, this.location, this.district, this.area, {this.crop});

  final String name;
  final String location;
  final String district;
  final double area;
  final String? crop;
}

final _lands = ValueNotifier<List<_Land>>([
  const _Land(
    'Lahan Blok A',
    'Dusun Krajan',
    'Sukamaju',
    1.5,
    crop: 'Padi IR64',
  ),
  const _Land('Lahan Blok B', 'Dusun Krajan', 'Sukamaju', 0.8),
]);

class _Schedule {
  const _Schedule(
    this.landName,
    this.variety,
    this.plantDate, {
    this.status = 'Aktif',
    this.reason,
    this.harvestDate,
    this.harvestKg,
    this.harvestNote,
  });
  final String landName;
  final String variety;
  final DateTime plantDate;
  final String status;
  final String? reason;
  final DateTime? harvestDate;
  final double? harvestKg;
  final String? harvestNote;
}

final _schedules = ValueNotifier<List<_Schedule>>([
  _Schedule('Lahan Blok A', 'IR64', DateTime(2026, 11, 25)),
]);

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
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _green,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Lahan Blok A',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      PetaniLandListPage.routeName,
                    ),
                    child: const Text(
                      'Ganti lahan ↓',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              const Text('Padi IR64', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 24),
              const Text(
                '🟡 16 Hari Setelah Tanam',
                style: TextStyle(color: Colors.white, fontSize: 17),
              ),
              const SizedBox(height: 18),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Waktu sejak tanam',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Text(
                    '16 dari 110 hari',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const LinearProgressIndicator(
                value: 16 / 110,
                color: Color(0xFFF3C64E),
                backgroundColor: Color(0xFF5A9875),
                minHeight: 8,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              const Divider(color: Colors.white30, height: 32),
              const Text(
                'Estimasi Panen',
                style: TextStyle(color: Colors.white70),
              ),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      '15 Maret 2027',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      PetaniLandDetailPage.routeName,
                      arguments: 'Lahan Blok A',
                    ),
                    child: const Text(
                      'Lihat Detail →',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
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

class PetaniLandListPage extends StatelessWidget {
  const PetaniLandListPage({super.key});
  static const routeName = '/petani/lahan';

  @override
  Widget build(BuildContext context) => _PetaniScaffold(
    selected: 1,
    child: ValueListenableBuilder<List<_Land>>(
      valueListenable: _lands,
      builder: (context, lands, _) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Lahan Saya',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${lands.length} lahan terdaftar',
            style: const TextStyle(color: _muted, fontSize: 16),
          ),
          const SizedBox(height: 22),
          _greenButton(
            '＋  Tambah Lahan',
            () => Navigator.pushNamed(context, PetaniAddLandPage.routeName),
          ),
          const SizedBox(height: 16),
          if (lands.isEmpty)
            _card(
              child: const Text(
                'Belum ada lahan. Tambahkan lahan pertama Anda.',
              ),
            ),
          for (final land in lands) ...[
            _landCard(context, land),
            const SizedBox(height: 16),
          ],
        ],
      ),
    ),
  );

  Widget _landCard(BuildContext context, _Land land) => _card(
    child: InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        PetaniLandDetailPage.routeName,
        arguments: land.name,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  land.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Kecamatan ${land.district} · ${land.area.toStringAsFixed(1).replaceAll('.', ',')} ha',
            style: const TextStyle(color: _muted),
          ),
          if (land.crop != null) ...[
            const SizedBox(height: 8),
            Text(land.crop!, style: const TextStyle(color: _muted)),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: land.crop != null ? _pale : const Color(0xFFF0F1EF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              land.crop != null ? 'Jadwal aktif' : 'Belum ada jadwal',
              style: TextStyle(
                color: land.crop != null ? _green : _muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class PetaniAddLandPage extends StatefulWidget {
  const PetaniAddLandPage({super.key});
  static const routeName = '/petani/tambah-lahan';

  @override
  State<PetaniAddLandPage> createState() => _PetaniAddLandPageState();
}

class _PetaniAddLandPageState extends State<PetaniAddLandPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _areaController = TextEditingController();
  String? _district;
  String? _editingName;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _editingName = ModalRoute.of(context)?.settings.arguments as String?;
    final land = _lands.value
        .where((item) => item.name == _editingName)
        .firstOrNull;
    if (land != null) {
      _nameController.text = land.name;
      _locationController.text = land.location;
      _areaController.text = land.area.toStringAsFixed(1).replaceAll('.', ',');
      _district = land.district;
    }
    _loaded = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameController.text.trim();
    if (_lands.value.any(
      (item) =>
          item.name.toLowerCase() == name.toLowerCase() &&
          item.name != _editingName,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama lahan sudah digunakan.')),
      );
      return;
    }
    final previous = _lands.value
        .where((item) => item.name == _editingName)
        .firstOrNull;
    final updated = _Land(
      name,
      _locationController.text.trim(),
      _district!,
      double.parse(_areaController.text.replaceAll(',', '.')),
      crop: previous?.crop,
    );
    _lands.value = [
      for (final land in _lands.value)
        if (land.name != _editingName) land else updated,
      if (_editingName == null) updated,
    ];
    if (_editingName != null && _editingName != name) {
      _schedules.value = [
        for (final schedule in _schedules.value)
          if (schedule.landName == _editingName)
            _Schedule(
              name,
              schedule.variety,
              schedule.plantDate,
              status: schedule.status,
              reason: schedule.reason,
            )
          else
            schedule,
      ];
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _editingName == null
              ? 'Lahan berhasil ditambahkan.'
              : 'Lahan berhasil diperbarui.',
        ),
      ),
    );
    Navigator.pushNamedAndRemoveUntil(
      context,
      PetaniLandListPage.routeName,
      (_) => false,
    );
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
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _editingName == null ? 'Tambah Lahan' : 'Edit Lahan',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _input(
                      'Nama lahan',
                      'Lahan Blok C',
                      controller: _nameController,
                    ),
                    const SizedBox(height: 20),
                    _input(
                      'Lokasi lahan',
                      'Dusun Krajan',
                      controller: _locationController,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Kecamatan',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 9),
                    DropdownButtonFormField<String>(
                      initialValue: _district,
                      hint: const Text('Pilih kecamatan'),
                      decoration: _decoration(),
                      items: const ['Sukamaju', 'Sukodono', 'Wonosari']
                          .map(
                            (name) => DropdownMenuItem(
                              value: name,
                              child: Text(name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _district = value),
                      validator: (value) =>
                          value == null ? 'Pilih kecamatan' : null,
                    ),
                    const SizedBox(height: 20),
                    _input(
                      'Luas lahan',
                      '0,0',
                      controller: _areaController,
                      suffix: 'ha',
                      number: true,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Masukkan angka lebih dari 0, contoh 0,8',
                      style: TextStyle(color: _muted),
                    ),
                    const SizedBox(height: 28),
                    _greenButton(
                      _editingName == null
                          ? 'Simpan Lahan'
                          : 'Simpan Perubahan',
                      _save,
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

  Widget _input(
    String label,
    String hint, {
    required TextEditingController controller,
    String? suffix,
    bool number = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      const SizedBox(height: 9),
      TextFormField(
        controller: controller,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: _decoration(hint: hint, suffix: suffix),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label wajib diisi';
          }
          if (number &&
              (double.tryParse(value.replaceAll(',', '.')) ?? 0) <= 0) {
            return 'Masukkan angka lebih dari 0';
          }
          return null;
        },
      ),
    ],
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

class PetaniLandDetailPage extends StatelessWidget {
  const PetaniLandDetailPage({super.key});
  static const routeName = '/petani/detail-lahan';

  @override
  Widget build(BuildContext context) {
    final name =
        ModalRoute.of(context)?.settings.arguments as String? ?? 'Lahan Blok A';
    return ValueListenableBuilder<List<_Land>>(
      valueListenable: _lands,
      builder: (context, lands, _) {
        final land = lands.where((item) => item.name == name).firstOrNull;
        final schedule = _schedules.value
            .where((item) => item.landName == name && item.status == 'Aktif')
            .firstOrNull;
        return Scaffold(
          backgroundColor: _background,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _pageHeader(context, 'Detail Lahan'),
                    const SizedBox(height: 26),
                    if (land == null)
                      const Text('Lahan tidak ditemukan.')
                    else ...[
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              land.name,
                              style: const TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 18),
                            _detailRow('Lokasi', land.location),
                            _detailRow('Kecamatan', land.district),
                            _detailRow(
                              'Luas',
                              '${land.area.toStringAsFixed(1).replaceAll('.', ',')} ha',
                            ),
                            const SizedBox(height: 16),
                            _outlineButton(
                              'Edit Lahan',
                              () => Navigator.pushNamed(
                                context,
                                PetaniAddLandPage.routeName,
                                arguments: land.name,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      const Text(
                        'Jadwal Tanam',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _card(
                        child: schedule == null
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Belum ada jadwal tanam',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _greenButton(
                                    'Buat Jadwal',
                                    () => Navigator.pushNamed(
                                      context,
                                      PetaniScheduleFormPage.routeName,
                                      arguments: land.name,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Padi ${schedule.variety}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Chip(
                                    label: Text('Jadwal aktif'),
                                    backgroundColor: _pale,
                                  ),
                                  _detailRow(
                                    'Tanggal tanam',
                                    _date(schedule.plantDate),
                                  ),
                                  _detailRow(
                                    'Estimasi panen',
                                    _date(
                                      schedule.plantDate.add(
                                        const Duration(days: 110),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  _greenButton(
                                    'Lihat Jadwal',
                                    () => Navigator.pushNamed(
                                      context,
                                      PetaniScheduleDetailPage.routeName,
                                      arguments: schedule,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(height: 18),
                      _outlineButton(
                        'Berbagi Data',
                        () => Navigator.pushNamed(
                          context,
                          PetaniShareDataPage.routeName,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class PetaniScheduleListPage extends StatefulWidget {
  const PetaniScheduleListPage({super.key});
  static const routeName = '/petani/jadwal';

  @override
  State<PetaniScheduleListPage> createState() => _PetaniScheduleListPageState();
}

class _PetaniScheduleListPageState extends State<PetaniScheduleListPage> {
  String _filter = 'Semua';

  @override
  Widget build(BuildContext context) => _PetaniScaffold(
    selected: 2,
    child: ValueListenableBuilder<List<_Schedule>>(
      valueListenable: _schedules,
      builder: (context, schedules, _) {
        final visible = _filter == 'Semua'
            ? schedules
            : schedules.where((item) => item.status == _filter).toList();
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Jadwal Tanam',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 22),
            _greenButton(
              '＋  Buat Jadwal',
              () => Navigator.pushNamed(
                context,
                PetaniScheduleFormPage.routeName,
              ),
            ),
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final status in [
                    'Semua',
                    'Aktif',
                    'Selesai Panen',
                    'Dibatalkan',
                  ]) ...[
                    ChoiceChip(
                      label: Text(status),
                      selected: _filter == status,
                      selectedColor: _pale,
                      onSelected: (_) => setState(() => _filter = status),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (visible.isEmpty)
              _card(
                child: Text(
                  _filter == 'Semua'
                      ? 'Belum ada jadwal tanam.'
                      : 'Tidak ada jadwal dengan status $_filter.',
                ),
              ),
            for (final schedule in visible) ...[
              _card(
                child: InkWell(
                  onTap: () => Navigator.pushNamed(
                    context,
                    PetaniScheduleDetailPage.routeName,
                    arguments: schedule,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              schedule.landName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text(schedule.status),
                            backgroundColor: _pale,
                          ),
                        ],
                      ),
                      Text(
                        'Padi ${schedule.variety}',
                        style: const TextStyle(color: _muted),
                      ),
                      const Divider(height: 28),
                      _detailRow('Tanggal tanam', _date(schedule.plantDate)),
                      _detailRow(
                        'Estimasi panen',
                        _date(
                          schedule.plantDate.add(const Duration(days: 110)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
          ],
        );
      },
    ),
  );
}

class PetaniScheduleFormPage extends StatefulWidget {
  const PetaniScheduleFormPage({super.key});
  static const routeName = '/petani/buat-jadwal';

  @override
  State<PetaniScheduleFormPage> createState() => _PetaniScheduleFormPageState();
}

class _PetaniScheduleFormPageState extends State<PetaniScheduleFormPage> {
  String? _landName;
  String _variety = 'IR64';
  DateTime? _plantDate;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _landName = ModalRoute.of(context)?.settings.arguments as String?;
      _initialized = true;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _plantDate ?? DateTime(2027, 1, 15),
      firstDate: DateTime(2026, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked != null) setState(() => _plantDate = picked);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ValueListenableBuilder<List<_Land>>(
            valueListenable: _lands,
            builder: (context, lands, _) {
              final land = lands
                  .where((item) => item.name == _landName)
                  .firstOrNull;
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _pageHeader(context, 'Buat Jadwal Tanam'),
                  const SizedBox(height: 28),
                  const Text(
                    'Lahan',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 9),
                  DropdownButtonFormField<String>(
                    key: ValueKey(_landName),
                    initialValue: _landName,
                    hint: const Text('Pilih lahan'),
                    decoration: _decoration(),
                    items: lands
                        .map(
                          (item) => DropdownMenuItem(
                            value: item.name,
                            child: Text(item.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _landName = value),
                  ),
                  if (land != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Kecamatan ${land.district} · ${land.area.toStringAsFixed(1).replaceAll('.', ',')} ha',
                      style: const TextStyle(color: _muted),
                    ),
                  ],
                  const SizedBox(height: 22),
                  const Text(
                    'Varietas padi',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 9),
                  DropdownButtonFormField<String>(
                    initialValue: _variety,
                    decoration: _decoration(),
                    items: const ['IR64', 'Ciherang', 'Inpari 32']
                        .map(
                          (item) =>
                              DropdownMenuItem(value: item, child: Text(item)),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _variety = value ?? 'IR64'),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _pale,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rekomendasi Waktu Tanam',
                          style: TextStyle(
                            color: _green,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Katam · Kecamatan ${land?.district ?? '-'}',
                          style: const TextStyle(color: _muted),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          '10–20 Januari 2027',
                          style: TextStyle(
                            color: _green,
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _outlineButton(
                          'Pilih tanggal dalam rentang',
                          () => setState(
                            () => _plantDate = DateTime(2027, 1, 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Tanggal tanam',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 9),
                  InkWell(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: _decoration(suffix: '▢'),
                      child: Text(
                        _plantDate == null
                            ? 'Pilih tanggal tanam'
                            : _date(_plantDate!),
                        style: TextStyle(
                          color: _plantDate == null ? _muted : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _greenButton('Lihat Pratinjau', () {
                    if (_landName == null || _plantDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Pilih lahan dan tanggal tanam terlebih dahulu.',
                          ),
                        ),
                      );
                      return;
                    }
                    Navigator.pushNamed(
                      context,
                      PetaniSchedulePreviewPage.routeName,
                      arguments: _Schedule(_landName!, _variety, _plantDate!),
                    );
                  }),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class PetaniSchedulePreviewPage extends StatelessWidget {
  const PetaniSchedulePreviewPage({super.key});
  static const routeName = '/petani/pratinjau-jadwal';

  @override
  Widget build(BuildContext context) {
    final schedule = ModalRoute.of(context)?.settings.arguments as _Schedule?;
    if (schedule == null) {
      return const Scaffold(
        body: Center(child: Text('Jadwal tidak ditemukan.')),
      );
    }
    final land = _lands.value
        .where((item) => item.name == schedule.landName)
        .firstOrNull;
    final harvest = schedule.plantDate.add(const Duration(days: 110));
    final firstFertilizer = schedule.plantDate.add(const Duration(days: 7));
    final secondFertilizer = schedule.plantDate.add(const Duration(days: 21));
    final isSaved = _schedules.value.contains(schedule);
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _pageHeader(context, 'Pratinjau Jadwal'),
                const SizedBox(height: 28),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        schedule.landName,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Kecamatan ${land?.district ?? '-'} · ${land?.area.toStringAsFixed(1).replaceAll('.', ',') ?? '-'} ha',
                        style: const TextStyle(color: _muted),
                      ),
                      const Divider(height: 30),
                      _detailRow('Varietas padi', schedule.variety),
                      _detailRow('Tanggal tanam', _date(schedule.plantDate)),
                      _detailRow('Umur panen', '110 hari setelah tanam'),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jadwal Pemupukan',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _detailRow(
                        'Pemupukan Tahap 1 · Urea · 50 kg/ha',
                        _date(firstFertilizer),
                      ),
                      const Divider(),
                      _detailRow(
                        'Pemupukan Tahap 2 · Urea · 50 kg/ha',
                        _date(secondFertilizer),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _pale,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Estimasi Panen',
                        style: TextStyle(
                          color: _green,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _date(harvest),
                        style: const TextStyle(
                          color: _green,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Perkiraan 110 hari setelah tanam.\nTanggal panen dapat berubah sesuai kondisi lahan.',
                        style: TextStyle(color: _muted, height: 1.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (!isSaved) ...[
                  _greenButton('Simpan Jadwal', () {
                    _schedules.value = [..._schedules.value, schedule];
                    _lands.value = [
                      for (final item in _lands.value)
                        if (item.name == schedule.landName)
                          _Land(
                            item.name,
                            item.location,
                            item.district,
                            item.area,
                            crop: 'Padi ${schedule.variety}',
                          )
                        else
                          item,
                    ];
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Jadwal berhasil disimpan.'),
                      ),
                    );
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      PetaniScheduleListPage.routeName,
                      (_) => false,
                    );
                  }),
                  const SizedBox(height: 12),
                  _outlineButton('Ubah Isian', () => Navigator.pop(context)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PetaniScheduleDetailPage extends StatelessWidget {
  const PetaniScheduleDetailPage({super.key});
  static const routeName = '/petani/detail-jadwal';

  Future<void> _cancel(BuildContext context, _Schedule schedule) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, update) => AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
          title: const Text('Batalkan jadwal tanam?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jadwal tanam ${schedule.landName} akan dibatalkan. Pengingat kegiatan yang tersisa akan dihentikan.',
              ),
              const SizedBox(height: 18),
              const Text(
                'Alasan pembatalan *',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                maxLines: 3,
                onChanged: (_) => update(() {}),
                decoration: _decoration(
                  hint: 'Contoh: Lahan tidak dapat ditanami karena banjir.',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Kembali'),
            ),
            FilledButton(
              onPressed: controller.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text('Ya, Batalkan Jadwal'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (reason == null || !context.mounted) return;
    _schedules.value = [
      for (final item in _schedules.value)
        if (identical(item, schedule))
          _Schedule(
            item.landName,
            item.variety,
            item.plantDate,
            status: 'Dibatalkan',
            reason: reason,
          )
        else
          item,
    ];
    _lands.value = [
      for (final land in _lands.value)
        if (land.name == schedule.landName)
          _Land(land.name, land.location, land.district, land.area)
        else
          land,
    ];
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Jadwal berhasil dibatalkan.')),
    );
    Navigator.pushNamedAndRemoveUntil(
      context,
      PetaniScheduleListPage.routeName,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ModalRoute.of(context)?.settings.arguments as _Schedule?;
    if (schedule == null) {
      return const Scaffold(
        body: Center(child: Text('Jadwal tidak ditemukan.')),
      );
    }
    final land = _lands.value
        .where((item) => item.name == schedule.landName)
        .firstOrNull;
    final harvest = schedule.plantDate.add(const Duration(days: 110));
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _pageHeader(context, 'Detail Jadwal Tanam'),
                const SizedBox(height: 26),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              schedule.landName,
                              style: const TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text(schedule.status),
                            backgroundColor: _pale,
                          ),
                        ],
                      ),
                      Text(
                        'Kecamatan ${land?.district ?? '-'} · ${land?.area.toStringAsFixed(1).replaceAll('.', ',') ?? '-'} ha',
                        style: const TextStyle(color: _muted),
                      ),
                      const Divider(height: 30),
                      _detailRow('Varietas padi', schedule.variety),
                      _detailRow('Tanggal tanam', _date(schedule.plantDate)),
                      _detailRow('Umur panen', '110 hari setelah tanam'),
                      if (schedule.reason != null)
                        _detailRow('Alasan pembatalan', schedule.reason!),
                      if (schedule.harvestDate != null)
                        _detailRow(
                          'Panen aktual',
                          _date(schedule.harvestDate!),
                        ),
                      if (schedule.harvestKg != null)
                        _detailRow('Hasil panen', '${schedule.harvestKg} kg'),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jadwal Pemupukan',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _detailRow(
                        'Pemupukan Tahap 1 · Urea · 50 kg/ha',
                        _date(schedule.plantDate.add(const Duration(days: 7))),
                      ),
                      const Divider(),
                      _detailRow(
                        'Pemupukan Tahap 2 · Urea · 50 kg/ha',
                        _date(schedule.plantDate.add(const Duration(days: 21))),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _pale,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Estimasi Panen',
                        style: TextStyle(
                          color: _green,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _date(harvest),
                        style: const TextStyle(
                          color: _green,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Perkiraan 110 hari setelah tanam.',
                        style: TextStyle(color: _muted),
                      ),
                    ],
                  ),
                ),
                if (schedule.status == 'Aktif') ...[
                  const SizedBox(height: 24),
                  _greenButton(
                    'Catat Panen',
                    () => Navigator.pushNamed(
                      context,
                      PetaniHarvestPage.routeName,
                      arguments: schedule,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _outlineButton(
                    'Ubah Tanggal Tanam',
                    () => Navigator.pushNamed(
                      context,
                      PetaniScheduleAdjustmentPage.routeName,
                      arguments: schedule,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed: () => _cancel(context, schedule),
                      child: const Text(
                        'Batalkan Jadwal',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PetaniScheduleAdjustmentPage extends StatefulWidget {
  const PetaniScheduleAdjustmentPage({super.key});
  static const routeName = '/petani/ubah-tanggal';

  @override
  State<PetaniScheduleAdjustmentPage> createState() =>
      _PetaniScheduleAdjustmentPageState();
}

class _PetaniScheduleAdjustmentPageState
    extends State<PetaniScheduleAdjustmentPage> {
  final _reasonController = TextEditingController();
  DateTime? _newDate;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(_Schedule schedule) async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: _newDate ?? schedule.plantDate.add(const Duration(days: 5)),
      firstDate: DateTime(2026, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (chosen != null) setState(() => _newDate = chosen);
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ModalRoute.of(context)?.settings.arguments as _Schedule?;
    if (schedule == null) {
      return const Scaffold(
        body: Center(child: Text('Jadwal tidak ditemukan.')),
      );
    }
    final difference = _newDate?.difference(schedule.plantDate).inDays;
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _pageHeader(context, 'Ubah Tanggal Tanam'),
                const SizedBox(height: 26),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${schedule.landName} · Padi ${schedule.variety}',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      _detailRow(
                        'Tanggal tanam saat ini',
                        _date(schedule.plantDate),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Tanggal tanam baru *',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 9),
                InkWell(
                  onTap: () => _pickDate(schedule),
                  child: InputDecorator(
                    decoration: _decoration(suffix: '▢'),
                    child: Text(
                      _newDate == null
                          ? 'Pilih tanggal tanam baru'
                          : _date(_newDate!),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _reasonController,
                  maxLines: 3,
                  decoration: _decoration(hint: 'Alasan perubahan *'),
                ),
                const SizedBox(height: 22),
                if (_newDate != null)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _pale,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Jadwal Setelah Perubahan',
                          style: TextStyle(
                            color: _green,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          difference == 0
                              ? 'Tanggal tanam tetap sama.'
                              : 'Tanam ${difference! > 0 ? 'dimundurkan' : 'dimajukan'} ${difference.abs()} hari.',
                        ),
                        const Divider(height: 28),
                        _adjustmentRow(
                          'Pemupukan 1',
                          schedule.plantDate.add(const Duration(days: 7)),
                          _newDate!.add(const Duration(days: 7)),
                        ),
                        _adjustmentRow(
                          'Pemupukan 2',
                          schedule.plantDate.add(const Duration(days: 21)),
                          _newDate!.add(const Duration(days: 21)),
                        ),
                        _adjustmentRow(
                          'Estimasi panen',
                          schedule.plantDate.add(const Duration(days: 110)),
                          _newDate!.add(const Duration(days: 110)),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Kegiatan yang sudah selesai tidak berubah. Pengingat lainnya akan diperbarui.',
                          style: TextStyle(color: _muted),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                _greenButton('Simpan Perubahan', () {
                  if (_newDate == null ||
                      _reasonController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Pilih tanggal baru dan isi alasan perubahan.',
                        ),
                      ),
                    );
                    return;
                  }
                  _schedules.value = [
                    for (final item in _schedules.value)
                      if (identical(item, schedule))
                        _Schedule(
                          item.landName,
                          item.variety,
                          _newDate!,
                          status: item.status,
                        )
                      else
                        item,
                  ];
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tanggal tanam berhasil diperbarui.'),
                    ),
                  );
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    PetaniScheduleListPage.routeName,
                    (_) => false,
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _adjustmentRow(String title, DateTime before, DateTime after) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Expanded(child: Text(title)),
            Text(
              '${before.day}/${before.month}',
              style: const TextStyle(color: _muted),
            ),
            const SizedBox(width: 20),
            Text(
              '${after.day}/${after.month}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
}

class _JournalEntry {
  const _JournalEntry(
    this.land,
    this.date,
    this.title,
    this.status, {
    this.note,
  });
  final String land;
  final DateTime date;
  final String title;
  final String status;
  final String? note;
}

final _journalEntries = [
  _JournalEntry(
    'Lahan Blok A',
    DateTime.utc(2026, 12, 2),
    'Pemupukan Tahap 1',
    'Belum',
  ),
  _JournalEntry(
    'Lahan Blok A',
    DateTime.utc(2026, 12, 2),
    'Pemeriksaan Irigasi',
    'Selesai',
    note: 'Kondisi air irigasi mencukupi.',
  ),
  _JournalEntry(
    'Lahan Blok A',
    DateTime.utc(2026, 12, 15),
    'Penyiangan Gulma',
    'Belum',
  ),
  _JournalEntry(
    'Lahan Blok A',
    DateTime.utc(2026, 12, 16),
    'Pemupukan Tahap 2',
    'Belum',
  ),
];

class PetaniJournalPage extends StatefulWidget {
  const PetaniJournalPage({super.key});
  static const routeName = '/petani/jurnal';

  @override
  State<PetaniJournalPage> createState() => _PetaniJournalPageState();
}

class _PetaniJournalPageState extends State<PetaniJournalPage> {
  String? _landName = 'Lahan Blok A';
  String _filter = 'Semua';
  String _query = '';

  @override
  Widget build(BuildContext context) => _PetaniScaffold(
    selected: 3,
    child: ValueListenableBuilder<List<_Land>>(
      valueListenable: _lands,
      builder: (context, lands, _) {
        final entries = _journalEntries
            .where(
              (item) =>
                  item.land == _landName &&
                  (_filter == 'Semua' || item.status == _filter) &&
                  item.title.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList();
        final dates = entries.map((item) => item.date).toSet().toList()
          ..sort((a, b) => a.compareTo(b));
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Jurnal Harian',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: _landName,
              decoration: _decoration(),
              items: lands
                  .map(
                    (item) => DropdownMenuItem(
                      value: item.name,
                      child: Text(item.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _landName = value),
            ),
            const SizedBox(height: 10),
            Text(
              '${lands.where((item) => item.name == _landName).firstOrNull?.crop ?? 'Belum ada jadwal'} · Jadwal aktif',
              style: const TextStyle(color: _muted),
            ),
            const SizedBox(height: 20),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: _decoration(hint: 'Cari kegiatan')
                  .copyWith(prefixIcon: const Icon(Icons.search)),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final status in [
                    'Semua',
                    'Belum',
                    'Selesai',
                    'Ditunda',
                  ]) ...[
                    ChoiceChip(
                      label: Text(status),
                      selected: _filter == status,
                      selectedColor: _pale,
                      onSelected: (_) => setState(() => _filter = status),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            if (entries.isEmpty)
              _card(child: const Text('Tidak ada kegiatan yang cocok.')),
            for (final date in dates) ...[
              Text(
                _date(date),
                style: const TextStyle(
                  color: _muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              for (final entry in entries.where(
                (item) => item.date == date,
              )) ...[
                _card(
                  child: InkWell(
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        PetaniActivityDetailPage.routeName,
                        arguments: entry,
                      );
                      if (mounted) setState(() {});
                    },
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.title,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (entry.note != null) ...[
                                const SizedBox(height: 5),
                                Text(
                                  entry.note!,
                                  style: const TextStyle(color: _muted),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Chip(
                          label: Text(entry.status),
                          backgroundColor: entry.status == 'Selesai'
                              ? _pale
                              : const Color(0xFFF0F1EF),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    ),
  );
}

class PetaniActivityDetailPage extends StatefulWidget {
  const PetaniActivityDetailPage({super.key});
  static const routeName = '/petani/detail-kegiatan';

  @override
  State<PetaniActivityDetailPage> createState() =>
      _PetaniActivityDetailPageState();
}

class _PetaniActivityDetailPageState extends State<PetaniActivityDetailPage> {
  final _noteController = TextEditingController();
  String? _status;
  bool _confirmed = false;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    final entry = ModalRoute.of(context)?.settings.arguments as _JournalEntry?;
    _status = entry?.status;
    _noteController.text = entry?.note ?? '';
    _confirmed = entry?.status == 'Selesai';
    _loaded = true;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _save(_JournalEntry entry) {
    if (_status == 'Selesai' && !_confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konfirmasi bahwa kegiatan telah selesai.'),
        ),
      );
      return;
    }
    final index = _journalEntries.indexOf(entry);
    if (index < 0) return;
    _journalEntries[index] = _JournalEntry(
      entry.land,
      entry.date,
      entry.title,
      _status ?? 'Belum',
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kegiatan berhasil diperbarui.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final entry = ModalRoute.of(context)?.settings.arguments as _JournalEntry?;
    if (entry == null) {
      return const Scaffold(
        body: Center(child: Text('Kegiatan tidak ditemukan.')),
      );
    }
    final land = _lands.value
        .where((item) => item.name == entry.land)
        .firstOrNull;
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _pageHeader(context, 'Detail Kegiatan'),
                const SizedBox(height: 26),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${entry.land} · ${land?.crop ?? 'Padi IR64'}',
                        style: const TextStyle(color: _muted),
                      ),
                      const Divider(height: 30),
                      _detailRow('Tanggal kegiatan', _date(entry.date)),
                      if (entry.title.contains('Pemupukan')) ...[
                        const Divider(),
                        _detailRow('Jenis pupuk', 'Urea'),
                        _detailRow('Dosis acuan', '50 kg/ha'),
                        _detailRow(
                          'Luas lahan',
                          '${land?.area.toStringAsFixed(1).replaceAll('.', ',') ?? '-'} ha',
                        ),
                        _detailRow(
                          'Total kebutuhan',
                          '${((land?.area ?? 0) * 50).toStringAsFixed(0)} kg',
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Status kegiatan',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 9),
                for (final status in ['Belum', 'Selesai', 'Ditunda']) ...[
                  _card(
                    child: InkWell(
                      onTap: () => setState(() {
                        _status = status;
                        if (status != 'Selesai') _confirmed = false;
                      }),
                      child: Row(
                        children: [
                          Icon(
                            _status == status
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: _status == status ? _green : _muted,
                          ),
                          const SizedBox(width: 12),
                          Text(status),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Catatan kegiatan',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 9),
                TextField(
                  controller: _noteController,
                  maxLines: 4,
                  decoration: _decoration(hint: 'Tulis catatan kegiatan'),
                ),
                const SizedBox(height: 14),
                CheckboxListTile(
                  value: _confirmed,
                  onChanged: (value) =>
                      setState(() => _confirmed = value ?? false),
                  title: const Text('Saya sudah menyelesaikan kegiatan ini.'),
                  activeColor: _green,
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 18),
                _greenButton('Simpan Perubahan', () => _save(entry)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PetaniHarvestPage extends StatefulWidget {
  const PetaniHarvestPage({super.key});
  static const routeName = '/petani/catat-panen';

  @override
  State<PetaniHarvestPage> createState() => _PetaniHarvestPageState();
}

class _PetaniHarvestPageState extends State<PetaniHarvestPage> {
  final _kgController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime? _harvestDate;
  bool _confirmed = false;

  @override
  void dispose() {
    _kgController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(_Schedule schedule) async {
    final chosen = await showDatePicker(
      context: context,
      initialDate:
          _harvestDate ?? schedule.plantDate.add(const Duration(days: 110)),
      firstDate: schedule.plantDate,
      lastDate: DateTime(2035, 12, 31),
    );
    if (chosen != null) setState(() => _harvestDate = chosen);
  }

  void _save(_Schedule schedule) {
    final kgText = _kgController.text.trim();
    final kg = kgText.isEmpty
        ? null
        : double.tryParse(kgText.replaceAll(',', '.'));
    if (_harvestDate == null ||
        !_confirmed ||
        (kgText.isNotEmpty && (kg == null || kg <= 0))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Isi tanggal panen, periksa hasil panen, dan centang konfirmasi.',
          ),
        ),
      );
      return;
    }
    _schedules.value = [
      for (final item in _schedules.value)
        if (identical(item, schedule))
          _Schedule(
            item.landName,
            item.variety,
            item.plantDate,
            status: 'Selesai Panen',
            harvestDate: _harvestDate,
            harvestKg: kg,
            harvestNote: _noteController.text.trim().isEmpty
                ? null
                : _noteController.text.trim(),
          )
        else
          item,
    ];
    _lands.value = [
      for (final land in _lands.value)
        if (land.name == schedule.landName)
          _Land(land.name, land.location, land.district, land.area)
        else
          land,
    ];
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Panen berhasil dicatat.')));
    Navigator.pushNamedAndRemoveUntil(
      context,
      PetaniScheduleListPage.routeName,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ModalRoute.of(context)?.settings.arguments as _Schedule?;
    if (schedule == null) {
      return const Scaffold(
        body: Center(child: Text('Jadwal tidak ditemukan.')),
      );
    }
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _pageHeader(context, 'Catat Panen'),
                const SizedBox(height: 26),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${schedule.landName} · Padi ${schedule.variety}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Divider(height: 30),
                      _detailRow(
                        'Estimasi panen',
                        _date(
                          schedule.plantDate.add(const Duration(days: 110)),
                        ),
                      ),
                      _detailRow('Tanggal tanam', _date(schedule.plantDate)),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Tanggal panen aktual *',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 9),
                InkWell(
                  onTap: () => _pickDate(schedule),
                  child: InputDecorator(
                    decoration: _decoration(suffix: '▢'),
                    child: Text(
                      _harvestDate == null
                          ? 'Pilih tanggal panen'
                          : _date(_harvestDate!),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Hasil panen (opsional)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 9),
                TextField(
                  controller: _kgController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _decoration(
                    hint: 'Masukkan hasil panen',
                    suffix: 'kg',
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Catatan panen (opsional)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 9),
                TextField(
                  controller: _noteController,
                  maxLines: 4,
                  decoration: _decoration(),
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  value: _confirmed,
                  onChanged: (value) =>
                      setState(() => _confirmed = value ?? false),
                  activeColor: _green,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Saya mengonfirmasi bahwa panen telah selesai.',
                  ),
                ),
                const Text(
                  'Setelah disimpan, jadwal tanam akan berstatus Selesai Panen.',
                  style: TextStyle(color: _muted),
                ),
                const SizedBox(height: 22),
                _greenButton('Simpan Panen', () => _save(schedule)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Share {
  const _Share(this.land, this.recipient, this.role, this.fields);
  final String land;
  final String recipient;
  final String role;
  final List<String> fields;
}

final _shares = ValueNotifier<List<_Share>>([
  const _Share('Lahan Blok A', 'Pak Hadi', 'Pemilik Lahan', [
    'Informasi lahan',
    'Jadwal tanam',
    'Estimasi panen',
  ]),
  const _Share('Lahan Blok A', 'Bu Rina', 'Tengkulak', ['Estimasi panen']),
  const _Share('Lahan Blok A', 'Pak Agus', 'Perangkat Desa', [
    'Estimasi panen',
  ]),
]);

class PetaniShareDataPage extends StatelessWidget {
  const PetaniShareDataPage({super.key});
  static const routeName = '/petani/berbagi-data';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ValueListenableBuilder<List<_Share>>(
            valueListenable: _shares,
            builder: (context, shares, _) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _pageHeader(context, 'Berbagi Data'),
                const SizedBox(height: 18),
                const Text(
                  'Atur siapa yang dapat melihat data lahan Anda.',
                  style: TextStyle(color: _muted),
                ),
                const SizedBox(height: 24),
                _greenButton(
                  '＋  Beri Akses',
                  () => Navigator.pushNamed(
                    context,
                    PetaniGrantAccessPage.routeName,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Akses yang Diberikan',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                if (shares.isEmpty)
                  _card(child: const Text('Belum ada akses yang diberikan.')),
                for (final share in shares) ...[
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${share.recipient} · ${share.role}',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(share.land, style: const TextStyle(color: _muted)),
                        const SizedBox(height: 8),
                        const Chip(
                          label: Text('Aktif'),
                          backgroundColor: _pale,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Data yang dibagikan',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          share.fields.join(' · '),
                          style: const TextStyle(color: _muted),
                        ),
                        const SizedBox(height: 16),
                        _outlineButton(
                          'Kelola Akses',
                          () => Navigator.pushNamed(
                            context,
                            PetaniManageAccessPage.routeName,
                            arguments: share,
                          ),
                        ),
                      ],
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

class PetaniGrantAccessPage extends StatefulWidget {
  const PetaniGrantAccessPage({super.key});
  static const routeName = '/petani/beri-akses';

  @override
  State<PetaniGrantAccessPage> createState() => _PetaniGrantAccessPageState();
}

class _PetaniGrantAccessPageState extends State<PetaniGrantAccessPage> {
  String? _landName;
  String? _role;
  String? _recipient;
  String _query = '';
  bool _info = true;
  bool _schedule = true;
  bool _estimate = true;

  static const _contacts = <String, List<String>>{
    'Pemilik Lahan': ['Pak Hadi', 'Bu Sari'],
    'Tengkulak': ['Bu Rina', 'Pak Dedi'],
    'Perangkat Desa': ['Pak Agus', 'Bu Dewi'],
  };

  void _save() {
    final fields = <String>[
      if (_info) 'Informasi lahan',
      if (_schedule) 'Jadwal tanam',
      if (_estimate) 'Estimasi panen',
    ];
    if (_landName == null ||
        _role == null ||
        _recipient == null ||
        fields.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pilih lahan, peran, penerima, dan data yang dibagikan.',
          ),
        ),
      );
      return;
    }
    if (_shares.value.any(
      (item) => item.land == _landName && item.recipient == _recipient,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Penerima sudah memiliki akses ke lahan ini.'),
        ),
      );
      return;
    }
    _shares.value = [
      ..._shares.value,
      _Share(_landName!, _recipient!, _role!, fields),
    ];
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Akses berhasil diberikan.')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ValueListenableBuilder<List<_Land>>(
            valueListenable: _lands,
            builder: (context, lands, _) {
              final suggestions = (_contacts[_role] ?? [])
                  .where(
                    (name) =>
                        _query.isNotEmpty &&
                        name.toLowerCase().contains(_query.toLowerCase()),
                  )
                  .toList();
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _pageHeader(context, 'Beri Akses'),
                  const SizedBox(height: 28),
                  const Text(
                    'Lahan *',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 9),
                  DropdownButtonFormField<String>(
                    initialValue: _landName,
                    hint: const Text('Pilih lahan'),
                    decoration: _decoration(),
                    items: lands
                        .map(
                          (item) => DropdownMenuItem(
                            value: item.name,
                            child: Text(item.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _landName = value),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Peran penerima *',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 9),
                  DropdownButtonFormField<String>(
                    initialValue: _role,
                    hint: const Text('Pilih peran'),
                    decoration: _decoration(),
                    items: _contacts.keys
                        .map(
                          (role) =>
                              DropdownMenuItem(value: role, child: Text(role)),
                        )
                        .toList(),
                    onChanged: (value) => setState(() {
                      _role = value;
                      _recipient = null;
                      _query = '';
                      _info = value == 'Pemilik Lahan';
                      _schedule = value == 'Pemilik Lahan';
                      _estimate = true;
                    }),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pemilik Lahan · Tengkulak · Perangkat Desa',
                    style: TextStyle(color: _muted),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Cari penerima *',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 9),
                  TextField(
                    onChanged: (value) => setState(() {
                      _query = value;
                      _recipient = null;
                    }),
                    decoration: _decoration(hint: 'Masukkan nama penerima')
                        .copyWith(prefixIcon: const Icon(Icons.search)),
                  ),
                  for (final name in suggestions) ...[
                    const SizedBox(height: 8),
                    ListTile(
                      tileColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: CircleAvatar(
                        backgroundColor: _pale,
                        child: Text(name.split(' ').last.substring(0, 1)),
                      ),
                      title: Text(name),
                      subtitle: Text(_role!),
                      onTap: () => setState(() {
                        _recipient = name;
                        _query = '';
                      }),
                    ),
                  ],
                  if (_recipient != null) ...[
                    const SizedBox(height: 12),
                    _card(
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: _pale,
                            child: Text(
                              _recipient!.split(' ').last.substring(0, 1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text('$_recipient · $_role')),
                          IconButton(
                            onPressed: () => setState(() => _recipient = null),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  const Text(
                    'Data yang dibagikan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  CheckboxListTile(
                    value: _info,
                    onChanged: _role == 'Pemilik Lahan'
                        ? (value) => setState(() => _info = value ?? false)
                        : null,
                    title: const Text('Informasi lahan'),
                    contentPadding: EdgeInsets.zero,
                    activeColor: _green,
                  ),
                  CheckboxListTile(
                    value: _schedule,
                    onChanged: _role == 'Pemilik Lahan'
                        ? (value) => setState(() => _schedule = value ?? false)
                        : null,
                    title: const Text('Jadwal tanam'),
                    contentPadding: EdgeInsets.zero,
                    activeColor: _green,
                  ),
                  CheckboxListTile(
                    value: _estimate,
                    onChanged: _role == null
                        ? null
                        : (value) => setState(() => _estimate = value ?? false),
                    title: const Text('Estimasi panen'),
                    contentPadding: EdgeInsets.zero,
                    activeColor: _green,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tengkulak hanya dapat melihat estimasi panen. Perangkat Desa hanya dapat melihat estimasi panen untuk rekap wilayah.',
                    style: TextStyle(color: _muted, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Penerima hanya dapat melihat data yang Anda pilih.',
                    style: TextStyle(color: _muted),
                  ),
                  const SizedBox(height: 26),
                  _greenButton('Beri Akses', _save),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class PetaniManageAccessPage extends StatefulWidget {
  const PetaniManageAccessPage({super.key});
  static const routeName = '/petani/kelola-akses';

  @override
  State<PetaniManageAccessPage> createState() => _PetaniManageAccessPageState();
}

class _PetaniManageAccessPageState extends State<PetaniManageAccessPage> {
  bool _info = false;
  bool _schedule = false;
  bool _estimate = false;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    final share = ModalRoute.of(context)?.settings.arguments as _Share?;
    _info = share?.fields.contains('Informasi lahan') ?? false;
    _schedule = share?.fields.contains('Jadwal tanam') ?? false;
    _estimate = share?.fields.contains('Estimasi panen') ?? false;
    _loaded = true;
  }

  void _save(_Share share) {
    final fields = [
      if (_info) 'Informasi lahan',
      if (_schedule) 'Jadwal tanam',
      if (_estimate) 'Estimasi panen',
    ];
    if (fields.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih setidaknya satu data untuk dibagikan.'),
        ),
      );
      return;
    }
    _shares.value = [
      for (final item in _shares.value)
        if (identical(item, share))
          _Share(item.land, item.recipient, item.role, fields)
        else
          item,
    ];
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Izin akses berhasil diperbarui.')),
    );
    Navigator.pop(context);
  }

  Future<void> _revoke(_Share share) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cabut akses?'),
        content: Text(
          '${share.recipient} tidak akan dapat melihat lagi data ${share.land} yang Anda bagikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Ya, Cabut Akses',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _shares.value = [
      for (final item in _shares.value)
        if (!identical(item, share)) item,
    ];
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Akses berhasil dicabut.')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final share = ModalRoute.of(context)?.settings.arguments as _Share?;
    if (share == null) {
      return const Scaffold(
        body: Center(child: Text('Akses tidak ditemukan.')),
      );
    }
    final changed =
        _info != share.fields.contains('Informasi lahan') ||
        _schedule != share.fields.contains('Jadwal tanam') ||
        _estimate != share.fields.contains('Estimasi panen');
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _pageHeader(context, 'Kelola Akses'),
                const SizedBox(height: 26),
                _card(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: _pale,
                        child: Text(share.recipient.split(' ').last[0]),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              share.recipient,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${share.role} · ${share.land}',
                              style: const TextStyle(color: _muted),
                            ),
                          ],
                        ),
                      ),
                      const Chip(label: Text('Aktif'), backgroundColor: _pale),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Data yang dibagikan',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                CheckboxListTile(
                  value: _info,
                  onChanged: share.role == 'Pemilik Lahan'
                      ? (value) => setState(() => _info = value ?? false)
                      : null,
                  activeColor: _green,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Informasi lahan'),
                ),
                CheckboxListTile(
                  value: _schedule,
                  onChanged: share.role == 'Pemilik Lahan'
                      ? (value) => setState(() => _schedule = value ?? false)
                      : null,
                  activeColor: _green,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Jadwal tanam'),
                ),
                CheckboxListTile(
                  value: _estimate,
                  onChanged: (value) =>
                      setState(() => _estimate = value ?? false),
                  activeColor: _green,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Estimasi panen'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Perubahan izin akan berlaku setelah disimpan.',
                  style: TextStyle(color: _muted),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: changed ? () => _save(share) : null,
                    style: FilledButton.styleFrom(backgroundColor: _green),
                    child: const Text('Simpan Perubahan'),
                  ),
                ),
                const Divider(height: 46),
                const Text(
                  'Cabut Akses',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Text(
                  '${share.recipient} tidak akan dapat melihat lagi data ${share.land} yang Anda bagikan.',
                  style: const TextStyle(color: _muted),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () => _revoke(share),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: const Text('Cabut Akses'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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
