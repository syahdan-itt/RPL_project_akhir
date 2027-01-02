import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/core/theme/app_theme.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/grant_access_page.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

class _GrantRepository extends FeatureRepository {
  @override
  Future<List<JsonMap>> searchRecipient(
    String land,
    String role,
    String query,
  ) async => const [];

  @override
  Future<void> grantAccess(
    String land,
    JsonMap recipient,
    AccessScope scope,
  ) async {}
}

const _captureKey = ValueKey('fe25-grant-access-capture');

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

Future<void> _pumpGrantPage(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) =>
          RepaintBoundary(key: _captureKey, child: child!),
      home: FeaturePage(
        title: 'Beri Akses',
        child: GrantAccessForm(
          lands: const [
            {'id': 'land-1', 'name': 'Sawah Contoh'},
          ],
          repository: _GrantRepository(),
        ),
      ),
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

  testWidgets('Grant access form renders role scopes at 390x844', (
    tester,
  ) async {
    _setView(tester, const Size(390, 844));
    await _pumpGrantPage(tester);
    expect(find.text('Peran penerima *'), findsOneWidget);
    expect(find.text('Data yang dibagikan'), findsOneWidget);
    expect(find.text('Informasi lahan'), findsOneWidget);
    expect(find.text('Jadwal tanam'), findsOneWidget);
    expect(find.text('Estimasi panen'), findsOneWidget);
    await _capture(tester, 'grant-access-390');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Grant access stays scrollable at 320x700 and 125% text', (
    tester,
  ) async {
    _setView(tester, const Size(320, 700), textScale: 1.25);
    await _pumpGrantPage(tester);
    await _capture(tester, 'grant-access-320-125');
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.textContaining('Tengkulak hanya menerima'),
      160,
      scrollable: scrollable,
    );
    await tester.scrollUntilVisible(
      find.byType(FilledButton),
      160,
      scrollable: scrollable,
    );
    final submit = find.byType(FilledButton);
    await tester.ensureVisible(submit);
    expect(submit, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
