import 'package:material_ui/material_ui.dart';

import '../../../shared/data/feature_repository.dart';
import '../../../shared/presentation/pages/feature_widgets.dart';

class PetaniScheduleCancelPage extends StatelessWidget {
  const PetaniScheduleCancelPage({super.key, this.repository});
  static const routeName = '/petani/batalkan-jadwal';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)?.settings.arguments;
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Batalkan Jadwal',
      child: id is! String
          ? const Center(child: Text('Pilih jadwal yang akan dibatalkan.'))
          : RemoteContent<JsonMap>(
              listenForChanges: false,
              load: () => repo.schedule(id),
              builder: (data, reload) => CancelScheduleForm(
                data: data,
                repository: repo,
                onReload: reload,
              ),
            ),
    );
  }
}

class CancelScheduleForm extends StatefulWidget {
  const CancelScheduleForm({
    super.key,
    required this.data,
    required this.repository,
    required this.onReload,
  });
  final JsonMap data;
  final FeatureRepository repository;
  final Future<void> Function() onReload;
  @override
  State<CancelScheduleForm> createState() => _CancelScheduleFormState();
}

class _CancelScheduleFormState extends State<CancelScheduleForm> {
  final reason = TextEditingController();
  bool busy = false;
  String? error;
  JsonMap get schedule => widget.data['schedule'] as JsonMap;
  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  Future<void> cancel() async {
    if (busy) return;
    if (reason.text.trim().isEmpty) {
      setState(() => error = 'Alasan pembatalan wajib diisi dengan teks.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final parameters = <String, dynamic>{
        'p_schedule_id': schedule['id'],
        'p_action': 'cancel',
        'p_reason': reason.text.trim(),
      };
      final preview = await widget.repository.changeSchedule({
        ...parameters,
        'p_confirm': false,
      });
      if (!mounted) return;
      if (!await confirmFeature(
        context,
        'Batalkan jadwal ${schedule['lands']['name']}?',
        'Pengingat mendatang berhenti. Riwayat tetap tersedia dan siklus hanya bisa dibaca. Jadwal yang dibatalkan tidak dapat diaktifkan kembali.',
        confirmLabel: 'Ya, batalkan',
      )) {
        return;
      }
      if (!mounted) return;
      final saved = await widget.repository.changeSchedule({
        ...parameters,
        'p_confirm': true,
        'p_expected_revision': preview['revision'],
      });
      if (saved['saved'] != true || saved['status'] != 'cancelled') {
        throw StateError('Belum dibatalkan');
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Jadwal belum dibatalkan. Muat ulang untuk memeriksa status terbaru, lalu coba lagi.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      !['draft', 'active', 'rescheduled'].contains(schedule['status'])
      ? const Center(child: Text('Jadwal ini hanya dapat dibaca.'))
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
                  Text('Status: ${cycleLabels[schedule['status']]}'),
                  Text(
                    'Tanggal tanam: ${displayDate(schedule['planting_date'])}',
                  ),
                ],
              ),
            ),
            const FeatureCard(
              highlight: true,
              child: Text(
                'Pembatalan menghentikan pengingat mendatang. Riwayat tetap tersimpan.',
              ),
            ),
            TextField(
              controller: reason,
              enabled: !busy,
              maxLines: 4,
              decoration: featureInput('Alasan pembatalan *'),
            ),
            if (error != null) FeatureMessage(error!, error: true),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: busy ? null : cancel,
              child: Text(busy ? 'Memproses…' : 'Batalkan Jadwal'),
            ),
            TextButton(
              onPressed: busy ? null : widget.onReload,
              child: const Text('Muat ulang status'),
            ),
          ],
        );
}
