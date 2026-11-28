part of 'database.dart';

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 2, max: 50)();

  TextColumn get additionalInfo => text().nullable()();
}

class Devices extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();

  TextColumn get serialNumber => text().unique()();
  TextColumn get sourcePath => text()();
}

class Rabbis extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();

  TextColumn get targetPath => text()();
}

@DataClassName('UserRabbiPermission')
class UserRabbiPermissions extends Table {
  IntColumn get userId => integer().references(Users, #id)();
  IntColumn get rabbiId => integer().references(Rabbis, #id)();
  TextColumn get specificPath => text().nullable()();

  @override
  Set<Column> get primaryKey => {userId, rabbiId};
}

class Transfers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get sourceFile => text()();
  TextColumn get destinationFile => text()();
  DateTimeColumn get timestamp => dateTime()();
}

@DataClassName('AppSetting')
class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  BoolColumn get convertToMp3 => boolean().withDefault(const Constant(false))();
  IntColumn get mp3Bitrate => integer().withDefault(const Constant(128))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Kept separately so existing USB-only installations preserve their data.
class UserAccounts extends Table {
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get loginName => text().nullable().unique()();
  TextColumn get passwordHash => text().nullable()();
  TextColumn get loginMethod => text().withDefault(const Constant('device'))();
  BoolColumn get suspended => boolean().withDefault(const Constant(false))();
  BoolColumn get fullAccess => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {userId};
}

class DevicePolicies extends Table {
  IntColumn get deviceId => integer().references(Devices, #id)();
  BoolColumn get restrictSource =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get suspended => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {deviceId};
}

class PermissionPolicies extends Table {
  IntColumn get userId => integer().references(Users, #id)();
  IntColumn get rabbiId => integer().references(Rabbis, #id)();
  TextColumn get specificPath => text().withDefault(const Constant(''))();
  BoolColumn get canManage => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {userId, rabbiId, specificPath};
}

@DataClassName('SecuritySetting')
class SecuritySettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get adminPasswordHash => text().nullable()();
  TextColumn get moderatorPasswordHash => text().nullable()();
  BoolColumn get waitingRoomEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get waitingRoomRootPath => text().nullable()();
  BoolColumn get allowDocuments =>
      boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {id};
}

class PendingUploads extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get stagingPath => text().unique()();
  TextColumn get destinationDirectory => text()();
  TextColumn get fileName => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get submittedAt => dateTime()();
  TextColumn get state => text().withDefault(const Constant('pending'))();
}
