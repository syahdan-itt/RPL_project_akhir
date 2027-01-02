part of 'petani_pages.dart';

typedef _PlanRow = Map<String, dynamic>;

class _PlanView extends StatefulWidget {
  const _PlanView(
    this.title,
    this.load,
    this.content, {
    this.index,
    this.showRefresh = true,
  });
  final String title;
  final int? index;
  final bool showRefresh;
  final Future<_PlanRow> Function(SupabaseClient) load;
  final Widget Function(BuildContext, _PlanRow, VoidCallback) content;
  @override
  State<_PlanView> createState() => _PlanViewState();
}

class _PlanViewState extends State<_PlanView> {
  late Future<_PlanRow> data = widget.load(Supabase.instance.client);
  void refresh() {
    if (mounted) {
      setState(() {
        data = widget.load(Supabase.instance.client);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<_PlanRow>(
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

class PetaniScheduleListPage extends StatelessWidget {
  const PetaniScheduleListPage({super.key});
  static const routeName = '/petani/jadwal';
  @override
  Widget build(BuildContext context) {
    return _PlanView(
      'Jadwal Tanam',
      _plans,
      (c, d, reload) => _ScheduleCards(d['plans'], reload),
      index: 2,
    );
  }
}

class _ScheduleCards extends StatefulWidget {
  const _ScheduleCards(this.plans, this.reload);
  final List plans;
  final VoidCallback reload;
  @override
  State<_ScheduleCards> createState() => _ScheduleCardsState();
}

class _ScheduleCardsState extends State<_ScheduleCards> {
  String filter = '';
  @override
  Widget build(BuildContext c) {
    final plans = widget.plans.where(
      (p) => filter.isEmpty || p['status'] == filter,
    );
    final reload = widget.reload;
    return Column(
      children: [
        _greenButton('Buat Jadwal', () async {
          await Navigator.pushNamed(c, PetaniScheduleFormPage.routeName);
          reload();
        }),
        Wrap(
          spacing: 5,
          children: [
            for (final e in {'': 'Semua', ...scheduleLabels}.entries)
              ChoiceChip(
                selected: filter == e.key,
                label: Text(e.value),
                onSelected: (_) => setState(() => filter = e.key),
              ),
          ],
        ),
        if (plans.isEmpty) const Text('Belum ada jadwal.'),
        for (final p in plans) ...[
          _card(
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                title: Text(p['lands']['name']),
                trailing: const Icon(Icons.chevron_right),
                subtitle: Text(
                  "${scheduleLabels[p['status']]} · Tanam ${_displayPlanDate(p['planting_date'])}\nEstimasi panen · ${_displayPlanDate(_estimateOf(p['harvests']))}",
                ),
                onTap: () async {
                  await Navigator.pushNamed(
                    c,
                    PetaniScheduleDetailPage.routeName,
                    arguments: p['id'],
                  );
                  reload();
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class PetaniScheduleFormPage extends StatelessWidget {
  const PetaniScheduleFormPage({super.key});
  static const routeName = '/petani/buat-jadwal';
  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    return _PlanView(
      'Buat Jadwal Tanam',
      _choices,
      (c, d, r) => PlantForm(d, arg),
      showRefresh: false,
    );
  }
}

class PetaniSchedulePreviewPage extends StatelessWidget {
  const PetaniSchedulePreviewPage({super.key});
  static const routeName = '/petani/pratinjau-jadwal';
  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    return arg is! ScheduleRequest
        ? const PetaniScheduleFormPage()
        : _PlanView(
            'Pratinjau jadwal',
            (db) => arg.send(db, false),
            (c, d, r) => SchedulePreview(arg, d),
            showRefresh: false,
          );
  }
}

class PetaniScheduleDetailPage extends StatelessWidget {
  const PetaniScheduleDetailPage({super.key});
  static const routeName = '/petani/detail-jadwal';
  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    return arg is! String
        ? const PetaniScheduleListPage()
        : _PlanView('Detail Jadwal', (db) => _plans(db, arg), (c, d, reload) {
            final p = d['plan'], v = p['variety_guidelines'], h = p['harvests'];
            final harvest = h is List ? h.firstOrNull : h;
            return _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("${p['lands']['name']} · ${p['area_ha']} ha"),
                  if (v != null) Text(_versionLabel(v)),
                  Text(scheduleLabels[p['status']] ?? 'Tidak diketahui'),
                  for (final e in {
                    'Semai': p['sowing_date'],
                    'Tanam': p['planting_date'],
                    'Estimasi panen': harvest?['estimated_harvest_date'],
                    'Realisasi': harvest?['actual_harvest_date'],
                  }.entries)
                    _detailRow(e.key, _displayPlanDate(e.value)),
                  const Text(
                    'Riwayat',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                  if (d['history'].isEmpty) const Text('Belum ada perubahan.'),
                  for (final h in d['history'])
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        title: Text(
                          "${scheduleLabels[h['new_status']]} · ${h['changed_at'].toString().split('T').first}",
                        ),
                        subtitle: Text(
                          "${h['old_planting_date'] ?? '—'} → ${h['new_planting_date']}\n${h['reason'] ?? 'Tanpa alasan'}",
                        ),
                      ),
                    ),
                  for (final action in scheduleActions(p['status']))
                    _scheduleActionButton(
                      action,
                      onPressed:
                          action == 'Jurnal' ||
                              action == 'Ubah tanggal' ||
                              action == 'Batalkan' ||
                              action == 'Catat panen'
                          ? () async {
                              await Navigator.pushNamed(c, switch (action) {
                                'Jurnal' => PetaniJournalPage.routeName,
                                'Catat panen' => PetaniHarvestPage.routeName,
                                'Batalkan' =>
                                  PetaniScheduleCancelPage.routeName,
                                _ => PetaniScheduleAdjustmentPage.routeName,
                              }, arguments: arg);
                              reload();
                            }
                          : null,
                    ),
                ],
              ),
            );
          }, showRefresh: false);
  }
}

String _displayPlanDate(dynamic value) {
  final parsed = DateTime.tryParse(value?.toString() ?? '');
  return parsed == null ? '—' : _date(parsed);
}

Widget _scheduleActionButton(String action, {VoidCallback? onPressed}) {
  if (action == 'Catat panen') {
    return FilledButton(onPressed: onPressed, child: Text(action));
  }
  if (action == 'Batalkan') {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: AppTheme.error),
      child: Text(action),
    );
  }
  return OutlinedButton(onPressed: onPressed, child: Text(action));
}

String _iso(DateTime d) => d.toIso8601String().split('T').first;
DateTime? estimatedDate(String basis, int days, DateTime plant, DateTime? sow) {
  if (days <= 0 || !['HSS', 'HST'].contains(basis)) return null;
  final start = basis == 'HSS' ? sow : plant;
  if (start == null || start.isAfter(plant)) return null;
  final harvest = DateTime.utc(start.year, start.month, start.day + days);
  return harvest.isAfter(plant) ? harvest : null;
}

num fertilizerKg(num dose, num area) => (dose * area * 1000).round() / 1000;
const scheduleLabels = {
  'draft': 'Draf',
  'active': 'Aktif',
  'rescheduled': 'Disesuaikan',
  'cancelled': 'Dibatalkan',
  'harvested': 'Selesai panen',
};
List<String> scheduleActions(String status) => switch (status) {
  'draft' => ['Aktifkan', 'Batalkan'],
  'active' ||
  'rescheduled' => ['Jurnal', 'Ubah tanggal', 'Batalkan', 'Catat panen'],
  _ => [],
};
Future<_PlanRow> _plans(SupabaseClient db, [String? id]) async {
  final f = await db
      .from('farmers')
      .select('id')
      .eq('user_id', db.auth.currentUser!.id)
      .single();
  final q = db
      .from('planting_schedules')
      .select(
        '*,lands!inner(name,farmer_id),variety_guidelines(version,basis,maturity_days,rice_varieties(name)),harvests(estimated_harvest_date,actual_harvest_date)',
      )
      .eq('lands.farmer_id', f['id']);
  if (id == null) {
    return {'plans': await q.order('created_at', ascending: false)};
  }
  return {
    'plan': await q.eq('id', id).single(),
    'history': await db
        .from('schedule_histories')
        .select()
        .eq('schedule_id', id)
        .order('changed_at', ascending: false),
  };
}

Future<_PlanRow> _choices(SupabaseClient db) async {
  final f = await db
      .from('farmers')
      .select('id')
      .eq('user_id', db.auth.currentUser!.id)
      .single();
  return {
    'lands': await db
        .from('lands')
        .select('id,name,area,district_id,districts(name,code)')
        .eq('farmer_id', f['id'])
        .isFilter('archived_at', null)
        .order('name'),
    'katam': await db
        .from('katam_guidelines')
        .select()
        .eq('is_verified', true)
        .ilike('commodity', 'padi')
        .order('start_date'),
    'versions': await db
        .from('variety_guidelines')
        .select('*,rice_varieties(name),fertilization_stages(*)')
        .eq('is_verified', true)
        .isFilter('archived_at', null)
        .order('version', ascending: false),
  };
}

String _versionLabel(dynamic v) =>
    "${v['rice_varieties']['name']} · v${v['version']} · ${v['maturity_days']} ${v['basis']}";

class PlantForm extends StatefulWidget {
  const PlantForm(this.data, this.initial, {super.key});
  final Map<String, dynamic> data;
  final Object? initial;
  @override
  State<PlantForm> createState() => _PlantFormState();
}

class _PlantFormState extends State<PlantForm> {
  late _PlanRow? land = (widget.data['lands'] as List)
      .where((e) => e['id'] == widget.initial)
      .firstOrNull;
  _PlanRow? version, season;
  DateTime? plant, sow;
  Widget choice(
    String label,
    List options,
    _PlanRow? value,
    String Function(dynamic) title,
    void Function(_PlanRow) select,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        DropdownButtonFormField<_PlanRow>(
          key: ObjectKey(value ?? label),
          initialValue: value,
          isExpanded: true,
          decoration: _decoration().copyWith(
            hintText: 'Pilih ${label.toLowerCase()}',
          ),
          items: [
            for (final o in options)
              DropdownMenuItem<_PlanRow>(
                value: o,
                child: Text(title(o), overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => setState(() {
            select(v!);
            plant = null;
            sow = null;
          }),
        ),
      ],
    ),
  );
  Future<void> pick(bool seed) async {
    final min = seed ? DateTime(1900) : DateTime.parse(season!['start_date']);
    final max = seed ? plant! : DateTime.parse(season!['end_date']);
    final value = await showDatePicker(
      context: context,
      initialDate: seed ? sow ?? max : plant ?? min,
      firstDate: min,
      lastDate: max,
    );
    if (value != null && mounted) {
      setState(() {
        if (seed) {
          sow = value;
        } else {
          plant = value;
          sow = null;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final periods = [
      for (final k in d['katam'])
        if (k['district_id'] == land?['district_id']) k,
    ];
    final versions = [
      for (final v in d['versions'])
        if ((!v['demo_only'] || land?['districts']['code'] == 'TEST-SKM') &&
            v['fertilization_stages'].isNotEmpty)
          v,
    ];
    final hss = version?['basis'] == 'HSS';
    final estimate = plant == null || version == null
        ? null
        : estimatedDate(
            version!['basis'],
            version!['maturity_days'],
            plant!,
            sow,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (d['lands'].isEmpty)
          const Text('Tambahkan lahan sebelum membuat jadwal.')
        else
          choice('Lahan', d['lands'], land, (l) => l['name'], (v) {
            land = v;
            season = null;
            version = null;
          }),
        if (land != null) ...[
          Text("${land!['districts']['name']} · ${land!['area']} ha"),
          if (periods.isEmpty)
            const Text('Belum ada Katam terverifikasi di kecamatan ini.')
          else
            choice(
              'Katam',
              periods,
              season,
              (k) =>
                  "MT ${k['season']} · ${k['start_date']} – ${k['end_date']}",
              (v) => season = v,
            ),
          if (versions.isEmpty)
            const Text('Acuan terverifikasi dengan tahap pupuk belum tersedia.')
          else
            choice(
              'Varietas',
              versions,
              version,
              _versionLabel,
              (v) => version = v,
            ),
        ],
        if (season != null)
          FeatureCard(
            highlight: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rekomendasi Waktu Tanam',
                  style: TextStyle(color: _green, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Katam · Kecamatan ${land!['districts']['name']}',
                  style: const TextStyle(color: _muted),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_displayPlanDate(season!['start_date'])} – ${_displayPlanDate(season!['end_date'])}',
                  style: const TextStyle(
                    color: _green,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (season!['source'] != null)
                  Text('Sumber · ${season!['source']}'),
              ],
            ),
          ),
        if (season != null && version != null) ...[
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => pick(false),
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                plant == null
                    ? 'Pilih tanggal tanam'
                    : 'Tanam · ${_date(plant!)}',
              ),
            ),
          ),
          if (hss)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: plant == null ? null : () => pick(true),
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(
                    sow == null
                        ? 'Pilih tanggal semai (wajib)'
                        : 'Semai · ${_date(sow!)}',
                  ),
                ),
              ),
            ),
          if (hss && sow != null && estimate == null)
            const Text('Estimasi panen harus setelah tanggal tanam.'),
          FilledButton(
            onPressed: estimate == null
                ? null
                : () => Navigator.pushNamed(
                    context,
                    PetaniSchedulePreviewPage.routeName,
                    arguments: ScheduleRequest(
                      land!,
                      version!,
                      season!,
                      plant!,
                      sow,
                      estimate,
                    ),
                  ),
            child: const Text('Pratinjau'),
          ),
        ],
      ],
    );
  }
}

class ScheduleRequest {
  ScheduleRequest(
    this.land,
    this.version,
    this.season,
    this.plant,
    this.sow,
    this.estimate,
  );
  final Map<String, dynamic> land, version, season;
  final DateTime plant, estimate;
  final DateTime? sow;
  Future<Map<String, dynamic>> send(SupabaseClient db, bool confirm) async {
    final result = await db.rpc(
      'plan_schedule',
      params: {
        'p_land_id': land['id'],
        'p_guideline_id': season['id'],
        'p_variety_guideline_id': version['id'],
        'p_planting_date': _iso(plant),
        'p_sowing_date': sow == null ? null : _iso(sow!),
        'p_confirm': confirm,
      },
    );
    if (confirm) {
      if (result['schedule_id'] is! String) throw StateError('Belum aktif');
    } else if (result['estimated_harvest_date'] != _iso(estimate) ||
        result['area_ha'] != land['area']) {
      throw StateError('Acuan berubah');
    }
    if (!confirm) {
      final stages = version['fertilization_stages'] as List;
      final activities = result['activities'] as List;
      if (stages.length != activities.length) {
        throw StateError('Tahap berubah');
      }
      for (final a in activities) {
        final stage = stages.singleWhere((s) => s['id'] == a['stage_id']);
        final date = DateTime.utc(
          plant.year,
          plant.month,
          plant.day + (stage['days_after_planting'] as int),
        );
        if (a['date'] != _iso(date) ||
            a['kg'] != fertilizerKg(stage['dose_kg_per_ha'], land['area'])) {
          throw StateError('Dosis atau tanggal berubah');
        }
      }
    }
    return result;
  }
}

class SchedulePreview extends StatefulWidget {
  const SchedulePreview(this.request, this.result, {super.key, this.activate});
  final Future<Map<String, dynamic>> Function()? activate;
  final ScheduleRequest request;
  final Map<String, dynamic> result;
  @override
  State<SchedulePreview> createState() => SchedulePreviewState();
}

class SchedulePreviewState extends State<SchedulePreview> {
  bool busy = false;
  String? error;
  Future<void> confirm() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final response =
          await (widget.activate?.call() ??
              widget.request.send(Supabase.instance.client, true));
      if (response['schedule_id'] is! String) {
        throw StateError('Belum aktif');
      }
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          PetaniScheduleDetailPage.routeName,
          (route) => route.isFirst,
          arguments: response['schedule_id'],
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'Aktivasi belum terkonfirmasi. Periksa daftar jadwal atau muat ulang acuan.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("${r.land['name']} · ${r.land['area']} ha"),
          Text(_versionLabel(r.version)),
          if (r.sow != null) Text('Semai · ${_date(r.sow!)}'),
          Text('Tanam · ${_date(r.plant)}'),
          const Divider(height: 32),
          const Text(
            'Jadwal Pemupukan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          for (final a in widget.result['activities'])
            Material(
              color: Colors.transparent,
              child: ListTile(
                title: Text("${a['type']} · ${a['date']}"),
                subtitle: Text(
                  "${(r.version['fertilization_stages'] as List).firstWhere((s) => s['id'] == a['stage_id'])['dose_kg_per_ha']} kg/ha · ${a['kg']} kg",
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _pale,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Estimasi Panen'),
                Text(
                  _date(r.estimate),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _green,
                  ),
                ),
                const Text('Tanggal dapat berubah sesuai kondisi lahan.'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Draf belum dapat disimpan di server. Kembali untuk mengubah isian.',
          ),
          if (error != null) Text(error!),
          if (busy)
            const Center(child: CircularProgressIndicator())
          else
            _greenButton('Konfirmasi dan aktifkan', confirm),
          if (!busy) _outlineButton('Ubah isian', () => Navigator.pop(context)),
        ],
      ),
    );
  }
}

String _estimateOf(dynamic h) =>
    (h is List ? h.firstOrNull : h)?['estimated_harvest_date'] ?? '—';
