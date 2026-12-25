import 'package:material_ui/material_ui.dart';

import '../../../pemilik_lahan/presentation/pages/pemilik_lahan_pages.dart';

class TengkulakEstimateListPage extends StatelessWidget {
  const TengkulakEstimateListPage({super.key});
  static const routeName = '/tengkulak';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFAFAF6),
    body: SafeArea(
      child: ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Estimasi Panen', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            SizedBox(height: 4),
            Text('1 estimasi dibagikan', style: TextStyle(fontSize: 16, color: Color(0xFF68736D))),
          ])),
          IconButton.filledTonal(
            tooltip: 'Profil',
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              builder: (context) => const SafeArea(child: Padding(
                padding: EdgeInsets.fromLTRB(24, 8, 24, 32),
                child: Text('Data estimasi dibagikan oleh petani.', style: TextStyle(fontSize: 16)),
              )),
            ),
            icon: const Icon(Icons.person_outline),
          ),
        ]),
        const SizedBox(height: 26),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE4E8E3)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.pushNamed(context, PemilikLahanEstimatePage.routeName),
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Lahan Blok A', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
                  SizedBox(height: 7),
                  Text('Kecamatan Sukamaju', style: TextStyle(color: Color(0xFF68736D))),
                  SizedBox(height: 18),
                  Text('Estimasi Panen', style: TextStyle(color: Color(0xFF68736D))),
                  SizedBox(height: 4),
                  Text('15 Maret 2027', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  SizedBox(height: 7),
                  Text('Tanggal ini masih bisa berubah.', style: TextStyle(color: Color(0xFF68736D))),
                ])),
                Icon(Icons.chevron_right, color: Color(0xFF195D3D)),
              ]),
            ),
          ),
        ),
      ]),
    ),
  );
}
