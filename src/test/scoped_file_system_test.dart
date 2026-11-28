import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/services/scoped_file_system.dart';
import 'package:path/path.dart' as p;

final throwsFileSystemException = throwsA(isA<FileSystemException>());

void main() {
  test('Windows boundaries reject sibling prefixes, traversal, ADS and device paths', () {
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
  });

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
        (await documents.list(root.path))
            .map((entry) => p.basename(entry.path)),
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
      final outside = await Directory(p.join(temporary.path, 'outside'))
          .create();
      final secret = await File(p.join(outside.path, 'secret.mp3'))
          .writeAsString('private');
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
  }, skip: !Platform.isWindows);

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
