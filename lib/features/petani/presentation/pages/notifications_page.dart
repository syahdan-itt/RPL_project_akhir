import 'package:material_ui/material_ui.dart';

import 'package:rpl_flutter/core/theme/app_theme.dart';

import '../../../shared/data/feature_repository.dart';
import '../../../shared/presentation/pages/feature_widgets.dart';
import '../../../shared/presentation/pages/feature_access_guard.dart';

class PetaniNotificationsPage extends StatelessWidget {
  const PetaniNotificationsPage({super.key, this.repository});
  static const routeName = '/petani/notifikasi';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Notifikasi',
      child: RemoteContent<List<JsonMap>>(
        load: repo.notifications,
        builder: (rows, reload) =>
            NotificationList(rows: rows, repository: repo, onReload: reload),
      ),
    );
  }
}

class NotificationList extends StatefulWidget {
  const NotificationList({
    super.key,
    required this.rows,
    required this.repository,
    required this.onReload,
  });
  final List<JsonMap> rows;
  final FeatureRepository repository;
  final Future<void> Function() onReload;
  @override
  State<NotificationList> createState() => _NotificationListState();
}

class _NotificationListState extends State<NotificationList> {
  late List<JsonMap> rows = widget.rows.map((r) => JsonMap.from(r)).toList();
  String? busyId;
  String? message;
  Future<void> open(JsonMap row) async {
    if (busyId != null) {
      return;
    }
    setState(() {
      busyId = row['id'];
      message = null;
    });
    try {
      if (row['read_at'] == null) {
        await widget.repository.markNotificationRead(row['id']);
        if (!mounted) {
          return;
        }
        setState(
          () => row['read_at'] = DateTime.now().toUtc().toIso8601String(),
        );
      }
      final destination = await widget.repository.notificationDestination(row);
      if (!mounted) {
        return;
      }
      if (destination == null) {
        setState(
          () => message = 'Kegiatan atau jadwal tidak lagi dapat diakses. Tidak ada aksi lama yang dibuka.',
        );
        return;
      }
      await Navigator.pushNamed(
        context,
        destination.route,
        arguments: destination.arguments,
      );
      if (mounted) {
        await widget.onReload();
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => message = 'Notifikasi belum berhasil dibuka. Periksa akses dan koneksi, lalu coba lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => busyId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 36, 20, 20),
    children: [
      TextButton.icon(
        onPressed: busyId != null ? null : widget.onReload,
        icon: const Icon(Icons.refresh),
        label: const Text('Muat ulang notifikasi'),
      ),
      if (message != null) FeatureMessage(message!, error: true),
      if (rows.isEmpty)
        const FeatureMessage('Belum ada notifikasi untuk akun Anda.'),
      for (final row in rows)
        FeatureCard(
          highlight: row['read_at'] == null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                isThreeLine: true,
                title: SizedBox(
                  width: 160,
                  child: Text(
                    row['title'],
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: row['read_at'] == null
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
                subtitle: Text(
                  '${row['message']}\n${row['read_at'] == null ? 'Belum dibaca' : 'Sudah dibaca'}',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 16,
                  ),
                ),
                trailing: busyId == row['id']
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: busyId == null ? () => open(row) : null,
              ),
              const SizedBox(height: 12),
              Text(
                'Dibuat:',
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              Text(row['created_at'], style: const TextStyle(fontSize: 16)),
              if (row['reminders'] is Map) ...[
                Text(
                  'Jadwal pengingat: ${row['reminders']['remind_at'] ?? 'Belum tersedia'}',
                ),
                Text(
                  'Waktu kirim layanan: ${row['reminders']['sent_at'] ?? 'Belum tersedia'}',
                ),
                Text(switch (reminderWithinTarget(
                  row['reminders']['remind_at'],
                  row['reminders']['sent_at'],
                )) {
                  true => 'Pengiriman memenuhi target ≤60 detik',
                  false => 'Pengiriman melewati target 60 detik',
                  null => 'Target pengiriman belum dapat diukur',
                }),
              ],
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: Text(
                  FeatureAccess.notificationArrivals[row['id']] == null
                      ? 'Waktu tiba perangkat belum terukur'
                      : 'Tiba melalui Realtime: ${FeatureAccess.notificationArrivals[row['id']]!.toLocal()}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
