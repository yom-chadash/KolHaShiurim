import 'package:path/path.dart' as p;
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/services/scoped_file_system.dart';
import 'package:kol_hashiurim/services/private_paths.dart';

/// Captures only service objects and the exact approved destination. The
/// callback remains safe to await while the originating widget is closing.
Future<void> Function() captureUploadAuthorization({
  required AuthStateNotifier auth,
  required AppDatabase database,
  required PrivatePathsGuard privatePaths,
  required int userId,
  required int rabbiId,
  required String? specificPath,
  required String destinationPath,
  bool requireManage = false,
  bool requireDocuments = false,
}) {
  final pathKey = AppDatabase.normalizePermissionPath(specificPath);
  return () async {
    await auth.validateSession();
    final permissions = await database.watchPermissionsForUser(userId).first;
    UserPermissionInfo? current;
    for (final permission in permissions) {
      final paths = permission.specificPaths.isEmpty
          ? <String?>[null]
          : permission.specificPaths;
      if (permission.rabbi.id == rabbiId &&
          paths.any(
            (path) => AppDatabase.normalizePermissionPath(path) == pathKey,
          )) {
        current = permission;
        break;
      }
    }
    if (current == null ||
        (requireManage && !current.canManagePath(specificPath))) {
      throw StateError('ההרשאה לתיקייה השתנתה. יש לבחור יעד מורשה מחדש.');
    }
    await privatePaths.ensurePublicDirectory(current.rabbi.targetPath);
    final currentPath = specificPath == null || specificPath.isEmpty
        ? current.rabbi.targetPath
        : p.join(current.rabbi.targetPath, specificPath);
    if (!p.equals(currentPath, destinationPath)) {
      throw StateError('תיקיית היעד שונתה. יש לבחור אותה מחדש.');
    }
    if (requireDocuments &&
        !(await database.getSecuritySettings()).allowDocuments) {
      throw StateError('העלאת מסמכים אינה מורשית כעת.');
    }
    await ScopedFileSystem(
      rootPath: current.rabbi.targetPath,
    ).resolvePath(currentPath);
  };
}
