import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/services/atomic_file.dart';
import 'package:kol_hashiurim/services/scoped_file_system.dart';
import 'package:kol_hashiurim/services/upload_service.dart';
import 'package:path/path.dart' as p;

import 'helpers/wav_fixture.dart';

void main() {
  late Directory temporary, device, library;
  late File source;
  late ScopedFileSystem deviceScope, libraryScope;
  final receipts = <UploadTransaction>[];
  setUp(() async {
    temporary = await Directory.systemTemp.createTemp('kol-upload-test-');
    device = await Directory(p.join(temporary.path, 'usb')).create();
    library = await Directory(p.join(temporary.path, 'library')).create();
    source = await File(
      p.join(device.path, 'source.mp3'),
    ).writeAsString('unchanged audio data');
    deviceScope = ScopedFileSystem(rootPath: device.path);
    libraryScope = ScopedFileSystem(rootPath: library.path);
  });
  tearDown(() async {
    for (final receipt in receipts) {
      try {
        await receipt.commit();
      } catch (_) {}
    }
    receipts.clear();
    await temporary.delete(recursive: true);
  });

  Future<UploadTransaction> publish({
    bool deleteSource = false,
    Duration window = const Duration(seconds: 20),
    UploadService? service,
    bool convert = false,
    File? original,
  }) async {
    final receipt = await (service ?? UploadService()).publish(
      source: source,
      sourceScope: deviceScope,
      destinationScope: libraryScope,
      destinationDirectory: library.path,
      fileName: 'lesson.mp3',
      deleteSourceOnCommit: deleteSource,
      undoWindow: window,
      convertToMp3: convert,
      originalSource: original,
    );
    receipts.add(receipt);
    return receipt;
  }

  test(
    'successful upload is reversible and source is retained until commit',
    () async {
      final receipt = await publish(deleteSource: true);
      expect(await receipt.destination.readAsString(), 'unchanged audio data');
      expect(await source.exists(), isTrue);
      expect(receipt.canUndo, isTrue);
      expect(
        receipt.deadline.difference(DateTime.now()).inSeconds,
        inInclusiveRange(18, 20),
      );
      await receipt.undo();
      await receipt.completion;
      await receipt.undo();
      expect(receipt.wasUndone, isTrue);
      expect(receipt.isCommitted, isFalse);
      expect(await source.exists(), isTrue);
      expect(await receipt.destination.exists(), isFalse);
    },
  );

  test(
    'explicit commit deletes only unchanged original after successful publication',
    () async {
      final receipt = await publish(deleteSource: true);
      await receipt.commit();
      await receipt.completion;
      await receipt.commit();
      expect(receipt.isCommitted, isTrue);
      expect(receipt.canUndo, isFalse);
      expect(await source.exists(), isFalse);
      expect(await receipt.destination.exists(), isTrue);
      await expectLater(receipt.undo(), throwsStateError);
    },
  );

  test('deadline auto commits; upload-only mode keeps original', () async {
    final receipt = await publish(window: const Duration(milliseconds: 10));
    await receipt.completion.timeout(const Duration(seconds: 2));
    expect(receipt.isCommitted, isTrue);
    expect(await source.exists(), isTrue);
    expect(await receipt.destination.exists(), isTrue);
  });

  test(
    'concurrent commits wait for the same deletion and completion',
    () async {
      var blockCleanup = false;
      final entered = Completer<void>();
      final release = Completer<void>();
      final receipt = await UploadService().publish(
        source: source,
        sourceScope: deviceScope,
        destinationScope: libraryScope,
        destinationDirectory: library.path,
        fileName: 'lesson.mp3',
        deleteSourceOnCommit: true,
        authorize: () async {
          if (blockCleanup) {
            if (!entered.isCompleted) entered.complete();
            await release.future;
          }
        },
      );
      receipts.add(receipt);
      blockCleanup = true;
      final first = receipt.commit();
      await entered.future;
      var secondFinished = false;
      final second = receipt.commit().then((_) => secondFinished = true);
      await Future<void>.delayed(Duration.zero);
      expect(secondFinished, isFalse);
      expect(await source.exists(), isTrue);
      release.complete();
      await Future.wait([first, second]);
      expect(await source.exists(), isFalse);
    },
  );

  test('concurrent undo calls are idempotent and preserve original', () async {
    final receipt = await publish(deleteSource: true);
    await Future.wait([receipt.undo(), receipt.undo()]);
    expect(receipt.wasUndone, isTrue);
    expect(await source.exists(), isTrue);
    expect(await receipt.destination.exists(), isFalse);
  });

  test('conflict never overwrites destination or deletes source', () async {
    final existing = await File(
      p.join(library.path, 'lesson.mp3'),
    ).writeAsString('first recording');
    await expectLater(
      publish(deleteSource: true),
      throwsA(isA<FileSystemException>()),
    );
    expect(await existing.readAsString(), 'first recording');
    expect(await source.exists(), isTrue);
    expect((await library.list().toList()).map((e) => e.path), [existing.path]);
  });

  test(
    'native no-replace publication resolves racing writers without overwrite',
    () async {
      final a = await File(
        p.join(library.path, 'a.stage'),
      ).writeAsString('one');
      final b = await File(
        p.join(library.path, 'b.stage'),
      ).writeAsString('two');
      final target = p.join(library.path, 'winner.mp3');
      final results = await Future.wait(
        [a, b].map((file) async {
          try {
            await moveWithoutReplacing(file.path, target);
            return true;
          } on FileSystemException {
            return false;
          }
        }),
      );
      expect(results.where((value) => value).length, 1);
      expect(await File(target).readAsString(), anyOf('one', 'two'));
      expect(
        [await a.exists(), await b.exists()].where((value) => value).length,
        1,
      );
    },
  );

  test(
    'changed original is preserved and reported as cleanup failure',
    () async {
      final receipt = await publish(deleteSource: true);
      final previousModified = (await source.stat()).modified;
      await source.writeAsString('replacement contents');
      await source.setLastModified(previousModified);
      await expectLater(receipt.commit(), throwsStateError);
      await expectLater(receipt.completion, throwsStateError);
      expect(receipt.isCommitted, isTrue);
      expect(await source.readAsString(), 'replacement contents');
      expect(await receipt.destination.readAsString(), 'unchanged audio data');
    },
  );

  test(
    'modified publication is never removed by undo or followed by source deletion',
    () async {
      final receipt = await publish(deleteSource: true);
      await receipt.destination.writeAsString('later recording');
      await expectLater(receipt.undo(), throwsStateError);
      await expectLater(receipt.completion, throwsStateError);
      expect(await receipt.destination.readAsString(), 'later recording');
      expect(await source.exists(), isTrue);
    },
  );

  test('missing publication prevents deletion of the original', () async {
    final receipt = await publish(deleteSource: true);
    await receipt.destination.delete();
    await expectLater(receipt.commit(), throwsA(isA<FileSystemException>()));
    expect(await source.exists(), isTrue);
  });

  test(
    'trim upload deletion applies to the explicitly bound original',
    () async {
      final original = source;
      source = await File(
        p.join(device.path, 'source -חתוך.mp3'),
      ).writeAsString('trimmed data');
      final receipt = await publish(deleteSource: true, original: original);
      await receipt.commit();
      expect(await original.exists(), isFalse);
      expect(await source.exists(), isTrue);
      expect(await receipt.destination.readAsString(), 'trimmed data');
    },
  );

  test(
    'failed conversion never publishes partial output and preserves source',
    () async {
      final service = UploadService(
        processRunner: (_, arguments, {timeout}) async {
          await File(arguments.last).writeAsString('partial output');
          return ProcessResult(1, 1, '', 'decoder failed');
        },
      );
      await expectLater(
        publish(deleteSource: true, service: service, convert: true),
        throwsStateError,
      );
      expect(await library.list().toList(), isEmpty);
      expect(await source.readAsString(), 'unchanged audio data');
    },
  );

  test(
    'conversion success is atomic and source deletion remains deferred',
    () async {
      final service = UploadService(
        processRunner: (_, arguments, {timeout}) async {
          expect(arguments, containsAll(['-n', 'libmp3lame', '128k']));
          expect(
            await File(p.join(library.path, 'lesson.mp3')).exists(),
            isFalse,
          );
          await File(arguments.last).writeAsString('converted recording');
          return ProcessResult(1, 0, '', '');
        },
      );
      final receipt = await publish(
        deleteSource: true,
        service: service,
        convert: true,
      );
      expect(await source.exists(), isTrue);
      expect(await receipt.destination.readAsString(), 'converted recording');
      await receipt.commit();
      expect(await source.exists(), isFalse);
    },
  );

  test(
    'revocation during conversion prevents publication and deletion',
    () async {
      var authorized = true;
      final service = UploadService(
        processRunner: (_, arguments, {timeout}) async {
          await File(arguments.last).writeAsString('converted recording');
          authorized = false;
          return ProcessResult(1, 0, '', '');
        },
      );
      await expectLater(
        service.publish(
          source: source,
          sourceScope: deviceScope,
          destinationScope: libraryScope,
          destinationDirectory: library.path,
          fileName: 'lesson.mp3',
          convertToMp3: true,
          deleteSourceOnCommit: true,
          authorize: () async {
            if (!authorized) throw StateError('Account suspended');
          },
        ),
        throwsStateError,
      );
      expect(await library.list().toList(), isEmpty);
      expect(await source.exists(), isTrue);
    },
  );

  test(
    'real FFmpeg converts a .part staging output to a complete MP3',
    () async {
      source = await File(
        p.join(device.path, 'source.wav'),
      ).writeAsBytes(pcmWav());
      final receipt = await publish(convert: true);
      await receipt.commit();
      expect(p.extension(receipt.destination.path), '.mp3');
      expect(await receipt.destination.length(), greaterThan(100));
      final probe = await Process.run('ffprobe', [
        '-v',
        'error',
        '-select_streams',
        'a:0',
        '-show_entries',
        'stream=codec_name',
        '-of',
        'default=noprint_wrappers=1:nokey=1',
        receipt.destination.path,
      ]);
      expect(probe.exitCode, 0);
      expect('${probe.stdout}'.trim(), 'mp3');
      expect(await source.exists(), isTrue);
    },
    skip: !File('/usr/bin/ffmpeg').existsSync()
        ? 'Requires system FFmpeg (Linux integration check).'
        : false,
  );

  test('destination link substitution is rejected before cleanup', () async {
    final receipt = await publish(deleteSource: true);
    final moved = await library.rename(
      p.join(temporary.path, 'original-library'),
    );
    final outside = await Directory(p.join(temporary.path, 'other')).create();
    final outsideFile = await File(
      p.join(outside.path, 'lesson.mp3'),
    ).writeAsString('do not delete');
    await Link(library.path).create(outside.path);
    await expectLater(receipt.commit(), throwsA(isA<FileSystemException>()));
    expect(await source.exists(), isTrue);
    expect(await outsideFile.readAsString(), 'do not delete');
    expect(await File(p.join(moved.path, 'lesson.mp3')).exists(), isTrue);
  }, skip: Platform.isWindows);
}
