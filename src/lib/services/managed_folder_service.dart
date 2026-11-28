import 'dart:io';

import 'package:path/path.dart' as p;

import 'atomic_file.dart';
import 'scoped_file_system.dart';
import 'upload_service.dart';

/// Construct this only for a destination for which the current account has
/// full management permission. Upload-only users must never receive this API.
class ManagedFolderService {
  final ScopedFileSystem scope;
  final Future<void> Function()? authorize;
  ManagedFolderService(this.scope, {this.authorize});

  Future<List<FileSystemEntity>> list(String path) async {
    await authorize?.call();
    final entries = await scope.list(path);
    await authorize?.call();
    return entries;
  }

  Future<Directory> createDirectory(String parentPath, String name) async {
    await authorize?.call();
    final parent = await scope.resolvePath(parentPath);
    final path = scope.childPath(parent, name);
    await scope.resolvePath(path, mustExist: false);
    if (await FileSystemEntity.type(path, followLinks: false) !=
        FileSystemEntityType.notFound) {
      throw FileSystemException('כבר קיים פריט בשם זה.', path);
    }
    // Create a uniquely named sibling and publish its directory entry without
    // replacement; Directory.create by itself silently accepts existing paths.
    final temporary = await Directory(parent).createTemp('.kol-folder-');
    try {
      await authorize?.call();
      await scope.resolvePath(parent);
      await moveWithoutReplacing(temporary.path, path);
      return Directory(path);
    } finally {
      if (await temporary.exists()) await temporary.delete();
    }
  }

  Future<FileSystemEntity> rename(String sourcePath, String newName) async {
    await authorize?.call();
    final source = await _mutablePath(sourcePath);
    final target = scope.childPath(p.dirname(source), newName);
    return _move(source, target);
  }

  Future<FileSystemEntity> move(
    String sourcePath,
    String destinationDirectory,
  ) async {
    await authorize?.call();
    final source = await _mutablePath(sourcePath);
    final parent = await scope.resolvePath(destinationDirectory);
    if (!await Directory(parent).exists()) {
      throw FileSystemException('היעד אינו תיקייה.', parent);
    }
    return _move(source, scope.childPath(parent, p.basename(source)));
  }

  Future<FileSystemEntity> _move(String source, String target) async {
    if (p.equals(source, target) || p.isWithin(source, target)) {
      throw const FormatException('אי אפשר להעביר פריט לתוך עצמו.');
    }
    await scope.resolvePath(target, mustExist: false);
    final type = await FileSystemEntity.type(source, followLinks: false);
    await _validateTree(source);
    await authorize?.call();
    await scope.resolvePath(source);
    await moveWithoutReplacing(source, target);
    return type == FileSystemEntityType.directory
        ? Directory(target)
        : File(target);
  }

  Future<void> delete(String sourcePath) async {
    await authorize?.call();
    final source = await _mutablePath(sourcePath);
    await _validateTree(source);
    await authorize?.call();
    await scope.resolvePath(source);
    if (await FileSystemEntity.type(source, followLinks: false) ==
        FileSystemEntityType.directory) {
      await Directory(source).delete(recursive: true);
    } else {
      await File(source).delete();
    }
  }

  Future<String> _mutablePath(String path) async {
    final resolved = await scope.resolvePath(path);
    if (p.equals(resolved, scope.rootPath)) {
      throw const FormatException(
        'אי אפשר לשנות או למחוק את תיקיית ההרשאה עצמה.',
      );
    }
    return resolved;
  }

  Future<void> _validateTree(String path) async {
    if (await FileSystemEntity.type(path, followLinks: false) !=
        FileSystemEntityType.directory) {
      return;
    }
    await for (final child in Directory(
      path,
    ).list(recursive: true, followLinks: false)) {
      await scope.resolvePath(child.path);
    }
  }

  Future<File> copyToDevice({
    required String sourcePath,
    required ScopedFileSystem deviceScope,
    String folderName = 'שיעורי הישיבה',
    String relativeFolder = '',
  }) async {
    await authorize?.call();
    final source = await scope.file(sourcePath);
    ScopedFileSystem.validateName(folderName);
    if (p.isAbsolute(relativeFolder) ||
        p.windows.isAbsolute(relativeFolder) ||
        relativeFolder.split(RegExp(r'[/\\]')).contains('..')) {
      throw const FormatException(
        'נתיב הייצוא חייב להיות יחסי וללא מעבר לתיקיית האב.',
      );
    }
    final components = <String>[
      folderName,
      ...relativeFolder
          .split(RegExp(r'[/\\]'))
          .where((part) => part.isNotEmpty),
      ...p
          .split(p.relative(p.dirname(source.path), from: scope.rootPath))
          .where((part) => part != '.'),
    ];
    var parent = deviceScope.rootPath;
    await deviceScope.resolvePath(parent);
    for (final part in components) {
      ScopedFileSystem.validateName(part);
      final next = deviceScope.childPath(parent, part);
      await deviceScope.resolvePath(next, mustExist: false);
      final type = await FileSystemEntity.type(next, followLinks: false);
      if (type == FileSystemEntityType.notFound) {
        await ManagedFolderService(
          deviceScope,
          authorize: authorize,
        ).createDirectory(parent, part);
      } else if (type != FileSystemEntityType.directory) {
        throw FileSystemException('פריט בנתיב הייצוא אינו תיקייה.', next);
      }
      parent = next;
    }
    final transaction = await UploadService().publish(
      source: source,
      sourceScope: scope,
      destinationScope: deviceScope,
      destinationDirectory: parent,
      fileName: p.basename(source.path),
      authorize: authorize,
    );
    await transaction.commit();
    return transaction.destination;
  }
}
