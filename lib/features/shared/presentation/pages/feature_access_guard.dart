import 'package:material_ui/material_ui.dart';

import '../../data/feature_repository.dart';
import 'feature_widgets.dart';

enum PrivacyStatus { active, withdrawn, deleted }

abstract final class FeatureAccess {
  static final status = ValueNotifier(PrivacyStatus.active);
  static final refresh = ValueNotifier(0);
  static final ready = ValueNotifier(true);
  static VoidCallback? retry;
  static final notificationArrivals = <String, DateTime>{};
  static void invalidate() => refresh.value++;
  static void suspend(PrivacyStatus value) {
    status.value = value;
    invalidate();
  }
}

/// Removes the protected subtree, including forms and navigation destinations.
class FeatureAccessGuard extends StatelessWidget {
  const FeatureAccessGuard({
    super.key,
    required this.child,
    this.repository,
    this.allowAfterWithdrawal = false,
  });
  final Widget child;
  final FeatureRepository? repository;
  final bool allowAfterWithdrawal;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<PrivacyStatus>(
    valueListenable: FeatureAccess.status,
    builder: (context, status, _) =>
        status == PrivacyStatus.active ||
            (allowAfterWithdrawal && status == PrivacyStatus.withdrawn)
        ? _SessionReadyGuard(child: child)
        : FeaturePage(
            title: 'Privasi Akun',
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (status == PrivacyStatus.withdrawn)
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/shared/hapus-akun'),
                    child: const Text('Hapus Akun'),
                  ),
                FeatureCard(
                  highlight: true,
                  child: Text(
                    status == PrivacyStatus.withdrawn
                        ? 'Persetujuan telah ditarik. Semua izin masuk dan keluar dicabut. Akun Anda tetap ada.'
                        : 'Penghapusan akun telah dikonfirmasi server. Data privat sudah ditutup.',
                  ),
                ),
                FilledButton(
                  onPressed: () async {
                    try {
                      await (repository ?? FeatureRepository()).signOut();
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Gagal membersihkan sesi. Coba keluar lagi.',
                            ),
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Keluar'),
                ),
              ],
            ),
          ),
  );
}

class _SessionReadyGuard extends StatelessWidget {
  const _SessionReadyGuard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: FeatureAccess.ready,
    builder: (context, ready, _) => ready
        ? child
        : FeaturePage(
            title: 'Periksa Akses',
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.sync_lock_outlined, size: 40),
                    const SizedBox(height: 16),
                    const Text(
                      'Data disembunyikan sampai koneksi dan akses Anda diperiksa kembali.',
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: FeatureAccess.retry,
                      child: const Text('Periksa akses lagi'),
                    ),
                  ],
                ),
              ),
            ),
          ),
  );
}
