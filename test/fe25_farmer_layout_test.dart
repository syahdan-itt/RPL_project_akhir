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
import 'package:rpl_flutter/features/petani/presentation/pages/petani_pages.dart';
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

const _captureKey = ValueKey('fe25-farmer-capture');
const _land = {
  'id': 'land-1',
  'name': 'Lahan Contoh',
  'location': 'Dusun Contoh',
  'area': 1.5,
  'latitude': -6.2,
  'longitude': 106.8,
  'district_id': 'district-1',
  'districts': {'id': 'district-1', 'name': 'Sukamaju', 'regency': 'Contoh'},
  'planting_schedules': [
    {'id': 'schedule-1', 'status': 'active', 'planting_date': '2026-11-25'},
  ],
};
final _otherLand = {
  ..._land,
  'id': 'land-2',
  'name': 'Lahan Contoh 2',
  'area': 0.8,
  'planting_schedules': [],
};

http.Response _jsonResponse(Object body, http.Request request) => http.Response(
  jsonEncode(body),
  200,
  request: request,
  headers: const {'content-type': 'application/json'},
);

Future<void> _pumpFarmer(WidgetTester tester, {double textScale = 1}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: RepaintBoundary(key: _captureKey, child: child!),
      ),
      routes: {
        PetaniHomePage.routeName: (_) => const PetaniHomePage(),
        PetaniLandListPage.routeName: (_) => const PetaniLandListPage(),
        PetaniAddLandPage.routeName: (_) => const PetaniAddLandPage(),
        PetaniLandDetailPage.routeName: (_) => const PetaniLandDetailPage(),
      },
      home: const PetaniHomePage(),
    ),
  );
  await tester.pumpAndSettle();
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

void _setView(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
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
          case 'farmers':
            return _jsonResponse({'id': 'farmer-1'}, request);
          case 'lands':
            return _jsonResponse(
              request.url.queryParameters.containsKey('id')
                  ? _land
                  : [_land, _otherLand],
              request,
            );
          case 'districts':
            return _jsonResponse([
              {'id': 'district-1', 'name': 'Sukamaju', 'regency': 'Contoh'},
            ], request);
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

  testWidgets('PTN-01 and PTN-02–04 render with synthetic Supabase data', (
    tester,
  ) async {
    _setView(tester, const Size(390, 844));
    await _pumpFarmer(tester);
    expect(find.text('Jadwal aktif · Tanam 25 November 2026'), findsOneWidget);
    await _capture(tester, 'ptn-01');

    await tester.tap(find.byTooltip('Tutup pengingat'));
    await tester.pumpAndSettle();
    await _capture(tester, 'beranda-petani');

    await tester.tap(find.text('Lahan'));
    await tester.pumpAndSettle();
    expect(find.text('Lahan Contoh'), findsOneWidget);
    expect(find.text('2 lahan terdaftar'), findsOneWidget);
    expect(find.text('Lahan Contoh 2'), findsOneWidget);
    await _capture(tester, 'ptn-02');

    await tester.tap(find.textContaining('Tambah Lahan'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Muat ulang'), findsNothing);
    await _capture(tester, 'ptn-03');
    await tester.ensureVisible(find.text('Simpan Lahan'));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lahan Contoh'));
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text('Jadwal Tanam'), findsOneWidget);
    expect(find.text('25 November 2026'), findsOneWidget);
    await _capture(tester, 'ptn-04');
    expect(tester.takeException(), isNull);
  });

  testWidgets('land form remains reachable at 320px and 125% text', (
    tester,
  ) async {
    _setView(tester, const Size(320, 700));
    await _pumpFarmer(tester, textScale: 1.25);
    await tester.tap(find.text('Lahan'));
    await tester.pumpAndSettle();
    await _capture(tester, 'ptn-02-320-125');
    await tester.ensureVisible(find.textContaining('Tambah Lahan'));
    await tester.tap(find.textContaining('Tambah Lahan'));
    await tester.pumpAndSettle();
    await _capture(tester, 'ptn-03-320-125');
    final submit = find.text('Simpan Lahan');
    await tester.ensureVisible(submit);
    expect(submit, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
