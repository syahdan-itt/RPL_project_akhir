import 'package:material_ui/material_ui.dart';

const _green = Color(0xFF195D3D);
const _pale = Color(0xFFE2F4E8);
const _background = Color(0xFFFAFAF6);
const _muted = Color(0xFF68736D);

class PemilikLahanListPage extends StatelessWidget {
  const PemilikLahanListPage({super.key});
  static const routeName = '/pemilik-lahan';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Lahan Mitra', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                    SizedBox(height: 4),
                    Text('1 lahan dibagikan', style: TextStyle(color: _muted, fontSize: 16)),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => const SafeArea(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(24, 8, 24, 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Profil Pemilik Lahan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                          SizedBox(height: 16),
                          Text('Anda dapat melihat data lahan yang dibagikan oleh petani.'),
                        ],
                      ),
                    ),
                  ),
                ),
                icon: const Icon(Icons.person_outline),
                tooltip: 'Profil',
              ),
            ],
          ),
          const SizedBox(height: 26),
          _card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.pushNamed(context, PemilikLahanDetailPage.routeName),
              child: const Padding(
                padding: EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Lahan Blok A', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
                          SizedBox(height: 7),
                          Text('Kecamatan Sukamaju · 1,5 ha', style: TextStyle(color: _muted)),
                          SizedBox(height: 5),
                          Text('Padi IR64', style: TextStyle(color: _muted)),
                          SizedBox(height: 13),
                          _Status('Jadwal aktif'),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: _green),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class PemilikLahanDetailPage extends StatelessWidget {
  const PemilikLahanDetailPage({super.key});
  static const routeName = '/pemilik-lahan/detail';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    appBar: AppBar(
      backgroundColor: _background,
      title: const Text('Detail Lahan Mitra', style: TextStyle(fontWeight: FontWeight.w700)),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _card(child: const Padding(
          padding: EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Lahan Blok A', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
            SizedBox(height: 7),
            Text('Kecamatan Sukamaju · 1,5 ha', style: TextStyle(color: _muted)),
          ]),
        )),
        const SizedBox(height: 16),
        _card(child: const Padding(
          padding: EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Jadwal Tanam', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            SizedBox(height: 19),
            Text('Padi IR64', style: TextStyle(fontSize: 17)),
            SizedBox(height: 14),
            _Status('Aktif'),
            SizedBox(height: 16),
            Divider(),
            SizedBox(height: 8),
            Row(children: [
              Expanded(child: Text('Tanggal tanam', style: TextStyle(color: _muted))),
              Text('25 November 2026'),
            ]),
          ]),
        )),
        const SizedBox(height: 16),
        Material(
          color: _pale,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.pushNamed(context, PemilikLahanEstimatePage.routeName),
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Estimasi Panen', style: TextStyle(color: _green, fontSize: 17, fontWeight: FontWeight.w600)),
                SizedBox(height: 10),
                Text('15 Maret 2027', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                SizedBox(height: 5),
                Text('Tanggal ini masih dapat berubah.', style: TextStyle(color: _muted)),
                SizedBox(height: 16),
                Divider(),
                Row(children: [
                  Expanded(child: Text('Lihat estimasi panen', style: TextStyle(color: _green, fontWeight: FontWeight.w600))),
                  Icon(Icons.chevron_right, color: _green),
                ]),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Data dibagikan oleh petani.', style: TextStyle(color: _muted)),
      ],
    ),
  );
}

class PemilikLahanEstimatePage extends StatelessWidget {
  const PemilikLahanEstimatePage({super.key});
  static const routeName = '/pemilik-lahan/estimasi';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    appBar: AppBar(backgroundColor: _background, title: const Text('Estimasi Panen')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      _card(child: const Padding(
        padding: EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Lahan Blok A', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          SizedBox(height: 6),
          Text('Padi IR64 · 1,5 ha', style: TextStyle(color: _muted)),
          SizedBox(height: 22),
          Text('Perkiraan tanggal panen', style: TextStyle(color: _muted)),
          SizedBox(height: 6),
          Text('15 Maret 2027', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: _green)),
          SizedBox(height: 10),
          Text('Estimasi dapat berubah mengikuti kondisi lahan dan jadwal tanam.', style: TextStyle(color: _muted)),
        ]),
      )),
    ]),
  );
}

Widget _card({required Widget child}) => Container(
  decoration: BoxDecoration(
    color: Colors.white,
    border: Border.all(color: const Color(0xFFE4E8E3)),
    borderRadius: BorderRadius.circular(18),
  ),
  child: child,
);

class _Status extends StatelessWidget {
  const _Status(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: _pale, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: const TextStyle(color: _green, fontWeight: FontWeight.w600)),
  );
}
