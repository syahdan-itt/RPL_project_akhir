part of 'petani_pages.dart';

typedef _JournalRow = Map<String, dynamic>;

class _JournalView extends StatefulWidget {
  const _JournalView(
    this.title,
    this.load,
    this.content, {
    this.index,
    this.showRefresh = true,
  });
  final String title;
  final int? index;
  final bool showRefresh;
  final Future<_JournalRow> Function(SupabaseClient) load;
  final Widget Function(BuildContext, _JournalRow, VoidCallback) content;
  @override
  State<_JournalView> createState() => _JournalViewState();
}

class _JournalViewState extends State<_JournalView> {
  late Future<_JournalRow> data = widget.load(Supabase.instance.client);
  void refresh() {
    if (mounted) {
      setState(() => data = widget.load(Supabase.instance.client));
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<_JournalRow>(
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
            widget.showRefresh ? 28 : 15,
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
            SizedBox(height: widget.showRefresh ? 20 : 15),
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

class PetaniJournalPage extends StatelessWidget {
  const PetaniJournalPage({super.key});
  static const routeName = '/petani/jurnal';
  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    return _JournalView(
      'Jurnal Harian',
      _cycles,
      (c, d, r) => JournalList(d['cycles'], arg),
      index: 3,
    );
  }
}

class PetaniActivityDetailPage extends StatelessWidget {
  const PetaniActivityDetailPage({super.key});
  static const routeName = '/petani/detail-kegiatan';
  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    return arg is! _ActivityKey
        ? const PetaniJournalPage()
        : _JournalView(
            'Detail Kegiatan',
            (db) => _activity(db, arg),
            (c, d, r) => JournalEditor(d, (row) async {
              final result = await Supabase.instance.client
                  .from('activities')
                  .update(row)
                  .eq('id', arg.id)
                  .eq('schedule_id', arg.schedule)
                  .select('id');
              return result.length == 1 && result.single['id'] == arg.id;
            }),
            showRefresh: false,
          );
  }
}

const journalStatuses = {
  'not_started': 'Belum',
  'done': 'Selesai',
  'postponed': 'Ditunda',
};
typedef _ActivityKey = ({String schedule, String id});
Future<_JournalRow> _cycles(SupabaseClient db) async {
  final f = await db
      .from('farmers')
      .select('id')
      .eq('user_id', db.auth.currentUser!.id)
      .single();
  return {
    'cycles': await db
        .from('planting_schedules')
        .select('id,planting_date,lands!inner(name,farmer_id,location)')
        .eq('lands.farmer_id', f['id'])
        .inFilter('status', ['active', 'rescheduled'])
        .order('planting_date', ascending: false),
  };
}

Future<_JournalRow> _activity(SupabaseClient db, _ActivityKey key) async {
  final row = await db
      .from('activities')
      .select(
        '*,fertilization_stages(fertilizer_type,dose_kg_per_ha),planting_schedules!inner(status,area_ha,planting_date,lands(name))',
      )
      .eq('id', key.id)
      .eq('schedule_id', key.schedule)
      .inFilter('planting_schedules.status', ['active', 'rescheduled'])
      .single();
  return row;
}

Future<List<_JournalRow>> _entriesFor(String id) async => Supabase
    .instance
    .client
    .from('activities')
    .select('id,schedule_id,name,planned_date,status')
    .eq('schedule_id', id)
    .order('planned_date');

class JournalList extends StatefulWidget {
  const JournalList(
    this.cycles,
    this.initial, {
    super.key,
    this.load = _entriesFor,
  });
  final List cycles;
  final Object? initial;
  final Future<List<Map<String, dynamic>>> Function(String) load;
  @override
  State<JournalList> createState() => _JournalListState();
}

class _JournalListState extends State<JournalList> {
  String search = '', filter = '';
  late String? selected = (widget.initial == null
      ? widget.cycles.firstOrNull
      : widget.cycles
            .where((e) => e['id'] == widget.initial)
            .firstOrNull)?['id'];
  late Future<List<_JournalRow>>? entries = selected == null
      ? null
      : widget.load(selected!);
  void change(String id) => setState(() {
    search = '';
    filter = '';
    selected = id;
    entries = widget.load(id);
  });
  @override
  Widget build(BuildContext context) {
    if (widget.cycles.isEmpty) return const Text('Belum ada jadwal aktif.');
    return Column(
      children: [
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: selected,
          decoration: _decoration().copyWith(
            labelText: 'Lahan dan tanggal tanam',
          ),
          items: [
            for (final s in widget.cycles)
              DropdownMenuItem<String>(
                value: s['id'],
                child: Text(
                  "${s['lands']['name']} · ${s['lands']['location']} · ${s['planting_date']}",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (v) => change(v!),
        ),
        if (selected != null) ...[
          const SizedBox(height: 16),
          TextField(
            key: ValueKey('search-$selected'),
            decoration: _decoration(hint: 'Cari kegiatan')
                .copyWith(prefixIcon: const Icon(Icons.search)),
            onChanged: (v) => setState(() => search = v.trim().toLowerCase()),
          ),
          Wrap(
            spacing: 5,
            children: [
              for (final e in {'': 'Semua', ...journalStatuses}.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: filter == e.key,
                  selectedColor: _pale,
                  onSelected: (_) => setState(() => filter = e.key),
                ),
            ],
          ),
        ],
        if (selected == null)
          const Text('Jadwal tidak tersedia. Pilih jadwal aktif.')
        else
          FutureBuilder<List<_JournalRow>>(
            key: ValueKey('cycle-$selected'),
            future: entries,
            builder: (c, s) {
              if (s.hasError) {
                return TextButton(
                  onPressed: () => change(selected!),
                  child: const Text('Gagal memuat kegiatan. Coba lagi'),
                );
              }
              if (s.connectionState != ConnectionState.done) {
                return const CircularProgressIndicator();
              }
              final rows = s.requireData.where(
                (e) =>
                    e['schedule_id'] == selected &&
                    (filter.isEmpty || e['status'] == filter) &&
                    e['name'].toString().toLowerCase().contains(search),
              );
              if (rows.isEmpty) return const Text('Belum ada kegiatan.');
              return Column(
                children: [
                  for (final a in rows)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _card(
                        child: Material(
                          color: Colors.transparent,
                          child: ListTile(
                            key: ValueKey<String>(a['id']),
                            title: Text(a['name']),
                            subtitle: Text(
                              "${a['planned_date']} · ${journalStatuses[a['status']]}",
                            ),
                            onTap: () async {
                              final id = selected!;
                              await Navigator.pushNamed(
                                context,
                                PetaniActivityDetailPage.routeName,
                                arguments: (
                                  schedule: id,
                                  id: a['id'] as String,
                                ),
                              );
                              if (mounted && id == selected) {
                                change(id);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

Map<String, dynamic> journalPatch(String status, String note, DateTime now) {
  if (!journalStatuses.containsKey(status)) {
    throw ArgumentError('Status tidak valid');
  }
  return {
    'status': status,
    'journal_note': note.trim(),
    'completed_at': status == 'done' ? now.toUtc().toIso8601String() : null,
  };
}

class JournalEditor extends StatefulWidget {
  const JournalEditor(this.entry, this.update, {super.key});
  final Map<String, dynamic> entry;
  final Future<bool> Function(Map<String, dynamic>) update;
  @override
  State<JournalEditor> createState() => _JournalEditorState();
}

class _JournalEditorState extends State<JournalEditor> {
  late String status = widget.entry['status'],
      note = widget.entry['journal_note'] ?? '';
  bool busy = false, failed = false;
  Future<void> save() async {
    if (busy) return;
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      if (status == 'done') {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Kegiatan sudah dikerjakan?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Ya, selesai'),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
      }
      final patch = journalPatch(status, note, DateTime.now());
      if (status == 'done' &&
          widget.entry['status'] == 'done' &&
          widget.entry['completed_at'] != null) {
        patch['completed_at'] = widget.entry['completed_at'];
      }
      final success = await widget.update(patch);
      if (!mounted) return;
      if (!success) {
        failed = true;
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Jurnal tersimpan.')));
      Navigator.pop(context, true);
    } catch (_) {
      failed = true;
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.entry;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            a['name'],
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            "${a['planting_schedules']['lands']['name']} · Tanam ${a['planting_schedules']['planting_date']}",
          ),
          const Divider(height: 24),
          _detailRow('Tanggal kegiatan', a['planned_date']),
          if (a['fertilization_stages'] case final Map stage) ...[
            _detailRow('Jenis pupuk', stage['fertilizer_type']),
            _detailRow('Dosis acuan', "${stage['dose_kg_per_ha']} kg/ha"),
            _detailRow(
              'Luas lahan',
              "${a['planting_schedules']['area_ha']} ha",
            ),
            _detailRow(
              'Total kebutuhan',
              "${(stage['dose_kg_per_ha'] * a['planting_schedules']['area_ha']).toStringAsFixed(3)} kg",
            ),
          ],
          const Divider(height: 24),
          const Text(
            'Status kegiatan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final e in journalStatuses.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: status == e.key,
                  selectedColor: _pale,
                  onSelected: busy
                      ? null
                      : (_) => setState(() => status = e.key),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: note,
            enabled: !busy,
            maxLines: 4,
            onChanged: (v) => note = v,
            decoration: _decoration().copyWith(
              labelText: 'Catatan jurnal (opsional)',
            ),
          ),
          const SizedBox(height: 16),
          if (failed)
            const Text('Perubahan belum tersimpan. Periksa akses dan koneksi.'),
          if (busy)
            const Center(child: CircularProgressIndicator())
          else
            _greenButton(failed ? 'Coba lagi' : 'Simpan', save),
        ],
      ),
    );
  }
}
