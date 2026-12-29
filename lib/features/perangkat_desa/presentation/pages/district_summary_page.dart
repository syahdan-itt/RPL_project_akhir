import 'package:material_ui/material_ui.dart';

import '../../../shared/data/feature_repository.dart';
import '../../../shared/presentation/pages/feature_widgets.dart';
import 'desa_pages.dart' show DesaShell;

class DesaHomePage extends StatelessWidget {
  const DesaHomePage({super.key, this.repository});
  static const routeName = '/desa';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final repo = repository ?? FeatureRepository();
    return DesaShell(
      index: 0,
      child: RemoteContent<JsonMap>(
        load: repo.districtSummary,
        builder: (data, reload) =>
            DistrictSummaryView(data: data, onReload: reload),
      ),
    );
  }
}

class DesaRecapPage extends StatelessWidget {
  const DesaRecapPage({super.key, this.repository});
  static const routeName = '/desa/rekap';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Rekap Estimasi Wilayah',
      child: RemoteContent<JsonMap>(
        load: repo.districtSummary,
        builder: (data, reload) =>
            DistrictSummaryView(data: data, onReload: reload),
      ),
    );
  }
}

class DistrictSummaryView extends StatefulWidget {
  const DistrictSummaryView({
    super.key,
    required this.data,
    required this.onReload,
    this.initialMonth,
  });
  final JsonMap data;
  final Future<void> Function() onReload;
  final DateTime? initialMonth;
  @override
  State<DistrictSummaryView> createState() => _DistrictSummaryViewState();
}

class _DistrictSummaryViewState extends State<DistrictSummaryView> {
  late DateTime month = DateTime(
    (widget.initialMonth ?? DateTime.now()).year,
    (widget.initialMonth ?? DateTime.now()).month,
  );
  void shift(int count) =>
      setState(() => month = DateTime(month.year, month.month + count));
  @override
  Widget build(BuildContext context) {
    final rows = (widget.data['estimates'] as List).where(
      (r) => r['harvest_month'].toString().startsWith(
        dateOnly(month).substring(0, 7),
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Beranda Desa',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
        ),
        Text('Kecamatan ${widget.data['district']}'),
        const SizedBox(height: 20),
        const Text(
          'Rekap Estimasi Panen',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
        ),
        Row(
          children: [
            IconButton(
              tooltip: 'Bulan sebelumnya',
              onPressed: () => shift(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                displayDate(dateOnly(month)).substring(2),
                textAlign: TextAlign.center,
              ),
            ),
            IconButton(
              tooltip: 'Bulan berikutnya',
              onPressed: () => shift(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        FeatureCard(
          child: Column(
            children: [
              if (rows.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Belum ada estimasi untuk bulan ini.'),
                ),
              for (final row in rows)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(row['variety']),
                  trailing: Text('${row['land_count']} lahan unik'),
                ),
            ],
          ),
        ),
        const Text(
          'Hanya mencakup lahan yang memberi izin estimasi di kecamatan Anda. Jumlah per varietas tidak dijumlahkan menjadi total karena lahan dapat muncul di lebih dari satu varietas.',
        ),
        TextButton.icon(
          onPressed: widget.onReload,
          icon: const Icon(Icons.refresh),
          label: const Text('Muat ulang rekap'),
        ),
        const SizedBox(height: 20),
        const Text(
          'Kelola Acuan',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        FeatureCard(
          child: Column(
            children: [
              ListTile(
                title: const Text('Pedoman Katam'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, '/desa/katam'),
              ),
              ListTile(
                title: const Text('Acuan Varietas & Pemupukan'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, '/desa/acuan'),
              ),
              ListTile(
                title: const Text('Privasi & Data Akun'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.pushNamed(context, '/shared/privasi-data-akun'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
