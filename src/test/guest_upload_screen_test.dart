import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/features/user_panel/providers/user_panel_providers.dart';
import 'package:kol_hashiurim/features/waiting_room/guest_upload_screen.dart';
import 'package:kol_hashiurim/features/waiting_room/guest_upload_validation.dart';
import 'package:kol_hashiurim/features/waiting_room/providers.dart';
import 'package:kol_hashiurim/models/device_info.dart';
import 'package:kol_hashiurim/services/device_service.dart';
import 'package:kol_hashiurim/services/media_service.dart';
import 'package:kol_hashiurim/services/private_paths.dart';
import 'package:kol_hashiurim/services/scoped_file_system.dart';

import 'helpers/test_log_service.dart';

class _TrackingMedia extends MediaService {
  int trims = 0;
  @override
  Future<File> trimCopy({
    required File source,
    required ScopedFileSystem sourceScope,
    required Duration removeStart,
    required Duration removeEnd,
  }) async {
    trims++;
    throw StateError(
      'A newly selected document must not inherit audio trimming',
    );
  }
}

Future<void> _until(WidgetTester tester, bool Function() ready) async {
  for (var i = 0; i < 200 && !ready(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(ready(), isTrue);
}

void main() {
  test(
    'guest device validator rejects replacement at the same mount',
    () async {
      var connected = [
        ConnectedDeviceInfo(mountPath: '/media/usb', serialNumber: '1234-ABCD'),
      ];
      final devices = DeviceService(
        TestLogService(),
        scanDevices: () async => connected,
      );
      addTearDown(devices.dispose);
      final validate = captureGuestDeviceValidation(
        devices,
        ConnectedDeviceInfo(mountPath: '/media/usb', serialNumber: '1234abcd'),
      );
      await validate();
      connected = [
        ConnectedDeviceInfo(mountPath: '/media/usb', serialNumber: 'FFFF-EEEE'),
      ];
      await expectLater(validate(), throwsStateError);
      connected = [
        ConnectedDeviceInfo(
          mountPath: '/media/other',
          serialNumber: '1234-ABCD',
        ),
      ];
      await expectLater(validate(), throwsStateError);
    },
  );

  testWidgets(
    'new guest selections clear trim values and document submission never trims',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      final directory = Directory.systemTemp.createTempSync('guest-wizard-');
      final usb = Directory('${directory.path}/usb')..createSync();
      final target = Directory('${directory.path}/public')..createSync();
      final staging = Directory('${directory.path}/private');
      File('${usb.path}/recording.wav').writeAsStringSync('first audio');
      File('${usb.path}/second.wav').writeAsStringSync('second audio');
      final document = File('${usb.path}/document.txt')
        ..writeAsStringSync('original document');
      File('${target.path}/17 - שיעור.txt').writeAsStringSync('existing');
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      await database.updateSecuritySettings(
        SecuritySettingsCompanion(
          waitingRoomEnabled: const Value(true),
          waitingRoomRootPath: Value(target.path),
          allowDocuments: const Value(true),
        ),
      );
      final media = _TrackingMedia();
      final logger = TestLogService();
      final drive = ConnectedDeviceInfo(
        mountPath: usb.path,
        serialNumber: '1234-ABCD',
      );
      final devices = DeviceService(logger, scanDevices: () async => [drive]);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final channels = <MethodChannel>[];
      void mock(String name, Future<Object?> Function(MethodCall) handler) {
        final channel = MethodChannel(name);
        channels.add(channel);
        messenger.setMockMethodCallHandler(channel, handler);
      }

      mock('com.ryanheise.audio_session', (_) async => null);
      mock('com.ryanheise.just_audio.methods', (call) async {
        if (call.method == 'init') {
          final id = (call.arguments as Map)['id'];
          mock('com.ryanheise.just_audio.events.$id', (_) async => null);
          mock('com.ryanheise.just_audio.data.$id', (_) async => null);
          mock('com.ryanheise.just_audio.methods.$id', (playerCall) async {
            if (playerCall.method == 'load') {
              ServicesBinding.instance.channelBuffers.push(
                'com.ryanheise.just_audio.events.$id',
                const StandardMethodCodec().encodeSuccessEnvelope({
                  'processingState': 3,
                  'updatePosition': 0,
                  'updateTime': DateTime.now().millisecondsSinceEpoch,
                  'bufferedPosition': 600000000,
                  'duration': 600000000,
                  'currentIndex': 0,
                }),
                (_) {},
              );
              return {'duration': 600000000};
            }
            return <String, Object?>{};
          });
        }
        return <String, Object?>{};
      });
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(database),
          logServiceProvider.overrideWithValue(logger),
          deviceServiceProvider.overrideWithValue(devices),
          mediaServiceProvider.overrideWithValue(media),
          privatePathsGuardProvider.overrideWithValue(
            PrivatePathsGuard(stagingDirectory: () async => staging),
          ),
          pendingStagingDirectoryProvider.overrideWith((_) async => staging),
        ],
      );
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        devices.dispose();
        await tester.pump(const Duration(milliseconds: 20));
        await tester.runAsync(database.close);
        for (final channel in channels) {
          messenger.setMockMethodCallHandler(channel, null);
        }
        directory.deleteSync(recursive: true);
        await tester.binding.setSurfaceSize(null);
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: GuestUploadScreen(),
            ),
          ),
        ),
      );
      await _until(
        tester,
        () => find.text('סרוק התקנים חיצוניים').evaluate().isNotEmpty,
      );
      await tester.tap(find.text('סרוק התקנים חיצוניים'));
      await _until(
        tester,
        () => find.text('recording.wav').evaluate().isNotEmpty,
      );

      Future<void> choose(String file) async {
        await tester.tap(find.text(file));
        await _until(
          tester,
          () =>
              find.widgetWithText(ListTile, file).evaluate().isNotEmpty &&
              tester
                  .widget<ListTile>(find.widgetWithText(ListTile, file).first)
                  .selected,
        );
        await tester.tap(find.byKey(const ValueKey('guest-next')));
        await _until(
          tester,
          () => find
              .byKey(const ValueKey('guest-upload-name'))
              .evaluate()
              .isNotEmpty,
        );
      }

      await choose('recording.wav');
      await tester.enterText(
        find.byKey(const ValueKey('guest-trim-start')),
        '1:30',
      );
      await tester.enterText(
        find.byKey(const ValueKey('guest-trim-end')),
        '0:10',
      );
      await tester.tap(find.widgetWithText(OutlinedButton, 'חזור'));
      await _until(tester, () => find.text('second.wav').evaluate().isNotEmpty);
      await choose('second.wav');
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('guest-trim-start')))
            .controller!
            .text,
        isEmpty,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('guest-trim-end')))
            .controller!
            .text,
        isEmpty,
      );
      await tester.enterText(
        find.byKey(const ValueKey('guest-trim-start')),
        '9999',
      );
      await tester.tap(find.widgetWithText(OutlinedButton, 'חזור'));
      await _until(
        tester,
        () => find.text('document.txt').evaluate().isNotEmpty,
      );
      await choose('document.txt');
      expect(find.byKey(const ValueKey('guest-trim-start')), findsNothing);
      await tester.tap(find.text('מספר שיעור הבא'));
      await _until(
        tester,
        () => tester
            .widget<TextField>(find.byKey(const ValueKey('guest-upload-name')))
            .controller!
            .text
            .contains('18'),
      );
      await tester.enterText(
        find.byKey(const ValueKey('guest-upload-name')),
        'מסמך לבדיקה',
      );
      await tester.tap(find.byKey(const ValueKey('guest-next')));
      await _until(
        tester,
        () => find.text('שלח לאחראי לאישור').evaluate().isNotEmpty,
      );
      await tester.tap(find.byKey(const ValueKey('guest-next')));
      await _until(
        tester,
        () => find.textContaining('הבקשה נשלחה לאחראי').evaluate().isNotEmpty,
      );
      final rows = await tester.runAsync(
        () => database.select(database.pendingUploads).get(),
      );
      expect(rows, hasLength(1));
      expect(rows!.single.fileName, 'מסמך לבדיקה.txt');
      expect(
        File(rows.single.stagingPath).readAsStringSync(),
        'original document',
      );
      expect(document.existsSync(), isTrue);
      expect(media.trims, 0);
      expect(tester.takeException(), isNull);
    },
  );
}
