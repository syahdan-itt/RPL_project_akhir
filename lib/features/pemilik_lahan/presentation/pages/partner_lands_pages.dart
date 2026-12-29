import 'package:material_ui/material_ui.dart';

import '../../../shared/data/feature_repository.dart';
import '../../../shared/presentation/pages/feature_widgets.dart';

class PemilikLahanListPage extends StatelessWidget {
  const PemilikLahanListPage({super.key, this.repository});
  static const routeName = '/pemilik-lahan';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Lahan Mitra',
      actions: [
        IconButton(
          tooltip: 'Privasi akun',
          icon: const Icon(Icons.privacy_tip_outlined),
          onPressed: () =>
              Navigator.pushNamed(context, '/shared/privasi-data-akun'),
        ),
      ],
      child: RemoteContent<List<JsonMap>>(
        load: repo.partnerLands,
        builder: (rows, reload) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Hanya lahan dan kategori yang dibagikan petani yang ditampilkan.',
            ),
            TextButton.icon(
              onPressed: reload,
              icon: const Icon(Icons.refresh),
              label: const Text('Muat ulang lahan'),
            ),
            if (rows.isEmpty)
              const FeatureMessage('Belum ada lahan mitra yang dapat diakses.'),
            for (final row in {
              for (final row in rows) row['land_id']: row,
            }.values)
              FeatureCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(row['land_name']),
                  subtitle: Text('Kecamatan ${row['district']}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await Navigator.pushNamed(
                      context,
                      PemilikLahanDetailPage.routeName,
                      arguments: row['land_id'],
                    );
                    await reload();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PemilikLahanDetailPage extends StatelessWidget {
  const PemilikLahanDetailPage({
    super.key,
    this.repository,
    this.estimateOnly = false,
  });
  static const routeName = '/pemilik-lahan/detail';
  final FeatureRepository? repository;
  final bool estimateOnly;
  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)?.settings.arguments;
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: estimateOnly ? 'Estimasi Panen' : 'Detail Lahan Mitra',
      child: RemoteContent<List<JsonMap>>(
        load: repo.partnerLands,
        builder: (rows, reload) {
          final matches = rows.where((r) => r['land_id'] == id).toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextButton.icon(
                onPressed: reload,
                icon: const Icon(Icons.refresh),
                label: const Text('Periksa akses terbaru'),
              ),
              if (matches.isEmpty)
                const FeatureMessage(
                  'Akses lahan tidak lagi tersedia. Data lama telah dibersihkan.',
                ),
              for (final row in matches)
                PartnerLandDetails(row: row, estimateOnly: estimateOnly),
            ],
          );
        },
      ),
    );
  }
}

class PemilikLahanEstimatePage extends StatelessWidget {
  const PemilikLahanEstimatePage({super.key});
  static const routeName = '/pemilik-lahan/estimasi';
  @override
  Widget build(BuildContext context) =>
      const PemilikLahanDetailPage(estimateOnly: true);
}

class PartnerLandDetails extends StatelessWidget {
  const PartnerLandDetails({
    super.key,
    required this.row,
    this.estimateOnly = false,
  });
  final JsonMap row;
  final bool estimateOnly;
  String value(String key, {bool date = false}) => row[key] == null
      ? 'Tidak dibagikan atau belum tersedia'
      : date
      ? displayDate(row[key])
      : '${row[key]}';
  @override
  Widget build(BuildContext context) => FeatureCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          row['land_name'],
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text('Kecamatan ${row['district']}'),
        const SizedBox(height: 16),
        if (!estimateOnly) ...[
          Text('Lokasi: ${value('location')}'),
          Text('Luas (ha): ${value('area')}'),
          const Divider(height: 28),
          Text('Tanggal tanam: ${value('planting_date', date: true)}'),
          Text(
            'Status: ${cycleLabels[row['plan_status']] ?? value('plan_status')}',
          ),
          Text('Varietas: ${value('variety')}'),
          const Divider(height: 28),
        ],
        Text('Estimasi panen: ${value('estimate', date: true)}'),
        const SizedBox(height: 16),
        const Text('Tanggal estimasi dapat berubah sesuai kondisi tanaman.'),
      ],
    ),
  );
}
