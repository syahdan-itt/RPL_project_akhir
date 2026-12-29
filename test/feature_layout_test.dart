import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show FontLoader;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/core/theme/app_theme.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/schedule_change_page.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/grant_access_page.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/notifications_page.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/privacy_page.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

import 'schedule_change_test.dart' show ChangeRepository, changeFixture;
import 'grant_access_test.dart' show GrantRepository;
import 'consent_test.dart' show ConsentRepository;
import 'notifications_test.dart' show NoticeRepository, noticeFixture;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (Platform.environment['AYO_CAPTURE_UI'] == '1') {
      final directory = Platform.environment['AYO_UI_FONT_DIRECTORY'];
      if (directory == null) {
        throw StateError(
          'Set AYO_UI_FONT_DIRECTORY to the Flutter SDK material_fonts directory for readable captures.',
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
                await File('$directory/$name').readAsBytes(),
              ),
            ),
          );
        }
        await loader.load();
      }
    }
  });
  final screens = <String, Widget Function()>{
    'schedule-change': () => ScheduleChangeForm(
      data: changeFixture(),
      repository: ChangeRepository(),
      onReload: () async {},
    ),
    'grant-access': () => GrantAccessForm(
      lands: const [
        {'id': 'A', 'name': 'Lahan sintetis A'},
      ],
      repository: GrantRepository(),
    ),
    'privacy': () => ConsentPanel(
      consent: const {
        'status': 'granted',
        'policy_version': 'G2-v2',
        'consented_at': '2026-12-01',
      },
      repository: ConsentRepository(),
    ),
    'notifications': () => NotificationList(
      rows: [noticeFixture()],
      repository: NoticeRepository(),
      onReload: () async {},
    ),
  };
  for (final entry in screens.entries) {
    testWidgets('Layar kecil dan teks diperbesar ${entry.key}', (t) async {
      t.view.physicalSize = const Size(320, 700);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      const capture = ValueKey('capture-feature');
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.light.copyWith(
            textTheme: AppTheme.light.textTheme.apply(fontFamily: 'Roboto'),
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.25)),
            child: child!,
          ),
          home: RepaintBoundary(
            key: capture,
            child: FeaturePage(
              title: const {
                'schedule-change': 'Ubah Tanggal Tanam',
                'grant-access': 'Beri Akses',
                'privacy': 'Privasi & Data Akun',
                'notifications': 'Notifikasi',
              }[entry.key]!,
              child: entry.value(),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byType(FeaturePage), findsOneWidget);
      if (Platform.environment['AYO_CAPTURE_UI'] == '1') {
        await t.runAsync(() async {
          final boundary = t.renderObject<RenderRepaintBoundary>(
            find.byKey(capture),
          );
          final image = await boundary.toImage(pixelRatio: 1.5);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final directory = Directory('docs/ui/remaining-features');
          await directory.create(recursive: true);
          await File('${directory.path}/${entry.key}.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    });
  }
}
