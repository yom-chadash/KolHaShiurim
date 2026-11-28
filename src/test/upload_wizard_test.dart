import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/features/user_panel/screens/user_transfer_screen.dart';
import 'package:kol_hashiurim/models/device_info.dart';
import 'package:kol_hashiurim/services/device_service.dart';
import 'package:kol_hashiurim/services/private_paths.dart';
import 'package:kol_hashiurim/tray/window_actions.dart';

import 'helpers/test_log_service.dart';

final _captureKey = GlobalKey();

Future<void> _capture(WidgetTester tester, String name) async {
  const directory = String.fromEnvironment('KOL_SCREENSHOT_DIR');
  if (directory.isEmpty) return;
  await tester.pump();
  final boundary =
      _captureKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory(directory).create(recursive: true);
    await File('$directory/$name.png').writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> _until(WidgetTester tester, bool Function() ready) async {
  for (var index = 0; index < 200 && !ready(); index++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(ready(), isTrue);
}

class _Fixture {
  final Directory directory;
  final Directory target;
  final File source;
  final AppDatabase database;
  final ProviderContainer container;
  final DeviceService devices;
  final int userId;
  final int rabbiId;

  _Fixture(
    this.directory,
    this.target,
    this.source,
    this.database,
    this.container,
    this.devices,
    this.userId,
    this.rabbiId,
  );

  static Future<_Fixture> create(
    WidgetTester tester, {
    bool mixedPermissions = false,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    const fontPath = String.fromEnvironment('KOL_SCREENSHOT_FONT');
    const iconPath = String.fromEnvironment('KOL_ICON_FONT');
    if (fontPath.isNotEmpty) {
      await tester.runAsync(() async {
        final font = FontLoader('KolScreenshot')
          ..addFont(
            Future.value(
              ByteData.sublistView(await File(fontPath).readAsBytes()),
            ),
          );
        await font.load();
        if (iconPath.isNotEmpty) {
          final icons = FontLoader('MaterialIcons')
            ..addFont(
              Future.value(
                ByteData.sublistView(await File(iconPath).readAsBytes()),
              ),
            );
          await icons.load();
        }
      });
    }
    final directory = Directory.systemTemp.createTempSync('kol-wizard-');
    final usb = Directory('${directory.path}/usb')..createSync();
    final records = Directory('${usb.path}/records')..createSync();
    final source = File('${records.path}/source.txt')
      ..writeAsStringSync('תוכן שיעור מקורי');
    File(
      '${usb.path}/private.txt',
    ).writeAsStringSync('not inside the authorized source');
    final target = Directory('${directory.path}/target')..createSync();
    Directory('${target.path}/child').createSync();
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final userId = await database.insertUser(
      UsersCompanion.insert(name: 'מקליט בדיקה'),
    );
    final rabbiId = await database.insertRabbi(
      RabbisCompanion.insert(name: 'תיקיית הרב', targetPath: target.path),
    );
    await database.insertDevice(
      DevicesCompanion.insert(
        userId: userId,
        serialNumber: '1234-ABCD',
        sourcePath: 'records',
      ),
    );
    await database.setPermissionsForUser(
      userId,
      {
        rabbiId: mixedPermissions ? [null, 'child'] : [null],
      },
      manageablePaths: mixedPermissions
          ? {
              rabbiId: {'child'},
            }
          : null,
    );
    await database.updateSecuritySettings(
      const SecuritySettingsCompanion(allowDocuments: Value(true)),
    );
    final drive = ConnectedDeviceInfo(
      mountPath: usb.path,
      serialNumber: '1234-ABCD',
    );
    final logger = TestLogService();
    final devices = DeviceService(logger, scanDevices: () async => [drive]);
    final container = ProviderContainer(
      overrides: [
        privatePathsGuardProvider.overrideWithValue(
          PrivatePathsGuard(
            stagingDirectory: () async =>
                Directory('${directory.path}/private-staging'),
          ),
        ),
        databaseProvider.overrideWithValue(database),
        deviceServiceProvider.overrideWithValue(devices),
        logServiceProvider.overrideWithValue(logger),
      ],
    );
    await container.read(authStateProvider.notifier).loginWithDevice(drive);
    final fixture = _Fixture(
      directory,
      target,
      source,
      database,
      container,
      devices,
      userId,
      rabbiId,
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      container.dispose();
      devices.dispose();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(database.close);
      directory.deleteSync(recursive: true);
      await tester.binding.setSurfaceSize(null);
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
          key: _captureKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: fontPath.isEmpty
                ? null
                : ThemeData(fontFamily: 'KolScreenshot', useMaterial3: true),
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: UserTransferScreen(),
            ),
          ),
        ),
      ),
    );
    await _until(tester, () => find.text('source.txt').evaluate().isNotEmpty);
    return fixture;
  }

  Future<void> chooseFileAndDestination(
    WidgetTester tester, {
    String label = 'תיקיית הרב',
  }) async {
    await tester.tap(find.text('source.txt'));
    await _until(
      tester,
      () => find.byIcon(Icons.check_circle).evaluate().isNotEmpty,
    );
    await tester.tap(find.byKey(const ValueKey('wizard-next')));
    await _until(
      tester,
      () => find.byKey(const ValueKey('upload-name')).evaluate().isNotEmpty,
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('upload-name')),
      '33 - סוגיה',
    );
  }

  Future<void> goToSummary(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('wizard-next')));
    await _until(
      tester,
      () => find.text('בדקו את פרטי ההעלאה').evaluate().isNotEmpty,
    );
  }
}

void main() {
  testWidgets(
    'window close finalizes deferred deletion before the caller logs out',
    (tester) async {
      final fixture = await _Fixture.create(tester);
      await fixture.chooseFileAndDestination(tester);
      await fixture.goToSummary(tester);
      await tester.tap(find.text('העלה ומחק קובץ מקור לחיסכון במקום'));
      await tester.tap(find.byKey(const ValueKey('wizard-next')));
      await _until(tester, () => find.text('בטל וערוך').evaluate().isNotEmpty);
      expect(fixture.source.existsSync(), isTrue);
      final guard = WindowActions.beforeWindowClose;
      expect(guard, isNotNull);
      final mayClose = await tester.runAsync(guard!);
      expect(mayClose, isTrue);
      expect(fixture.source.existsSync(), isFalse);
      expect(fixture.container.read(authStateProvider).isUser, isTrue);
      fixture.container.read(authStateProvider.notifier).logout();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 20));
      expect(WindowActions.beforeWindowClose, isNull);
      expect(
        File('${fixture.target.path}/33 - סוגיה.txt').existsSync(),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'scoped wizard preserves edits on Back, undo keeps source, close commits deletion',
    (tester) async {
      final fixture = await _Fixture.create(tester);
      expect(find.text('private.txt'), findsNothing);
      await _capture(tester, 'wizard-source');
      await fixture.chooseFileAndDestination(tester);
      await _capture(tester, 'wizard-details');
      await fixture.goToSummary(tester);
      await _capture(tester, 'wizard-summary');
      expect(find.text('33 - סוגיה.txt'), findsOneWidget);
      expect(find.textContaining('תיקיית הרב - 33'), findsNothing);
      await tester.tap(find.widgetWithText(OutlinedButton, 'חזור'));
      await tester.pump();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('upload-name')))
            .controller!
            .text,
        '33 - סוגיה',
      );
      await fixture.goToSummary(tester);
      await tester.tap(find.text('העלה ומחק קובץ מקור לחיסכון במקום'));
      await tester.tap(find.byKey(const ValueKey('wizard-next')));
      final published = File('${fixture.target.path}/33 - סוגיה.txt');
      await _until(tester, () => find.text('בטל וערוך').evaluate().isNotEmpty);
      await _capture(tester, 'wizard-undo');
      expect(published.existsSync(), isTrue);
      expect(
        fixture.source.existsSync(),
        isTrue,
        reason: 'deletion is deferred through the undo window',
      );
      await tester.tap(find.text('בטל וערוך'));
      await _until(
        tester,
        () => find.byKey(const ValueKey('upload-name')).evaluate().isNotEmpty,
      );
      expect(published.existsSync(), isFalse);
      expect(fixture.source.readAsStringSync(), 'תוכן שיעור מקורי');
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('upload-name')))
            .controller!
            .text,
        '33 - סוגיה',
      );
      await fixture.goToSummary(tester);
      await tester.tap(find.byKey(const ValueKey('wizard-next')));
      await _until(tester, () => find.text('בטל וערוך').evaluate().isNotEmpty);
      await tester.tap(find.byTooltip('סיים וסגור אפשרות עריכה'));
      await _until(tester, () => !fixture.source.existsSync());
      await _until(tester, () => find.text('בטל וערוך').evaluate().isEmpty);
      expect(published.readAsStringSync(), 'תוכן שיעור מקורי');
      expect(fixture.container.read(authStateProvider).isUser, isTrue);
      final transfers = await tester.runAsync(
        () => fixture.database.select(fixture.database.transfers).get(),
      );
      expect(
        transfers,
        hasLength(1),
        reason: 'undone upload is not logged as completed',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'revoked destination cannot be published from an already open summary',
    (tester) async {
      final fixture = await _Fixture.create(tester);
      await fixture.chooseFileAndDestination(tester);
      await fixture.goToSummary(tester);
      await fixture.database.setPermissionsForUser(fixture.userId, {});
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('wizard-next')));
      await _until(
        tester,
        () => find.textContaining('הרשאת היעד השתנתה').evaluate().isNotEmpty,
      );
      expect(
        File('${fixture.target.path}/33 - סוגיה.txt').existsSync(),
        isFalse,
      );
      expect(fixture.source.existsSync(), isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'management of one child never grants management of an upload-only root',
    (tester) async {
      final fixture = await _Fixture.create(tester, mixedPermissions: true);
      await fixture.chooseFileAndDestination(tester);
      expect(fixture.container.read(sessionAccessProvider)!.fullAccess, isTrue);
      expect(find.text('ניהול התיקייה והעתקה להתקן'), findsNothing);
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('תיקיית הרב / child').last);
      await tester.pumpAndSettle();
      expect(find.text('ניהול התיקייה והעתקה להתקן'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
