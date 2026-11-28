import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;
import 'package:win32/win32.dart' as win32;

typedef _RenameAt2Native = Int32 Function(
  Int32,
  Pointer<Utf8>,
  Int32,
  Pointer<Utf8>,
  Uint32,
);
typedef _RenameAt2Dart = int Function(
  int,
  Pointer<Utf8>,
  int,
  Pointer<Utf8>,
  int,
);
typedef _LinkNative = Int32 Function(Pointer<Utf8>, Pointer<Utf8>);
typedef _LinkDart = int Function(Pointer<Utf8>, Pointer<Utf8>);

/// Publishes a complete file without ever replacing an existing directory entry.
/// The staging file must be on the same filesystem as the destination.
/// File.rename is deliberately not used: on POSIX it replaces existing files.
Future<void> moveWithoutReplacing(String source, String destination) async {
  if (p.equals(p.normalize(source), p.normalize(destination))) {
    throw FileSystemException('המקור והיעד זהים.', destination);
  }
  if (await FileSystemEntity.type(destination, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw FileSystemException('כבר קיים פריט בשם זה. בחר שם אחר.', destination);
  }
  if (Platform.isWindows) {
    final from = source.toNativeUtf16();
    final to = destination.toNativeUtf16();
    try {
      // MoveFileW fails when the destination already exists, including a race
      // after the check above. Both files are on the same destination volume.
      if (win32.MoveFile(from, to) == 0) {
        throw FileSystemException(
          'לא ניתן להעביר את הקובץ ללא דריסה.',
          destination,
          OSError('MoveFileW', win32.GetLastError()),
        );
      }
    } finally {
      calloc.free(from);
      calloc.free(to);
    }
    return;
  }
  final from = source.toNativeUtf8();
  final to = destination.toNativeUtf8();
  try {
    final libc = DynamicLibrary.process();
    if (Platform.isLinux && libc.providesSymbol('renameat2')) {
      final renameAt2 = libc.lookupFunction<_RenameAt2Native, _RenameAt2Dart>(
        'renameat2',
      );
      // AT_FDCWD and RENAME_NOREPLACE. This also supports directories and FAT.
      if (renameAt2(-100, from, -100, to, 1) == 0) return;
      throw FileSystemException('העברה נכשלה; היעד לא נדרס.', destination);
    }
    // Portable POSIX fallback for regular files. Creating a hard link is
    // atomic and fails if the destination exists; unlink only our staging file.
    if (await FileSystemEntity.type(source, followLinks: false) !=
        FileSystemEntityType.file) {
      throw UnsupportedError('העברת תיקיות אטומית אינה נתמכת במערכת זו.');
    }
    final link = libc.lookupFunction<_LinkNative, _LinkDart>('link');
    if (link(from, to) != 0) {
      throw FileSystemException('פרסום הקובץ נכשל; היעד לא נדרס.', destination);
    }
    await File(source).delete();
  } finally {
    calloc.free(from);
    calloc.free(to);
  }
}
