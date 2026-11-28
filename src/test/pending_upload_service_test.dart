import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/services/pending_upload_service.dart';
import 'package:kol_hashiurim/services/scoped_file_system.dart';
import 'package:path/path.dart' as p;

void main() {
  late AppDatabase db;
  late Directory temporary, source, public, stage, nested;
  late File recording;
  late PendingUploadService service;
  var authorized = true;
  setUp(() async {
    temporary = await Directory.systemTemp.createTemp('pending-upload-test-');
    source = await Directory(p.join(temporary.path, 'usb')).create();
    public = await Directory(p.join(temporary.path, 'public')).create();
    stage = await Directory(p.join(temporary.path, 'private')).create();
    nested = await Directory(
      p.join(public.path, 'rabbi', 'series'),
    ).create(recursive: true);
    recording = await File(
      p.join(source.path, 'original.mp3'),
    ).writeAsBytes([1, 2, 3, 4]);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.getSecuritySettings();
    await db.updateSecuritySettings(
      SecuritySettingsCompanion(
        waitingRoomEnabled: const Value(true),
        waitingRoomRootPath: Value(public.path),
      ),
    );
    authorized = true;
    service = PendingUploadService(
      database: db,
      stagingDirectory: stage,
      mayModerate: () => authorized,
    );
  });
  tearDown(() async {
    await db.close();
    await temporary.delete(recursive: true);
  });
  Future<int> submit() => service.submit(
    source: recording,
    sourceScope: ScopedFileSystem(rootPath: source.path),
    destinationDirectory: nested.path,
    fileName: 'lesson.mp3',
    note: 'שיעור חדש',
  );

  test(
    'approval publishes private submission to its nested destination once',
    () async {
      final id = await submit();
      final request = await db.select(db.pendingUploads).getSingle();
      expect(await File(request.stagingPath).readAsBytes(), [1, 2, 3, 4]);
      expect(await File(p.join(nested.path, 'lesson.mp3')).exists(), false);
      expect(request.note, 'שיעור חדש');
      await service.approve(id);
      expect(await File(p.join(nested.path, 'lesson.mp3')).readAsBytes(), [
        1,
        2,
        3,
        4,
      ]);
      expect(await recording.exists(), true);
      expect(await File(request.stagingPath).exists(), false);
      expect(
        (await db.select(db.pendingUploads).getSingle()).state,
        'approved',
      );
      await expectLater(service.approve(id), throwsStateError);
    },
  );
  test('rejection deletes only the private copy', () async {
    final id = await submit();
    final staged = (await db.select(db.pendingUploads).getSingle()).stagingPath;
    await service.reject(id);
    expect(await recording.exists(), true);
    expect(await File(staged).exists(), false);
    expect(await File(p.join(nested.path, 'lesson.mp3')).exists(), false);
    expect((await db.select(db.pendingUploads).getSingle()).state, 'rejected');
  });
  test('collision preserves destination and pending original', () async {
    final id = await submit();
    final existing = await File(
      p.join(nested.path, 'lesson.mp3'),
    ).writeAsString('existing');
    await expectLater(service.approve(id), throwsA(isA<FileSystemException>()));
    expect(await existing.readAsString(), 'existing');
    final row = await db.select(db.pendingUploads).getSingle();
    expect(row.state, 'pending');
    expect(await File(row.stagingPath).exists(), true);
  });
  test('guest cannot read or moderate pending submissions', () async {
    final id = await submit();
    authorized = false;
    await expectLater(service.preview(id), throwsStateError);
    await expectLater(service.approve(id), throwsStateError);
    await expectLater(service.reject(id), throwsStateError);
    expect(() => service.watchPending(), throwsStateError);
    expect((await db.select(db.pendingUploads).getSingle()).state, 'pending');
  });
  test('staging may not overlap any public rabbi directory', () async {
    await db.insertRabbi(
      RabbisCompanion.insert(name: 'רב', targetPath: temporary.path),
    );
    await expectLater(submit(), throwsStateError);
    expect(await db.select(db.pendingUploads).get(), isEmpty);
  });
  test('path escape and extension changes are rejected', () async {
    await expectLater(
      service.submit(
        source: recording,
        sourceScope: ScopedFileSystem(rootPath: source.path),
        destinationDirectory: source.path,
        fileName: 'lesson.mp3',
      ),
      throwsA(isA<FileSystemException>()),
    );
    await expectLater(
      service.submit(
        source: recording,
        sourceScope: ScopedFileSystem(rootPath: source.path),
        destinationDirectory: nested.path,
        fileName: 'lesson.wav',
      ),
      throwsFormatException,
    );
    expect(await db.select(db.pendingUploads).get(), isEmpty);
  });
  test('disabled waiting room rejects submissions', () async {
    await db.updateSecuritySettings(
      const SecuritySettingsCompanion(waitingRoomEnabled: Value(false)),
    );
    await expectLater(submit(), throwsStateError);
  });

  test('recovery cannot steal a request from an active operation', () async {
    final id = await submit();
    final approval = service.approve(id);
    await expectLater(service.recover(id), throwsStateError);
    await approval;
    expect((await db.select(db.pendingUploads).getSingle()).state, 'approved');
  });

  test('recovery recognizes a fully published interrupted approval', () async {
    final id = await submit();
    final row = await db.select(db.pendingUploads).getSingle();
    await File(row.stagingPath).copy(p.join(nested.path, row.fileName));
    await (db.update(db.pendingUploads)..where((row) => row.id.equals(id)))
        .write(const PendingUploadsCompanion(state: Value('publishing')));
    await service.recover(id);
    expect((await db.select(db.pendingUploads).getSingle()).state, 'approved');
    expect(await File(row.stagingPath).exists(), false);
    expect(await recording.exists(), true);
  });

  test(
    'unpublished interrupted approval returns to pending without deletion',
    () async {
      final id = await submit();
      await (db.update(db.pendingUploads)..where((row) => row.id.equals(id)))
          .write(const PendingUploadsCompanion(state: Value('publishing')));
      await service.recover(id);
      final row = await db.select(db.pendingUploads).getSingle();
      expect(row.state, 'pending');
      expect(await File(row.stagingPath).exists(), true);
    },
  );
}
