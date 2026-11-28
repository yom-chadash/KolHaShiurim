import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/services/media_service.dart';
import 'package:kol_hashiurim/services/scoped_file_system.dart';
import 'package:path/path.dart' as p;

import 'helpers/wav_fixture.dart';

void main() {
  late Directory directory;
  late File source;
  late ScopedFileSystem scope;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('kol-media-');
    source = await File(p.join(directory.path, 'שיעור.wav'))
        .writeAsBytes(pcmWav(oddMetadata: true));
    scope = ScopedFileSystem(rootPath: directory.path);
  });
  tearDown(() async => directory.delete(recursive: true));

  test(
    'WAV duration works without ffprobe and handles padded metadata chunks',
    () async {
      final service = MediaService(
        processRunner: (_, __, {timeout}) async =>
            throw StateError('Must not launch ffprobe'),
      );
      expect(await service.duration(source), const Duration(seconds: 2));
      final preview = await service.preparePreview(source);
      expect(preview.file.path, source.path);
      expect(preview.duration, const Duration(seconds: 2));
      await preview.dispose();
      expect(await source.exists(), isTrue);
    },
  );

  test('broken decoder gets PCM WAV preview and temporary cleanup', () async {
    final service = MediaService(
      processRunner: (_, arguments, {timeout}) async {
        expect(arguments, containsAll(['pcm_s16le', '-n']));
        await File(arguments.last).writeAsBytes(pcmWav());
        return ProcessResult(1, 0, '', '');
      },
    );
    final preview = await service.preparePreview(source, decoderFailed: true);
    expect(preview.file.path, isNot(source.path));
    expect(await preview.file.exists(), isTrue);
    await preview.dispose();
    expect(await preview.file.exists(), isFalse);
    expect(await source.exists(), isTrue);
  });

  test(
    'trim rejects negative or whole recording cuts before running FFmpeg',
    () async {
      final service = MediaService(
        processRunner: (_, __, {timeout}) async =>
            throw StateError('Must not run'),
      );
      await expectLater(
        service.trimCopy(
          source: source,
          sourceScope: scope,
          removeStart: const Duration(seconds: 1),
          removeEnd: const Duration(seconds: 1),
        ),
        throwsFormatException,
      );
      await expectLater(
        service.trimCopy(
          source: source,
          sourceScope: scope,
          removeStart: const Duration(seconds: -1),
          removeEnd: Duration.zero,
        ),
        throwsFormatException,
      );
      expect(await source.readAsBytes(), pcmWav(oddMetadata: true));
    },
  );

  test('trim creates unique sibling copies and preserves recording', () async {
    final service = MediaService(
      processRunner: (_, arguments, {timeout}) async {
        expect(
          arguments,
          containsAllInOrder(['-ss', '0.500000', '-t', '1.250000']),
        );
        await File(arguments.last).writeAsBytes(pcmWav(seconds: 1.25));
        return ProcessResult(1, 0, '', '');
      },
    );
    final first = await service.trimCopy(
      source: source,
      sourceScope: scope,
      removeStart: const Duration(milliseconds: 500),
      removeEnd: const Duration(milliseconds: 250),
    );
    final second = await service.trimCopy(
      source: source,
      sourceScope: scope,
      removeStart: const Duration(milliseconds: 500),
      removeEnd: const Duration(milliseconds: 250),
    );
    expect(p.dirname(first.path), directory.path);
    expect(p.basename(first.path), 'שיעור -חתוך.wav');
    expect(p.basename(second.path), 'שיעור -חתוך (1).wav');
    expect(
      await MediaService.wavDuration(first),
      const Duration(milliseconds: 1250),
    );
    expect(await source.readAsBytes(), pcmWav(oddMetadata: true));
    expect((await directory.list().toList()).length, 3);
  });

  test('processing timeout leaves source and removes staging data', () async {
    final service = MediaService(
      processRunner: (_, arguments, {timeout}) async {
        await File(arguments.last).writeAsString('partial');
        throw TimeoutException('timeout');
      },
    );
    await expectLater(
      service.trimCopy(
        source: source,
        sourceScope: scope,
        removeStart: const Duration(milliseconds: 500),
        removeEnd: Duration.zero,
      ),
      throwsStateError,
    );
    expect((await directory.list().toList()).map((e) => e.path), [source.path]);
    expect(await source.readAsBytes(), pcmWav(oddMetadata: true));
  });

  test(
    'real FFmpeg trims PCM WAV to the requested duration',
    () async {
      final service = MediaService();
      final trimmed = await service.trimCopy(
        source: source,
        sourceScope: scope,
        removeStart: const Duration(milliseconds: 500),
        removeEnd: const Duration(milliseconds: 250),
      );
      expect(
        await service.duration(trimmed),
        const Duration(milliseconds: 1250),
      );
      expect(await service.duration(source), const Duration(seconds: 2));
    },
    skip: !File('/usr/bin/ffmpeg').existsSync()
        ? 'Requires system FFmpeg (Linux integration check).'
        : false,
  );
}
