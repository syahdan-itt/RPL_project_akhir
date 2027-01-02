part of 'desa_pages.dart';

typedef _GuideRow = Map<String, dynamic>;

class _GuideView extends StatefulWidget {
  const _GuideView(
    this.title,
    this.load,
    this.content, {
    this.index,
    this.showRefresh = true,
  });
  final String title;
  final int? index;
  final bool showRefresh;
  final Future<_GuideRow> Function(SupabaseClient) load;
  final Widget Function(BuildContext, _GuideRow, VoidCallback) content;
  @override
  State<_GuideView> createState() => _GuideViewState();
}

class _GuideViewState extends State<_GuideView> {
  late Future<_GuideRow> data = widget.load(Supabase.instance.client);
  void refresh() {
    if (mounted) {
      setState(() => data = widget.load(Supabase.instance.client));
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<_GuideRow>(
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
          padding: EdgeInsets.fromLTRB(
            20,
            widget.showRefresh ? 28 : 16,
            20,
            40,
          ),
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
            backgroundColor: AppTheme.background,
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: body,
                ),
              ),
            ),
          )
        : DesaShell(index: widget.index!, child: body);
  }
}

class DesaKatamPage extends StatelessWidget {
  const DesaKatamPage({super.key});
  static const routeName = '/desa/katam';
  @override
  Widget build(BuildContext context) {
    return _guides(true);
  }
}

class DesaAcuanPage extends StatelessWidget {
  const DesaAcuanPage({super.key});
  static const routeName = '/desa/acuan';
  @override
  Widget build(BuildContext context) {
    return _guides(false);
  }
}

class DesaKatamEditPage extends StatelessWidget {
  const DesaKatamEditPage({super.key});
  static const routeName = '/desa/katam/edit';
  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    return _editGuide(true, arg);
  }
}

class DesaAcuanEditPage extends StatelessWidget {
  const DesaAcuanEditPage({super.key});
  static const routeName = '/desa/acuan/edit';
  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    return _editGuide(false, arg);
  }
}

Future<_GuideRow> _guidance(SupabaseClient db, bool katam) async {
  final officer = await db
      .from('village_officials')
      .select('id,district_id,districts(name)')
      .eq('user_id', db.auth.currentUser!.id)
      .single();
  return {
    'officer': officer,
    'list': katam
        ? await db
              .from('katam_guidelines')
              .select()
              .eq('district_id', officer['district_id'])
              .order('start_date', ascending: false)
        : await db
              .from('variety_guidelines')
              .select('*,rice_varieties(name),fertilization_stages(*)')
              .eq('created_by', officer['id'])
              .order('version', ascending: false),
    if (!katam)
      'options': await db
          .from('rice_varieties')
          .select('id,name')
          .order('name'),
  };
}

Widget _guides(bool k) => _GuideView(
  k ? 'Pedoman Katam' : 'Acuan Varietas & Pemupukan',
  (db) => _guidance(db, k),
  (c, d, refresh) {
    Future<void> edit([Object? arg]) async {
      await Navigator.pushNamed(
        c,
        k ? DesaKatamEditPage.routeName : DesaAcuanEditPage.routeName,
        arguments: arg,
      );
      refresh();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("Kecamatan ${d['officer']['districts']['name']}"),
        FilledButton(
          onPressed: () => edit(),
          child: Text(k ? 'Tambah pedoman' : 'Tambah versi'),
        ),
        if (!k)
          TextButton(
            onPressed: () => edit('new'),
            child: const Text('Tambah nama varietas'),
          ),
        if (d['list'].isEmpty) const Text('Belum ada pedoman.'),
        for (final g in d['list'])
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  desaLabel(
                    k
                        ? "${g['commodity']} · MT ${g['season']}"
                        : "${g['rice_varieties']['name']} · v${g['version']}",
                  ),
                  Text(
                    k
                        ? "${g['start_date']} – ${g['end_date']}\n${g['source']} (${g['source_year']})"
                        : "${g['maturity_days']} hari · ${g['basis']}",
                  ),
                  Text(
                    g['archived_at'] != null
                        ? 'Arsip'
                        : g['is_verified']
                        ? 'Terverifikasi'
                        : 'Belum diverifikasi',
                    style: const TextStyle(color: green),
                  ),
                  if (!k)
                    for (final stage in (List.of(
                      g['fertilization_stages'],
                    )..sort((a, b) => a['stage_no'].compareTo(b['stage_no']))))
                      Text(
                        "Tahap ${stage['stage_no']} · hari +${stage['days_after_planting']} · ${stage['fertilizer_type']} ${stage['dose_kg_per_ha']} kg/ha",
                      ),
                  if (!k)
                    TextButton(
                      onPressed: () => edit({'copy': g['id']}),
                      child: const Text('Buat versi baru'),
                    ),
                  if (!g['is_verified'] &&
                      g['created_by'] == d['officer']['id'] &&
                      g['archived_at'] == null) ...[
                    if (k)
                      TextButton(
                        onPressed: () => edit({'edit': g['id']}),
                        child: const Text('Edit pedoman'),
                      ),
                    if (!k)
                      TextButton(
                        onPressed: () => edit({'stage': g['id']}),
                        child: const Text('Tambah tahap pemupukan'),
                      ),
                    TextButton(
                      onPressed: !k && g['fertilization_stages'].isEmpty
                          ? null
                          : () => edit({'verify': g['id']}),
                      child: const Text('Verifikasi'),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  },
  index: k ? 1 : 2,
);
Widget _editGuide(bool k, Object? arg) => _GuideView(
  k ? 'Pedoman Katam' : 'Edit Acuan',
  (db) => _guidance(db, k),
  (c, d, r) {
    final action = arg is Map
        ? arg.keys.single
        : arg == 'new'
        ? 'new'
        : 'create';
    final target = arg is Map
        ? (d['list'] as List).where((e) => e['id'] == arg[action]).firstOrNull
        : null;
    if (arg is Map && target == null) {
      return const Text('Acuan tidak tersedia.');
    }
    return GuideForm(k, d, action, target);
  },
  showRefresh: false,
);
String? guideError(
  String key,
  String input,
  Map<String, String> values,
  Iterable<int> used,
) {
  final v = input.trim(), n = int.tryParse(input.trim());
  if (v.isEmpty) return 'Wajib diisi';
  if (['source', 'name', 'fertilizer_type'].contains(key)) return null;
  if (key.endsWith('_date')) {
    final date = DateTime.tryParse(v);
    if (date == null || date.toIso8601String().split('T').first != v) {
      return 'Gunakan YYYY-MM-DD';
    }
    if (key == 'end_date' && v.compareTo(values['start_date'] ?? '') < 0) {
      return 'Akhir sebelum awal';
    }
    return null;
  }
  if (key == 'dose_kg_per_ha') {
    final dose = double.tryParse(v.replaceAll(',', '.'));
    return dose != null && dose.isFinite && dose >= 0.001
        ? null
        : 'Dosis minimal 0,001 kg/ha';
  }
  if (n == null || n < (key == 'days_after_planting' ? 0 : 1)) {
    return key == 'days_after_planting'
        ? 'Hari minimal 0'
        : 'Masukkan bilangan bulat positif';
  }
  if (key == 'season' && n > 3) return 'Pilih musim 1–3';
  if (key == 'stage_no' && used.contains(n)) return 'Nomor sudah digunakan';
  return null;
}

class GuideForm extends StatefulWidget {
  const GuideForm(this.k, this.data, this.action, this.target, {super.key});
  final bool k;
  final Map<String, dynamic> data;
  final String action;
  final Map<String, dynamic>? target;
  @override
  State<GuideForm> createState() => _GuideFormState();
}

class _GuideFormState extends State<GuideForm> {
  final key = GlobalKey<FormState>();
  late final values = <String, String>{
    if (widget.action == 'edit')
      for (final k in fields.keys) k: widget.target![k].toString(),
  };
  late String basis = widget.target?['basis'] ?? 'HST';
  late String? variety = widget.target?['variety_id'];
  bool busy = false;
  String? error;
  Map<String, String> get fields => switch (widget.action) {
    'new' => {'name': 'Nama varietas'},
    'stage' => {
      'stage_no': 'Nomor tahap',
      'days_after_planting': 'Hari sejak tanam',
      'fertilizer_type': 'Jenis pupuk',
      'dose_kg_per_ha': 'Dosis (kg/ha)',
    },
    'verify' => {},
    _ =>
      widget.k
          ? {
              'season': 'Musim tanam (1–3)',
              'start_date': 'Awal (YYYY-MM-DD)',
              'end_date': 'Akhir (YYYY-MM-DD)',
              'source': 'Sumber',
              'source_year': 'Tahun sumber',
            }
          : {'version': 'Versi', 'maturity_days': 'Umur (hari)'},
  };
  Future<void> save() async {
    if (busy || !key.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final db = Supabase.instance.client,
          officer = widget.data['officer'],
          target = widget.target;
      final table = db.from(
        widget.k ? 'katam_guidelines' : 'variety_guidelines',
      );
      final row = <String, dynamic>{
        for (final e in values.entries)
          e.key:
              [
                'source',
                'fertilizer_type',
                'name',
                'start_date',
                'end_date',
              ].contains(e.key)
              ? e.value.trim()
              : num.parse(e.value.trim().replaceAll(',', '.')),
      };
      switch (widget.action) {
        case 'edit':
          await table
              .update(row)
              .eq('id', target!['id'])
              .eq('district_id', officer['district_id'])
              .eq('is_verified', false)
              .select('id')
              .single();
        case 'verify':
          await table
              .update({'is_verified': true})
              .eq('id', target!['id'])
              .eq('created_by', officer['id'])
              .eq('is_verified', false)
              .select('id')
              .single();
        case 'stage':
          await db
              .from('fertilization_stages')
              .insert({...row, 'variety_guideline_id': target!['id']})
              .select('id')
              .single();
        case 'new':
          await db.from('rice_varieties').insert(row).select('id').single();
        default:
          await table
              .insert({
                ...row,
                'created_by': officer['id'],
                'is_verified': false,
                if (widget.k) ...{
                  'district_id': officer['district_id'],
                  'commodity': 'Padi',
                } else ...{
                  'variety_id': variety,
                  'basis': basis,
                },
              })
              .select('id')
              .single();
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = e is PostgrestException && e.code == '23505'
              ? 'Nama, versi atau nomor tahap sudah digunakan.'
              : 'Tidak dapat menyimpan. Periksa akses dan coba lagi.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.target;
    return Form(
      key: key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("Kecamatan ${widget.data['officer']['districts']['name']}"),
          if (g != null)
            desaLabel(
              widget.k
                  ? "Padi · MT ${g['season']} · ${g['start_date']} – ${g['end_date']}"
                  : "${g['rice_varieties']['name']} v${g['version']}",
            ),
          if (fields.containsKey('version')) ...[
            if (widget.data['options'].isEmpty)
              const Text('Tambahkan nama varietas terlebih dahulu.'),
            DropdownButtonFormField<String>(
              initialValue: variety,
              hint: const Text('Varietas'),
              items: [
                for (final o in widget.data['options'])
                  DropdownMenuItem<String>(
                    value: o['id'],
                    child: Text(o['name']),
                  ),
              ],
              onChanged: (v) => variety = v,
              validator: (v) => v == null ? 'Pilih varietas' : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: basis,
              items: const [
                DropdownMenuItem(
                  value: 'HSS',
                  child: Text('Sejak semai (HSS)'),
                ),
                DropdownMenuItem(
                  value: 'HST',
                  child: Text('Sejak tanam (HST)'),
                ),
              ],
              onChanged: (v) => basis = v!,
            ),
          ],
          if (widget.action == 'stage') desaLabel('Jadwal Pemupukan'),
          for (final e in fields.entries)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: TextFormField(
                initialValue: values[e.key],
                decoration: desaInput().copyWith(
                  labelText: e.value,
                  filled: true,
                  fillColor: AppTheme.surface,
                ),
                onChanged: (v) => values[e.key] = v,
                validator: (v) => guideError(e.key, v ?? '', values, [
                  if (widget.action == 'stage')
                    for (final s in g!['fertilization_stages'])
                      s['stage_no'] as int,
                ]),
              ),
            ),
          const SizedBox(height: 20),
          if (error != null) Text(error!),
          if (widget.action == 'verify')
            const Text(
              'Terbitkan pedoman ini? Setelah terbit, isinya tidak dapat diubah.',
            ),
          if (busy)
            const Center(child: CircularProgressIndicator())
          else
            FilledButton(
              onPressed: save,
              style: FilledButton.styleFrom(backgroundColor: green),
              child: Text(
                widget.action == 'verify' ? 'Konfirmasi verifikasi' : 'Simpan',
              ),
            ),
        ],
      ),
    );
  }
}
