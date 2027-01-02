part of 'petani_pages.dart';

typedef _LandRow = Map<String, dynamic>;

class _LandView extends StatefulWidget {
  const _LandView(
    this.title,
    this.load,
    this.content, {
    this.index,
    this.showRefresh = true,
  });
  final String title;
  final int? index;
  final bool showRefresh;
  final Future<_LandRow> Function(SupabaseClient) load;
  final Widget Function(BuildContext, _LandRow, VoidCallback) content;
  @override
  State<_LandView> createState() => _LandViewState();
}

class _LandViewState extends State<_LandView> {
  late Future<_LandRow> data = widget.load(Supabase.instance.client);
  void refresh() {
    if (mounted) {
      setState(() {
        data = widget.load(Supabase.instance.client);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<_LandRow>(
      future: data,
      builder: (context, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!s.hasData) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Data tidak tersedia. Periksa akses dan koneksi.'),
                TextButton(onPressed: refresh, child: const Text('Coba lagi')),
              ],
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
          children: [
            Row(
              children: [
                if (Navigator.canPop(context)) const BackButton(),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (widget.showRefresh)
                  IconButton(
                    onPressed: refresh,
                    tooltip: 'Muat ulang',
                    icon: const Icon(Icons.refresh),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            widget.content(context, s.data!, refresh),
          ],
        );
      },
    );
    return widget.index == null
        ? Scaffold(
            backgroundColor: _background,
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: body,
                ),
              ),
            ),
          )
        : _PetaniScaffold(selected: widget.index!, child: body);
  }
}

class PetaniLandListPage extends StatelessWidget {
  const PetaniLandListPage({super.key});
  static const routeName = '/petani/lahan';
  @override
  Widget build(BuildContext context) {
    return _LandView(
      'Lahan Saya',
      (db) => _loadLand(db, null),
      (c, d, reload) => Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "${d['lands'].length} lahan terdaftar",
              style: const TextStyle(color: _muted),
            ),
          ),
          const SizedBox(height: 16),
          _greenButton('+ Tambah Lahan', () async {
            await Navigator.pushNamed(c, PetaniAddLandPage.routeName);
            reload();
          }),
          if (d['lands'].isEmpty) const Text('Belum ada lahan.'),
          for (final l in d['lands']) ...[
            _card(
              child: Material(
                color: Colors.transparent,
                child: ListTile(
                  title: Text(l['name']),
                  trailing: const Icon(Icons.chevron_right),
                  subtitle: Text(
                    "${l['location']} · ${l['districts']['name']} · ${l['area']} ha\n${_runningCycle(l) == null ? 'Tidak ada jadwal aktif' : 'Jadwal aktif'}",
                  ),
                  onTap: () async {
                    await Navigator.pushNamed(
                      c,
                      PetaniLandDetailPage.routeName,
                      arguments: l['id'],
                    );
                    reload();
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
      index: 1,
    );
  }
}

class PetaniLandDetailPage extends StatelessWidget {
  const PetaniLandDetailPage({super.key});
  static const routeName = '/petani/detail-lahan';
  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    return arg is! String
        ? const PetaniLandListPage()
        : _LandView('Detail Lahan', (db) => _loadLand(db, arg), (c, d, reload) {
            final l = d['land'];
            final schedule = _runningCycle(l);
            final plantingDate = DateTime.tryParse(
              schedule?['planting_date']?.toString() ?? '',
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _card(
                  child: Column(
                    children: [
                      for (final e in {
                        'Nama': l['name'],
                        'Lokasi': l['location'],
                        'Kecamatan': l['districts']['name'],
                        'Luas': "${l['area']} ha",
                        'Lintang': l['latitude'],
                        'Bujur': l['longitude'],
                      }.entries)
                        _detailRow(e.key, e.value?.toString() ?? '—'),
                      const SizedBox(height: 8),
                      _outlineButton('Edit Lahan', () async {
                        await Navigator.pushNamed(
                          c,
                          PetaniAddLandPage.routeName,
                          arguments: arg,
                        );
                        reload();
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Jadwal Tanam',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        schedule == null
                            ? 'Belum ada jadwal aktif'
                            : 'Jadwal aktif',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (plantingDate != null) ...[
                        const SizedBox(height: 12),
                        _detailRow('Tanggal tanam', _date(plantingDate)),
                      ],
                      const SizedBox(height: 12),
                      if (schedule != null)
                        _greenButton(
                          'Lihat Jadwal',
                          () => Navigator.pushNamed(
                            c,
                            PetaniScheduleDetailPage.routeName,
                            arguments: schedule['id'],
                          ),
                        )
                      else
                        _outlineButton(
                          'Buat Jadwal',
                          () => Navigator.pushNamed(
                            c,
                            PetaniScheduleFormPage.routeName,
                            arguments: arg,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          });
  }
}

class PetaniAddLandPage extends StatelessWidget {
  const PetaniAddLandPage({super.key});
  static const routeName = '/petani/tambah-lahan';
  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    return _LandView(
      arg == null ? 'Tambah Lahan' : 'Edit Lahan',
      (db) => _loadLand(db, arg as String?, edit: true),
      (c, d, reload) => LandEditor(d),
      showRefresh: false,
    );
  }
}

Future<_LandRow> _loadLand(
  SupabaseClient db,
  String? id, {
  bool edit = false,
}) async {
  final uid = db.auth.currentUser!.id;
  final f = await db.from('farmers').select('id').eq('user_id', uid).single();
  final q = db
      .from('lands')
      .select('*,districts(name),planting_schedules(id,status,planting_date)')
      .eq('farmer_id', f['id'])
      .isFilter('archived_at', null);
  return {
    'owner': f['id'],
    'uid': uid,
    if (id != null)
      'land': await q.eq('id', id).single()
    else if (!edit)
      'lands': await q.order('name'),
    if (edit)
      'districts': await db
          .from('districts')
          .select('id,name,regency')
          .order('name'),
  };
}

double? landNumber(String v) => double.tryParse(v.trim().replaceAll(',', '.'));
String? landError(String key, String v, String other) {
  if (key == 'name' || key == 'location') {
    return v.trim().isEmpty ? 'Wajib diisi' : null;
  }
  final area = key == 'area';
  if (!area && v.trim().isEmpty) {
    return other.trim().isEmpty ? null : 'Lengkapi pasangan koordinat';
  }
  final n = landNumber(v);
  if (n == null || !n.isFinite) return 'Masukkan angka';
  if (area) {
    return n >= 0.0001 && n < 100000000 ? null : 'Luas minimal 0,0001 ha';
  }
  final limit = key == 'latitude' ? 90 : 180;
  return n.abs() > limit ? 'Gunakan −$limit sampai $limit' : null;
}

class LandEditor extends StatefulWidget {
  const LandEditor(this.data, {super.key});
  final Map<String, dynamic> data;
  @override
  State<LandEditor> createState() => _LandEditorState();
}

class _LandEditorState extends State<LandEditor> {
  final form = GlobalKey<FormState>();
  late final values = {
    for (final k in labels.keys) k: widget.data['land']?[k]?.toString() ?? '',
  };
  late String? district = widget.data['land']?['district_id'];
  static const labels = {
    'name': 'Nama lahan',
    'location': 'Lokasi lahan',
    'area': 'Luas lahan',
    'latitude': 'Lintang (opsional)',
    'longitude': 'Bujur (opsional)',
  };
  static const hints = {
    'name': 'Lahan Blok C',
    'location': 'Dusun Krajan',
    'area': '0,0',
    'latitude': 'Contoh: -6,2',
    'longitude': 'Contoh: 106,8',
  };
  bool busy = false;
  String? error;
  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final db = Supabase.instance.client, d = widget.data;
      if (db.auth.currentUser?.id != d['uid']) throw StateError('Sesi berubah');
      final row = {
        'name': values['name']!.trim(),
        'location': values['location']!.trim(),
        if (d['land'] == null) 'district_id': district,
        for (final k in ['area', 'latitude', 'longitude'])
          k: landNumber(values[k]!),
      };
      final table = db.from('lands');
      if (d['land'] == null) {
        await table
            .insert({...row, 'farmer_id': d['owner']})
            .select('id')
            .single();
      } else {
        await table
            .update(row)
            .eq('farmer_id', d['owner'])
            .eq('id', d['land']['id'])
            .isFilter('archived_at', null)
            .select('id')
            .single();
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'Gagal menyimpan lahan. Coba lagi.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: form,
    child: Column(
      children: [
        for (final e in labels.entries) ...[
          if (e.key == 'area') ...[
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kecamatan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  if (widget.data['districts'].isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text('Kecamatan belum tersedia.'),
                    ),
                  DropdownButtonFormField<String>(
                    initialValue: district,
                    isExpanded: true,
                    decoration: featureInput(null)
                        .copyWith(hintText: 'Pilih kecamatan'),
                    items: [
                      for (final d in widget.data['districts'])
                        DropdownMenuItem<String>(
                          value: d['id'],
                          child: Text("${d['name']} · ${d['regency']}"),
                        ),
                    ],
                    onChanged: widget.data["land"] != null
                        ? null
                        : (v) => district = v,
                    validator: (v) => v == null ? 'Pilih kecamatan' : null,
                  ),
                ],
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: values[e.key],
                  maxLength: e.key == 'location'
                      ? 200
                      : e.key == 'name'
                      ? 100
                      : null,
                  decoration: featureInput(null).copyWith(
                    hintText: hints[e.key],
                    counterText: "",
                    suffixText: e.key == "area" ? "ha" : null,
                    helperText: e.key == 'area'
                        ? 'Masukkan angka lebih dari 0, contoh 0,8'
                        : null,
                  ),
                  onChanged: (v) => values[e.key] = v,
                  validator: (v) => landError(
                    e.key,
                    v ?? '',
                    values[e.key == 'latitude' ? 'longitude' : 'latitude']!,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (error != null) Text(error!),
        if (busy)
          const CircularProgressIndicator()
        else
          _greenButton('Simpan Lahan', save),
      ],
    ),
  );
}

_LandRow? _runningCycle(_LandRow l) => (l['planting_schedules'] as List)
    .where((e) => ['active', 'rescheduled'].contains(e['status']))
    .firstOrNull;

class _LandSummary extends StatelessWidget {
  const _LandSummary();
  @override
  Widget build(BuildContext context) => FutureBuilder<_LandRow>(
    future: _loadLand(Supabase.instance.client, null),
    builder: (c, state) {
      if (state.connectionState != ConnectionState.done) {
        return const LinearProgressIndicator();
      }
      final lands = state.data?['lands'];
      final _LandRow? land = lands is List && lands.isNotEmpty
          ? Map<String, dynamic>.from(lands.first)
          : null;
      final schedule = land == null ? null : _runningCycle(land);
      final plantingDate = DateTime.tryParse(
        schedule?['planting_date']?.toString() ?? '',
      );
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _green,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              land?['name'] ??
                  (state.hasError ? 'Gagal memuat lahan' : 'Belum ada lahan'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (land != null)
              Text(
                "${land['districts']['name']} · ${land['area']} ha",
                style: const TextStyle(color: Colors.white),
              ),
            if (land != null) ...[
              const SizedBox(height: 12),
              Text(
                schedule == null
                    ? 'Belum ada jadwal aktif'
                    : 'Jadwal aktif${plantingDate == null ? '' : ' · Tanam ${_date(plantingDate)}'}',
                style: const TextStyle(color: Colors.white),
              ),
            ],
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, PetaniLandListPage.routeName),
              child: const Text(
                'Lihat Lahan Saya',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    },
  );
}
