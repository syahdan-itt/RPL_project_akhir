import 'package:material_ui/material_ui.dart';

import '../../../shared/data/feature_repository.dart';
import '../../../shared/presentation/pages/feature_widgets.dart';

class PetaniScheduleAdjustmentPage extends StatelessWidget {
  const PetaniScheduleAdjustmentPage({super.key, this.repository});
  static const routeName = '/petani/ubah-tanggal';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)?.settings.arguments;
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Ubah Tanggal Tanam',
      child: id is! String
          ? const Center(child: Text('Pilih jadwal dari daftar jadwal tanam.'))
          : RemoteContent<JsonMap>(
              listenForChanges: false,
              load: () => repo.schedule(id),
              builder: (data, reload) => ScheduleChangeForm(
                data: data,
                repository: repo,
                onReload: reload,
              ),
            ),
    );
  }
}

class ScheduleChangeForm extends StatefulWidget {
  const ScheduleChangeForm({
    super.key,
    required this.data,
    required this.repository,
    required this.onReload,
  });
  final JsonMap data;
  final FeatureRepository repository;
  final Future<void> Function() onReload;
  @override
  State<ScheduleChangeForm> createState() => _ScheduleChangeFormState();
}

class _ScheduleChangeFormState extends State<ScheduleChangeForm> {
  final reason = TextEditingController();
  final date = TextEditingController();
  JsonMap? preview;
  String? error;
  bool busy = false;
  JsonMap get schedule => widget.data['schedule'] as JsonMap;
  @override
  void dispose() {
    reason.dispose();
    date.dispose();
    super.dispose();
  }

  void invalidate() => setState(() {
    preview = null;
    error = null;
  });
  Future<void> run(bool save) async {
    if (busy) return;
    final chosen = DateTime.tryParse(date.text.trim());
    final sow = DateTime.tryParse(schedule['sowing_date']?.toString() ?? '');
    if (chosen == null ||
        dateOnly(chosen) != date.text.trim() ||
        date.text.trim() == schedule['planting_date'] ||
        (sow != null && chosen.isBefore(sow)) ||
        reason.text.trim().isEmpty) {
      setState(
        () => error = 'Isi tanggal baru yang sah dan alasan perubahan. Tanggal tidak boleh mendahului semai.',
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (save) {
        if (preview == null ||
            !await confirmFeature(
              context,
              'Simpan perubahan tanggal?',
              'Kegiatan yang selesai tetap. Kegiatan tersisa dan pengingat diperbarui sesuai pratinjau.',
            )) {
          return;
        }
        if (!mounted) return;
      }
      final result = await widget.repository.changeSchedule({
        'p_schedule_id': schedule['id'],
        'p_action': 'reschedule',
        'p_date': dateOnly(chosen),
        'p_reason': reason.text.trim(),
        'p_confirm': save,
        if (save) 'p_expected_revision': preview!['revision'],
      });
      if (!mounted) return;
      if (save) {
        if (result['saved'] != true) throw StateError('Belum tersimpan');
        Navigator.pop(context, true);
      } else {
        setState(() => preview = result);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          preview = null;
          error = 'Perubahan belum tersimpan. Data mungkin berubah atau tanggal di luar pedoman Katam. Muat ulang lalu coba lagi.';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!['active', 'rescheduled'].contains(schedule['status'])) {
      return const Center(child: Text('Jadwal ini hanya dapat dibaca.'));
    }
    final version = schedule['variety_guidelines'] as Map;
    final movements = {
      for (final row in (preview?['moves'] as List? ?? []))
        row['id']: row['date'],
    };
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FeatureCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${schedule['lands']['name']} · ${version['rice_varieties']['name']}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Tanggal tanam saat ini: ${displayDate(schedule['planting_date'])}',
              ),
              if (version['basis'] == 'HSS')
                Text('Tanggal semai: ${displayDate(schedule['sowing_date'])}'),
              Text(
                'Umur acuan: ${version['maturity_days']} ${version['basis']}',
              ),
            ],
          ),
        ),
        TextField(
          controller: date,
          enabled: !busy,
          decoration: featureInput('Tanggal tanam baru *').copyWith(
            helperText: 'Format YYYY-MM-DD',
            helperMaxLines: 2,
            suffixIcon: IconButton(
              tooltip: 'Pilih tanggal',
              onPressed: busy
                  ? null
                  : () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            DateTime.tryParse(date.text) ??
                            DateTime.parse(schedule['planting_date']),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null && mounted) {
                        date.text = dateOnly(picked);
                        invalidate();
                      }
                    },
              icon: const Icon(Icons.calendar_month_outlined),
            ),
          ),
          onChanged: (_) => invalidate(),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: reason,
          enabled: !busy,
          maxLines: 3,
          decoration: featureInput('Alasan perubahan *'),
          onChanged: (_) => invalidate(),
        ),
        if (error != null) FeatureMessage(error!, error: true),
        const SizedBox(height: 16),
        if (preview != null)
          FeatureCard(
            highlight: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Jadwal Setelah Perubahan',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
                const SizedBox(height: 12),
                for (final row in widget.data['activities'] as List)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(row['name']),
                    subtitle: Text(
                      '${displayDate(row['planned_date'])} → ${displayDate(movements[row['id']] ?? row['planned_date'])}${row['status'] == 'done' ? ' · Selesai, tetap' : ''}',
                    ),
                  ),
                Text(
                  'Estimasi panen: ${displayDate(harvestOf(schedule)?['estimated_harvest_date'])} → ${displayDate(preview!['estimated_harvest_date'])}',
                ),
                const SizedBox(height: 12),
                const Text(
                  'Kegiatan selesai tidak berubah. Pengingat lainnya akan diperbarui.',
                ),
              ],
            ),
          ),
        FilledButton(
          onPressed: busy ? null : () => run(preview != null),
          child: Text(
            busy
                ? 'Memproses…'
                : preview == null
                ? 'Tinjau perubahan'
                : 'Simpan Perubahan',
          ),
        ),
        TextButton(
          onPressed: busy ? null : widget.onReload,
          child: const Text('Muat ulang jadwal'),
        ),
      ],
    );
  }
}
