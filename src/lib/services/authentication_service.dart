import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/models/device_info.dart';
import 'package:kol_hashiurim/services/device_service.dart';
import 'package:kol_hashiurim/services/password_service.dart';

class AuthenticationException implements Exception {
  final String message;
  const AuthenticationException(this.message);
  @override
  String toString() => message;
}

class SessionAccess {
  final bool viaPassword;

  /// UI summary only: at least one permitted path is manageable.
  /// A file action must still check fresh UserPermissionInfo.canManagePath.
  final bool fullAccess;
  final bool restrictSource;
  final bool isGuest;
  const SessionAccess({
    this.viaPassword = false,
    this.fullAccess = false,
    this.restrictSource = true,
    this.isGuest = false,
  });
}

class AuthenticatedUser {
  final User user;
  final Device device;
  final String mountPath;
  final SessionAccess access;
  const AuthenticatedUser({
    required this.user,
    required this.device,
    required this.mountPath,
    required this.access,
  });
}

class DeviceLoginCandidate {
  final User user;
  final Device device;
  final ConnectedDeviceInfo connected;
  final bool requiresPassword;
  const DeviceLoginCandidate({
    required this.user,
    required this.device,
    required this.connected,
    required this.requiresPassword,
  });
}

class AuthenticationService {
  final AppDatabase database;
  final DeviceService devices;
  final PasswordService passwords;
  final DateTime Function() _now;
  final Map<String, (int, DateTime?)> _attempts = {};

  AuthenticationService(
    this.database,
    this.devices,
    this.passwords, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static String normalizeLogin(String value) => value.trim().toLowerCase();
  static String normalizeSerial(String value) =>
      value.replaceAll('-', '').trim().toUpperCase();
  static bool _sameDrive(ConnectedDeviceInfo a, ConnectedDeviceInfo b) =>
      normalizeSerial(a.serialNumber) == normalizeSerial(b.serialNumber) &&
      p.equals(p.normalize(a.mountPath), p.normalize(b.mountPath));

  void _checkAttempts(String key) {
    final until = _attempts[key]?.$2;
    if (until != null && until.isAfter(_now())) {
      throw const AuthenticationException(
        'ניסיונות כניסה רבים מדי. יש להמתין חצי דקה ולנסות שוב.',
      );
    }
  }

  void _recordFailure(String key) {
    final entry = _attempts[key];
    final count = entry?.$2 != null && !entry!.$2!.isAfter(_now())
        ? 1
        : (entry?.$1 ?? 0) + 1;
    _attempts[key] = (
      count,
      count >= 5 ? _now().add(const Duration(seconds: 30)) : null,
    );
  }

  Future<void> _verify(String key, String password, String? hash) async {
    _checkAttempts(key);
    if (!await passwords.verify(password, hash)) {
      _recordFailure(key);
      throw const AuthenticationException(
        'פרטי הכניסה אינם נכונים או שהחשבון אינו זמין.',
      );
    }
    _attempts.remove(key);
  }

  Future<Device?> _registeredDevice(String serial) async {
    final normalized = normalizeSerial(serial);
    final candidates = await database.select(database.devices).get();
    for (final candidate in candidates) {
      if (normalizeSerial(candidate.serialNumber) == normalized) {
        return candidate;
      }
    }
    return null;
  }

  Future<User?> _user(int id) => (database.select(
    database.users,
  )..where((u) => u.id.equals(id))).getSingleOrNull();

  Future<List<DeviceLoginCandidate>> scanAuthorizedDevices() async {
    final connected = await devices.getConnectedDevices();
    final result = <DeviceLoginCandidate>[];
    for (final drive in connected) {
      final device = await _registeredDevice(drive.serialNumber);
      if (device == null) continue;
      final account = await database.getAccount(device.userId);
      final policy = await database.getDevicePolicy(device.id);
      final user = await _user(device.userId);
      if (user == null ||
          account.suspended ||
          policy.suspended ||
          !const ['device', 'either', 'both'].contains(account.loginMethod)) {
        continue;
      }
      result.add(
        DeviceLoginCandidate(
          user: user,
          device: device,
          connected: drive,
          requiresPassword: account.loginMethod == 'both',
        ),
      );
    }
    return result;
  }

  Future<ConnectedDeviceInfo> _freshDrive(ConnectedDeviceInfo drive) async {
    final connected = await devices.getConnectedDevices();
    for (final current in connected) {
      if (_sameDrive(current, drive)) return current;
    }
    throw const AuthenticationException(
      'ההתקן הוסר או הוחלף. יש לסרוק ולהתחבר שוב.',
    );
  }

  Future<AuthenticatedUser> loginWithDevice(
    ConnectedDeviceInfo drive, {
    String password = '',
  }) async {
    await _freshDrive(drive);
    final device = await _registeredDevice(drive.serialNumber);
    if (device == null) {
      throw const AuthenticationException('ההתקן אינו מורשה.');
    }
    final account = await database.getAccount(device.userId);
    final policy = await database.getDevicePolicy(device.id);
    final user = await _user(device.userId);
    if (user == null ||
        account.suspended ||
        policy.suspended ||
        !const ['device', 'either', 'both'].contains(account.loginMethod)) {
      throw const AuthenticationException(
        'ההתקן או החשבון אינם מורשים לכניסה.',
      );
    }
    final needsPassword = account.loginMethod == 'both';
    if (needsPassword) {
      await _verify('user:${user.id}', password, account.passwordHash);
    }
    return AuthenticatedUser(
      user: user,
      device: device,
      mountPath: drive.mountPath,
      access: SessionAccess(
        viaPassword: needsPassword,
        fullAccess: account.fullAccess,
        restrictSource: policy.restrictSource,
      ),
    );
  }

  Future<AuthenticatedUser> loginWithPassword(
    String loginName,
    String password,
    ConnectedDeviceInfo drive,
  ) async {
    final normalized = normalizeLogin(loginName);
    _checkAttempts('login:$normalized');
    final account = await (database.select(
      database.userAccounts,
    )..where((a) => a.loginName.equals(normalized))).getSingleOrNull();
    if (account == null ||
        account.suspended ||
        !const ['password', 'either', 'both'].contains(account.loginMethod)) {
      _recordFailure('login:$normalized');
      throw const AuthenticationException(
        'פרטי הכניסה אינם נכונים או שהחשבון אינו זמין.',
      );
    }
    await _verify('login:$normalized', password, account.passwordHash);
    await _freshDrive(drive);
    final user = await _user(account.userId);
    if (user == null) throw const AuthenticationException('החשבון אינו זמין.');
    if (account.loginMethod == 'both') {
      final registered = await _registeredDevice(drive.serialNumber);
      if (registered == null || registered.userId != user.id) {
        throw const AuthenticationException(
          'נדרשים גם הסיסמה וגם ההתקן המשויך לחשבון.',
        );
      }
      final policy = await database.getDevicePolicy(registered.id);
      if (policy.suspended) throw const AuthenticationException('ההתקן מושהה.');
      return AuthenticatedUser(
        user: user,
        device: registered,
        mountPath: drive.mountPath,
        access: SessionAccess(
          viaPassword: true,
          fullAccess: account.fullAccess,
          restrictSource: policy.restrictSource,
        ),
      );
    }
    return AuthenticatedUser(
      user: user,
      device: Device(
        id: -1,
        userId: user.id,
        serialNumber: drive.serialNumber,
        sourcePath: '',
      ),
      mountPath: drive.mountPath,
      access: SessionAccess(
        viaPassword: true,
        fullAccess: account.fullAccess,
        restrictSource: false,
      ),
    );
  }

  Future<void> validateSession(AuthenticatedUser session) async {
    await _freshDrive(
      ConnectedDeviceInfo(
        mountPath: session.mountPath,
        serialNumber: session.device.serialNumber,
      ),
    );
    final account = await database.getAccount(session.user.id);
    if (await _user(session.user.id) == null || account.suspended) {
      throw const AuthenticationException(
        'החשבון הושהה או הוסר. יש להתחבר שוב.',
      );
    }
    if (session.device.id < 0) {
      if (!session.access.viaPassword ||
          !const ['password', 'either'].contains(account.loginMethod)) {
        throw const AuthenticationException(
          'שיטת הכניסה לחשבון השתנתה. יש להתחבר שוב.',
        );
      }
    } else {
      final current = await _registeredDevice(session.device.serialNumber);
      final policy = await database.getDevicePolicy(session.device.id);
      if (current == null ||
          current.id != session.device.id ||
          current.userId != session.user.id ||
          current.sourcePath != session.device.sourcePath ||
          policy.suspended ||
          policy.restrictSource != session.access.restrictSource ||
          !const ['device', 'either', 'both'].contains(account.loginMethod) ||
          (account.loginMethod == 'both' && !session.access.viaPassword)) {
        throw const AuthenticationException(
          'הרשאת ההתקן השתנתה. יש להתחבר שוב.',
        );
      }
    }
  }

  Future<bool> administratorConfigured() async =>
      (await database.getSecuritySettings()).adminPasswordHash != null;

  Future<void> setupAdministrator(String password) async {
    final hash = await passwords.hash(password);
    await database.transaction(() async {
      if (await administratorConfigured()) {
        throw const AuthenticationException(
          'סיסמת מנהל כבר הוגדרה. יש להתחבר באמצעותה.',
        );
      }
      await database.updateSecuritySettings(
        SecuritySettingsCompanion(adminPasswordHash: Value(hash)),
      );
    });
  }

  Future<void> authenticateAdministrator(String password) async => _verify(
    'administrator',
    password,
    (await database.getSecuritySettings()).adminPasswordHash,
  );

  Future<void> authenticateModerator(String password) async => _verify(
    'moderator',
    password,
    (await database.getSecuritySettings()).moderatorPasswordHash,
  );

  Future<void> changeAdministratorPassword(
    String current,
    String replacement,
  ) async {
    await authenticateAdministrator(current);
    final hash = await passwords.hash(replacement);
    await database.updateSecuritySettings(
      SecuritySettingsCompanion(adminPasswordHash: Value(hash)),
    );
  }
}
