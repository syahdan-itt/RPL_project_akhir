import 'package:material_ui/material_ui.dart';

import '../../../shared/data/feature_repository.dart';
import '../../../shared/presentation/pages/feature_widgets.dart';
import '../../../shared/presentation/pages/estimate_detail_page.dart';

class TengkulakEstimateListPage extends StatelessWidget {
  const TengkulakEstimateListPage({super.key, this.repository});
  static const routeName = '/tengkulak';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Estimasi Panen',
      actions: [
        IconButton(
          tooltip: 'Privasi akun',
          icon: const Icon(Icons.privacy_tip_outlined),
          onPressed: () =>
              Navigator.pushNamed(context, '/shared/privasi-data-akun'),
        ),
      ],
      child: RemoteContent<List<JsonMap>>(
        load: repo.brokerEstimates,
        builder: (rows, reload) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Tanggal estimasi dapat berubah sesuai kondisi tanaman.',
            ),
            TextButton.icon(
              onPressed: reload,
              icon: const Icon(Icons.refresh),
              label: const Text('Muat ulang estimasi'),
            ),
            if (rows.isEmpty)
              const FeatureMessage(
                'Belum ada estimasi yang dibagikan untuk siklus berjalan.',
              ),
            for (final row in rows)
              FeatureCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(row['land_name']),
                  subtitle: Text(
                    'Kecamatan ${row['district']}\nEstimasi ${displayDate(row['estimate'])}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await Navigator.pushNamed(
                      context,
                      SharedEstimateDetailPage.routeName,
                      arguments: EstimateReference(
                        row['land_name'],
                        row['district'],
                        row['estimate'],
                      ),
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
