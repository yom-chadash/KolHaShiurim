import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'atomic_file.dart';
import 'file_service.dart' show ProcessRunner;
import 'process_runner.dart';
import 'scoped_file_system.dart';

class MediaPreview {
  final File file;
  final Duration duration;
  final Directory? _temporaryDirectory;
  MediaPreview(this.file, this.duration, [this._temporaryDirectory]);

  Future<void> dispose() async {
    final temporary = _temporaryDirectory;
    if (temporary != null && await temporary.exists()) {
      await temporary.delete(recursive: true);
    }
  }
}

/// Media metadata and editing do not modify the recording itself.
/// FFmpeg/ffprobe are optional system dependencies, never downloaded at runtime.
class MediaService {
  final ProcessRunner _processRunner;
  final Duration processingTimeout;
  MediaService({
    ProcessRunner? processRunner,
    this.processingTimeout = const Duration(minutes: 15),
  }) : _processRunner = processRunner ?? runProcess;

  Future<ProcessResult> runFfmpeg(List<String> arguments) async {
    try {
      final result = await _processRunner('ffmpeg', [
        '-nostdin',
        '-hide_banner',
        '-loglevel',
        'error',
        ...arguments,
      ], timeout: processingTimeout);
      if (result.exitCode != 0) {
        final detail = '${result.stderr}';
        throw StateError(
          'עיבוד ההקלטה נכשל: ${detail.length > 1200 ? detail.substring(0, 1200) : detail}',
        );
      }
      return result;
    } on ProcessException {
      throw StateError('לעריכת שמע יש להתקין FFmpeg ולהוסיף אותו ל־PATH.');
    } on TimeoutException {
      throw StateError('עיבוד ההקלטה נמשך זמן רב מדי והופסק. המקור נשמר.');
    }
  }

  Future<Duration> duration(File source) async {
    if (['.wav', '.wave'].contains(p.extension(source.path).toLowerCase())) {
      final wave = await wavDuration(source);
      if (wave != null && wave > Duration.zero) return wave;
    }
    try {
      final result = await _processRunner('ffprobe', [
        '-v',
        'error',
        '-select_streams',
        'a:0',
        '-show_entries',
        'format=duration:stream=duration',
        '-of',
        'json',
        source.path,
      ], timeout: const Duration(seconds: 20));
      if (result.exitCode != 0) {
        throw const FormatException('לא ניתן לקרוא את אורך ההקלטה.');
      }
      final data = jsonDecode('${result.stdout}') as Map<String, dynamic>;
      final streams = data['streams'] as List<dynamic>? ?? [];
      final candidates = [
        for (final stream in streams)
          (stream as Map<String, dynamic>)['duration'],
        (data['format'] as Map<String, dynamic>?)?['duration'],
      ];
      for (final candidate in candidates) {
        final seconds = double.tryParse('$candidate');
        if (seconds != null && seconds.isFinite && seconds > 0) {
          return Duration(microseconds: (seconds * 1000000).round());
        }
      }
      throw const FormatException('לא זוהה אורך שמע תקין בקובץ.');
    } on ProcessException {
      throw StateError(
        'לא ניתן לקרוא את אורך ההקלטה. התקן FFmpeg עם ffprobe, או השתמש בקובץ WAV תקין.',
      );
    } on TimeoutException {
      throw StateError('קריאת פרטי ההקלטה ארכה זמן רב מדי.');
    }
  }

  /// Reads RIFF/RIFX WAV chunks without loading the recording into memory.
  /// PCM, IEEE float and WAVE_FORMAT_EXTENSIBLE use data byte count; compressed
  /// WAV uses fact sample frames when available, otherwise ffprobe is required.
  static Future<Duration?> wavDuration(File source) async {
    final input = await source.open();
    try {
      final length = await input.length();
      if (length < 12) return null;
      final header = await input.read(12);
      final riff = ascii.decode(header.sublist(0, 4), allowInvalid: true);
      if ((riff != 'RIFF' && riff != 'RIFX') ||
          ascii.decode(header.sublist(8, 12), allowInvalid: true) != 'WAVE') {
        return null;
      }
      final endian = riff == 'RIFX' ? Endian.big : Endian.little;
      int? format, sampleRate, byteRate, frameCount;
      var dataBytes = 0;
      var position = 12;
      for (var chunks = 0; position + 8 <= length && chunks < 10000; chunks++) {
        await input.setPosition(position);
        final chunk = await input.read(8);
        final id = ascii.decode(chunk.sublist(0, 4), allowInvalid: true);
        final size = ByteData.sublistView(chunk).getUint32(4, endian);
        if (size > length - position - 8) return null;
        if (id == 'fmt ' && size >= 16) {
          final bytes = ByteData.sublistView(
            await input.read(size > 40 ? 40 : size),
          );
          format = bytes.getUint16(0, endian);
          sampleRate = bytes.getUint32(4, endian);
          byteRate = bytes.getUint32(8, endian);
          if (format == 0xfffe && size >= 40) {
            format = bytes.getUint16(24, endian);
          }
        } else if (id == 'data') {
          dataBytes += size;
        } else if (id == 'fact' && size >= 4) {
          frameCount = ByteData.sublistView(
            await input.read(4),
          ).getUint32(0, endian);
        }
        position += 8 + size + (size.isOdd ? 1 : 0);
      }
      double? seconds;
      if ((format == 1 || format == 3) && byteRate != null && byteRate > 0) {
        seconds = dataBytes / byteRate;
      } else if (frameCount != null && sampleRate != null && sampleRate > 0) {
        seconds = frameCount / sampleRate;
      }
      if (seconds == null || seconds <= 0 || !seconds.isFinite) return null;
      return Duration(microseconds: (seconds * 1000000).round());
    } finally {
      await input.close();
    }
  }

  Future<MediaPreview> preparePreview(
    File source, {
    bool decoderFailed = false,
  }) async {
    final total = await duration(source);
    if (!decoderFailed) return MediaPreview(source, total);
    final temporary = await Directory.systemTemp.createTemp('kol-preview-');
    final output = File(p.join(temporary.path, 'preview.wav'));
    try {
      await runFfmpeg([
        '-i',
        source.path,
        '-map',
        '0:a:0',
        '-vn',
        '-c:a',
        'pcm_s16le',
        '-ac',
        '2',
        '-ar',
        '44100',
        '-n',
        output.path,
      ]);
      if (!await output.exists() || await output.length() == 0) {
        throw StateError('לא נוצר קובץ שמע לתצוגה מקדימה.');
      }
      return MediaPreview(output, total, temporary);
    } catch (_) {
      await temporary.delete(recursive: true);
      rethrow;
    }
  }

  Future<File> trimCopy({
    required File source,
    required ScopedFileSystem sourceScope,
    required Duration removeStart,
    required Duration removeEnd,
  }) async {
    await sourceScope.file(source.path);
    if (removeStart.isNegative || removeEnd.isNegative) {
      throw const FormatException('משך החיתוך אינו יכול להיות שלילי.');
    }
    if (removeStart == Duration.zero && removeEnd == Duration.zero) {
      return source;
    }
    final total = await duration(source);
    final remaining = total - removeStart - removeEnd;
    if (remaining <= Duration.zero) {
      throw const FormatException('החיתוך חייב להשאיר חלק מההקלטה.');
    }
    final originalStat = await source.stat();
    var extension = p.extension(source.path).toLowerCase();
    const encoders = {
      '.mp3': 'libmp3lame',
      '.wav': 'pcm_s16le',
      '.wave': 'pcm_s16le',
      '.m4a': 'aac',
      '.flac': 'flac',
      '.ogg': 'libvorbis',
      '.opus': 'libopus',
      '.wma': 'wmav2',
      '.aiff': 'pcm_s16be',
      '.aif': 'pcm_s16be',
      '.aac': 'aac',
    };
    if (!encoders.containsKey(extension)) extension = '.wav';
    final parent = p.dirname(source.path);
    await sourceScope.resolvePath(parent);
    final temporary = await Directory(parent).createTemp('.kol-trim-');
    final staged = File(p.join(temporary.path, 'trimmed$extension'));
    try {
      await runFfmpeg([
        '-i',
        source.path,
        '-ss',
        _seconds(removeStart),
        '-t',
        _seconds(remaining),
        '-map',
        '0:a:0',
        '-vn',
        '-c:a',
        encoders[extension]!,
        '-n',
        staged.path,
      ]);
      if (!await staged.exists() || await staged.length() == 0) {
        throw StateError('החיתוך לא יצר הקלטה. המקור נשמר.');
      }
      await sourceScope.file(source.path);
      final after = await source.stat();
      if (after.size != originalStat.size ||
          after.modified != originalStat.modified) {
        throw StateError('קובץ המקור השתנה במהלך החיתוך. נסה שוב.');
      }
      final stem = '${p.basenameWithoutExtension(source.path)} -חתוך';
      var suffix = 0;
      while (suffix < 10000) {
        final name = '$stem${suffix == 0 ? '' : ' ($suffix)'}$extension';
        final target = sourceScope.childPath(parent, name);
        await sourceScope.resolvePath(target, mustExist: false);
        if (await FileSystemEntity.type(target, followLinks: false) !=
            FileSystemEntityType.notFound) {
          suffix++;
          continue;
        }
        await moveWithoutReplacing(staged.path, target);
        return File(target);
      }
      throw StateError('לא נמצא שם פנוי לעותק החתוך.');
    } finally {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    }
  }

  static String _seconds(Duration value) =>
      (value.inMicroseconds / 1000000).toStringAsFixed(6);
}
