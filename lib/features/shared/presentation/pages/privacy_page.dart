import 'package:material_ui/material_ui.dart';

import '../../data/feature_repository.dart';
import 'feature_widgets.dart';
import 'feature_access_guard.dart';

class SharedPrivacyPage extends StatelessWidget {
  const SharedPrivacyPage({super.key, this.repository});
  static const routeName = '/shared/privasi-data-akun';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Privasi & Data Akun',
      child: RemoteContent<JsonMap>(
        load: repo.consent,
        builder: (data, reload) =>
            ConsentPanel(consent: data, repository: repo),
      ),
    );
  }
}

class ConsentPanel extends StatefulWidget {
  const ConsentPanel({
    super.key,
    required this.consent,
    required this.repository,
  });
  final JsonMap consent;
  final FeatureRepository repository;
  @override
  State<ConsentPanel> createState() => _ConsentPanelState();
}

class _ConsentPanelState extends State<ConsentPanel> {
  bool busy = false;
  bool withdrawn = false;
  String? error;
  Future<void> withdraw() async {
    if (busy) {
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (!await confirmFeature(
        context,
        'Tarik persetujuan?',
        'Seluruh izin berbagi yang Anda berikan dan terima akan dicabut. Pemrosesan berbasis persetujuan dihentikan. Akun tetap ada. Tindakan ini terpisah dari penghapusan akun.',
        confirmLabel: 'Tarik persetujuan',
      )) {
        return;
      }
      if (!mounted) {
        return;
      }
      await widget.repository.withdrawConsent();
      FeatureAccess.suspend(PrivacyStatus.withdrawn);
      if (mounted) {
        setState(() => withdrawn = true);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Persetujuan belum berhasil ditarik. Status terakhir tetap berlaku. Periksa koneksi dan coba lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = !withdrawn && widget.consent['status'] == 'granted';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FeatureCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Persetujuan Penggunaan Data',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              Text(
                'Status: ${active
                    ? 'Aktif'
                    : withdrawn || widget.consent['status'] == 'withdrawn'
                    ? 'Ditarik'
                    : 'Belum tersedia'}',
              ),
              Text(
                'Versi kebijakan: ${widget.consent['policy_version'] ?? 'Belum tersedia'}',
              ),
              Text('Disetujui: ${displayDate(widget.consent['consented_at'])}'),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (dialog) => AlertDialog(
                    title: const Text('Penggunaan Data'),
                    content: const SingleChildScrollView(
                      child: Text(
                        'Data digunakan untuk lahan, jadwal, jurnal dan estimasi panen. Berbagi dilakukan sesuai kategori dan penerima yang Anda pilih. Persetujuan dapat ditarik; akun tidak otomatis dihapus.',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialog),
                        child: const Text('Tutup'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Lihat Persetujuan'),
              ),
              if (active)
                OutlinedButton(
                  onPressed: busy ? null : withdraw,
                  child: Text(busy ? 'Memproses…' : 'Tarik Persetujuan'),
                ),
              if (withdrawn)
                const FeatureMessage('Persetujuan ditarik. Akun tetap ada.'),
            ],
          ),
        ),
        if (error != null) FeatureMessage(error!, error: true),
        FeatureCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Penghapusan Akun',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Penghapusan akun memerlukan verifikasi dan konfirmasi tersendiri.',
              ),
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () => Navigator.pushNamed(context, '/shared/hapus-akun'),
                child: const Text('Hapus Akun'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
