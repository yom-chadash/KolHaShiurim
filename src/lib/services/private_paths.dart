import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PrivatePathOverlapException implements Exception {
  const PrivatePathOverlapException();
  String get message =>
      'תיקיית ההמתנה היא פרטית. יש לבחור יעד שאינו מכיל אותה ואינו נמצא בתוכה.';
  @override
  String toString() => message;
}

/// Keeps private pending recordings out of every public/managed grant, even
/// when an administrator changes a target after recordings have been staged.
/// The resolver is injectable so tests do not need a native path-provider.
class PrivatePathsGuard {
  final Future<Directory> Function() _stagingDirectory;

  PrivatePathsGuard({Future<Directory> Function()? stagingDirectory})
    : _stagingDirectory = stagingDirectory ?? defaultStagingDirectory;

  static Future<Directory> defaultStagingDirectory() async => Directory(
    p.join((await getApplicationSupportDirectory()).path, 'pending_uploads'),
  );

  Future<void> ensurePublicDirectory(String directoryPath) async {
    if (directoryPath.trim().isEmpty || !p.isAbsolute(directoryPath.trim())) {
      throw const FormatException('יש לבחור נתיב יעד מוחלט במחשב.');
    }
    final candidate = p.normalize(directoryPath.trim());
    final staging = p.normalize(p.absolute((await _stagingDirectory()).path));
    if (_overlap(candidate, staging)) {
      throw const PrivatePathOverlapException();
    }
    final canonicalCandidate = await _canonicalDirectory(candidate);
    final canonicalStaging = await _canonicalDirectory(staging);
    // Compare both representations so an alias, junction, or not-yet-created
    // child cannot hide the protected directory from configuration validation.
    for (final public in {candidate, canonicalCandidate}) {
      for (final private in {staging, canonicalStaging}) {
        if (_overlap(public, private)) {
          throw const PrivatePathOverlapException();
        }
      }
    }
  }

  static bool _overlap(String first, String second) =>
      p.equals(first, second) ||
      p.isWithin(first, second) ||
      p.isWithin(second, first);

  /// Resolve the longest existing ancestor, then append missing components.
  /// This validates future destinations without creating any directories.
  static Future<String> _canonicalDirectory(String path) async {
    var current = path;
    final missing = <String>[];
    while (true) {
      final type = await FileSystemEntity.type(current, followLinks: false);
      if (type != FileSystemEntityType.notFound) {
        final resolved = await Directory(current).resolveSymbolicLinks();
        if (!await Directory(resolved).exists()) {
          throw FileSystemException('נתיב היעד אינו תיקייה.', current);
        }
        return p.normalize(p.joinAll([resolved, ...missing.reversed]));
      }
      final parent = p.dirname(current);
      if (p.equals(parent, current)) {
        throw FileSystemException('לא ניתן לאמת את נתיב היעד.', path);
      }
      missing.add(p.basename(current));
      current = parent;
    }
  }
}
