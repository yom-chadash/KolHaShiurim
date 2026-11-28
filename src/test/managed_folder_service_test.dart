import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/services/managed_folder_service.dart';
import 'package:kol_hashiurim/services/scoped_file_system.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory temporary, root, device;
  late ScopedFileSystem scope, deviceScope;
  late ManagedFolderService manager;
  setUp(() async {
    temporary = await Directory.systemTemp.createTemp('kol-manage-');
    root = await Directory(p.join(temporary.path, 'authorized')).create();
    device = await Directory(p.join(temporary.path, 'device')).create();
    scope = ScopedFileSystem(rootPath: root.path);
    deviceScope = ScopedFileSystem(rootPath: device.path);
    manager = ManagedFolderService(scope);
  });
  tearDown(() async => temporary.delete(recursive: true));

  test(
    'management can create, rename, move and remove within the permission',
    () async {
      final folder = await manager.createDirectory(root.path, 'שיעורים');
      final file = await File(
        p.join(root.path, 'old.mp3'),
      ).writeAsString('recording');
      final renamed = await manager.rename(file.path, 'new.mp3');
      final moved = await manager.move(renamed.path, folder.path);
      expect(await File(moved.path).readAsString(), 'recording');
      await manager.delete(moved.path);
      await manager.delete(folder.path);
      expect(await root.list().toList(), isEmpty);
    },
  );

  test(
    'management refuses root deletion, outside moves, traversal and conflicts',
    () async {
      final a = await File(p.join(root.path, 'a.mp3')).writeAsString('first');
      final b = await File(p.join(root.path, 'b.mp3')).writeAsString('second');
      await expectLater(manager.delete(root.path), throwsFormatException);
      await expectLater(
        manager.rename(root.path, 'renamed'),
        throwsFormatException,
      );
      await expectLater(
        manager.move(a.path, temporary.path),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        manager.rename(a.path, '../escape.mp3'),
        throwsFormatException,
      );
      await expectLater(
        manager.rename(a.path, 'b.mp3'),
        throwsA(isA<FileSystemException>()),
      );
      expect(await a.readAsString(), 'first');
      expect(await b.readAsString(), 'second');
    },
  );

  test(
    'export preserves source hierarchy and explicit Rabbi permission prefix',
    () async {
      final chapter = await Directory(p.join(root.path, 'פרק א')).create();
      final file = await File(
        p.join(chapter.path, '33.mp3'),
      ).writeAsString('recording');
      final copied = await manager.copyToDevice(
        sourcePath: file.path,
        deviceScope: deviceScope,
        relativeFolder: p.join('ר דניאל', 'וועדים', 'מחזור א'),
      );
      expect(
        copied.path,
        p.join(
          device.path,
          'שיעורי הישיבה',
          'ר דניאל',
          'וועדים',
          'מחזור א',
          'פרק א',
          '33.mp3',
        ),
      );
      expect(await copied.readAsString(), 'recording');
      expect(await file.exists(), isTrue);
      await expectLater(
        manager.copyToDevice(
          sourcePath: file.path,
          deviceScope: deviceScope,
          relativeFolder: '../outside',
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'linked export folders cannot redirect writes outside the USB root',
    () async {
      final file = await File(
        p.join(root.path, 'lesson.mp3'),
      ).writeAsString('recording');
      final outside = await Directory(
        p.join(temporary.path, 'outside'),
      ).create();
      await Link(p.join(device.path, 'שיעורי הישיבה')).create(outside.path);
      await expectLater(
        manager.copyToDevice(sourcePath: file.path, deviceScope: deviceScope),
        throwsA(isA<FileSystemException>()),
      );
      expect(await outside.list().toList(), isEmpty);
    },
    skip: Platform.isWindows,
  );

  test('revocation after path inspection prevents managed mutation', () async {
    final file = await File(
      p.join(root.path, 'lesson.mp3'),
    ).writeAsString('recording');
    var checks = 0;
    final guarded = ManagedFolderService(
      scope,
      authorize: () async {
        if (++checks >= 2) throw StateError('Permission revoked');
      },
    );
    await expectLater(
      guarded.rename(file.path, 'renamed.mp3'),
      throwsStateError,
    );
    expect(await file.readAsString(), 'recording');
    expect(await File(p.join(root.path, 'renamed.mp3')).exists(), isFalse);
    checks = 0;
    await expectLater(guarded.delete(file.path), throwsStateError);
    expect(await file.exists(), isTrue);
  });

  test('revocation during export prevents final publication to USB', () async {
    final file = await File(
      p.join(root.path, 'lesson.mp3'),
    ).writeAsString('recording');
    final export = await Directory(
      p.join(device.path, 'שיעורי הישיבה'),
    ).create();
    var checks = 0;
    final guarded = ManagedFolderService(
      scope,
      authorize: () async {
        // Initial export check, publication start, then after the actual copy.
        if (++checks >= 3) throw StateError('Permission revoked');
      },
    );
    await expectLater(
      guarded.copyToDevice(sourcePath: file.path, deviceScope: deviceScope),
      throwsStateError,
    );
    expect(await file.readAsString(), 'recording');
    expect(await export.list().toList(), isEmpty);
  });
}
