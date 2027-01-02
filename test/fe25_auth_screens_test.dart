import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/core/theme/app_theme.dart';
import 'package:rpl_flutter/features/auth/data/auth_repository.dart';
import 'package:rpl_flutter/features/auth/presentation/pages/auth_pages.dart';

const _captureKey = ValueKey('fe25-auth-capture');

class _AuthRepository extends Fake implements AuthRepository {
  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> resetPassword(String email) async {}

  @override
  Future<bool> signUp({
    required String fullname,
    required String contact,
    required bool consent,
    required String email,
    required String password,
  }) async => true;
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

void _setView(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Widget _app() => MaterialApp(
  theme: AppTheme.light,
  builder: (context, child) => RepaintBoundary(key: _captureKey, child: child!),
  home: AuthPages(repository: _AuthRepository()),
);

void main() {
  setUpAll(_loadCaptureFonts);

  testWidgets('AUTH-01–04 follow reference screens and preserve navigation', (
    tester,
  ) async {
    _setView(tester, const Size(390, 844));
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await _capture(tester, 'auth-01');
    expect(find.text('Ayomacul'), findsOneWidget);

    await tester.tap(find.text('Daftar sebagai Petani'));
    await tester.pumpAndSettle();
    await _capture(tester, 'auth-02');
    await tester.enterText(find.byType(TextField).at(0), 'Uji');
    await tester.enterText(find.byType(TextField).at(1), 'uji@example.org');
    await tester.enterText(find.byType(TextField).at(2), '08123456789');
    await tester.enterText(find.byType(TextField).at(3), '12345678');
    expect(find.text('Nama lengkap *'), findsOneWidget);
    expect(find.text('Nomor HP'), findsOneWidget);

    final next = find.widgetWithText(FilledButton, 'Lanjutkan');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    await _capture(tester, 'auth-03');
    expect(find.text('Penggunaan Data'), findsOneWidget);
    expect(find.textContaining('G2-v2'), findsOneWidget);

    final reject = find.text('Tolak dan kembali');
    await tester.ensureVisible(reject);
    await tester.tap(reject);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Kembali'), findsNothing);
    await tester.enterText(find.byType(TextField).at(0), '');
    await tester.tap(find.text('Lupa kata sandi?'));
    await tester.pumpAndSettle();
    await _capture(tester, 'auth-04');
    final back = find.byTooltip('Kembali');
    expect(tester.getRect(back).top, inInclusiveRange(0, 100));
    expect(find.text('Kirim Tautan Reset'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AUTH-02/03 scroll and remain usable at 320px and 125%', (
    tester,
  ) async {
    _setView(tester, const Size(320, 700), textScale: 1.25);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final openRegistration = find.text('Daftar sebagai Petani');
    await tester.ensureVisible(openRegistration);
    await tester.tap(openRegistration);
    await tester.pumpAndSettle();
    await _capture(tester, 'auth-02-320-125');
    await tester.enterText(find.byType(TextField).at(0), 'Uji');
    await tester.enterText(find.byType(TextField).at(1), 'uji@example.org');
    await tester.enterText(find.byType(TextField).at(2), '08123456789');
    await tester.enterText(find.byType(TextField).at(3), '12345678');
    final next = find.widgetWithText(FilledButton, 'Lanjutkan');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    final checkbox = find.byType(Checkbox);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Daftar sebagai Petani'),
    );
    expect(tester.takeException(), isNull);
  });
}
