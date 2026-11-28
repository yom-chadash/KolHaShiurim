import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/models/device_info.dart';
import 'package:kol_hashiurim/services/authentication_service.dart';
import 'package:kol_hashiurim/services/device_service.dart';
import 'package:kol_hashiurim/services/password_service.dart';

import 'helpers/test_log_service.dart';

void main() {
  const password = 'secure-test-password';
  const passwords = PasswordService(iterations: 10000);
  late AppDatabase db;
  late DeviceService devices;
  late AuthenticationService auth;
  late List<ConnectedDeviceInfo> connected;
  late DateTime now;
  late int userId;
  late int deviceId;
  final drive = ConnectedDeviceInfo(
    mountPath: '/media/recordings',
    serialNumber: '1234-ABCD',
  );
  final other = ConnectedDeviceInfo(
    mountPath: '/media/other',
    serialNumber: 'EEEE-FFFF',
  );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    connected = [drive];
    devices = DeviceService(
      TestLogService(),
      scanDevices: () async => connected,
    );
    now = DateTime(2026, 11, 28);
    auth = AuthenticationService(db, devices, passwords, now: () => now);
    userId = await db.insertUser(UsersCompanion.insert(name: 'Recorder'));
    deviceId = await db.insertDevice(
      DevicesCompanion.insert(
        userId: userId,
        serialNumber: '1234-abcd',
        sourcePath: 'records',
      ),
    );
  });
  tearDown(() async {
    devices.dispose();
    await db.close();
  });

  Future<void> account(String mode, {bool suspended = false}) async {
    await db.saveAccount(
      UserAccountsCompanion(
        userId: Value(userId),
        loginName: const Value('recorder'),
        passwordHash: Value(await passwords.hash(password)),
        loginMethod: Value(mode),
        suspended: Value(suspended),
      ),
    );
  }

  test(
    'passwords are salted, verify correctly and reject malformed hashes',
    () async {
      final first = await passwords.hash(password);
      final second = await passwords.hash(password);
      expect(first, isNot(second));
      expect(first, isNot(contains(password)));
      expect(await passwords.verify(password, first), isTrue);
      expect(await passwords.verify('incorrect', first), isFalse);
      expect(
        await passwords.verify(password, 'pbkdf2-sha256\$999999999\$a\$b'),
        isFalse,
      );
      expect(
        await passwords.verify(password, 'pbkdf2-sha256\$10000\$?\$?'),
        isFalse,
      );
      expect(await passwords.verify(password, null), isFalse);
    },
  );

  test(
    'legacy USB accounts retain restricted source and can reconnect repeatedly',
    () async {
      expect(
        (await auth.scanAuthorizedDevices()).single.requiresPassword,
        isFalse,
      );
      for (var i = 0; i < 3; i++) {
        final session = await auth.loginWithDevice(drive);
        expect(session.user.id, userId);
        expect(session.access.restrictSource, isTrue);
        expect(session.access.viaPassword, isFalse);
        await auth.validateSession(session);
      }
      connected = [];
      await expectLater(
        auth.loginWithDevice(drive),
        throwsA(isA<AuthenticationException>()),
      );
    },
  );

  test(
    'credential-only account accepts only live external source and no USB shortcut',
    () async {
      await account('password');
      expect(await auth.scanAuthorizedDevices(), isEmpty);
      await expectLater(
        auth.loginWithDevice(drive),
        throwsA(isA<AuthenticationException>()),
      );
      final session = await auth.loginWithPassword(
        ' Recorder ',
        password,
        drive,
      );
      expect(session.device.id, -1);
      expect(session.device.sourcePath, isEmpty);
      expect(session.access.viaPassword, isTrue);
      expect(session.access.restrictSource, isFalse);
      connected = [];
      await expectLater(
        auth.validateSession(session),
        throwsA(isA<AuthenticationException>()),
      );
      await expectLater(
        auth.loginWithPassword('recorder', password, drive),
        throwsA(isA<AuthenticationException>()),
      );
    },
  );

  test('both factors required for either login entry point', () async {
    await account('both');
    expect(
      (await auth.scanAuthorizedDevices()).single.requiresPassword,
      isTrue,
    );
    await expectLater(
      auth.loginWithDevice(drive),
      throwsA(isA<AuthenticationException>()),
    );
    final session = await auth.loginWithDevice(drive, password: password);
    expect(session.device.id, deviceId);
    expect(session.access.viaPassword, isTrue);
    connected = [drive, other];
    await expectLater(
      auth.loginWithPassword('recorder', password, other),
      throwsA(isA<AuthenticationException>()),
    );
    expect(
      (await auth.loginWithPassword('recorder', password, drive)).device.id,
      deviceId,
    );
  });

  test(
    'suspension and source policy changes invalidate active sessions',
    () async {
      await account('either');
      final session = await auth.loginWithDevice(drive);
      await db.saveAccount(
        UserAccountsCompanion(
          userId: Value(userId),
          suspended: const Value(true),
        ),
      );
      expect(await auth.scanAuthorizedDevices(), isEmpty);
      await expectLater(
        auth.validateSession(session),
        throwsA(isA<AuthenticationException>()),
      );
      await expectLater(
        auth.loginWithPassword('recorder', password, drive),
        throwsA(isA<AuthenticationException>()),
      );
      await db.saveAccount(
        UserAccountsCompanion(
          userId: Value(userId),
          suspended: const Value(false),
        ),
      );
      await db.saveDevicePolicy(
        DevicePoliciesCompanion(
          deviceId: Value(deviceId),
          suspended: const Value(true),
        ),
      );
      expect(await auth.scanAuthorizedDevices(), isEmpty);
      await expectLater(
        auth.loginWithDevice(drive),
        throwsA(isA<AuthenticationException>()),
      );
      await db.saveDevicePolicy(
        DevicePoliciesCompanion(
          deviceId: Value(deviceId),
          suspended: const Value(false),
          restrictSource: const Value(false),
        ),
      );
      await expectLater(
        auth.validateSession(session),
        throwsA(isA<AuthenticationException>()),
      );
    },
  );

  test('unknown accounts cannot be brute forced beyond cooldown', () async {
    for (var i = 0; i < 5; i++) {
      await expectLater(
        auth.loginWithPassword('missing', password, drive),
        throwsA(isA<AuthenticationException>()),
      );
    }
    try {
      await auth.loginWithPassword('missing', password, drive);
      fail('must reject');
    } on AuthenticationException catch (e) {
      expect(e.message, contains('חצי דקה'));
    }
    now = now.add(const Duration(seconds: 31));
    try {
      await auth.loginWithPassword('missing', password, drive);
      fail('must reject');
    } on AuthenticationException catch (e) {
      expect(e.message, isNot(contains('חצי דקה')));
    }
  });

  test(
    'admin starts unconfigured, has no default password, and changes securely',
    () async {
      expect(await auth.administratorConfigured(), isFalse);
      await expectLater(
        auth.authenticateAdministrator('admin'),
        throwsA(isA<AuthenticationException>()),
      );
      await auth.setupAdministrator(password);
      await expectLater(
        auth.setupAdministrator('replacement123'),
        throwsA(isA<AuthenticationException>()),
      );
      await auth.authenticateAdministrator(password);
      await expectLater(
        auth.changeAdministratorPassword('wrong', 'replacement123'),
        throwsA(isA<AuthenticationException>()),
      );
      await auth.changeAdministratorPassword(password, 'replacement123');
      await expectLater(
        auth.authenticateAdministrator(password),
        throwsA(isA<AuthenticationException>()),
      );
      await auth.authenticateAdministrator('replacement123');
    },
  );

  test(
    'per-path management defaults to upload-only and rejects traversal',
    () async {
      await account('password');
      final rabbiId = await db.insertRabbi(
        RabbisCompanion.insert(name: 'Rabbi', targetPath: '/lessons'),
      );
      await db.setPermissionsForUser(
        userId,
        {
          rabbiId: ['weekly', 'daily'],
        },
        manageablePaths: {
          rabbiId: {'weekly'},
        },
      );
      final permission =
          (await db.watchPermissionsForUser(userId).first).single;
      expect(permission.canManagePath('weekly'), isTrue);
      expect(permission.canManagePath('daily'), isFalse);
      expect(permission.canManagePath(null), isFalse);
      expect((await db.getAccount(userId)).fullAccess, isTrue);
      expect((await db.getAccount(userId)).loginMethod, 'password');
      expect(
        await passwords.verify(
          password,
          (await db.getAccount(userId)).passwordHash,
        ),
        isTrue,
      );
      await expectLater(
        db.setPermissionsForUser(userId, {
          rabbiId: ['../private'],
        }),
        throwsArgumentError,
      );
      expect(
        (await db.watchPermissionsForUser(userId).first).single.canManagePath(
          'weekly',
        ),
        isTrue,
      );
    },
  );
  test(
    'root and child grants round-trip without broadening child management',
    () async {
      final rabbiId = await db.insertRabbi(
        RabbisCompanion.insert(name: 'Rabbi', targetPath: '/lessons'),
      );
      await db.setPermissionsForUser(
        userId,
        {
          rabbiId: [null, 'weekly', 'weekly/./'],
        },
        manageablePaths: {
          rabbiId: {'weekly'},
        },
      );
      final permission =
          (await db.watchPermissionsForUser(userId).first).single;
      expect(permission.specificPaths, [null, 'weekly']);
      expect(permission.canManagePath(null), isFalse);
      expect(permission.canManagePath('weekly'), isTrue);
      await db.setPermissionsForUser(
        userId,
        {rabbiId: permission.specificPaths},
        manageablePaths: {
          rabbiId: {'weekly'},
        },
      );
      expect(
        (await db.watchPermissionsForUser(userId).first).single.specificPaths,
        [null, 'weekly'],
      );
    },
  );
}
