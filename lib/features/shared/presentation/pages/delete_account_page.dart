import 'package:material_ui/material_ui.dart';

import '../../data/feature_repository.dart';
import 'feature_access_guard.dart';
import 'feature_widgets.dart';

class SharedDeleteAccountPage extends StatelessWidget {
  const SharedDeleteAccountPage({super.key, this.repository});
  static const routeName = '/shared/hapus-akun';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) => FeaturePage(
    title: 'Hapus Akun',
    child: DeleteAccountForm(repository: repository ?? FeatureRepository()),
  );
}

class DeleteAccountForm extends StatefulWidget {
  const DeleteAccountForm({super.key, required this.repository});
  final FeatureRepository repository;
  @override
  State<DeleteAccountForm> createState() => _DeleteAccountFormState();
}

class _DeleteAccountFormState extends State<DeleteAccountForm> {
  final confirmation = TextEditingController();
  final password = TextEditingController();
  bool understood = false;
  bool busy = false;
  String? message;
  bool failed = false;
  bool accepted = false;
  @override
  void dispose() {
    confirmation.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy ||
        !understood ||
        confirmation.text != 'HAPUS' ||
        password.text.isEmpty) {
      return;
    }
    setState(() {
      busy = true;
      message = null;
      failed = false;
    });
    try {
      if (!await confirmFeature(
        context,
        'Hapus akun Anda?',
        'Anda akan kehilangan akses ke akun dan data terkait. Layanan memeriksa identitas dan menangani penghapusan data. Ini berbeda dari penarikan persetujuan.',
        confirmLabel: 'Ya, hapus akun',
      )) {
        return;
      }
      if (!mounted) {
        return;
      }
      final result = await widget.repository.deleteAccount(
        confirmation.text,
        password.text,
      );
      if (result == AccountDeletionResult.deleted) {
        FeatureAccess.suspend(PrivacyStatus.deleted);
        if (mounted) {
          setState(
            () => message = 'Akun telah dihapus sesuai konfirmasi server.',
          );
        }
        await widget.repository.signOut();
      } else {
        if (mounted) {
          setState(() {
            accepted = true;
            message = 'Permintaan penghapusan diterima. Akun belum dinyatakan terhapus.';
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          failed = true;
          message = FeatureAccess.status.value == PrivacyStatus.deleted
              ? 'Akun telah dihapus. Coba keluar kembali untuk membersihkan sesi perangkat.'
              : 'Permintaan gagal. Akun belum dinyatakan terhapus. Periksa password dan koneksi, lalu coba lagi.';
        });
      }
    } finally {
      password.clear();
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const FeatureCard(
        highlight: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.delete_outline, size: 36, color: Colors.red),
            SizedBox(height: 12),
            Text(
              'Pahami konsekuensi penghapusan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              'Anda akan kehilangan akses ke profil, lahan, jadwal, jurnal, panen, dan izin berbagi yang terkait. Penghapusan dilakukan layanan akun setelah verifikasi password, bukan langsung oleh aplikasi.',
            ),
          ],
        ),
      ),
      TextField(
        controller: password,
        enabled: !busy && !accepted,
        obscureText: true,
        enableSuggestions: false,
        autocorrect: false,
        decoration: featureInput('Password akun saat ini'),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: confirmation,
        enabled: !busy && !accepted,
        decoration: featureInput('Ketik HAPUS untuk mengonfirmasi'),
        onChanged: (_) => setState(() {}),
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Saya memahami konsekuensi penghapusan akun.'),
        value: understood,
        onChanged: busy || accepted
            ? null
            : (v) => setState(() => understood = v!),
      ),
      if (message != null) FeatureMessage(message!, error: failed),
      FilledButton(
        onPressed:
            busy ||
                accepted ||
                !understood ||
                confirmation.text != 'HAPUS' ||
                password.text.isEmpty
            ? null
            : submit,
        child: Text(busy ? 'Memproses…' : 'Hapus Akun'),
      ),
      TextButton(
        onPressed: busy ? null : () => Navigator.maybePop(context),
        child: const Text('Kembali'),
      ),
    ],
  );
}
