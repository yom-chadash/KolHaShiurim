import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/features/user_panel/widgets/audio_preview_panel.dart';
import 'package:kol_hashiurim/services/scoped_file_system.dart';
import 'package:kol_hashiurim/services/upload_service.dart';

import 'helpers/test_log_service.dart';

Future<void> _pumpUntil(WidgetTester tester, bool Function() ready) async {
  for (var i = 0; i < 100 && !ready(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(ready(), isTrue);
}

void main() {
  for (final deleteSource in [true, false]) {
    testWidgets(
      deleteSource
          ? 'preview release precedes publication and deferred source deletion'
          : 'preview release and committed upload preserve an unselected source',
      (tester) async {
        final directory = Directory.systemTemp.createTempSync(
          'preview-delete-',
        );
        final source = File('${directory.path}/source.wav')
          ..writeAsStringSync('original audio bytes');
        final destination = Directory('${directory.path}/destination')
          ..createSync();
        final logger = TestLogService();
        final release = Completer<void>();
        var releaseRequested = false;
        var loaded = false;
        UploadTransaction? receipt;
        final key = GlobalKey<AudioPreviewPanelState>();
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
          final args = call.arguments as Map;
          if (call.method == 'init') {
            final id = args['id'];
            mock('com.ryanheise.just_audio.events.$id', (_) async => null);
            mock('com.ryanheise.just_audio.data.$id', (_) async => null);
            mock('com.ryanheise.just_audio.methods.$id', (playerCall) async {
              if (playerCall.method == 'load') {
                loaded = true;
                ServicesBinding.instance.channelBuffers.push(
                  'com.ryanheise.just_audio.events.$id',
                  const StandardMethodCodec().encodeSuccessEnvelope({
                    'processingState': 3,
                    'updatePosition': 0,
                    'updateTime': DateTime.now().millisecondsSinceEpoch,
                    'bufferedPosition': 1000000,
                    'duration': 1000000,
                    'currentIndex': 0,
                  }),
                  (_) {},
                );
                return {'duration': 1000000};
              }
              return <String, Object?>{};
            });
          } else if (call.method == 'disposePlayer') {
            releaseRequested = true;
            await release.future;
          }
          return <String, Object?>{};
        });

        final container = ProviderContainer(
          overrides: [logServiceProvider.overrideWithValue(logger)],
        );
        addTearDown(() async {
          if (!release.isCompleted) release.complete();
          if (receipt != null) await tester.runAsync(() => receipt!.commit());
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump();
          container.dispose();
          for (final channel in channels) {
            messenger.setMockMethodCallHandler(channel, null);
          }
          directory.deleteSync(recursive: true);
        });

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Scaffold(
                body: Column(
                  children: [
                    AudioPreviewPanel(key: key, file: source),
                    FilledButton(
                      onPressed: () async {
                        // This is the same awaited boundary used when leaving the
                        // wizard's selection step and before any media mutation.
                        await key.currentState!.stop();
                        receipt = await UploadService().publish(
                          source: source,
                          sourceScope: ScopedFileSystem(
                            rootPath: directory.path,
                          ),
                          destinationScope: ScopedFileSystem(
                            rootPath: destination.path,
                          ),
                          destinationDirectory: destination.path,
                          fileName: 'published.wav',
                          deleteSourceOnCommit: deleteSource,
                        );
                      },
                      child: const Text('העלה'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await _pumpUntil(tester, () => loaded);
        await tester.tap(find.text('העלה'));
        await _pumpUntil(tester, () => releaseRequested);
        expect(receipt, isNull);
        expect(source.existsSync(), isTrue);
        release.complete();
        await _pumpUntil(tester, () => receipt != null);
        expect(receipt!.destination.readAsStringSync(), 'original audio bytes');
        expect(
          source.existsSync(),
          isTrue,
          reason: 'source must survive throughout the undo window',
        );
        await tester.runAsync(() => receipt!.commit());
        expect(source.existsSync(), !deleteSource);
        expect(receipt!.destination.existsSync(), isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
