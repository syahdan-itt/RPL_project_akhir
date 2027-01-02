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
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';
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

class _CancelRepository extends FeatureRepository {
  @override
  Future<JsonMap> changeSchedule(JsonMap parameters) async => {
    'saved': parameters['p_confirm'],
    'status': 'cancelled',
    'revision': 'synthetic-revision',
  };
}

const _captureKey = ValueKey('fe25-schedule-capture');
const _land = {
  'id': 'land-1',
  'name': 'Lahan Contoh',
  'area': 1.5,
  'district_id': 'district-1',
  'districts': {'name': 'Sukamaju', 'code': 'TEST-SKM'},
};
const _version = {
  'id': 'version-1',
  'version': 1,
  'basis': 'HST',
  'maturity_days': 110,
  'demo_only': false,
  'rice_varieties': {'name': 'Padi Contoh'},
  'fertilization_stages': [
    {
      'id': 'stage-1',
      'type': 'Pemupukan awal',
      'days_after_planting': 10,
      'dose_kg_per_ha': 100,
    },
  ],
};
const _plan = {
  'id': 'schedule-1',
  'status': 'active',
  'area_ha': 1.5,
  'planting_date': '2027-01-15',
  'sowing_date': null,
  'lands': {'name': 'Lahan Contoh'},
  'variety_guidelines': _version,
  'harvests': [
    {'estimated_harvest_date': '2027-05-05', 'actual_harvest_date': null},
  ],
};
const _changeData = {
  'schedule': {
    'id': 'schedule-1',
    'status': 'active',
    'planting_date': '2027-01-15',
    'sowing_date': null,
    'lands': {'name': 'Lahan Contoh'},
    'variety_guidelines': {
      'basis': 'HST',
      'maturity_days': 110,
      'rice_varieties': {'name': 'Padi Contoh'},
    },
    'harvests': [
      {'estimated_harvest_date': '2027-05-05'},
    ],
  },
  'activities': [
    {
      'id': 'activity-1',
      'name': 'Pemupukan awal',
      'status': 'not_started',
      'planned_date': '2027-01-25',
    },
  ],
};

http.Response _jsonResponse(Object body, http.Request request) => http.Response(
  jsonEncode(body),
  200,
  request: request,
  headers: const {'content-type': 'application/json'},
);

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
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _pumpPage(
  WidgetTester tester,
  Widget page, {
  Map<String, WidgetBuilder> routes = const {},
}) async {
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      theme: AppTheme.light,
      builder: (context, child) =>
          RepaintBoundary(key: _captureKey, child: child!),
      routes: routes,
      home: page,
    ),
  );
  await tester.pumpAndSettle();
}

Map<String, WidgetBuilder> _scheduleRoutes() => {
  PetaniScheduleFormPage.routeName: (_) => const PetaniScheduleFormPage(),
  PetaniSchedulePreviewPage.routeName: (_) => const PetaniSchedulePreviewPage(),
  PetaniScheduleDetailPage.routeName: (_) => const PetaniScheduleDetailPage(),
  PetaniScheduleCancelPage.routeName: (_) => const PetaniScheduleCancelPage(),
  PetaniScheduleAdjustmentPage.routeName: (_) =>
      const PetaniScheduleAdjustmentPage(),
};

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
        final table = request.url.path.split('/').last;
        switch (table) {
          case 'farmers':
            return _jsonResponse({'id': 'farmer-1'}, request);
          case 'planting_schedules':
            return _jsonResponse(
              request.url.queryParameters.containsKey('id') ? _plan : [_plan],
              request,
            );
          case 'schedule_histories':
            return _jsonResponse([], request);
          case 'lands':
            return _jsonResponse([_land], request);
          case 'katam_guidelines':
            return _jsonResponse([
              {
                'id': 'katam-1',
                'district_id': 'district-1',
                'season': 'I',
                'start_date': '2027-01-01',
                'end_date': '2027-03-31',
                'source': 'Acuan sintetis',
              },
            ], request);
          case 'variety_guidelines':
            return _jsonResponse([_version], request);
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

  testWidgets('PTN-05–08 render schedule list, form, preview and detail', (
    tester,
  ) async {
    _setView(tester, const Size(390, 844));
    await _pumpPage(
      tester,
      const PetaniScheduleListPage(),
      routes: _scheduleRoutes(),
    );
    expect(find.text('Jadwal Tanam'), findsOneWidget);
    expect(find.textContaining('Tanam 15 Januari 2027'), findsOneWidget);
    await _capture(tester, 'ptn-05');

    await tester.tap(find.text('Lahan Contoh'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Jadwal'), findsOneWidget);
    expect(find.text('Lahan Contoh · 1.5 ha'), findsOneWidget);
    await _capture(tester, 'ptn-08');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buat Jadwal'));
    await tester.pumpAndSettle();
    expect(find.text('Buat Jadwal Tanam'), findsOneWidget);
    await _capture(tester, 'ptn-06');

    final request = ScheduleRequest(
      _land,
      _version,
      {
        'id': 'katam-1',
        'season': 'I',
        'start_date': '2027-01-01',
        'end_date': '2027-03-31',
      },
      DateTime.utc(2027, 1, 15),
      null,
      DateTime.utc(2027, 5, 5),
    );
    await _pumpPage(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: SchedulePreview(request, const {'activities': []}),
        ),
      ),
    );
    expect(find.text('Estimasi Panen'), findsOneWidget);
    await _capture(tester, 'ptn-07');

    _setView(tester, const Size(320, 700), textScale: 1.25);
    await _pumpPage(
      tester,
      const PetaniScheduleListPage(),
      routes: _scheduleRoutes(),
    );
    await _capture(tester, 'ptn-05-320-125');
    await tester.tap(find.text('Lahan Contoh'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Jadwal'), findsOneWidget);
    await _capture(tester, 'ptn-08-320-125');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Jadwal'));
    await tester.pumpAndSettle();
    expect(find.byType(PlantForm), findsOneWidget);
    expect(find.text('Lahan'), findsOneWidget);
    await _capture(tester, 'ptn-06-320-125');
    await _pumpPage(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: SchedulePreview(request, const {'activities': []}),
        ),
      ),
    );
    await _capture(tester, 'ptn-07-320-125');
    expect(tester.takeException(), isNull);
  });

  testWidgets('PTN-08A cancellation confirmation and PTN-09 adjustment fit', (
    tester,
  ) async {
    _setView(tester, const Size(390, 844));
    await _pumpPage(
      tester,
      FeaturePage(
        title: 'Batalkan Jadwal',
        child: CancelScheduleForm(
          data: _changeData,
          repository: _CancelRepository(),
          onReload: () async {},
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Tidak tersedia air');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await _capture(tester, 'ptn-08a');
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();

    await _pumpPage(
      tester,
      FeaturePage(
        title: 'Ubah Tanggal Tanam',
        child: ScheduleChangeForm(
          data: _changeData,
          repository: _CancelRepository(),
          onReload: () async {},
        ),
      ),
    );
    await _capture(tester, 'ptn-09');

    _setView(tester, const Size(320, 700), textScale: 1.25);
    await _pumpPage(
      tester,
      FeaturePage(
        title: 'Batalkan Jadwal',
        child: CancelScheduleForm(
          data: _changeData,
          repository: _CancelRepository(),
          onReload: () async {},
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Tidak tersedia air');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('Ya, batalkan'), findsOneWidget);
    await _capture(tester, 'ptn-08a-320-125');
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();

    await _pumpPage(
      tester,
      FeaturePage(
        title: 'Ubah Tanggal Tanam',
        child: ScheduleChangeForm(
          data: _changeData,
          repository: _CancelRepository(),
          onReload: () async {},
        ),
      ),
    );
    await _capture(tester, 'ptn-09-320-125');
    expect(find.text('Tinjau perubahan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
