import 'package:material_ui/material_ui.dart';

import '../../../shared/data/feature_repository.dart';
import '../../../shared/presentation/pages/feature_widgets.dart';

class PetaniHarvestPage extends StatelessWidget {
  const PetaniHarvestPage({super.key, this.repository});
  static const routeName = '/petani/catat-panen';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)?.settings.arguments;
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Catat Panen Aktual',
      child: id is! String
          ? const Center(
              child: Text('Pilih jadwal yang akan dicatat panennya.'),
            )
          : RemoteContent<JsonMap>(
              load: () => repo.schedule(id),
              builder: (data, reload) =>
                  HarvestForm(data: data, repository: repo, onReload: reload),
            ),
    );
  }
}

class HarvestForm extends StatefulWidget {
  const HarvestForm({
    super.key,
    required this.data,
    required this.repository,
    required this.onReload,
  });
  final JsonMap data;
  final FeatureRepository repository;
  final Future<void> Function() onReload;
  @override
  State<HarvestForm> createState() => _HarvestFormState();
}

class _HarvestFormState extends State<HarvestForm> {
  final date = TextEditingController();
  final weight = TextEditingController();
  final note = TextEditingController();
  bool busy = false;
  String? error;
  JsonMap get schedule => widget.data['schedule'] as JsonMap;
  @override
  void dispose() {
    date.dispose();
    weight.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy) {
      return;
    }
    final actual = DateTime.tryParse(date.text.trim());
    final kg = weight.text.trim().isEmpty
        ? null
        : double.tryParse(weight.text.trim().replaceAll(',', '.'));
    final now = DateTime.now().toUtc().add(const Duration(hours: 7));
    final jakartaToday = DateTime(now.year, now.month, now.day);
    if (actual == null ||
        dateOnly(actual) != date.text.trim() ||
        actual.isBefore(DateTime.parse(schedule['planting_date'])) ||
        actual.isAfter(jakartaToday)) {
      setState(
        () => error =
            'Isi tanggal panen yang sah, sejak tanggal tanam sampai hari ini.',
      );
      return;
    }
    if (weight.text.trim().isNotEmpty &&
        (kg == null || !kg.isFinite || kg < 0)) {
      setState(
        () => error =
            'Hasil panen harus berupa angka kg nol atau lebih, atau kosongkan.',
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final params = <String, dynamic>{
        'p_schedule_id': schedule['id'],
        'p_action': 'harvest',
        'p_date': dateOnly(actual),
        'p_yield': kg,
        'p_note': note.text.trim().isEmpty ? null : note.text.trim(),
      };
      final preview = await widget.repository.changeSchedule({
        ...params,
        'p_confirm': false,
      });
      if (!mounted) {
        return;
      }
      if (!await confirmFeature(
        context,
        'Konfirmasi panen?',
        'Tanggal aktual: ${displayDate(date.text)}. Hasil: ${kg == null ? 'belum diketahui' : '$kg kg'}. Estimasi tetap tersimpan. Siklus ditutup dan pengingat mendatang dihentikan.',
        confirmLabel: 'Simpan panen',
      )) {
        return;
      }
      if (!mounted) {
        return;
      }
      final result = await widget.repository.changeSchedule({
        ...params,
        'p_confirm': true,
        'p_expected_revision': preview['revision'],
      });
      if (result['saved'] != true || result['status'] != 'harvested') {
        throw StateError('Belum tersimpan');
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Panen belum tersimpan. Muat ulang status jadwal dan coba lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      !['active', 'rescheduled'].contains(schedule['status'])
      ? const Center(child: Text('Siklus ini hanya dapat dibaca.'))
      : ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FeatureCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    schedule['lands']['name'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('Tanam: ${displayDate(schedule['planting_date'])}'),
                  Text(
                    'Estimasi panen: ${displayDate(harvestOf(schedule)?['estimated_harvest_date'])}',
                  ),
                  const Text('Estimasi tidak ditimpa oleh tanggal aktual.'),
                ],
              ),
            ),
            TextField(
              controller: date,
              enabled: !busy,
              decoration: featureInput('Tanggal panen aktual (YYYY-MM-DD) *')
                  .copyWith(
                    suffixIcon: IconButton(
                      tooltip: 'Pilih tanggal panen',
                      icon: const Icon(Icons.calendar_month_outlined),
                      onPressed: busy
                          ? null
                          : () async {
                              final now = DateTime.now().toUtc().add(
                                const Duration(hours: 7),
                              );
                              final today = DateTime(
                                now.year,
                                now.month,
                                now.day,
                              );
                              final start = DateTime.parse(
                                schedule['planting_date'],
                              );
                              if (start.isAfter(today)) {
                                setState(
                                  () => error =
                                      'Tanggal tanam masih di masa depan.',
                                );
                                return;
                              }
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: today,
                                firstDate: start,
                                lastDate: today,
                              );
                              if (picked != null && mounted) {
                                setState(() => date.text = dateOnly(picked));
                              }
                            },
                    ),
                  ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: weight,
              enabled: !busy,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: featureInput('Hasil panen (kg, opsional)').copyWith(
                helperText: 'Kosong: belum diketahui. Nol: hasil panen 0 kg.',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: note,
              enabled: !busy,
              maxLines: 3,
              decoration: featureInput('Catatan (opsional)'),
            ),
            if (error != null) FeatureMessage(error!, error: true),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: busy ? null : save,
              child: Text(busy ? 'Memproses…' : 'Catat Panen'),
            ),
            TextButton(
              onPressed: busy ? null : widget.onReload,
              child: const Text('Muat ulang status'),
            ),
          ],
        );
}
