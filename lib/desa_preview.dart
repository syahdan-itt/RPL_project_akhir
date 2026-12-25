import 'package:material_ui/material_ui.dart';

import 'features/perangkat_desa/presentation/pages/desa_pages.dart';

void main() => runApp(
  MaterialApp(
    title: 'Preview Perangkat Desa',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF195D3D)),
    ),
    initialRoute: DesaHomePage.routeName,
    routes: {
      DesaHomePage.routeName: (_) => const DesaHomePage(),
      DesaKatamPage.routeName: (_) => const DesaKatamPage(),
      DesaKatamEditPage.routeName: (_) => const DesaKatamEditPage(),
      DesaAcuanPage.routeName: (_) => const DesaAcuanPage(),
      DesaAcuanEditPage.routeName: (_) => const DesaAcuanEditPage(),
      DesaProfilePage.routeName: (_) => const DesaProfilePage(),
    },
  ),
);
