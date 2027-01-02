import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/core/theme/app_theme.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/privacy_page.dart';

class _ConsentRepository extends FeatureRepository {
  @override
  Future<void> withdrawConsent() async {}
}

const _captureKey = ValueKey('fe25-privacy-capture');
const _consent = {
  'status': 'granted',
  'policy_version': 'G2-v2',
  'consented_at': '2026-12-01T00:00:00Z',
};

Future<void> _loadCaptureFonts() async {
  if (Platform.environment['FE25_CAPTURE_UI'] != '1') return;
  final directory = Platform.environment['AYO_UI_FONT_DIRECTORY'];
  if (directory == null) {
    throw StateError(
      'Set AYO_UI_FONT_DIRECTORY to the Flutter SDK material_fonts directory.',
    );
  }
  for (final entry in {
    'Roboto': ['roboto-regular.ttf', 'roboto-bold.ttf'],
    'MaterialIcons': ['materialicons-regular.otf'],
  }.entries) {
    final loader = FontLoader(entry.key);
    for (final name in entry.value) {
      loader.addFont(
        Future.value(
          ByteData.sublistView(
            await File('$directory${Platform.pathSeparator}$name')
                .readAsBytes(),
          ),
        ),
      );
    }
    await loader.load();
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  if (Platform.environment['FE25_CAPTURE_UI'] != '1') return;
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_captureKey),
    );
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final directory = Directory('.dart_tool/fe25/render');
      await directory.create(recursive: true);
      await File('${directory.path}${Platform.pathSeparator}$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

Future<void> _pumpPrivacy(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) =>
          RepaintBoundary(key: _captureKey, child: child!),
      home: FeaturePage(
        title: 'Privasi & Data Akun',
        child: ConsentPanel(
          consent: _consent,
          repository: _ConsentRepository(),
        ),
      ),
      routes: {
        '/shared/hapus-akun': (_) =>
            const Scaffold(body: Text('DELETE ACCOUNT ROUTE')),
      },
    ),
  );
  await tester.pumpAndSettle();
}

void _setView(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  setUpAll(_loadCaptureFonts);

  testWidgets('Privacy and consent cards render at 390x844', (tester) async {
    _setView(tester, const Size(390, 844));
    await _pumpPrivacy(tester);
    expect(find.text('Privasi & Data Akun'), findsOneWidget);
    expect(find.text('Persetujuan Penggunaan Data'), findsOneWidget);
    expect(find.text('Status: Aktif'), findsOneWidget);
    expect(find.text('Tarik Persetujuan'), findsOneWidget);
    expect(find.text('Penghapusan Akun'), findsOneWidget);
    await tester.tap(find.text('Lihat Persetujuan'));
    await tester.pumpAndSettle();
    expect(find.text('Penggunaan Data'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    await _capture(tester, 'privacy-consent-390');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Account deletion action remains reachable at 320x700', (
    tester,
  ) async {
    _setView(tester, const Size(320, 700), textScale: 1.25);
    await _pumpPrivacy(tester);
    await _capture(tester, 'privacy-consent-320-125');
    final delete = find.text('Hapus Akun');
    await tester.scrollUntilVisible(
      delete,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(delete);
    await tester.pumpAndSettle();
    expect(delete, findsOneWidget);
    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(find.text('DELETE ACCOUNT ROUTE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
