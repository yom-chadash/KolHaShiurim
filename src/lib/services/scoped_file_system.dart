import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;
import 'package:win32/win32.dart' as win32;

String _windowsNativePath(String path) =>
    path.startsWith(r'\\') ? r'\\?\UNC\' + path.substring(2) : r'\\?\' + path;

String _withoutWindowsNamespace(String path) {
  if (path.startsWith(r'\\?\UNC\')) return r'\\' + path.substring(8);
  if (path.startsWith(r'\\?\')) return path.substring(4);
  return path;
}

/// Expands 8.3 spellings without treating them as filesystem redirections.
/// GetLongPathName is a name expansion API, not a substitute for link checks.
String _filesystemSpelling(String path) {
  if (!Platform.isWindows) return p.normalize(path);
  final native = _windowsNativePath(path).toNativeUtf16();
  try {
    final size = win32.GetLongPathName(native, nullptr, 0);
    if (size == 0) {
      throw FileSystemException(
        'לא ניתן לקרוא את שם הנתיב.',
        path,
        OSError('GetLongPathNameW', win32.GetLastError()),
      );
    }
    final buffer = calloc<Uint16>(size).cast<Utf16>();
    try {
      final written = win32.GetLongPathName(native, buffer, size);
      if (written == 0 || written >= size) {
        throw FileSystemException(
          'הנתיב אינו זמין או השתנה בזמן הבדיקה.',
          path,
          OSError('GetLongPathNameW', win32.GetLastError()),
        );
      }
      return p.normalize(_withoutWindowsNamespace(buffer.toDartString()));
    } finally {
      calloc.free(buffer);
    }
  } finally {
    calloc.free(native);
  }
}

void _rejectWindowsReparsePoint(String path) {
  final native = _windowsNativePath(path).toNativeUtf16();
  try {
    // This API reports the entry's own attributes, including junctions and
    // symbolic links, rather than only the attributes of their final target.
    final attributes = win32.GetFileAttributes(native);
    if (attributes == 0xFFFFFFFF) {
      // INVALID_FILE_ATTRIBUTES
      throw FileSystemException(
        'לא ניתן לבדוק את הנתיב.',
        path,
        OSError('GetFileAttributesW', win32.GetLastError()),
      );
    }
    if ((attributes & win32.FILE_ATTRIBUTE_REPARSE_POINT) != 0) {
      throw FileSystemException('קישורים ונקודות ניתוב אינם מותרים.', path);
    }
  } finally {
    calloc.free(native);
  }
}

void _rejectWindowsRootAliases(String root) {
  if (!Platform.isWindows) return;
  final components = p.split(root);
  var current = components.first;
  // A drive/UNC share is the namespace anchor. Inspect every component below
  // it, including ancestors of the configured root, so a junction cannot be
  // hidden by configuring one of its ordinary descendant directories.
  for (final component in components.skip(1)) {
    current = p.join(current, component);
    _rejectWindowsReparsePoint(current);
  }
}

/// A filesystem boundary shared by the kiosk picker and every file mutation.
/// Paths are checked lexically and against real filesystem paths. Links and
/// Windows junctions are refused instead of being followed by the picker.
class ScopedFileSystem {
  final String rootPath;
  final bool allowDocuments;

  ScopedFileSystem({required String rootPath, this.allowDocuments = false})
    : rootPath = p.normalize(p.absolute(rootPath));

  static const audioExtensions = {
    '.mp3',
    '.wav',
    '.wave',
    '.m4a',
    '.flac',
    '.aac',
    '.ogg',
    '.wma',
    '.aiff',
    '.aif',
    '.alac',
    '.amr',
    '.opus',
    '.dsd',
    '.dsf',
    '.dff',
    '.pcm',
  };
  static const documentExtensions = {
    '.pdf',
    '.txt',
    '.doc',
    '.docx',
    '.odt',
    '.rtf',
  };

  static bool containsPath(String root, String candidate, {p.Style? style}) {
    final context = style == null ? p.context : p.Context(style: style);
    // A Windows alternate data stream is never a regular chosen file.
    if (context.style == p.Style.windows) {
      if (candidate.startsWith(r'\\?\') || candidate.startsWith(r'\\.\')) {
        return false;
      }
      final withoutDrive = context.split(candidate).skip(1).join('\\');
      if (withoutDrive.contains(':')) return false;
    }
    if (context.split(candidate).contains('..')) return false;
    final normalizedRoot = context.normalize(context.absolute(root));
    final normalizedCandidate = context.normalize(context.absolute(candidate));
    return context.equals(normalizedRoot, normalizedCandidate) ||
        context.isWithin(normalizedRoot, normalizedCandidate);
  }

  bool isAllowedFile(String path) {
    final extension = p.extension(path).toLowerCase();
    return audioExtensions.contains(extension) ||
        (allowDocuments && documentExtensions.contains(extension));
  }

  Future<String> resolvePath(String path, {bool mustExist = true}) async {
    final absolute = p.isAbsolute(path) ? path : p.join(rootPath, path);
    if (!containsPath(rootPath, absolute)) {
      throw FileSystemException('הנתיב מחוץ לתיקייה המורשית.', path);
    }
    final normalized = p.normalize(absolute);
    if (!await Directory(rootPath).exists()) {
      throw FileSystemException('התיקייה או ההתקן אינם זמינים.', rootPath);
    }
    _rejectWindowsRootAliases(rootPath);
    final realRoot = p.normalize(
      _withoutWindowsNamespace(
        await Directory(rootPath).resolveSymbolicLinks(),
      ),
    );
    // Do not silently accept replacement of the configured root with a link.
    // Windows may return a long name for a valid 8.3 root (e.g. RUNNER~1).
    if (!p.equals(realRoot, _filesystemSpelling(rootPath))) {
      throw FileSystemException(
        'אין להשתמש בתיקיית שורש שהיא קישור.',
        rootPath,
      );
    }
    var current = rootPath;
    final relative = p.relative(normalized, from: rootPath);
    final components = relative == '.' ? <String>[] : p.split(relative);
    for (var i = 0; i < components.length; i++) {
      current = p.join(current, components[i]);
      final type = await FileSystemEntity.type(current, followLinks: false);
      if (type == FileSystemEntityType.notFound) {
        if (mustExist || i != components.length - 1) {
          throw FileSystemException('הנתיב לא קיים.', current);
        }
        return normalized;
      }
      if (type == FileSystemEntityType.link) {
        throw FileSystemException('קישורים אינם מותרים בתיקייה זו.', current);
      }
      if (Platform.isWindows) _rejectWindowsReparsePoint(current);
      final real = type == FileSystemEntityType.directory
          ? await Directory(current).resolveSymbolicLinks()
          : await File(current).resolveSymbolicLinks();
      final canonical = p.normalize(_withoutWindowsNamespace(real));
      if (!containsPath(realRoot, canonical) ||
          !p.equals(canonical, _filesystemSpelling(current))) {
        throw FileSystemException('הנתיב מפנה מחוץ לתיקייה המורשית.', current);
      }
      if (i < components.length - 1 && type != FileSystemEntityType.directory) {
        throw FileSystemException('רכיב בנתיב אינו תיקייה.', current);
      }
    }
    return normalized;
  }

  Future<File> file(String path) async {
    final resolved = await resolvePath(path);
    if (!isAllowedFile(resolved) ||
        await FileSystemEntity.type(resolved, followLinks: false) !=
            FileSystemEntityType.file) {
      throw FileSystemException('סוג הקובץ אינו מורשה להעלאה.', path);
    }
    return File(resolved);
  }

  Future<List<FileSystemEntity>> list(String directoryPath) async {
    final directory = Directory(await resolvePath(directoryPath));
    if (!await directory.exists()) {
      throw FileSystemException('הנתיב אינו תיקייה.', directoryPath);
    }
    final result = <FileSystemEntity>[];
    await for (final entry in directory.list(followLinks: false)) {
      if (RegExp(
        r'^\.kol-(upload|trim|copy|convert|folder)-',
      ).hasMatch(p.basename(entry.path))) {
        continue;
      }
      if (entry is! Directory && entry is! File) continue;
      if (entry is File && !isAllowedFile(entry.path)) continue;
      try {
        await resolvePath(entry.path);
        result.add(entry);
      } on FileSystemException {
        // An unavailable or linked entry is not exposed by the picker.
      }
    }
    result.sort((a, b) {
      if ((a is Directory) != (b is Directory)) return a is Directory ? -1 : 1;
      return p
          .basename(a.path)
          .toLowerCase()
          .compareTo(p.basename(b.path).toLowerCase());
    });
    return result;
  }

  String childPath(String parent, String name) {
    validateName(name);
    final child = p.join(parent, name);
    if (!containsPath(rootPath, child)) {
      throw FileSystemException('הנתיב מחוץ לתיקייה המורשית.', child);
    }
    return child;
  }

  static void validateName(String name) {
    if (name.trim().isEmpty ||
        name == '.' ||
        name == '..' ||
        RegExp(r'[<>:"/\\|?*\x00-\x1f]').hasMatch(name) ||
        name.endsWith('.') ||
        name.endsWith(' ') ||
        RegExp(
          r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)',
          caseSensitive: false,
        ).hasMatch(name)) {
      throw const FormatException(
        'שם לא תקין: אין להשתמש בתווי נתיב או בשמות מערכת.',
      );
    }
  }
}
