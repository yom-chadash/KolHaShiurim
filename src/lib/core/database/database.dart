import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
part 'tables.dart';
part 'database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Devices,
    Rabbis,
    UserRabbiPermissions,
    Transfers,
    AppSettings,
    UserAccounts,
    DevicePolicies,
    PermissionPolicies,
    SecuritySettings,
    PendingUploads,
  ],
)
class AppDatabase extends _$AppDatabase {
  final bool _watchExternalChanges;
  final Duration _externalChangeInterval;
  Timer? _externalChangeTimer;
  Future<void>? _externalPoll;
  int? _lastDataVersion;
  bool _closing = false;

  AppDatabase()
    : _watchExternalChanges = true,
      _externalChangeInterval = const Duration(seconds: 2),
      super(_openConnection());
  AppDatabase.forDirectory(
    Directory directory, {
    Duration externalChangeInterval = const Duration(seconds: 2),
  }) : _watchExternalChanges = true,
       _externalChangeInterval = externalChangeInterval,
       super(_openConnection(directory));
  AppDatabase.forTesting(
    super.executor, {
    bool watchExternalChanges = false,
    Duration externalChangeInterval = const Duration(seconds: 2),
  }) : _watchExternalChanges = watchExternalChanges,
       _externalChangeInterval = externalChangeInterval;

  Future<void> _startExternalChangePolling() async {
    if (!_watchExternalChanges || _closing) return;
    _lastDataVersion = (await customSelect(
      'PRAGMA data_version',
    ).getSingle()).read<int>('data_version');
    _externalChangeTimer ??= Timer.periodic(_externalChangeInterval, (_) {
      if (_closing || _externalPoll != null) return;
      _externalPoll = _refreshExternalChanges().whenComplete(
        () => _externalPoll = null,
      );
    });
  }

  Future<void> _refreshExternalChanges() async {
    try {
      final version = (await customSelect(
        'PRAGMA data_version',
      ).getSingle()).read<int>('data_version');
      final previous = _lastDataVersion;
      _lastDataVersion = version;
      // SQLite changes data_version only for commits by another connection.
      // Own writes already notify Drift and must not cause a refresh loop.
      if (!_closing && previous != null && previous != version) {
        notifyUpdates({
          for (final table in allTables) TableUpdate(table.actualTableName),
        });
      }
    } catch (_) {
      // A temporary database lock is retried on the next poll. No state is
      // changed on failure and close waits for any outstanding query.
    }
  }

  @override
  Future<void> close() async {
    _closing = true;
    _externalChangeTimer?.cancel();
    _externalChangeTimer = null;
    await _externalPoll;
    await super.close();
  }

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      beforeOpen: (_) => _startExternalChangePolling(),
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.createTable(appSettings);
        }
        if (from < 3) {
          await m.addColumn(
            userRabbiPermissions,
            userRabbiPermissions.specificPath,
          );
        }
        if (from < 4) {
          await m.addColumn(users, users.additionalInfo);
        }
        if (from < 5) {}
        if (from < 6) {
          await m.alterTable(
            TableMigration(
              devices,
              columnTransformer: {
                devices.id: devices.id,
                devices.userId: devices.userId,
                devices.serialNumber: devices.serialNumber,
                devices.sourcePath: devices.sourcePath,
              },
            ),
          );
        }
        if (from < 7) {
          await m.createTable(userAccounts);
          await m.createTable(devicePolicies);
          await m.createTable(permissionPolicies);
          await m.createTable(securitySettings);
          await m.createTable(pendingUploads);
        }
      },
    );
  }

  Future<List<User>> getAllUsers() => select(users).get();
  Stream<List<User>> watchAllUsers() => select(users).watch();

  Future<int> insertUser(UsersCompanion user) => into(users).insert(user);
  Future<bool> updateUser(UsersCompanion user) => update(users).replace(user);
  Future<int> deleteUser(int id) => transaction(() async {
    final assigned = await (select(
      devices,
    )..where((d) => d.userId.equals(id))).get();
    if (assigned.isNotEmpty) {
      throw StateError('יש להסיר את התקני המשתמש לפני מחיקתו.');
    }
    await (delete(userAccounts)..where((a) => a.userId.equals(id))).go();
    await (delete(permissionPolicies)..where((a) => a.userId.equals(id))).go();
    await (delete(
      userRabbiPermissions,
    )..where((a) => a.userId.equals(id))).go();
    return (delete(users)..where((u) => u.id.equals(id))).go();
  });

  Stream<List<Device>> watchAllDevices() => select(devices).watch();

  Stream<List<DeviceWithUser>> watchAllDevicesWithUser() {
    final query = select(
      devices,
    ).join([innerJoin(users, users.id.equalsExp(devices.userId))]);
    return query.watch().map((rows) {
      return rows.map((row) {
        return DeviceWithUser(
          device: row.readTable(devices),
          user: row.readTable(users),
        );
      }).toList();
    });
  }

  Future<Device?> getDeviceBySerial(String serial) => (select(
    devices,
  )..where((d) => d.serialNumber.equals(serial))).getSingleOrNull();

  Future<int> insertDevice(DevicesCompanion device) =>
      into(devices).insert(device);
  Future<bool> updateDevice(DevicesCompanion device) =>
      update(devices).replace(device);
  Future<int> deleteDevice(int id) => transaction(() async {
    await (delete(devicePolicies)..where((d) => d.deviceId.equals(id))).go();
    return (delete(devices)..where((d) => d.id.equals(id))).go();
  });

  Stream<List<Rabbi>> watchAllRabbis() => select(rabbis).watch();
  Future<int> insertRabbi(RabbisCompanion rabbi) => into(rabbis).insert(rabbi);
  Future<bool> updateRabbi(RabbisCompanion rabbi) =>
      update(rabbis).replace(rabbi);
  Future<int> deleteRabbi(int id) => transaction(() async {
    await (delete(permissionPolicies)..where((p) => p.rabbiId.equals(id))).go();
    await (delete(
      userRabbiPermissions,
    )..where((p) => p.rabbiId.equals(id))).go();
    return (delete(rabbis)..where((r) => r.id.equals(id))).go();
  });

  Stream<List<UserPermissionInfo>> watchPermissionsForUser(int userId) {
    final query = select(userRabbiPermissions).join([
      innerJoin(rabbis, rabbis.id.equalsExp(userRabbiPermissions.rabbiId)),
      leftOuterJoin(
        permissionPolicies,
        permissionPolicies.userId.equalsExp(userRabbiPermissions.userId) &
            permissionPolicies.rabbiId.equalsExp(userRabbiPermissions.rabbiId),
      ),
    ])..where(userRabbiPermissions.userId.equals(userId));
    return query.watch().map((rows) {
      final result = <int, UserPermissionInfo>{};
      for (final row in rows) {
        final permission = row.readTable(userRabbiPermissions);
        final info = result.putIfAbsent(permission.rabbiId, () {
          final raw = permission.specificPath;
          List<String?> paths;
          try {
            paths = raw == null || raw.isEmpty
                ? [null]
                : (json.decode(raw) as List).cast<String?>();
          } catch (_) {
            paths = [raw];
          }
          if (paths.isEmpty) paths = [null];
          return UserPermissionInfo(
            rabbi: row.readTable(rabbis),
            specificPaths: paths,
          );
        });
        final policy = row.readTableOrNull(permissionPolicies);
        if (policy != null) {
          info.managePaths[normalizePermissionPath(policy.specificPath)] =
              policy.canManage;
        }
      }
      return result.values.toList();
    });
  }

  static String normalizePermissionPath(String? value) {
    final text = (value ?? '').trim().replaceAll('\\', '/');
    if (text.isEmpty) return '';
    final normalized = p.posix
        .normalize(text)
        .replaceAll(RegExp(r'^/+|/+$'), '');
    return normalized == '.' ? '' : normalized;
  }

  Future<void> setPermissionsForUser(
    int userId,
    Map<int, List<String?>> permissions, {
    Map<int, Set<String>>? manageablePaths,
  }) async {
    await transaction(() async {
      await (delete(
        permissionPolicies,
      )..where((p) => p.userId.equals(userId))).go();
      await (delete(
        userRabbiPermissions,
      )..where((p) => p.userId.equals(userId))).go();

      for (final entry in permissions.entries) {
        final rabbiId = entry.key;
        final paths = entry.value;
        final cleanPaths = <String?>[];
        final seen = <String>{};
        for (final raw in paths) {
          final path = (raw ?? '').trim();
          final portable = path.replaceAll('\\', '/');
          if (p.posix.isAbsolute(portable) ||
              p.windows.isAbsolute(path) ||
              portable.split('/').contains('..')) {
            throw ArgumentError('נתיב הרשאה חייב להיות יחסי ובתוך תיקיית הרב.');
          }
          final normalized = normalizePermissionPath(path);
          if (seen.add(normalized)) {
            cleanPaths.add(normalized.isEmpty ? null : normalized);
          }
        }
        final specificPathJson = json.encode(cleanPaths);
        await into(userRabbiPermissions).insert(
          UserRabbiPermissionsCompanion.insert(
            userId: userId,
            rabbiId: rabbiId,
            specificPath: Value(specificPathJson),
          ),
        );
        final allowed = cleanPaths.isEmpty ? <String?>[null] : cleanPaths;
        for (final path in allowed) {
          final normalized = normalizePermissionPath(path);
          await into(permissionPolicies).insert(
            PermissionPoliciesCompanion.insert(
              userId: userId,
              rabbiId: rabbiId,
              specificPath: Value(normalized),
              canManage: Value(
                manageablePaths?[rabbiId]?.contains(normalized) ?? false,
              ),
            ),
          );
        }
      }
      await into(userAccounts).insertOnConflictUpdate(
        UserAccountsCompanion(
          userId: Value(userId),
          fullAccess: Value(
            manageablePaths?.values.any((paths) => paths.isNotEmpty) ?? false,
          ),
        ),
      );
    });
  }

  Future<UserAccount> getAccount(int userId) async {
    return await (select(
          userAccounts,
        )..where((a) => a.userId.equals(userId))).getSingleOrNull() ??
        UserAccount(
          userId: userId,
          loginMethod: 'device',
          suspended: false,
          fullAccess: false,
        );
  }

  Future<DevicePolicy> getDevicePolicy(int deviceId) async {
    return await (select(
          devicePolicies,
        )..where((a) => a.deviceId.equals(deviceId))).getSingleOrNull() ??
        DevicePolicy(
          deviceId: deviceId,
          restrictSource: true,
          suspended: false,
        );
  }

  Future<void> saveAccount(UserAccountsCompanion account) =>
      into(userAccounts).insertOnConflictUpdate(account);

  Future<void> saveDevicePolicy(DevicePoliciesCompanion policy) =>
      into(devicePolicies).insertOnConflictUpdate(policy);

  Future<SecuritySetting> getSecuritySettings() async {
    await into(securitySettings).insert(
      SecuritySettingsCompanion.insert(),
      mode: InsertMode.insertOrIgnore,
    );
    return (select(securitySettings)..where((s) => s.id.equals(1))).getSingle();
  }

  Stream<SecuritySetting> watchSecuritySettings() async* {
    await getSecuritySettings();
    yield* (select(
      securitySettings,
    )..where((s) => s.id.equals(1))).watchSingle();
  }

  Future<void> updateSecuritySettings(
    SecuritySettingsCompanion settings,
  ) async {
    await getSecuritySettings();
    await (update(
      securitySettings,
    )..where((s) => s.id.equals(1))).write(settings);
  }

  Future<List<UserRabbiPermission>> getPermissionsForUser(int userId) async {
    final permissions = await (select(
      userRabbiPermissions,
    )..where((p) => p.userId.equals(userId))).get();
    return permissions;
  }

  Future<int> logTransfer(TransfersCompanion transfer) =>
      into(transfers).insert(transfer);

  Future<AppSetting> getAppSettings() async {
    var setting = await (select(
      appSettings,
    )..where((s) => s.id.equals(1))).getSingleOrNull();

    if (setting == null) {
      final defaultSettings = AppSettingsCompanion.insert(id: const Value(1));
      await into(
        appSettings,
      ).insert(defaultSettings, mode: InsertMode.insertOrIgnore);
      setting = await (select(
        appSettings,
      )..where((s) => s.id.equals(1))).getSingle();
    }
    return setting;
  }

  Stream<AppSetting> watchAppSettings() {
    return (select(appSettings)..where((s) => s.id.equals(1))).watchSingle();
  }

  Future<void> updateAppSettings(AppSettingsCompanion settings) {
    return (update(appSettings)..where((s) => s.id.equals(1))).write(settings);
  }
}

class DeviceWithUser {
  final Device device;
  final User user;
  DeviceWithUser({required this.device, required this.user});
}

class UserPermissionInfo {
  final Rabbi rabbi;
  final List<String?> specificPaths;
  final Map<String, bool> managePaths;
  UserPermissionInfo({
    required this.rabbi,
    required this.specificPaths,
    Map<String, bool>? managePaths,
  }) : managePaths = managePaths ?? {};
  bool canManagePath(String? path) =>
      managePaths[AppDatabase.normalizePermissionPath(path)] == true;
}

LazyDatabase _openConnection([Directory? directory]) {
  return LazyDatabase(() async {
    final dbFolder = directory ?? await getApplicationDocumentsDirectory();
    final currentFile = File(p.join(dbFolder.path, 'kol_hashiurim.sqlite'));
    final legacyFile = File(p.join(dbFolder.path, 'torah_shiurim.sqlite'));
    // Open the old file in place, so SQLite also sees any uncheckpointed WAL.
    // Once the current file exists, keep using it rather than replacing data.
    var file = currentFile;
    if (!await currentFile.exists() && await legacyFile.exists()) {
      file = legacyFile;
    }
    return NativeDatabase(
      file,
      setup: (database) {
        database.execute('PRAGMA journal_mode=WAL;');
        database.execute('PRAGMA busy_timeout=5000;');
      },
    );
  });
}
