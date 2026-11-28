import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/services/scoped_file_system.dart';
import 'package:path/path.dart' as p;
import 'package:win32/win32.dart' as win32;

final throwsFileSystemException = throwsA(isA<FileSystemException>());

String _windowsShortName(String path) {
  final native = path.toNativeUtf16();
  try {
    final size = win32.GetShortPathName(native, nullptr, 0);
    if (size == 0) {
      throw FileSystemException(
        'GetShortPathNameW failed',
        path,
        OSError('GetShortPathNameW', win32.GetLastError()),
      );
    }
    final output = calloc<Uint16>(size).cast<Utf16>();
    try {
      final length = win32.GetShortPathName(native, output, size);
      if (length == 0 || length >= size) {
        throw FileSystemException('GetShortPathNameW failed', path);
      }
      return p.normalize(output.toDartString());
    } finally {
      calloc.free(output);
    }
  } finally {
    calloc.free(native);
  }
}

void main() {
  test(
    'Windows boundaries reject sibling prefixes, traversal, ADS and device paths',
    () {
      const root = r'C:\Recordings';
      bool allowed(String path) =>
          ScopedFileSystem.containsPath(root, path, style: p.Style.windows);
      expect(allowed(r'C:\Recordings\Lesson.WAV'), isTrue);
      expect(allowed(r'c:\recordings\sub\lesson.mp3'), isTrue);
      expect(allowed(r'C:\Recordings2\lesson.mp3'), isFalse);
      expect(allowed(r'C:\Recordings\..\private.mp3'), isFalse);
      expect(allowed(r'C:\Recordings\lesson.mp3:secret'), isFalse);
      expect(allowed(r'\\?\C:\Recordings\lesson.mp3'), isFalse);
      expect(allowed(r'D:\Recordings\lesson.mp3'), isFalse);
    },
  );

  test('POSIX boundaries reject prefix and parent traversal', () {
    expect(
      ScopedFileSystem.containsPath(
        '/media/usb',
        '/media/usb/a.mp3',
        style: p.Style.posix,
      ),
      isTrue,
    );
    expect(
      ScopedFileSystem.containsPath(
        '/media/usb',
        '/media/usb2/a.mp3',
        style: p.Style.posix,
      ),
      isFalse,
    );
    expect(
      ScopedFileSystem.containsPath(
        '/media/usb',
        '/media/usb/sub/../a.mp3',
        style: p.Style.posix,
      ),
      isFalse,
    );
  });

  late Directory temporary;
  late Directory root;
  late ScopedFileSystem scope;
  setUp(() async {
    temporary = await Directory.systemTemp.createTemp('kol-scope-');
    root = await Directory(p.join(temporary.path, 'usb')).create();
    scope = ScopedFileSystem(rootPath: root.path);
  });
  tearDown(() async => temporary.delete(recursive: true));

  test(
    'browser shows directories and audio, documents only when configured',
    () async {
      await Directory(p.join(root.path, 'child')).create();
      await File(p.join(root.path, 'lesson.WAV')).writeAsString('audio');
      await File(p.join(root.path, 'notes.pdf')).writeAsString('document');
      await File(p.join(root.path, 'program.exe')).writeAsString('executable');
      final entries = await scope.list(root.path);
      expect(entries.map((entry) => p.basename(entry.path)), [
        'child',
        'lesson.WAV',
      ]);
      final documents = ScopedFileSystem(
        rootPath: root.path,
        allowDocuments: true,
      );
      expect(
        (await documents.list(
          root.path,
        )).map((entry) => p.basename(entry.path)),
        ['child', 'lesson.WAV', 'notes.pdf'],
      );
      await expectLater(
        scope.file(p.join(root.path, 'notes.pdf')),
        throwsFileSystemException,
      );
      await expectLater(
        scope.resolvePath(temporary.path),
        throwsFileSystemException,
      );
    },
  );

  test(
    'missing leaf is allowed only under an existing authorized parent',
    () async {
      expect(
        await scope.resolvePath(p.join(root.path, 'new.mp3'), mustExist: false),
        p.join(root.path, 'new.mp3'),
      );
      await expectLater(
        scope.resolvePath(
          p.join(root.path, 'new', 'file.mp3'),
          mustExist: false,
        ),
        throwsFileSystemException,
      );
      await expectLater(
        scope.resolvePath(p.join(root.path, '..', 'new.mp3'), mustExist: false),
        throwsFileSystemException,
      );
    },
  );

  test(
    'linked files and directories cannot escape or appear in the browser',
    () async {
      final outside = await Directory(
        p.join(temporary.path, 'outside'),
      ).create();
      final secret = await File(
        p.join(outside.path, 'secret.mp3'),
      ).writeAsString('private');
      await Link(p.join(root.path, 'escape')).create(outside.path);
      await Link(p.join(root.path, 'song.mp3')).create(secret.path);
      expect(await scope.list(root.path), isEmpty);
      await expectLater(
        scope.file(p.join(root.path, 'song.mp3')),
        throwsFileSystemException,
      );
      await expectLater(
        scope.file(p.join(root.path, 'escape', 'secret.mp3')),
        throwsFileSystemException,
      );
      await expectLater(
        scope.resolvePath(
          p.join(root.path, 'escape', 'new.mp3'),
          mustExist: false,
        ),
        throwsFileSystemException,
      );
    },
    skip: Platform.isWindows
        ? 'Windows junction coverage is tested separately without symlink privileges.'
        : false,
  );

  test('Windows junction targets are refused', () async {
    final outside = await Directory(p.join(temporary.path, 'outside')).create();
    await Directory(p.join(outside.path, 'nested')).create();
    await File(p.join(outside.path, 'secret.mp3')).writeAsString('private');
    final junction = p.join(root.path, 'junction');
    final result = await Process.run('cmd.exe', [
      '/c',
      'mklink',
      '/J',
      junction,
      outside.path,
    ]);
    expect(result.exitCode, 0, reason: '${result.stderr}');
    await expectLater(
      scope.file(p.join(junction, 'secret.mp3')),
      throwsFileSystemException,
    );
    expect(await scope.list(root.path), isEmpty);
    // Configuring the junction itself, or an ordinary directory below it,
    // must not turn the redirection into an accepted root.
    await expectLater(
      ScopedFileSystem(rootPath: junction).resolvePath(junction),
      throwsFileSystemException,
    );
    final nestedAlias = p.join(junction, 'nested');
    await expectLater(
      ScopedFileSystem(rootPath: nestedAlias).resolvePath(nestedAlias),
      throwsFileSystemException,
    );
  }, skip: !Platform.isWindows);

  test(
    'Windows 8.3 roots and child names retain safe filesystem access',
    () async {
      final directory = await Directory(
        p.join(root.path, 'long recordings directory'),
      ).create();
      final child = await Directory(
        p.join(directory.path, 'long series directory'),
      ).create();
      final recording = await File(
        p.join(child.path, 'long recorded lesson.wav'),
      ).writeAsString('audio');
      final longRoot = await directory.resolveSymbolicLinks();
      final shortRoot = _windowsShortName(longRoot);
      if (p.equals(shortRoot, longRoot)) {
        markTestSkipped(
          'This Windows volume has no 8.3 aliases for the test root or its ancestors.',
        );
        return;
      }
      final shortScope = ScopedFileSystem(rootPath: shortRoot);
      expect(await shortScope.resolvePath(shortRoot), shortRoot);
      final relative = p.relative(recording.path, from: directory.path);
      final throughShortRoot = p.join(shortRoot, relative);
      expect(
        await (await shortScope.file(throughShortRoot)).readAsString(),
        'audio',
      );
      expect(
        await shortScope.resolvePath(
          p.join(shortRoot, 'new.wav'),
          mustExist: false,
        ),
        p.join(shortRoot, 'new.wav'),
      );
      expect((await shortScope.list(shortRoot)).single, isA<Directory>());

      // The root may be long while a descendant is named using an 8.3 alias.
      final shortRecording = _windowsShortName(
        await recording.resolveSymbolicLinks(),
      );
      final shortRelative = p.relative(shortRecording, from: shortRoot);
      final mixed = p.join(longRoot, shortRelative);
      final longScope = ScopedFileSystem(rootPath: longRoot);
      expect(await (await longScope.file(mixed)).readAsString(), 'audio');
      await expectLater(
        shortScope.resolvePath(temporary.path),
        throwsFileSystemException,
      );
    },
    skip: !Platform.isWindows,
  );

  test('unsafe names are rejected on every host', () {
    for (final name in [
      '../x.mp3',
      r'a\b.mp3',
      'x:stream',
      'CON.mp3',
      'NUL',
      'COM1.txt',
      'name.',
    ]) {
      expect(
        () => ScopedFileSystem.validateName(name),
        throwsFormatException,
        reason: name,
      );
    }
    expect(
      () => ScopedFileSystem.validateName('33 - טז סיון.mp3'),
      returnsNormally,
    );
  });
}
