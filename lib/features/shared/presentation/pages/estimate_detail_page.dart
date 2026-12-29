import 'package:material_ui/material_ui.dart';

import '../../data/feature_repository.dart';
import 'feature_widgets.dart';

class SharedEstimateDetailPage extends StatelessWidget {
  const SharedEstimateDetailPage({super.key, this.repository});
  static const routeName = '/shared/detail-estimasi-panen';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final ref = ModalRoute.of(context)?.settings.arguments;
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Detail Estimasi Panen',
      child: RemoteContent<List<JsonMap>>(
        load: repo.brokerEstimates,
        builder: (rows, reload) {
          final match = ref is EstimateReference
              ? rows.where(ref.matches).firstOrNull
              : null;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextButton.icon(
                onPressed: reload,
                icon: const Icon(Icons.refresh),
                label: const Text('Periksa akses terbaru'),
              ),
              if (match == null)
                const FeatureMessage(
                  'Estimasi ini berubah, siklus berakhir, atau akses sudah dicabut. Kembali ke daftar untuk data terbaru.',
                )
              else
                FeatureCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        match['land_name'],
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('Kecamatan ${match['district']}'),
                      const Divider(height: 28),
                      Text('Estimasi panen: ${displayDate(match['estimate'])}'),
                      const SizedBox(height: 16),
                      const Text('Tanggal estimasi masih dapat berubah.'),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
