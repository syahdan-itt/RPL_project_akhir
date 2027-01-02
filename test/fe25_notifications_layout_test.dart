import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/core/theme/app_theme.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/notifications_page.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

class _NoticeRepository extends FeatureRepository {
  @override
  Future<void> markNotificationRead(String id) async {}

  @override
  Future<NoticeDestination?> notificationDestination(JsonMap row) async => null;
}

const _captureKey = ValueKey('fe25-notifications-capture');
const _notice = {
  'id': 'notice-1',
  'title': 'Tanggal Tanam Diubah',
  'message': 'Perubahan jadwal',
  'read_at': null,
  'created_at': '2027-01-01T00:00:00Z',
  'schedule_id': 'schedule-1',
  'reminder_id': null,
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

Future<void> _pumpNotifications(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) =>
          RepaintBoundary(key: _captureKey, child: child!),
      home: FeaturePage(
        title: 'Notifikasi',
        child: NotificationList(
          rows: const [_notice],
          repository: _NoticeRepository(),
          onReload: () async {},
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

  testWidgets('Unread notification renders its delivery details', (
    tester,
  ) async {
    _setView(tester, const Size(390, 844));
    await _pumpNotifications(tester);
    expect(find.text('Tanggal Tanam Diubah'), findsOneWidget);
    expect(find.textContaining('Belum dibaca'), findsOneWidget);
    expect(find.text('Waktu tiba perangkat belum terukur'), findsOneWidget);
    await _capture(tester, 'notifications-390');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Refresh and notification remain reachable at 320x700', (
    tester,
  ) async {
    _setView(tester, const Size(320, 700), textScale: 1.25);
    await _pumpNotifications(tester);
    await _capture(tester, 'notifications-320-125');
    final refresh = find.text('Muat ulang notifikasi');
    await tester.ensureVisible(refresh);
    expect(refresh, findsOneWidget);
    expect(find.text('Tanggal Tanam Diubah'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
