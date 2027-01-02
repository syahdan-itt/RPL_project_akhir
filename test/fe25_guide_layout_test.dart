import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/core/theme/app_theme.dart';
import 'package:rpl_flutter/features/perangkat_desa/presentation/pages/desa_pages.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MemoryAuthStorage extends GotrueAsyncStorage {
  final _items = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _items[key];

  @override
  Future<void> setItem({required String key, required String value}) async {
    _items[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    _items.remove(key);
  }
}

const _captureKey = ValueKey('fe25-guide-capture');
const _guide = {
  'id': 'guide-1',
  'created_by': 'officer-1',
  'version': 2,
  'rice_varieties': {'name': 'Padi'},
  'fertilization_stages': [
    {
      'id': 'stage-1',
      'stage_no': 1,
      'days_after_planting': 10,
      'fertilizer_type': 'Urea',
      'dose_kg_per_ha': 50,
    },
  ],
};

http.Response _jsonResponse(Object body, http.Request request) => http.Response(
  jsonEncode(body),
  200,
  request: request,
  headers: const {'content-type': 'application/json'},
);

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

Future<void> _openStageEditor(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) =>
          RepaintBoundary(key: _captureKey, child: child!),
      routes: {DesaAcuanEditPage.routeName: (_) => const DesaAcuanEditPage()},
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => Navigator.pushNamed(
                context,
                DesaAcuanEditPage.routeName,
                arguments: const {'stage': 'guide-1'},
              ),
              child: const Text('Buka acuan'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Buka acuan'));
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
  setUpAll(() async {
    await _loadCaptureFonts();
    await Supabase.initialize(
      url: 'https://fe25-test.supabase.co',
      publishableKey: 'fe25-public-test-key',
      authOptions: FlutterAuthClientOptions(
        autoRefreshToken: false,
        persistSession: false,
        detectSessionInUri: false,
        pkceAsyncStorage: _MemoryAuthStorage(),
      ),
      httpClient: MockClient((request) async {
        switch (request.url.path.split('/').last) {
          case 'village_officials':
            return _jsonResponse({
              'id': 'officer-1',
              'district_id': 'district-1',
              'districts': {'name': 'Uji'},
            }, request);
          case 'variety_guidelines':
            return _jsonResponse([_guide], request);
          case 'rice_varieties':
            return _jsonResponse([], request);
          default:
            throw StateError('Unexpected Supabase request: ${request.url}');
        }
      }),
      debug: false,
    );
    final expiry =
        DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
        1000;
    final payload = base64Url
        .encode(utf8.encode(jsonEncode({'exp': expiry, 'sub': 'user-1'})))
        .replaceAll('=', '');
    await Supabase.instance.client.auth.recoverSession(
      jsonEncode({
        'access_token': 'eyJhbGciOiJub25lIn0.$payload.signature',
        'refresh_token': 'synthetic-refresh-token',
        'token_type': 'bearer',
        'user': {
          'id': 'user-1',
          'aud': 'authenticated',
          'role': 'authenticated',
          'email': 'farmer@example.org',
          'app_metadata': {},
          'user_metadata': {},
          'created_at': '2026-01-01T00:00:00Z',
        },
      }),
    );
  });

  testWidgets('Stage editor matches shared UI at 390x844', (tester) async {
    _setView(tester, const Size(390, 844));
    await _openStageEditor(tester);
    expect(find.text('Edit Acuan'), findsOneWidget);
    expect(find.text('Jadwal Pemupukan'), findsOneWidget);
    expect(find.text('Padi v2'), findsOneWidget);
    expect(find.text('Nomor tahap'), findsOneWidget);
    expect(find.byTooltip('Muat ulang'), findsNothing);
    await _capture(tester, 'guide-stage-edit-390');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Stage editor scrolls and keeps save reachable at 320x700', (
    tester,
  ) async {
    _setView(tester, const Size(320, 700), textScale: 1.25);
    await _openStageEditor(tester);
    await _capture(tester, 'guide-stage-edit-320-125');
    final save = find.text('Simpan');
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField).first);
    await tester.tap(find.byType(TextFormField).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(save);
    expect(save, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
