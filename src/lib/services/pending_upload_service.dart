import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../core/database/database.dart';
import 'scoped_file_system.dart';
import 'upload_service.dart';

/// Moderation keeps submissions outside every public destination until approval.
/// A database claim prevents two administration windows publishing one request.
class PendingUploadService {
  static final Set<String> _activeRequests = {};
  final AppDatabase database;
  final Directory stagingDirectory;
  final UploadService uploads;
  final bool Function() mayModerate;

  PendingUploadService({
    required this.database,
    required this.stagingDirectory,
    required this.mayModerate,
    UploadService? uploads,
  }) : uploads = uploads ?? UploadService();

  Future<(SecuritySetting, ScopedFileSystem)> _publicScope() async {
    final settings = await database.getSecuritySettings();
    final root = settings.waitingRoomRootPath;
    if (!settings.waitingRoomEnabled || root == null || root.trim().isEmpty) {
      throw StateError('חדר ההמתנה אינו פעיל.');
    }
    final scope = ScopedFileSystem(
      rootPath: root,
      allowDocuments: settings.allowDocuments,
    );
    await scope.resolvePath(scope.rootPath);
    await stagingDirectory.create(recursive: true);
    final staging = p.normalize(await stagingDirectory.resolveSymbolicLinks());
    if (ScopedFileSystem.containsPath(scope.rootPath, staging) ||
        ScopedFileSystem.containsPath(staging, scope.rootPath)) {
      throw StateError('יש לבחור יעד ציבורי נפרד מתיקיית ההמתנה הפרטית.');
    }
    final publicDirectories = await database.select(database.rabbis).get();
    for (final rabbi in publicDirectories) {
      final directory = Directory(rabbi.targetPath);
      final publicRoot = p.normalize(
        await directory.exists()
            ? await directory.resolveSymbolicLinks()
            : p.absolute(directory.path),
      );
      if (ScopedFileSystem.containsPath(publicRoot, staging) ||
          ScopedFileSystem.containsPath(staging, publicRoot)) {
        throw StateError(
          'תיקיית ההמתנה הפרטית חופפת ליעד של ${rabbi.name}. יש לשנות את הגדרת היעד.',
        );
      }
    }
    return (settings, scope);
  }

  ScopedFileSystem _stagingScope({bool allowDocuments = true}) =>
      ScopedFileSystem(
        rootPath: stagingDirectory.path,
        allowDocuments: allowDocuments,
      );

  Future<int> submit({
    required File source,
    required ScopedFileSystem sourceScope,
    required String destinationDirectory,
    required String fileName,
    String note = '',
    Future<void> Function()? authorizeSource,
  }) async {
    final (settings, publicScope) = await _publicScope();
    await publicScope.resolvePath(destinationDirectory);
    ScopedFileSystem.validateName(fileName);
    if (!publicScope.isAllowedFile(fileName) ||
        p.extension(source.path).toLowerCase() !=
            p.extension(fileName).toLowerCase()) {
      throw const FormatException('יש לשמור על סיומת הקובץ המקורי.');
    }
    if (note.length > 2000) {
      throw const FormatException('ההערה ארוכה מדי (עד 2,000 תווים).');
    }
    final random = Random.secure();
    final token = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final receipt = await uploads.publish(
      source: source,
      sourceScope: sourceScope,
      destinationScope: _stagingScope(allowDocuments: settings.allowDocuments),
      destinationDirectory: stagingDirectory.path,
      fileName: '$token${p.extension(fileName)}',
      undoWindow: const Duration(minutes: 10),
      authorize: () async {
        await authorizeSource?.call();
        final (_, currentScope) = await _publicScope();
        await currentScope.resolvePath(destinationDirectory);
        if (!currentScope.isAllowedFile(fileName)) {
          throw StateError('הרשאת סוג הקובץ השתנתה.');
        }
      },
    );
    try {
      final id = await database
          .into(database.pendingUploads)
          .insert(
            PendingUploadsCompanion.insert(
              stagingPath: receipt.destination.path,
              destinationDirectory: destinationDirectory,
              fileName: fileName,
              note: Value(note.trim()),
              submittedAt: DateTime.now(),
            ),
          );
      await receipt.commit();
      return id;
    } catch (_) {
      if (receipt.canUndo) await receipt.undo();
      rethrow;
    }
  }

  void _requireModerator() {
    if (!mayModerate()) {
      throw StateError('נדרשת כניסת מנהל או אחראי חדר המתנה.');
    }
  }

  Stream<List<PendingUpload>> watchPending() {
    _requireModerator();
    return (database.select(database.pendingUploads)
          ..where(
            (row) => row.state.isIn(['pending', 'publishing', 'rejecting']),
          )
          ..orderBy([(row) => OrderingTerm.asc(row.submittedAt)]))
        .watch();
  }

  Future<PendingUpload> _get(int id) async {
    final row = await (database.select(
      database.pendingUploads,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (row == null) throw StateError('הבקשה כבר טופלה או אינה קיימת.');
    return row;
  }

  Future<File> preview(int id) async {
    _requireModerator();
    return _stagingScope().file((await _get(id)).stagingPath);
  }

  Future<void> _claim(int id, String state) async {
    _requireModerator();
    final count =
        await (database.update(database.pendingUploads)
              ..where((row) => row.id.equals(id) & row.state.equals('pending')))
            .write(PendingUploadsCompanion(state: Value(state)));
    if (count != 1) throw StateError('הבקשה מטופלת בחלון אחר. רענן את הרשימה.');
  }

  Future<void> _setState(int id, String state) async {
    await (database.update(database.pendingUploads)
          ..where((row) => row.id.equals(id)))
        .write(PendingUploadsCompanion(state: Value(state)));
  }

  /// OS locks disappear if a process exits unexpectedly. Unlike a timeout,
  /// this cannot mistake a slow, still-running upload for an abandoned one.
  /// The in-isolate guard also covers POSIX's process-wide lock semantics.
  Future<void> _withRequestLock(int id, Future<void> Function() action) async {
    _requireModerator();
    final lockPath = p.join(stagingDirectory.path, 'request-$id.lock');
    if (!_activeRequests.add(lockPath)) {
      throw StateError('הבקשה מטופלת כעת. יש להמתין לסיום הפעולה.');
    }
    RandomAccessFile? handle;
    try {
      await stagingDirectory.create(recursive: true);
      await _stagingScope().resolvePath(lockPath, mustExist: false);
      handle = await File(lockPath).open(mode: FileMode.append);
      try {
        await handle.lock(FileLock.exclusive);
      } on FileSystemException {
        throw StateError(
          'הבקשה מטופלת בחלון אחר. אין לבצע שחזור בזמן שהיא פעילה.',
        );
      }
      _requireModerator();
      await action();
    } finally {
      try {
        await handle?.close();
      } finally {
        _activeRequests.remove(lockPath);
      }
    }
  }

  Future<void> approve(int id) => _withRequestLock(id, () => _approve(id));

  Future<void> _approve(int id) async {
    await _claim(id, 'publishing');
    UploadTransaction? receipt;
    try {
      final request = await _get(id);
      final (_, publicScope) = await _publicScope();
      final source = await _stagingScope().file(request.stagingPath);
      _requireModerator();
      receipt = await uploads.publish(
        source: source,
        sourceScope: _stagingScope(),
        destinationScope: publicScope,
        destinationDirectory: request.destinationDirectory,
        fileName: request.fileName,
        undoWindow: const Duration(minutes: 10),
        authorize: () async {
          _requireModerator();
          final (_, currentScope) = await _publicScope();
          await currentScope.resolvePath(request.destinationDirectory);
          if (!currentScope.isAllowedFile(request.fileName)) {
            throw StateError('הרשאת סוג הקובץ השתנתה.');
          }
        },
      );
      _requireModerator();
      await _setState(id, 'approved');
      await receipt.commit();
      // The approved record is kept for audit/recovery; failure to remove its
      // private copy must never expose a second public copy or permit retry.
      try {
        await source.delete();
      } on FileSystemException {
        /* private cleanup only */
      }
    } catch (_) {
      if (receipt?.canUndo ?? false) await receipt!.undo();
      if (!(receipt?.isCommitted ?? false)) await _setState(id, 'pending');
      rethrow;
    }
  }

  Future<void> reject(int id) => _withRequestLock(id, () => _reject(id));

  Future<void> _reject(int id) async {
    await _claim(id, 'rejecting');
    var removed = false;
    try {
      final request = await _get(id);
      final source = await _stagingScope().file(request.stagingPath);
      _requireModerator();
      await source.delete();
      removed = true;
      await _setState(id, 'rejected');
    } catch (_) {
      if (!removed) await _setState(id, 'pending');
      rethrow;
    }
  }

  /// Explicit recovery after an interrupted approval, using a byte comparison
  /// before marking an existing destination as the approved submission.
  Future<void> recover(int id) => _withRequestLock(id, () => _recover(id));

  Future<void> _recover(int id) async {
    _requireModerator();
    final request = await _get(id);
    if (request.state == 'rejecting') {
      if (!await File(request.stagingPath).exists()) {
        await _setState(id, 'rejected');
      } else {
        await _setState(id, 'pending');
      }
      return;
    }
    if (request.state != 'publishing') return;
    final (_, publicScope) = await _publicScope();
    final destinationPath = publicScope.childPath(
      request.destinationDirectory,
      request.fileName,
    );
    await publicScope.resolvePath(destinationPath, mustExist: false);
    final destination = File(destinationPath);
    if (!await destination.exists()) {
      await _setState(id, 'pending');
      return;
    }
    final source = await _stagingScope().file(request.stagingPath);
    final sourceHash = await sha256.bind(source.openRead()).first;
    final targetHash = await sha256.bind(destination.openRead()).first;
    _requireModerator();
    if (sourceHash != targetHash) {
      throw StateError(
        'קובץ היעד שונה מהבקשה. יש לבדוק את ההתנגשות לפני ניסיון נוסף.',
      );
    }
    await _setState(id, 'approved');
    await source.delete();
  }
}
