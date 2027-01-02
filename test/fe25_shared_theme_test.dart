import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/core/theme/app_theme.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

const _captureKey = ValueKey('fe25-shared-capture');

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

void main() {
  setUpAll(() async {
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
  });

  test('shared design tokens match FE-25 specifications', () {
    expect(AppTheme.light.colorScheme.primary, const Color(0xff1b5e3b));
    expect(AppTheme.light.scaffoldBackgroundColor, const Color(0xfff7f8f4));
    expect(AppTheme.textPrimary, const Color(0xff18251d));
    expect(AppTheme.border, const Color(0xffdde4dc));
    expect(AppTheme.successSurface, const Color(0xffe1f2e7));
    expect(
      AppTheme.light.filledButtonTheme.style?.minimumSize?.resolve({})?.height,
      52,
    );
    final input = featureInput('Email');
    expect(
      input.contentPadding,
      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
    expect(
      (input.border as OutlineInputBorder).borderRadius,
      BorderRadius.circular(12),
    );
  });

  for (final size in [const Size(390, 844), const Size(320, 700)]) {
    testWidgets('shared components fit ${size.width.toInt()}px viewport', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(size.width == 320 ? 1.25 : 1),
            ),
            child: RepaintBoundary(key: _captureKey, child: child!),
          ),
          home: FeaturePage(
            title: 'Komponen bersama',
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                FeatureCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Lahan Saya'),
                      TextField(decoration: featureInput('Nama lahan')),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {},
                        child: const Text('Tambah Lahan'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final card = tester.widget<Container>(
        find.descendant(
          of: find.byType(FeatureCard),
          matching: find.byType(Container),
        ),
      );
      final decoration = card.decoration! as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(16));
      expect(decoration.border?.top.color, AppTheme.border);
      await _capture(tester, size.width == 320 ? 'shared-320' : 'shared-390');
    });
  }
}
