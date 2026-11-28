import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'atomic_file.dart';
import 'file_service.dart' show ProcessRunner;
import 'media_service.dart';
import 'scoped_file_system.dart';

class _FileSnapshot {
  final FileStat stat;
  final Digest digest;
  _FileSnapshot(this.stat, this.digest);

  static Future<_FileSnapshot> capture(File file) async {
    final before = await file.stat();
    final hash = await sha256.bind(file.openRead()).first;
    final after = await file.stat();
    if (!_sameStat(before, after)) {
      throw StateError('הקובץ השתנה בזמן הקריאה. יש לנסות שוב.');
    }
    return _FileSnapshot(after, hash);
  }

  static bool _sameStat(FileStat a, FileStat b) =>
      a.type == FileSystemEntityType.file &&
      b.type == a.type &&
      a.size == b.size &&
      a.modified == b.modified &&
      a.changed == b.changed;

  Future<bool> matches(File file) async {
    if (!_sameStat(stat, await file.stat())) return false;
    final current = await capture(file);
    return digest == current.digest && _sameStat(stat, current.stat);
  }
}

/// A successful publication remains reversible until its deadline. Source
/// deletion is delayed until commit and requires the unchanged original bytes.
class UploadTransaction {
  final File destination;
  final DateTime deadline;
  final File _originalSource;
  final ScopedFileSystem _sourceScope;
  final ScopedFileSystem _destinationScope;
  final _FileSnapshot _originalSnapshot;
  final _FileSnapshot _destinationSnapshot;
  final bool _deleteSourceOnCommit;
  final Future<void> Function()? _authorize;
  final Completer<void> _completion = Completer<void>();
  Timer? _timer;
  bool _busy = false;
  bool _wasUndone = false;
  bool _isCommitted = false;
  bool _finished = false;

  UploadTransaction._({
    required this.destination,
    required this.deadline,
    required File originalSource,
    required ScopedFileSystem sourceScope,
    required ScopedFileSystem destinationScope,
    required _FileSnapshot originalSnapshot,
    required _FileSnapshot destinationSnapshot,
    required bool deleteSourceOnCommit,
    Future<void> Function()? authorize,
  }) : _originalSource = originalSource,
       _sourceScope = sourceScope,
       _destinationScope = destinationScope,
       _originalSnapshot = originalSnapshot,
       _destinationSnapshot = destinationSnapshot,
       _deleteSourceOnCommit = deleteSourceOnCommit,
       _authorize = authorize {
    // Suppress unhandled timer errors when the owning window has been closed;
    // consumers can still await completion and receive the original failure.
    _completion.future.ignore();
    final delay = deadline.difference(DateTime.now());
    _timer = Timer(delay.isNegative ? Duration.zero : delay, () {
      commit().ignore();
    });
  }

  bool get canUndo => !_busy && !_finished && DateTime.now().isBefore(deadline);
  bool get wasUndone => _wasUndone;
  bool get isCommitted => _isCommitted;
  Future<void> get completion => _completion.future;

  Future<void> undo() async {
    if (_busy) await _completion.future;
    if (_wasUndone) return;
    if (!canUndo) throw StateError('חלון הזמן לביטול ההעלאה הסתיים.');
    _busy = true;
    _timer?.cancel();
    try {
      await _destinationScope.resolvePath(destination.path);
      if (!await _destinationSnapshot.matches(destination)) {
        throw StateError('הקובץ שפורסם השתנה. הביטול לא מחק אותו.');
      }
      await destination.delete();
      _wasUndone = true;
      _finished = true;
      _completion.complete();
    } catch (error, stack) {
      // A modified or disconnected destination must never cause deletion of
      // the source. The receipt ends here and callers receive the exact error.
      _finished = true;
      _completion.completeError(error, stack);
      rethrow;
    } finally {
      _busy = false;
    }
  }

  Future<void> commit() async {
    if (_finished || _busy) return _completion.future;
    _busy = true;
    _timer?.cancel();
    // Publication succeeded already. Even when source cleanup fails, the UI
    // must report a cleanup warning rather than claiming the upload failed.
    _isCommitted = true;
    try {
      if (_deleteSourceOnCommit) {
        await _authorize?.call();
        await _destinationScope.resolvePath(destination.path);
        if (!await _destinationSnapshot.matches(destination)) {
          throw StateError('קובץ היעד השתנה או אינו זמין. המקור לא נמחק.');
        }
        await _sourceScope.file(_originalSource.path);
        if (!await _originalSnapshot.matches(_originalSource)) {
          throw StateError('קובץ המקור השתנה מאז ההעלאה ולכן לא נמחק.');
        }
        // Revalidate the path after the potentially long checksum operation.
        await _authorize?.call();
        await _sourceScope.file(_originalSource.path);
        await _originalSource.delete();
      }
      _finished = true;
      _completion.complete();
    } catch (error, stack) {
      _finished = true;
      _completion.completeError(error, stack);
      rethrow;
    } finally {
      _busy = false;
    }
  }
}

class UploadService {
  final MediaService _media;
  UploadService({ProcessRunner? processRunner})
    : _media = MediaService(processRunner: processRunner);

  Future<UploadTransaction> publish({
    required File source,
    required ScopedFileSystem sourceScope,
    required ScopedFileSystem destinationScope,
    required String destinationDirectory,
    required String fileName,
    File? originalSource,
    bool deleteSourceOnCommit = false,
    Duration undoWindow = const Duration(seconds: 20),
    bool convertToMp3 = false,
    int mp3Bitrate = 128,
    Future<void> Function()? authorize,
  }) async {
    if (undoWindow.isNegative) {
      throw ArgumentError.value(undoWindow, 'undoWindow');
    }
    await authorize?.call();
    ScopedFileSystem.validateName(fileName);
    await sourceScope.file(source.path);
    final original = await sourceScope.file((originalSource ?? source).path);
    final directory = await destinationScope.resolvePath(destinationDirectory);
    if (!await Directory(directory).exists()) {
      throw FileSystemException('יעד ההעלאה אינו תיקייה.', directory);
    }
    if (convertToMp3) {
      if (!ScopedFileSystem.audioExtensions.contains(
        p.extension(source.path).toLowerCase(),
      )) {
        throw const FormatException('אי אפשר להמיר מסמך לקובץ שמע.');
      }
      if (![32, 48, 64, 96, 128, 160, 192, 256, 320].contains(mp3Bitrate)) {
        throw const FormatException('קצב הסיביות אינו נתמך.');
      }
      fileName = '${p.basenameWithoutExtension(fileName)}.mp3';
    }
    final destinationPath = destinationScope.childPath(directory, fileName);
    await destinationScope.resolvePath(destinationPath, mustExist: false);
    if (!destinationScope.isAllowedFile(destinationPath)) {
      throw const FormatException('סוג הקובץ אינו מורשה ביעד.');
    }
    if (await FileSystemEntity.type(destinationPath, followLinks: false) !=
        FileSystemEntityType.notFound) {
      throw FileSystemException(
        'כבר קיים קובץ בשם זה. בחר שם אחר.',
        destinationPath,
      );
    }
    final originalSnapshot = await _FileSnapshot.capture(original);
    final sourceSnapshot = p.equals(source.path, original.path)
        ? originalSnapshot
        : await _FileSnapshot.capture(source);
    if (sourceSnapshot.stat.size == 0) {
      throw const FormatException('אי אפשר להעלות קובץ ריק.');
    }
    await destinationScope.resolvePath(directory);
    final temporary = await Directory(directory).createTemp('.kol-upload-');
    // A partial file has no playable extension, including to other catalog
    // scanners that might recursively enumerate this directory during a copy.
    final staged = File(p.join(temporary.path, '$fileName.part'));
    try {
      if (convertToMp3) {
        await _media.runFfmpeg([
          '-i',
          source.path,
          '-map',
          '0:a:0',
          '-vn',
          '-c:a',
          'libmp3lame',
          '-b:a',
          '${mp3Bitrate}k',
          '-f',
          'mp3',
          '-n',
          staged.path,
        ]);
      } else {
        final output = staged.openWrite();
        try {
          await output.addStream(source.openRead());
          await output.flush();
        } finally {
          await output.close();
        }
      }
      if (!await staged.exists() || await staged.length() == 0) {
        throw StateError('לא נוצר קובץ תקין. המקור נשמר.');
      }
      await sourceScope.file(source.path);
      if (!await sourceSnapshot.matches(source)) {
        throw StateError('המקור השתנה במהלך ההעלאה. לא פורסם קובץ.');
      }
      final stagedHash = await sha256.bind(staged.openRead()).first;
      if (!convertToMp3 && stagedHash != sourceSnapshot.digest) {
        throw StateError('אימות העתקת הקובץ נכשל. המקור נשמר.');
      }
      await authorize?.call();
      await destinationScope.resolvePath(destinationPath, mustExist: false);
      await moveWithoutReplacing(staged.path, destinationPath);
      final destination = File(destinationPath);
      final publishedSnapshot = _FileSnapshot(
        await destination.stat(),
        stagedHash,
      );
      return UploadTransaction._(
        destination: destination,
        deadline: DateTime.now().add(undoWindow),
        originalSource: original,
        sourceScope: sourceScope,
        destinationScope: destinationScope,
        originalSnapshot: originalSnapshot,
        destinationSnapshot: publishedSnapshot,
        deleteSourceOnCommit: deleteSourceOnCommit,
        authorize: authorize,
      );
    } finally {
      try {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      } on FileSystemException {
        // A disconnected drive/antivirus may leave our private staging folder.
        // Cleanup must not turn a successful publication into a failed return
        // while its receipt's timer is already running.
      }
    }
  }
}
