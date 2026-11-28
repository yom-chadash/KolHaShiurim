import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:kol_hashiurim/services/private_paths.dart';

void main() {
  late Directory root;
  late Directory support;
  late Directory staging;
  late PrivatePathsGuard guard;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('kol-private-paths-');
    support = await Directory(p.join(root.path, 'support')).create();
    staging = Directory(p.join(support.path, 'pending_uploads'));
    guard = PrivatePathsGuard(stagingDirectory: () async => staging);
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });

  test(
    'rejects private root, ancestor, and future descendants before staging exists',
    () async {
      for (final path in [
        staging.path,
        support.path,
        root.path,
        p.join(staging.path, 'future'),
      ]) {
        await expectLater(
          guard.ensurePublicDirectory(path),
          throwsA(isA<PrivatePathOverlapException>()),
        );
      }
      expect(
        await staging.exists(),
        isFalse,
        reason: 'validation must not create staging',
      );
    },
  );

  test('allows sibling and prefix-sibling public paths', () async {
    await guard.ensurePublicDirectory(p.join(root.path, 'lessons'));
    await guard.ensurePublicDirectory(
      p.join(support.path, 'pending_uploads_public'),
    );
    await guard.ensurePublicDirectory(
      p.join(root.path, 'lessons', 'new', 'nested'),
    );
  });

  test(
    'rejects symlink aliases and missing descendants below an alias',
    () async {
      await staging.create();
      final alias = Link(p.join(root.path, 'public-looking'));
      await alias.create(support.path);
      try {
        await expectLater(
          guard.ensurePublicDirectory(alias.path),
          throwsA(isA<PrivatePathOverlapException>()),
        );
        await expectLater(
          guard.ensurePublicDirectory(
            p.join(alias.path, 'pending_uploads', 'future'),
          ),
          throwsA(isA<PrivatePathOverlapException>()),
        );
      } finally {
        await alias.delete();
      }
    },
    skip: Platform.isWindows
        ? 'Creating symbolic links requires Windows developer mode.'
        : false,
  );

  test(
    'resolves the configured private directory through its own alias',
    () async {
      final actual = await Directory(
        p.join(root.path, 'actual-private'),
      ).create();
      final alias = Link(staging.path);
      await alias.create(actual.path);
      try {
        await expectLater(
          guard.ensurePublicDirectory(actual.path),
          throwsA(isA<PrivatePathOverlapException>()),
        );
        await expectLater(
          guard.ensurePublicDirectory(p.join(actual.path, 'child')),
          throwsA(isA<PrivatePathOverlapException>()),
        );
      } finally {
        await alias.delete();
      }
    },
    skip: Platform.isWindows
        ? 'Creating symbolic links requires Windows developer mode.'
        : false,
  );

  test(
    'rechecks policy after a previously public directory is changed to an alias',
    () async {
      await staging.create();
      final target = await Directory(p.join(root.path, 'target')).create();
      await guard.ensurePublicDirectory(target.path);
      await target.delete();
      final alias = Link(target.path);
      await alias.create(staging.path);
      try {
        await expectLater(
          guard.ensurePublicDirectory(target.path),
          throwsA(isA<PrivatePathOverlapException>()),
        );
      } finally {
        await alias.delete();
      }
    },
    skip: Platform.isWindows
        ? 'Creating symbolic links requires Windows developer mode.'
        : false,
  );

  test('does not accept relative configuration paths', () async {
    await expectLater(
      guard.ensurePublicDirectory('relative/path'),
      throwsFormatException,
    );
  });
}
