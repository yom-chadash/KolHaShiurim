// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _additionalInfoMeta = const VerificationMeta(
    'additionalInfo',
  );
  @override
  late final GeneratedColumn<String> additionalInfo = GeneratedColumn<String>(
    'additional_info',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, additionalInfo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('additional_info')) {
      context.handle(
        _additionalInfoMeta,
        additionalInfo.isAcceptableOrUnknown(
          data['additional_info']!,
          _additionalInfoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      additionalInfo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}additional_info'],
      ),
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final int id;
  final String name;
  final String? additionalInfo;
  const User({required this.id, required this.name, this.additionalInfo});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || additionalInfo != null) {
      map['additional_info'] = Variable<String>(additionalInfo);
    }
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      name: Value(name),
      additionalInfo: additionalInfo == null && nullToAbsent
          ? const Value.absent()
          : Value(additionalInfo),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      additionalInfo: serializer.fromJson<String?>(json['additionalInfo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'additionalInfo': serializer.toJson<String?>(additionalInfo),
    };
  }

  User copyWith({
    int? id,
    String? name,
    Value<String?> additionalInfo = const Value.absent(),
  }) => User(
    id: id ?? this.id,
    name: name ?? this.name,
    additionalInfo: additionalInfo.present
        ? additionalInfo.value
        : this.additionalInfo,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      additionalInfo: data.additionalInfo.present
          ? data.additionalInfo.value
          : this.additionalInfo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('additionalInfo: $additionalInfo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, additionalInfo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.name == this.name &&
          other.additionalInfo == this.additionalInfo);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> additionalInfo;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.additionalInfo = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.additionalInfo = const Value.absent(),
  }) : name = Value(name);
  static Insertable<User> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? additionalInfo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (additionalInfo != null) 'additional_info': additionalInfo,
    });
  }

  UsersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? additionalInfo,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (additionalInfo.present) {
      map['additional_info'] = Variable<String>(additionalInfo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('additionalInfo: $additionalInfo')
          ..write(')'))
        .toString();
  }
}

class $DevicesTable extends Devices with TableInfo<$DevicesTable, Device> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _serialNumberMeta = const VerificationMeta(
    'serialNumber',
  );
  @override
  late final GeneratedColumn<String> serialNumber = GeneratedColumn<String>(
    'serial_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sourcePathMeta = const VerificationMeta(
    'sourcePath',
  );
  @override
  late final GeneratedColumn<String> sourcePath = GeneratedColumn<String>(
    'source_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, userId, serialNumber, sourcePath];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Device> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('serial_number')) {
      context.handle(
        _serialNumberMeta,
        serialNumber.isAcceptableOrUnknown(
          data['serial_number']!,
          _serialNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serialNumberMeta);
    }
    if (data.containsKey('source_path')) {
      context.handle(
        _sourcePathMeta,
        sourcePath.isAcceptableOrUnknown(data['source_path']!, _sourcePathMeta),
      );
    } else if (isInserting) {
      context.missing(_sourcePathMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Device map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Device(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      serialNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serial_number'],
      )!,
      sourcePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_path'],
      )!,
    );
  }

  @override
  $DevicesTable createAlias(String alias) {
    return $DevicesTable(attachedDatabase, alias);
  }
}

class Device extends DataClass implements Insertable<Device> {
  final int id;
  final int userId;
  final String serialNumber;
  final String sourcePath;
  const Device({
    required this.id,
    required this.userId,
    required this.serialNumber,
    required this.sourcePath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<int>(userId);
    map['serial_number'] = Variable<String>(serialNumber);
    map['source_path'] = Variable<String>(sourcePath);
    return map;
  }

  DevicesCompanion toCompanion(bool nullToAbsent) {
    return DevicesCompanion(
      id: Value(id),
      userId: Value(userId),
      serialNumber: Value(serialNumber),
      sourcePath: Value(sourcePath),
    );
  }

  factory Device.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Device(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int>(json['userId']),
      serialNumber: serializer.fromJson<String>(json['serialNumber']),
      sourcePath: serializer.fromJson<String>(json['sourcePath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int>(userId),
      'serialNumber': serializer.toJson<String>(serialNumber),
      'sourcePath': serializer.toJson<String>(sourcePath),
    };
  }

  Device copyWith({
    int? id,
    int? userId,
    String? serialNumber,
    String? sourcePath,
  }) => Device(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    serialNumber: serialNumber ?? this.serialNumber,
    sourcePath: sourcePath ?? this.sourcePath,
  );
  Device copyWithCompanion(DevicesCompanion data) {
    return Device(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      serialNumber: data.serialNumber.present
          ? data.serialNumber.value
          : this.serialNumber,
      sourcePath: data.sourcePath.present
          ? data.sourcePath.value
          : this.sourcePath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Device(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('sourcePath: $sourcePath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, serialNumber, sourcePath);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Device &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.serialNumber == this.serialNumber &&
          other.sourcePath == this.sourcePath);
}

class DevicesCompanion extends UpdateCompanion<Device> {
  final Value<int> id;
  final Value<int> userId;
  final Value<String> serialNumber;
  final Value<String> sourcePath;
  const DevicesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.sourcePath = const Value.absent(),
  });
  DevicesCompanion.insert({
    this.id = const Value.absent(),
    required int userId,
    required String serialNumber,
    required String sourcePath,
  }) : userId = Value(userId),
       serialNumber = Value(serialNumber),
       sourcePath = Value(sourcePath);
  static Insertable<Device> custom({
    Expression<int>? id,
    Expression<int>? userId,
    Expression<String>? serialNumber,
    Expression<String>? sourcePath,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (serialNumber != null) 'serial_number': serialNumber,
      if (sourcePath != null) 'source_path': sourcePath,
    });
  }

  DevicesCompanion copyWith({
    Value<int>? id,
    Value<int>? userId,
    Value<String>? serialNumber,
    Value<String>? sourcePath,
  }) {
    return DevicesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      serialNumber: serialNumber ?? this.serialNumber,
      sourcePath: sourcePath ?? this.sourcePath,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (serialNumber.present) {
      map['serial_number'] = Variable<String>(serialNumber.value);
    }
    if (sourcePath.present) {
      map['source_path'] = Variable<String>(sourcePath.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('sourcePath: $sourcePath')
          ..write(')'))
        .toString();
  }
}

class $RabbisTable extends Rabbis with TableInfo<$RabbisTable, Rabbi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RabbisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _targetPathMeta = const VerificationMeta(
    'targetPath',
  );
  @override
  late final GeneratedColumn<String> targetPath = GeneratedColumn<String>(
    'target_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, targetPath];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rabbis';
  @override
  VerificationContext validateIntegrity(
    Insertable<Rabbi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target_path')) {
      context.handle(
        _targetPathMeta,
        targetPath.isAcceptableOrUnknown(data['target_path']!, _targetPathMeta),
      );
    } else if (isInserting) {
      context.missing(_targetPathMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Rabbi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Rabbi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      targetPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_path'],
      )!,
    );
  }

  @override
  $RabbisTable createAlias(String alias) {
    return $RabbisTable(attachedDatabase, alias);
  }
}

class Rabbi extends DataClass implements Insertable<Rabbi> {
  final int id;
  final String name;
  final String targetPath;
  const Rabbi({required this.id, required this.name, required this.targetPath});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['target_path'] = Variable<String>(targetPath);
    return map;
  }

  RabbisCompanion toCompanion(bool nullToAbsent) {
    return RabbisCompanion(
      id: Value(id),
      name: Value(name),
      targetPath: Value(targetPath),
    );
  }

  factory Rabbi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Rabbi(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      targetPath: serializer.fromJson<String>(json['targetPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'targetPath': serializer.toJson<String>(targetPath),
    };
  }

  Rabbi copyWith({int? id, String? name, String? targetPath}) => Rabbi(
    id: id ?? this.id,
    name: name ?? this.name,
    targetPath: targetPath ?? this.targetPath,
  );
  Rabbi copyWithCompanion(RabbisCompanion data) {
    return Rabbi(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      targetPath: data.targetPath.present
          ? data.targetPath.value
          : this.targetPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Rabbi(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetPath: $targetPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, targetPath);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Rabbi &&
          other.id == this.id &&
          other.name == this.name &&
          other.targetPath == this.targetPath);
}

class RabbisCompanion extends UpdateCompanion<Rabbi> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> targetPath;
  const RabbisCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.targetPath = const Value.absent(),
  });
  RabbisCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String targetPath,
  }) : name = Value(name),
       targetPath = Value(targetPath);
  static Insertable<Rabbi> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? targetPath,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (targetPath != null) 'target_path': targetPath,
    });
  }

  RabbisCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? targetPath,
  }) {
    return RabbisCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      targetPath: targetPath ?? this.targetPath,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (targetPath.present) {
      map['target_path'] = Variable<String>(targetPath.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RabbisCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetPath: $targetPath')
          ..write(')'))
        .toString();
  }
}

class $UserRabbiPermissionsTable extends UserRabbiPermissions
    with TableInfo<$UserRabbiPermissionsTable, UserRabbiPermission> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserRabbiPermissionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _rabbiIdMeta = const VerificationMeta(
    'rabbiId',
  );
  @override
  late final GeneratedColumn<int> rabbiId = GeneratedColumn<int>(
    'rabbi_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES rabbis (id)',
    ),
  );
  static const VerificationMeta _specificPathMeta = const VerificationMeta(
    'specificPath',
  );
  @override
  late final GeneratedColumn<String> specificPath = GeneratedColumn<String>(
    'specific_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, rabbiId, specificPath];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_rabbi_permissions';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserRabbiPermission> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('rabbi_id')) {
      context.handle(
        _rabbiIdMeta,
        rabbiId.isAcceptableOrUnknown(data['rabbi_id']!, _rabbiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rabbiIdMeta);
    }
    if (data.containsKey('specific_path')) {
      context.handle(
        _specificPathMeta,
        specificPath.isAcceptableOrUnknown(
          data['specific_path']!,
          _specificPathMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, rabbiId};
  @override
  UserRabbiPermission map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserRabbiPermission(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      rabbiId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rabbi_id'],
      )!,
      specificPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}specific_path'],
      ),
    );
  }

  @override
  $UserRabbiPermissionsTable createAlias(String alias) {
    return $UserRabbiPermissionsTable(attachedDatabase, alias);
  }
}

class UserRabbiPermission extends DataClass
    implements Insertable<UserRabbiPermission> {
  final int userId;
  final int rabbiId;
  final String? specificPath;
  const UserRabbiPermission({
    required this.userId,
    required this.rabbiId,
    this.specificPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<int>(userId);
    map['rabbi_id'] = Variable<int>(rabbiId);
    if (!nullToAbsent || specificPath != null) {
      map['specific_path'] = Variable<String>(specificPath);
    }
    return map;
  }

  UserRabbiPermissionsCompanion toCompanion(bool nullToAbsent) {
    return UserRabbiPermissionsCompanion(
      userId: Value(userId),
      rabbiId: Value(rabbiId),
      specificPath: specificPath == null && nullToAbsent
          ? const Value.absent()
          : Value(specificPath),
    );
  }

  factory UserRabbiPermission.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserRabbiPermission(
      userId: serializer.fromJson<int>(json['userId']),
      rabbiId: serializer.fromJson<int>(json['rabbiId']),
      specificPath: serializer.fromJson<String?>(json['specificPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<int>(userId),
      'rabbiId': serializer.toJson<int>(rabbiId),
      'specificPath': serializer.toJson<String?>(specificPath),
    };
  }

  UserRabbiPermission copyWith({
    int? userId,
    int? rabbiId,
    Value<String?> specificPath = const Value.absent(),
  }) => UserRabbiPermission(
    userId: userId ?? this.userId,
    rabbiId: rabbiId ?? this.rabbiId,
    specificPath: specificPath.present ? specificPath.value : this.specificPath,
  );
  UserRabbiPermission copyWithCompanion(UserRabbiPermissionsCompanion data) {
    return UserRabbiPermission(
      userId: data.userId.present ? data.userId.value : this.userId,
      rabbiId: data.rabbiId.present ? data.rabbiId.value : this.rabbiId,
      specificPath: data.specificPath.present
          ? data.specificPath.value
          : this.specificPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserRabbiPermission(')
          ..write('userId: $userId, ')
          ..write('rabbiId: $rabbiId, ')
          ..write('specificPath: $specificPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, rabbiId, specificPath);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserRabbiPermission &&
          other.userId == this.userId &&
          other.rabbiId == this.rabbiId &&
          other.specificPath == this.specificPath);
}

class UserRabbiPermissionsCompanion
    extends UpdateCompanion<UserRabbiPermission> {
  final Value<int> userId;
  final Value<int> rabbiId;
  final Value<String?> specificPath;
  final Value<int> rowid;
  const UserRabbiPermissionsCompanion({
    this.userId = const Value.absent(),
    this.rabbiId = const Value.absent(),
    this.specificPath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserRabbiPermissionsCompanion.insert({
    required int userId,
    required int rabbiId,
    this.specificPath = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       rabbiId = Value(rabbiId);
  static Insertable<UserRabbiPermission> custom({
    Expression<int>? userId,
    Expression<int>? rabbiId,
    Expression<String>? specificPath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (rabbiId != null) 'rabbi_id': rabbiId,
      if (specificPath != null) 'specific_path': specificPath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserRabbiPermissionsCompanion copyWith({
    Value<int>? userId,
    Value<int>? rabbiId,
    Value<String?>? specificPath,
    Value<int>? rowid,
  }) {
    return UserRabbiPermissionsCompanion(
      userId: userId ?? this.userId,
      rabbiId: rabbiId ?? this.rabbiId,
      specificPath: specificPath ?? this.specificPath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (rabbiId.present) {
      map['rabbi_id'] = Variable<int>(rabbiId.value);
    }
    if (specificPath.present) {
      map['specific_path'] = Variable<String>(specificPath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserRabbiPermissionsCompanion(')
          ..write('userId: $userId, ')
          ..write('rabbiId: $rabbiId, ')
          ..write('specificPath: $specificPath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransfersTable extends Transfers
    with TableInfo<$TransfersTable, Transfer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransfersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _sourceFileMeta = const VerificationMeta(
    'sourceFile',
  );
  @override
  late final GeneratedColumn<String> sourceFile = GeneratedColumn<String>(
    'source_file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _destinationFileMeta = const VerificationMeta(
    'destinationFile',
  );
  @override
  late final GeneratedColumn<String> destinationFile = GeneratedColumn<String>(
    'destination_file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    sourceFile,
    destinationFile,
    timestamp,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transfers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transfer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('source_file')) {
      context.handle(
        _sourceFileMeta,
        sourceFile.isAcceptableOrUnknown(data['source_file']!, _sourceFileMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceFileMeta);
    }
    if (data.containsKey('destination_file')) {
      context.handle(
        _destinationFileMeta,
        destinationFile.isAcceptableOrUnknown(
          data['destination_file']!,
          _destinationFileMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationFileMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transfer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transfer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      sourceFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_file'],
      )!,
      destinationFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_file'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
    );
  }

  @override
  $TransfersTable createAlias(String alias) {
    return $TransfersTable(attachedDatabase, alias);
  }
}

class Transfer extends DataClass implements Insertable<Transfer> {
  final int id;
  final int userId;
  final String sourceFile;
  final String destinationFile;
  final DateTime timestamp;
  const Transfer({
    required this.id,
    required this.userId,
    required this.sourceFile,
    required this.destinationFile,
    required this.timestamp,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<int>(userId);
    map['source_file'] = Variable<String>(sourceFile);
    map['destination_file'] = Variable<String>(destinationFile);
    map['timestamp'] = Variable<DateTime>(timestamp);
    return map;
  }

  TransfersCompanion toCompanion(bool nullToAbsent) {
    return TransfersCompanion(
      id: Value(id),
      userId: Value(userId),
      sourceFile: Value(sourceFile),
      destinationFile: Value(destinationFile),
      timestamp: Value(timestamp),
    );
  }

  factory Transfer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transfer(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int>(json['userId']),
      sourceFile: serializer.fromJson<String>(json['sourceFile']),
      destinationFile: serializer.fromJson<String>(json['destinationFile']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int>(userId),
      'sourceFile': serializer.toJson<String>(sourceFile),
      'destinationFile': serializer.toJson<String>(destinationFile),
      'timestamp': serializer.toJson<DateTime>(timestamp),
    };
  }

  Transfer copyWith({
    int? id,
    int? userId,
    String? sourceFile,
    String? destinationFile,
    DateTime? timestamp,
  }) => Transfer(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    sourceFile: sourceFile ?? this.sourceFile,
    destinationFile: destinationFile ?? this.destinationFile,
    timestamp: timestamp ?? this.timestamp,
  );
  Transfer copyWithCompanion(TransfersCompanion data) {
    return Transfer(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      sourceFile: data.sourceFile.present
          ? data.sourceFile.value
          : this.sourceFile,
      destinationFile: data.destinationFile.present
          ? data.destinationFile.value
          : this.destinationFile,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transfer(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('sourceFile: $sourceFile, ')
          ..write('destinationFile: $destinationFile, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, sourceFile, destinationFile, timestamp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transfer &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.sourceFile == this.sourceFile &&
          other.destinationFile == this.destinationFile &&
          other.timestamp == this.timestamp);
}

class TransfersCompanion extends UpdateCompanion<Transfer> {
  final Value<int> id;
  final Value<int> userId;
  final Value<String> sourceFile;
  final Value<String> destinationFile;
  final Value<DateTime> timestamp;
  const TransfersCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.sourceFile = const Value.absent(),
    this.destinationFile = const Value.absent(),
    this.timestamp = const Value.absent(),
  });
  TransfersCompanion.insert({
    this.id = const Value.absent(),
    required int userId,
    required String sourceFile,
    required String destinationFile,
    required DateTime timestamp,
  }) : userId = Value(userId),
       sourceFile = Value(sourceFile),
       destinationFile = Value(destinationFile),
       timestamp = Value(timestamp);
  static Insertable<Transfer> custom({
    Expression<int>? id,
    Expression<int>? userId,
    Expression<String>? sourceFile,
    Expression<String>? destinationFile,
    Expression<DateTime>? timestamp,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (sourceFile != null) 'source_file': sourceFile,
      if (destinationFile != null) 'destination_file': destinationFile,
      if (timestamp != null) 'timestamp': timestamp,
    });
  }

  TransfersCompanion copyWith({
    Value<int>? id,
    Value<int>? userId,
    Value<String>? sourceFile,
    Value<String>? destinationFile,
    Value<DateTime>? timestamp,
  }) {
    return TransfersCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sourceFile: sourceFile ?? this.sourceFile,
      destinationFile: destinationFile ?? this.destinationFile,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (sourceFile.present) {
      map['source_file'] = Variable<String>(sourceFile.value);
    }
    if (destinationFile.present) {
      map['destination_file'] = Variable<String>(destinationFile.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransfersCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('sourceFile: $sourceFile, ')
          ..write('destinationFile: $destinationFile, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _convertToMp3Meta = const VerificationMeta(
    'convertToMp3',
  );
  @override
  late final GeneratedColumn<bool> convertToMp3 = GeneratedColumn<bool>(
    'convert_to_mp3',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("convert_to_mp3" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _mp3BitrateMeta = const VerificationMeta(
    'mp3Bitrate',
  );
  @override
  late final GeneratedColumn<int> mp3Bitrate = GeneratedColumn<int>(
    'mp3_bitrate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(128),
  );
  @override
  List<GeneratedColumn> get $columns => [id, convertToMp3, mp3Bitrate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('convert_to_mp3')) {
      context.handle(
        _convertToMp3Meta,
        convertToMp3.isAcceptableOrUnknown(
          data['convert_to_mp3']!,
          _convertToMp3Meta,
        ),
      );
    }
    if (data.containsKey('mp3_bitrate')) {
      context.handle(
        _mp3BitrateMeta,
        mp3Bitrate.isAcceptableOrUnknown(data['mp3_bitrate']!, _mp3BitrateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      convertToMp3: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}convert_to_mp3'],
      )!,
      mp3Bitrate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mp3_bitrate'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final bool convertToMp3;
  final int mp3Bitrate;
  const AppSetting({
    required this.id,
    required this.convertToMp3,
    required this.mp3Bitrate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['convert_to_mp3'] = Variable<bool>(convertToMp3);
    map['mp3_bitrate'] = Variable<int>(mp3Bitrate);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      convertToMp3: Value(convertToMp3),
      mp3Bitrate: Value(mp3Bitrate),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      convertToMp3: serializer.fromJson<bool>(json['convertToMp3']),
      mp3Bitrate: serializer.fromJson<int>(json['mp3Bitrate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'convertToMp3': serializer.toJson<bool>(convertToMp3),
      'mp3Bitrate': serializer.toJson<int>(mp3Bitrate),
    };
  }

  AppSetting copyWith({int? id, bool? convertToMp3, int? mp3Bitrate}) =>
      AppSetting(
        id: id ?? this.id,
        convertToMp3: convertToMp3 ?? this.convertToMp3,
        mp3Bitrate: mp3Bitrate ?? this.mp3Bitrate,
      );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      convertToMp3: data.convertToMp3.present
          ? data.convertToMp3.value
          : this.convertToMp3,
      mp3Bitrate: data.mp3Bitrate.present
          ? data.mp3Bitrate.value
          : this.mp3Bitrate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('convertToMp3: $convertToMp3, ')
          ..write('mp3Bitrate: $mp3Bitrate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, convertToMp3, mp3Bitrate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.convertToMp3 == this.convertToMp3 &&
          other.mp3Bitrate == this.mp3Bitrate);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<bool> convertToMp3;
  final Value<int> mp3Bitrate;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.convertToMp3 = const Value.absent(),
    this.mp3Bitrate = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.convertToMp3 = const Value.absent(),
    this.mp3Bitrate = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<bool>? convertToMp3,
    Expression<int>? mp3Bitrate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (convertToMp3 != null) 'convert_to_mp3': convertToMp3,
      if (mp3Bitrate != null) 'mp3_bitrate': mp3Bitrate,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<bool>? convertToMp3,
    Value<int>? mp3Bitrate,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      convertToMp3: convertToMp3 ?? this.convertToMp3,
      mp3Bitrate: mp3Bitrate ?? this.mp3Bitrate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (convertToMp3.present) {
      map['convert_to_mp3'] = Variable<bool>(convertToMp3.value);
    }
    if (mp3Bitrate.present) {
      map['mp3_bitrate'] = Variable<int>(mp3Bitrate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('convertToMp3: $convertToMp3, ')
          ..write('mp3Bitrate: $mp3Bitrate')
          ..write(')'))
        .toString();
  }
}

class $UserAccountsTable extends UserAccounts
    with TableInfo<$UserAccountsTable, UserAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _loginNameMeta = const VerificationMeta(
    'loginName',
  );
  @override
  late final GeneratedColumn<String> loginName = GeneratedColumn<String>(
    'login_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loginMethodMeta = const VerificationMeta(
    'loginMethod',
  );
  @override
  late final GeneratedColumn<String> loginMethod = GeneratedColumn<String>(
    'login_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('device'),
  );
  static const VerificationMeta _suspendedMeta = const VerificationMeta(
    'suspended',
  );
  @override
  late final GeneratedColumn<bool> suspended = GeneratedColumn<bool>(
    'suspended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("suspended" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fullAccessMeta = const VerificationMeta(
    'fullAccess',
  );
  @override
  late final GeneratedColumn<bool> fullAccess = GeneratedColumn<bool>(
    'full_access',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("full_access" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    loginName,
    passwordHash,
    loginMethod,
    suspended,
    fullAccess,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserAccount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('login_name')) {
      context.handle(
        _loginNameMeta,
        loginName.isAcceptableOrUnknown(data['login_name']!, _loginNameMeta),
      );
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    }
    if (data.containsKey('login_method')) {
      context.handle(
        _loginMethodMeta,
        loginMethod.isAcceptableOrUnknown(
          data['login_method']!,
          _loginMethodMeta,
        ),
      );
    }
    if (data.containsKey('suspended')) {
      context.handle(
        _suspendedMeta,
        suspended.isAcceptableOrUnknown(data['suspended']!, _suspendedMeta),
      );
    }
    if (data.containsKey('full_access')) {
      context.handle(
        _fullAccessMeta,
        fullAccess.isAcceptableOrUnknown(data['full_access']!, _fullAccessMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  UserAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserAccount(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      loginName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login_name'],
      ),
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      ),
      loginMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login_method'],
      )!,
      suspended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}suspended'],
      )!,
      fullAccess: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}full_access'],
      )!,
    );
  }

  @override
  $UserAccountsTable createAlias(String alias) {
    return $UserAccountsTable(attachedDatabase, alias);
  }
}

class UserAccount extends DataClass implements Insertable<UserAccount> {
  final int userId;
  final String? loginName;
  final String? passwordHash;
  final String loginMethod;
  final bool suspended;
  final bool fullAccess;
  const UserAccount({
    required this.userId,
    this.loginName,
    this.passwordHash,
    required this.loginMethod,
    required this.suspended,
    required this.fullAccess,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<int>(userId);
    if (!nullToAbsent || loginName != null) {
      map['login_name'] = Variable<String>(loginName);
    }
    if (!nullToAbsent || passwordHash != null) {
      map['password_hash'] = Variable<String>(passwordHash);
    }
    map['login_method'] = Variable<String>(loginMethod);
    map['suspended'] = Variable<bool>(suspended);
    map['full_access'] = Variable<bool>(fullAccess);
    return map;
  }

  UserAccountsCompanion toCompanion(bool nullToAbsent) {
    return UserAccountsCompanion(
      userId: Value(userId),
      loginName: loginName == null && nullToAbsent
          ? const Value.absent()
          : Value(loginName),
      passwordHash: passwordHash == null && nullToAbsent
          ? const Value.absent()
          : Value(passwordHash),
      loginMethod: Value(loginMethod),
      suspended: Value(suspended),
      fullAccess: Value(fullAccess),
    );
  }

  factory UserAccount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserAccount(
      userId: serializer.fromJson<int>(json['userId']),
      loginName: serializer.fromJson<String?>(json['loginName']),
      passwordHash: serializer.fromJson<String?>(json['passwordHash']),
      loginMethod: serializer.fromJson<String>(json['loginMethod']),
      suspended: serializer.fromJson<bool>(json['suspended']),
      fullAccess: serializer.fromJson<bool>(json['fullAccess']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<int>(userId),
      'loginName': serializer.toJson<String?>(loginName),
      'passwordHash': serializer.toJson<String?>(passwordHash),
      'loginMethod': serializer.toJson<String>(loginMethod),
      'suspended': serializer.toJson<bool>(suspended),
      'fullAccess': serializer.toJson<bool>(fullAccess),
    };
  }

  UserAccount copyWith({
    int? userId,
    Value<String?> loginName = const Value.absent(),
    Value<String?> passwordHash = const Value.absent(),
    String? loginMethod,
    bool? suspended,
    bool? fullAccess,
  }) => UserAccount(
    userId: userId ?? this.userId,
    loginName: loginName.present ? loginName.value : this.loginName,
    passwordHash: passwordHash.present ? passwordHash.value : this.passwordHash,
    loginMethod: loginMethod ?? this.loginMethod,
    suspended: suspended ?? this.suspended,
    fullAccess: fullAccess ?? this.fullAccess,
  );
  UserAccount copyWithCompanion(UserAccountsCompanion data) {
    return UserAccount(
      userId: data.userId.present ? data.userId.value : this.userId,
      loginName: data.loginName.present ? data.loginName.value : this.loginName,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      loginMethod: data.loginMethod.present
          ? data.loginMethod.value
          : this.loginMethod,
      suspended: data.suspended.present ? data.suspended.value : this.suspended,
      fullAccess: data.fullAccess.present
          ? data.fullAccess.value
          : this.fullAccess,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserAccount(')
          ..write('userId: $userId, ')
          ..write('loginName: $loginName, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('loginMethod: $loginMethod, ')
          ..write('suspended: $suspended, ')
          ..write('fullAccess: $fullAccess')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    loginName,
    passwordHash,
    loginMethod,
    suspended,
    fullAccess,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserAccount &&
          other.userId == this.userId &&
          other.loginName == this.loginName &&
          other.passwordHash == this.passwordHash &&
          other.loginMethod == this.loginMethod &&
          other.suspended == this.suspended &&
          other.fullAccess == this.fullAccess);
}

class UserAccountsCompanion extends UpdateCompanion<UserAccount> {
  final Value<int> userId;
  final Value<String?> loginName;
  final Value<String?> passwordHash;
  final Value<String> loginMethod;
  final Value<bool> suspended;
  final Value<bool> fullAccess;
  const UserAccountsCompanion({
    this.userId = const Value.absent(),
    this.loginName = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.loginMethod = const Value.absent(),
    this.suspended = const Value.absent(),
    this.fullAccess = const Value.absent(),
  });
  UserAccountsCompanion.insert({
    this.userId = const Value.absent(),
    this.loginName = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.loginMethod = const Value.absent(),
    this.suspended = const Value.absent(),
    this.fullAccess = const Value.absent(),
  });
  static Insertable<UserAccount> custom({
    Expression<int>? userId,
    Expression<String>? loginName,
    Expression<String>? passwordHash,
    Expression<String>? loginMethod,
    Expression<bool>? suspended,
    Expression<bool>? fullAccess,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (loginName != null) 'login_name': loginName,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (loginMethod != null) 'login_method': loginMethod,
      if (suspended != null) 'suspended': suspended,
      if (fullAccess != null) 'full_access': fullAccess,
    });
  }

  UserAccountsCompanion copyWith({
    Value<int>? userId,
    Value<String?>? loginName,
    Value<String?>? passwordHash,
    Value<String>? loginMethod,
    Value<bool>? suspended,
    Value<bool>? fullAccess,
  }) {
    return UserAccountsCompanion(
      userId: userId ?? this.userId,
      loginName: loginName ?? this.loginName,
      passwordHash: passwordHash ?? this.passwordHash,
      loginMethod: loginMethod ?? this.loginMethod,
      suspended: suspended ?? this.suspended,
      fullAccess: fullAccess ?? this.fullAccess,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (loginName.present) {
      map['login_name'] = Variable<String>(loginName.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (loginMethod.present) {
      map['login_method'] = Variable<String>(loginMethod.value);
    }
    if (suspended.present) {
      map['suspended'] = Variable<bool>(suspended.value);
    }
    if (fullAccess.present) {
      map['full_access'] = Variable<bool>(fullAccess.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserAccountsCompanion(')
          ..write('userId: $userId, ')
          ..write('loginName: $loginName, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('loginMethod: $loginMethod, ')
          ..write('suspended: $suspended, ')
          ..write('fullAccess: $fullAccess')
          ..write(')'))
        .toString();
  }
}

class $DevicePoliciesTable extends DevicePolicies
    with TableInfo<$DevicePoliciesTable, DevicePolicy> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicePoliciesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<int> deviceId = GeneratedColumn<int>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES devices (id)',
    ),
  );
  static const VerificationMeta _restrictSourceMeta = const VerificationMeta(
    'restrictSource',
  );
  @override
  late final GeneratedColumn<bool> restrictSource = GeneratedColumn<bool>(
    'restrict_source',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("restrict_source" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _suspendedMeta = const VerificationMeta(
    'suspended',
  );
  @override
  late final GeneratedColumn<bool> suspended = GeneratedColumn<bool>(
    'suspended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("suspended" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [deviceId, restrictSource, suspended];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_policies';
  @override
  VerificationContext validateIntegrity(
    Insertable<DevicePolicy> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('restrict_source')) {
      context.handle(
        _restrictSourceMeta,
        restrictSource.isAcceptableOrUnknown(
          data['restrict_source']!,
          _restrictSourceMeta,
        ),
      );
    }
    if (data.containsKey('suspended')) {
      context.handle(
        _suspendedMeta,
        suspended.isAcceptableOrUnknown(data['suspended']!, _suspendedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId};
  @override
  DevicePolicy map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DevicePolicy(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}device_id'],
      )!,
      restrictSource: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}restrict_source'],
      )!,
      suspended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}suspended'],
      )!,
    );
  }

  @override
  $DevicePoliciesTable createAlias(String alias) {
    return $DevicePoliciesTable(attachedDatabase, alias);
  }
}

class DevicePolicy extends DataClass implements Insertable<DevicePolicy> {
  final int deviceId;
  final bool restrictSource;
  final bool suspended;
  const DevicePolicy({
    required this.deviceId,
    required this.restrictSource,
    required this.suspended,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<int>(deviceId);
    map['restrict_source'] = Variable<bool>(restrictSource);
    map['suspended'] = Variable<bool>(suspended);
    return map;
  }

  DevicePoliciesCompanion toCompanion(bool nullToAbsent) {
    return DevicePoliciesCompanion(
      deviceId: Value(deviceId),
      restrictSource: Value(restrictSource),
      suspended: Value(suspended),
    );
  }

  factory DevicePolicy.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DevicePolicy(
      deviceId: serializer.fromJson<int>(json['deviceId']),
      restrictSource: serializer.fromJson<bool>(json['restrictSource']),
      suspended: serializer.fromJson<bool>(json['suspended']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<int>(deviceId),
      'restrictSource': serializer.toJson<bool>(restrictSource),
      'suspended': serializer.toJson<bool>(suspended),
    };
  }

  DevicePolicy copyWith({
    int? deviceId,
    bool? restrictSource,
    bool? suspended,
  }) => DevicePolicy(
    deviceId: deviceId ?? this.deviceId,
    restrictSource: restrictSource ?? this.restrictSource,
    suspended: suspended ?? this.suspended,
  );
  DevicePolicy copyWithCompanion(DevicePoliciesCompanion data) {
    return DevicePolicy(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      restrictSource: data.restrictSource.present
          ? data.restrictSource.value
          : this.restrictSource,
      suspended: data.suspended.present ? data.suspended.value : this.suspended,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DevicePolicy(')
          ..write('deviceId: $deviceId, ')
          ..write('restrictSource: $restrictSource, ')
          ..write('suspended: $suspended')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deviceId, restrictSource, suspended);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DevicePolicy &&
          other.deviceId == this.deviceId &&
          other.restrictSource == this.restrictSource &&
          other.suspended == this.suspended);
}

class DevicePoliciesCompanion extends UpdateCompanion<DevicePolicy> {
  final Value<int> deviceId;
  final Value<bool> restrictSource;
  final Value<bool> suspended;
  const DevicePoliciesCompanion({
    this.deviceId = const Value.absent(),
    this.restrictSource = const Value.absent(),
    this.suspended = const Value.absent(),
  });
  DevicePoliciesCompanion.insert({
    this.deviceId = const Value.absent(),
    this.restrictSource = const Value.absent(),
    this.suspended = const Value.absent(),
  });
  static Insertable<DevicePolicy> custom({
    Expression<int>? deviceId,
    Expression<bool>? restrictSource,
    Expression<bool>? suspended,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (restrictSource != null) 'restrict_source': restrictSource,
      if (suspended != null) 'suspended': suspended,
    });
  }

  DevicePoliciesCompanion copyWith({
    Value<int>? deviceId,
    Value<bool>? restrictSource,
    Value<bool>? suspended,
  }) {
    return DevicePoliciesCompanion(
      deviceId: deviceId ?? this.deviceId,
      restrictSource: restrictSource ?? this.restrictSource,
      suspended: suspended ?? this.suspended,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<int>(deviceId.value);
    }
    if (restrictSource.present) {
      map['restrict_source'] = Variable<bool>(restrictSource.value);
    }
    if (suspended.present) {
      map['suspended'] = Variable<bool>(suspended.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicePoliciesCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('restrictSource: $restrictSource, ')
          ..write('suspended: $suspended')
          ..write(')'))
        .toString();
  }
}

class $PermissionPoliciesTable extends PermissionPolicies
    with TableInfo<$PermissionPoliciesTable, PermissionPolicy> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PermissionPoliciesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _rabbiIdMeta = const VerificationMeta(
    'rabbiId',
  );
  @override
  late final GeneratedColumn<int> rabbiId = GeneratedColumn<int>(
    'rabbi_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES rabbis (id)',
    ),
  );
  static const VerificationMeta _specificPathMeta = const VerificationMeta(
    'specificPath',
  );
  @override
  late final GeneratedColumn<String> specificPath = GeneratedColumn<String>(
    'specific_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _canManageMeta = const VerificationMeta(
    'canManage',
  );
  @override
  late final GeneratedColumn<bool> canManage = GeneratedColumn<bool>(
    'can_manage',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("can_manage" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    rabbiId,
    specificPath,
    canManage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'permission_policies';
  @override
  VerificationContext validateIntegrity(
    Insertable<PermissionPolicy> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('rabbi_id')) {
      context.handle(
        _rabbiIdMeta,
        rabbiId.isAcceptableOrUnknown(data['rabbi_id']!, _rabbiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rabbiIdMeta);
    }
    if (data.containsKey('specific_path')) {
      context.handle(
        _specificPathMeta,
        specificPath.isAcceptableOrUnknown(
          data['specific_path']!,
          _specificPathMeta,
        ),
      );
    }
    if (data.containsKey('can_manage')) {
      context.handle(
        _canManageMeta,
        canManage.isAcceptableOrUnknown(data['can_manage']!, _canManageMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, rabbiId, specificPath};
  @override
  PermissionPolicy map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PermissionPolicy(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      rabbiId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rabbi_id'],
      )!,
      specificPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}specific_path'],
      )!,
      canManage: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}can_manage'],
      )!,
    );
  }

  @override
  $PermissionPoliciesTable createAlias(String alias) {
    return $PermissionPoliciesTable(attachedDatabase, alias);
  }
}

class PermissionPolicy extends DataClass
    implements Insertable<PermissionPolicy> {
  final int userId;
  final int rabbiId;
  final String specificPath;
  final bool canManage;
  const PermissionPolicy({
    required this.userId,
    required this.rabbiId,
    required this.specificPath,
    required this.canManage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<int>(userId);
    map['rabbi_id'] = Variable<int>(rabbiId);
    map['specific_path'] = Variable<String>(specificPath);
    map['can_manage'] = Variable<bool>(canManage);
    return map;
  }

  PermissionPoliciesCompanion toCompanion(bool nullToAbsent) {
    return PermissionPoliciesCompanion(
      userId: Value(userId),
      rabbiId: Value(rabbiId),
      specificPath: Value(specificPath),
      canManage: Value(canManage),
    );
  }

  factory PermissionPolicy.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PermissionPolicy(
      userId: serializer.fromJson<int>(json['userId']),
      rabbiId: serializer.fromJson<int>(json['rabbiId']),
      specificPath: serializer.fromJson<String>(json['specificPath']),
      canManage: serializer.fromJson<bool>(json['canManage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<int>(userId),
      'rabbiId': serializer.toJson<int>(rabbiId),
      'specificPath': serializer.toJson<String>(specificPath),
      'canManage': serializer.toJson<bool>(canManage),
    };
  }

  PermissionPolicy copyWith({
    int? userId,
    int? rabbiId,
    String? specificPath,
    bool? canManage,
  }) => PermissionPolicy(
    userId: userId ?? this.userId,
    rabbiId: rabbiId ?? this.rabbiId,
    specificPath: specificPath ?? this.specificPath,
    canManage: canManage ?? this.canManage,
  );
  PermissionPolicy copyWithCompanion(PermissionPoliciesCompanion data) {
    return PermissionPolicy(
      userId: data.userId.present ? data.userId.value : this.userId,
      rabbiId: data.rabbiId.present ? data.rabbiId.value : this.rabbiId,
      specificPath: data.specificPath.present
          ? data.specificPath.value
          : this.specificPath,
      canManage: data.canManage.present ? data.canManage.value : this.canManage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PermissionPolicy(')
          ..write('userId: $userId, ')
          ..write('rabbiId: $rabbiId, ')
          ..write('specificPath: $specificPath, ')
          ..write('canManage: $canManage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, rabbiId, specificPath, canManage);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PermissionPolicy &&
          other.userId == this.userId &&
          other.rabbiId == this.rabbiId &&
          other.specificPath == this.specificPath &&
          other.canManage == this.canManage);
}

class PermissionPoliciesCompanion extends UpdateCompanion<PermissionPolicy> {
  final Value<int> userId;
  final Value<int> rabbiId;
  final Value<String> specificPath;
  final Value<bool> canManage;
  final Value<int> rowid;
  const PermissionPoliciesCompanion({
    this.userId = const Value.absent(),
    this.rabbiId = const Value.absent(),
    this.specificPath = const Value.absent(),
    this.canManage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PermissionPoliciesCompanion.insert({
    required int userId,
    required int rabbiId,
    this.specificPath = const Value.absent(),
    this.canManage = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       rabbiId = Value(rabbiId);
  static Insertable<PermissionPolicy> custom({
    Expression<int>? userId,
    Expression<int>? rabbiId,
    Expression<String>? specificPath,
    Expression<bool>? canManage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (rabbiId != null) 'rabbi_id': rabbiId,
      if (specificPath != null) 'specific_path': specificPath,
      if (canManage != null) 'can_manage': canManage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PermissionPoliciesCompanion copyWith({
    Value<int>? userId,
    Value<int>? rabbiId,
    Value<String>? specificPath,
    Value<bool>? canManage,
    Value<int>? rowid,
  }) {
    return PermissionPoliciesCompanion(
      userId: userId ?? this.userId,
      rabbiId: rabbiId ?? this.rabbiId,
      specificPath: specificPath ?? this.specificPath,
      canManage: canManage ?? this.canManage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (rabbiId.present) {
      map['rabbi_id'] = Variable<int>(rabbiId.value);
    }
    if (specificPath.present) {
      map['specific_path'] = Variable<String>(specificPath.value);
    }
    if (canManage.present) {
      map['can_manage'] = Variable<bool>(canManage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PermissionPoliciesCompanion(')
          ..write('userId: $userId, ')
          ..write('rabbiId: $rabbiId, ')
          ..write('specificPath: $specificPath, ')
          ..write('canManage: $canManage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SecuritySettingsTable extends SecuritySettings
    with TableInfo<$SecuritySettingsTable, SecuritySetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SecuritySettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _adminPasswordHashMeta = const VerificationMeta(
    'adminPasswordHash',
  );
  @override
  late final GeneratedColumn<String> adminPasswordHash =
      GeneratedColumn<String>(
        'admin_password_hash',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _moderatorPasswordHashMeta =
      const VerificationMeta('moderatorPasswordHash');
  @override
  late final GeneratedColumn<String> moderatorPasswordHash =
      GeneratedColumn<String>(
        'moderator_password_hash',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _waitingRoomEnabledMeta =
      const VerificationMeta('waitingRoomEnabled');
  @override
  late final GeneratedColumn<bool> waitingRoomEnabled = GeneratedColumn<bool>(
    'waiting_room_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("waiting_room_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _waitingRoomRootPathMeta =
      const VerificationMeta('waitingRoomRootPath');
  @override
  late final GeneratedColumn<String> waitingRoomRootPath =
      GeneratedColumn<String>(
        'waiting_room_root_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _allowDocumentsMeta = const VerificationMeta(
    'allowDocuments',
  );
  @override
  late final GeneratedColumn<bool> allowDocuments = GeneratedColumn<bool>(
    'allow_documents',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_documents" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    adminPasswordHash,
    moderatorPasswordHash,
    waitingRoomEnabled,
    waitingRoomRootPath,
    allowDocuments,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'security_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SecuritySetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('admin_password_hash')) {
      context.handle(
        _adminPasswordHashMeta,
        adminPasswordHash.isAcceptableOrUnknown(
          data['admin_password_hash']!,
          _adminPasswordHashMeta,
        ),
      );
    }
    if (data.containsKey('moderator_password_hash')) {
      context.handle(
        _moderatorPasswordHashMeta,
        moderatorPasswordHash.isAcceptableOrUnknown(
          data['moderator_password_hash']!,
          _moderatorPasswordHashMeta,
        ),
      );
    }
    if (data.containsKey('waiting_room_enabled')) {
      context.handle(
        _waitingRoomEnabledMeta,
        waitingRoomEnabled.isAcceptableOrUnknown(
          data['waiting_room_enabled']!,
          _waitingRoomEnabledMeta,
        ),
      );
    }
    if (data.containsKey('waiting_room_root_path')) {
      context.handle(
        _waitingRoomRootPathMeta,
        waitingRoomRootPath.isAcceptableOrUnknown(
          data['waiting_room_root_path']!,
          _waitingRoomRootPathMeta,
        ),
      );
    }
    if (data.containsKey('allow_documents')) {
      context.handle(
        _allowDocumentsMeta,
        allowDocuments.isAcceptableOrUnknown(
          data['allow_documents']!,
          _allowDocumentsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SecuritySetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SecuritySetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      adminPasswordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}admin_password_hash'],
      ),
      moderatorPasswordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moderator_password_hash'],
      ),
      waitingRoomEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}waiting_room_enabled'],
      )!,
      waitingRoomRootPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}waiting_room_root_path'],
      ),
      allowDocuments: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_documents'],
      )!,
    );
  }

  @override
  $SecuritySettingsTable createAlias(String alias) {
    return $SecuritySettingsTable(attachedDatabase, alias);
  }
}

class SecuritySetting extends DataClass implements Insertable<SecuritySetting> {
  final int id;
  final String? adminPasswordHash;
  final String? moderatorPasswordHash;
  final bool waitingRoomEnabled;
  final String? waitingRoomRootPath;
  final bool allowDocuments;
  const SecuritySetting({
    required this.id,
    this.adminPasswordHash,
    this.moderatorPasswordHash,
    required this.waitingRoomEnabled,
    this.waitingRoomRootPath,
    required this.allowDocuments,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || adminPasswordHash != null) {
      map['admin_password_hash'] = Variable<String>(adminPasswordHash);
    }
    if (!nullToAbsent || moderatorPasswordHash != null) {
      map['moderator_password_hash'] = Variable<String>(moderatorPasswordHash);
    }
    map['waiting_room_enabled'] = Variable<bool>(waitingRoomEnabled);
    if (!nullToAbsent || waitingRoomRootPath != null) {
      map['waiting_room_root_path'] = Variable<String>(waitingRoomRootPath);
    }
    map['allow_documents'] = Variable<bool>(allowDocuments);
    return map;
  }

  SecuritySettingsCompanion toCompanion(bool nullToAbsent) {
    return SecuritySettingsCompanion(
      id: Value(id),
      adminPasswordHash: adminPasswordHash == null && nullToAbsent
          ? const Value.absent()
          : Value(adminPasswordHash),
      moderatorPasswordHash: moderatorPasswordHash == null && nullToAbsent
          ? const Value.absent()
          : Value(moderatorPasswordHash),
      waitingRoomEnabled: Value(waitingRoomEnabled),
      waitingRoomRootPath: waitingRoomRootPath == null && nullToAbsent
          ? const Value.absent()
          : Value(waitingRoomRootPath),
      allowDocuments: Value(allowDocuments),
    );
  }

  factory SecuritySetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SecuritySetting(
      id: serializer.fromJson<int>(json['id']),
      adminPasswordHash: serializer.fromJson<String?>(
        json['adminPasswordHash'],
      ),
      moderatorPasswordHash: serializer.fromJson<String?>(
        json['moderatorPasswordHash'],
      ),
      waitingRoomEnabled: serializer.fromJson<bool>(json['waitingRoomEnabled']),
      waitingRoomRootPath: serializer.fromJson<String?>(
        json['waitingRoomRootPath'],
      ),
      allowDocuments: serializer.fromJson<bool>(json['allowDocuments']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'adminPasswordHash': serializer.toJson<String?>(adminPasswordHash),
      'moderatorPasswordHash': serializer.toJson<String?>(
        moderatorPasswordHash,
      ),
      'waitingRoomEnabled': serializer.toJson<bool>(waitingRoomEnabled),
      'waitingRoomRootPath': serializer.toJson<String?>(waitingRoomRootPath),
      'allowDocuments': serializer.toJson<bool>(allowDocuments),
    };
  }

  SecuritySetting copyWith({
    int? id,
    Value<String?> adminPasswordHash = const Value.absent(),
    Value<String?> moderatorPasswordHash = const Value.absent(),
    bool? waitingRoomEnabled,
    Value<String?> waitingRoomRootPath = const Value.absent(),
    bool? allowDocuments,
  }) => SecuritySetting(
    id: id ?? this.id,
    adminPasswordHash: adminPasswordHash.present
        ? adminPasswordHash.value
        : this.adminPasswordHash,
    moderatorPasswordHash: moderatorPasswordHash.present
        ? moderatorPasswordHash.value
        : this.moderatorPasswordHash,
    waitingRoomEnabled: waitingRoomEnabled ?? this.waitingRoomEnabled,
    waitingRoomRootPath: waitingRoomRootPath.present
        ? waitingRoomRootPath.value
        : this.waitingRoomRootPath,
    allowDocuments: allowDocuments ?? this.allowDocuments,
  );
  SecuritySetting copyWithCompanion(SecuritySettingsCompanion data) {
    return SecuritySetting(
      id: data.id.present ? data.id.value : this.id,
      adminPasswordHash: data.adminPasswordHash.present
          ? data.adminPasswordHash.value
          : this.adminPasswordHash,
      moderatorPasswordHash: data.moderatorPasswordHash.present
          ? data.moderatorPasswordHash.value
          : this.moderatorPasswordHash,
      waitingRoomEnabled: data.waitingRoomEnabled.present
          ? data.waitingRoomEnabled.value
          : this.waitingRoomEnabled,
      waitingRoomRootPath: data.waitingRoomRootPath.present
          ? data.waitingRoomRootPath.value
          : this.waitingRoomRootPath,
      allowDocuments: data.allowDocuments.present
          ? data.allowDocuments.value
          : this.allowDocuments,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SecuritySetting(')
          ..write('id: $id, ')
          ..write('adminPasswordHash: $adminPasswordHash, ')
          ..write('moderatorPasswordHash: $moderatorPasswordHash, ')
          ..write('waitingRoomEnabled: $waitingRoomEnabled, ')
          ..write('waitingRoomRootPath: $waitingRoomRootPath, ')
          ..write('allowDocuments: $allowDocuments')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    adminPasswordHash,
    moderatorPasswordHash,
    waitingRoomEnabled,
    waitingRoomRootPath,
    allowDocuments,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SecuritySetting &&
          other.id == this.id &&
          other.adminPasswordHash == this.adminPasswordHash &&
          other.moderatorPasswordHash == this.moderatorPasswordHash &&
          other.waitingRoomEnabled == this.waitingRoomEnabled &&
          other.waitingRoomRootPath == this.waitingRoomRootPath &&
          other.allowDocuments == this.allowDocuments);
}

class SecuritySettingsCompanion extends UpdateCompanion<SecuritySetting> {
  final Value<int> id;
  final Value<String?> adminPasswordHash;
  final Value<String?> moderatorPasswordHash;
  final Value<bool> waitingRoomEnabled;
  final Value<String?> waitingRoomRootPath;
  final Value<bool> allowDocuments;
  const SecuritySettingsCompanion({
    this.id = const Value.absent(),
    this.adminPasswordHash = const Value.absent(),
    this.moderatorPasswordHash = const Value.absent(),
    this.waitingRoomEnabled = const Value.absent(),
    this.waitingRoomRootPath = const Value.absent(),
    this.allowDocuments = const Value.absent(),
  });
  SecuritySettingsCompanion.insert({
    this.id = const Value.absent(),
    this.adminPasswordHash = const Value.absent(),
    this.moderatorPasswordHash = const Value.absent(),
    this.waitingRoomEnabled = const Value.absent(),
    this.waitingRoomRootPath = const Value.absent(),
    this.allowDocuments = const Value.absent(),
  });
  static Insertable<SecuritySetting> custom({
    Expression<int>? id,
    Expression<String>? adminPasswordHash,
    Expression<String>? moderatorPasswordHash,
    Expression<bool>? waitingRoomEnabled,
    Expression<String>? waitingRoomRootPath,
    Expression<bool>? allowDocuments,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (adminPasswordHash != null) 'admin_password_hash': adminPasswordHash,
      if (moderatorPasswordHash != null)
        'moderator_password_hash': moderatorPasswordHash,
      if (waitingRoomEnabled != null)
        'waiting_room_enabled': waitingRoomEnabled,
      if (waitingRoomRootPath != null)
        'waiting_room_root_path': waitingRoomRootPath,
      if (allowDocuments != null) 'allow_documents': allowDocuments,
    });
  }

  SecuritySettingsCompanion copyWith({
    Value<int>? id,
    Value<String?>? adminPasswordHash,
    Value<String?>? moderatorPasswordHash,
    Value<bool>? waitingRoomEnabled,
    Value<String?>? waitingRoomRootPath,
    Value<bool>? allowDocuments,
  }) {
    return SecuritySettingsCompanion(
      id: id ?? this.id,
      adminPasswordHash: adminPasswordHash ?? this.adminPasswordHash,
      moderatorPasswordHash:
          moderatorPasswordHash ?? this.moderatorPasswordHash,
      waitingRoomEnabled: waitingRoomEnabled ?? this.waitingRoomEnabled,
      waitingRoomRootPath: waitingRoomRootPath ?? this.waitingRoomRootPath,
      allowDocuments: allowDocuments ?? this.allowDocuments,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (adminPasswordHash.present) {
      map['admin_password_hash'] = Variable<String>(adminPasswordHash.value);
    }
    if (moderatorPasswordHash.present) {
      map['moderator_password_hash'] = Variable<String>(
        moderatorPasswordHash.value,
      );
    }
    if (waitingRoomEnabled.present) {
      map['waiting_room_enabled'] = Variable<bool>(waitingRoomEnabled.value);
    }
    if (waitingRoomRootPath.present) {
      map['waiting_room_root_path'] = Variable<String>(
        waitingRoomRootPath.value,
      );
    }
    if (allowDocuments.present) {
      map['allow_documents'] = Variable<bool>(allowDocuments.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SecuritySettingsCompanion(')
          ..write('id: $id, ')
          ..write('adminPasswordHash: $adminPasswordHash, ')
          ..write('moderatorPasswordHash: $moderatorPasswordHash, ')
          ..write('waitingRoomEnabled: $waitingRoomEnabled, ')
          ..write('waitingRoomRootPath: $waitingRoomRootPath, ')
          ..write('allowDocuments: $allowDocuments')
          ..write(')'))
        .toString();
  }
}

class $PendingUploadsTable extends PendingUploads
    with TableInfo<$PendingUploadsTable, PendingUpload> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingUploadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _stagingPathMeta = const VerificationMeta(
    'stagingPath',
  );
  @override
  late final GeneratedColumn<String> stagingPath = GeneratedColumn<String>(
    'staging_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _destinationDirectoryMeta =
      const VerificationMeta('destinationDirectory');
  @override
  late final GeneratedColumn<String> destinationDirectory =
      GeneratedColumn<String>(
        'destination_directory',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _submittedAtMeta = const VerificationMeta(
    'submittedAt',
  );
  @override
  late final GeneratedColumn<DateTime> submittedAt = GeneratedColumn<DateTime>(
    'submitted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    stagingPath,
    destinationDirectory,
    fileName,
    note,
    submittedAt,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_uploads';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingUpload> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('staging_path')) {
      context.handle(
        _stagingPathMeta,
        stagingPath.isAcceptableOrUnknown(
          data['staging_path']!,
          _stagingPathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stagingPathMeta);
    }
    if (data.containsKey('destination_directory')) {
      context.handle(
        _destinationDirectoryMeta,
        destinationDirectory.isAcceptableOrUnknown(
          data['destination_directory']!,
          _destinationDirectoryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationDirectoryMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('submitted_at')) {
      context.handle(
        _submittedAtMeta,
        submittedAt.isAcceptableOrUnknown(
          data['submitted_at']!,
          _submittedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_submittedAtMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingUpload map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingUpload(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      stagingPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staging_path'],
      )!,
      destinationDirectory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_directory'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      submittedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}submitted_at'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $PendingUploadsTable createAlias(String alias) {
    return $PendingUploadsTable(attachedDatabase, alias);
  }
}

class PendingUpload extends DataClass implements Insertable<PendingUpload> {
  final int id;
  final String stagingPath;
  final String destinationDirectory;
  final String fileName;
  final String note;
  final DateTime submittedAt;
  final String state;
  const PendingUpload({
    required this.id,
    required this.stagingPath,
    required this.destinationDirectory,
    required this.fileName,
    required this.note,
    required this.submittedAt,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['staging_path'] = Variable<String>(stagingPath);
    map['destination_directory'] = Variable<String>(destinationDirectory);
    map['file_name'] = Variable<String>(fileName);
    map['note'] = Variable<String>(note);
    map['submitted_at'] = Variable<DateTime>(submittedAt);
    map['state'] = Variable<String>(state);
    return map;
  }

  PendingUploadsCompanion toCompanion(bool nullToAbsent) {
    return PendingUploadsCompanion(
      id: Value(id),
      stagingPath: Value(stagingPath),
      destinationDirectory: Value(destinationDirectory),
      fileName: Value(fileName),
      note: Value(note),
      submittedAt: Value(submittedAt),
      state: Value(state),
    );
  }

  factory PendingUpload.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingUpload(
      id: serializer.fromJson<int>(json['id']),
      stagingPath: serializer.fromJson<String>(json['stagingPath']),
      destinationDirectory: serializer.fromJson<String>(
        json['destinationDirectory'],
      ),
      fileName: serializer.fromJson<String>(json['fileName']),
      note: serializer.fromJson<String>(json['note']),
      submittedAt: serializer.fromJson<DateTime>(json['submittedAt']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'stagingPath': serializer.toJson<String>(stagingPath),
      'destinationDirectory': serializer.toJson<String>(destinationDirectory),
      'fileName': serializer.toJson<String>(fileName),
      'note': serializer.toJson<String>(note),
      'submittedAt': serializer.toJson<DateTime>(submittedAt),
      'state': serializer.toJson<String>(state),
    };
  }

  PendingUpload copyWith({
    int? id,
    String? stagingPath,
    String? destinationDirectory,
    String? fileName,
    String? note,
    DateTime? submittedAt,
    String? state,
  }) => PendingUpload(
    id: id ?? this.id,
    stagingPath: stagingPath ?? this.stagingPath,
    destinationDirectory: destinationDirectory ?? this.destinationDirectory,
    fileName: fileName ?? this.fileName,
    note: note ?? this.note,
    submittedAt: submittedAt ?? this.submittedAt,
    state: state ?? this.state,
  );
  PendingUpload copyWithCompanion(PendingUploadsCompanion data) {
    return PendingUpload(
      id: data.id.present ? data.id.value : this.id,
      stagingPath: data.stagingPath.present
          ? data.stagingPath.value
          : this.stagingPath,
      destinationDirectory: data.destinationDirectory.present
          ? data.destinationDirectory.value
          : this.destinationDirectory,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      note: data.note.present ? data.note.value : this.note,
      submittedAt: data.submittedAt.present
          ? data.submittedAt.value
          : this.submittedAt,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingUpload(')
          ..write('id: $id, ')
          ..write('stagingPath: $stagingPath, ')
          ..write('destinationDirectory: $destinationDirectory, ')
          ..write('fileName: $fileName, ')
          ..write('note: $note, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    stagingPath,
    destinationDirectory,
    fileName,
    note,
    submittedAt,
    state,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingUpload &&
          other.id == this.id &&
          other.stagingPath == this.stagingPath &&
          other.destinationDirectory == this.destinationDirectory &&
          other.fileName == this.fileName &&
          other.note == this.note &&
          other.submittedAt == this.submittedAt &&
          other.state == this.state);
}

class PendingUploadsCompanion extends UpdateCompanion<PendingUpload> {
  final Value<int> id;
  final Value<String> stagingPath;
  final Value<String> destinationDirectory;
  final Value<String> fileName;
  final Value<String> note;
  final Value<DateTime> submittedAt;
  final Value<String> state;
  const PendingUploadsCompanion({
    this.id = const Value.absent(),
    this.stagingPath = const Value.absent(),
    this.destinationDirectory = const Value.absent(),
    this.fileName = const Value.absent(),
    this.note = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.state = const Value.absent(),
  });
  PendingUploadsCompanion.insert({
    this.id = const Value.absent(),
    required String stagingPath,
    required String destinationDirectory,
    required String fileName,
    this.note = const Value.absent(),
    required DateTime submittedAt,
    this.state = const Value.absent(),
  }) : stagingPath = Value(stagingPath),
       destinationDirectory = Value(destinationDirectory),
       fileName = Value(fileName),
       submittedAt = Value(submittedAt);
  static Insertable<PendingUpload> custom({
    Expression<int>? id,
    Expression<String>? stagingPath,
    Expression<String>? destinationDirectory,
    Expression<String>? fileName,
    Expression<String>? note,
    Expression<DateTime>? submittedAt,
    Expression<String>? state,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (stagingPath != null) 'staging_path': stagingPath,
      if (destinationDirectory != null)
        'destination_directory': destinationDirectory,
      if (fileName != null) 'file_name': fileName,
      if (note != null) 'note': note,
      if (submittedAt != null) 'submitted_at': submittedAt,
      if (state != null) 'state': state,
    });
  }

  PendingUploadsCompanion copyWith({
    Value<int>? id,
    Value<String>? stagingPath,
    Value<String>? destinationDirectory,
    Value<String>? fileName,
    Value<String>? note,
    Value<DateTime>? submittedAt,
    Value<String>? state,
  }) {
    return PendingUploadsCompanion(
      id: id ?? this.id,
      stagingPath: stagingPath ?? this.stagingPath,
      destinationDirectory: destinationDirectory ?? this.destinationDirectory,
      fileName: fileName ?? this.fileName,
      note: note ?? this.note,
      submittedAt: submittedAt ?? this.submittedAt,
      state: state ?? this.state,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (stagingPath.present) {
      map['staging_path'] = Variable<String>(stagingPath.value);
    }
    if (destinationDirectory.present) {
      map['destination_directory'] = Variable<String>(
        destinationDirectory.value,
      );
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (submittedAt.present) {
      map['submitted_at'] = Variable<DateTime>(submittedAt.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingUploadsCompanion(')
          ..write('id: $id, ')
          ..write('stagingPath: $stagingPath, ')
          ..write('destinationDirectory: $destinationDirectory, ')
          ..write('fileName: $fileName, ')
          ..write('note: $note, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $DevicesTable devices = $DevicesTable(this);
  late final $RabbisTable rabbis = $RabbisTable(this);
  late final $UserRabbiPermissionsTable userRabbiPermissions =
      $UserRabbiPermissionsTable(this);
  late final $TransfersTable transfers = $TransfersTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $UserAccountsTable userAccounts = $UserAccountsTable(this);
  late final $DevicePoliciesTable devicePolicies = $DevicePoliciesTable(this);
  late final $PermissionPoliciesTable permissionPolicies =
      $PermissionPoliciesTable(this);
  late final $SecuritySettingsTable securitySettings = $SecuritySettingsTable(
    this,
  );
  late final $PendingUploadsTable pendingUploads = $PendingUploadsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    devices,
    rabbis,
    userRabbiPermissions,
    transfers,
    appSettings,
    userAccounts,
    devicePolicies,
    permissionPolicies,
    securitySettings,
    pendingUploads,
  ];
}

typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> additionalInfo,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> additionalInfo,
    });

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, User> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DevicesTable, List<Device>> _devicesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.devices,
    aliasName: $_aliasNameGenerator(db.users.id, db.devices.userId),
  );

  $$DevicesTableProcessedTableManager get devicesRefs {
    final manager = $$DevicesTableTableManager(
      $_db,
      $_db.devices,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_devicesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $UserRabbiPermissionsTable,
    List<UserRabbiPermission>
  >
  _userRabbiPermissionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.userRabbiPermissions,
        aliasName: $_aliasNameGenerator(
          db.users.id,
          db.userRabbiPermissions.userId,
        ),
      );

  $$UserRabbiPermissionsTableProcessedTableManager
  get userRabbiPermissionsRefs {
    final manager = $$UserRabbiPermissionsTableTableManager(
      $_db,
      $_db.userRabbiPermissions,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _userRabbiPermissionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TransfersTable, List<Transfer>>
  _transfersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transfers,
    aliasName: $_aliasNameGenerator(db.users.id, db.transfers.userId),
  );

  $$TransfersTableProcessedTableManager get transfersRefs {
    final manager = $$TransfersTableTableManager(
      $_db,
      $_db.transfers,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_transfersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UserAccountsTable, List<UserAccount>>
  _userAccountsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.userAccounts,
    aliasName: $_aliasNameGenerator(db.users.id, db.userAccounts.userId),
  );

  $$UserAccountsTableProcessedTableManager get userAccountsRefs {
    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_userAccountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PermissionPoliciesTable, List<PermissionPolicy>>
  _permissionPoliciesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.permissionPolicies,
        aliasName: $_aliasNameGenerator(
          db.users.id,
          db.permissionPolicies.userId,
        ),
      );

  $$PermissionPoliciesTableProcessedTableManager get permissionPoliciesRefs {
    final manager = $$PermissionPoliciesTableTableManager(
      $_db,
      $_db.permissionPolicies,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _permissionPoliciesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get additionalInfo => $composableBuilder(
    column: $table.additionalInfo,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> devicesRefs(
    Expression<bool> Function($$DevicesTableFilterComposer f) f,
  ) {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableFilterComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> userRabbiPermissionsRefs(
    Expression<bool> Function($$UserRabbiPermissionsTableFilterComposer f) f,
  ) {
    final $$UserRabbiPermissionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userRabbiPermissions,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserRabbiPermissionsTableFilterComposer(
            $db: $db,
            $table: $db.userRabbiPermissions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> transfersRefs(
    Expression<bool> Function($$TransfersTableFilterComposer f) f,
  ) {
    final $$TransfersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableFilterComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> userAccountsRefs(
    Expression<bool> Function($$UserAccountsTableFilterComposer f) f,
  ) {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> permissionPoliciesRefs(
    Expression<bool> Function($$PermissionPoliciesTableFilterComposer f) f,
  ) {
    final $$PermissionPoliciesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.permissionPolicies,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PermissionPoliciesTableFilterComposer(
            $db: $db,
            $table: $db.permissionPolicies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get additionalInfo => $composableBuilder(
    column: $table.additionalInfo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get additionalInfo => $composableBuilder(
    column: $table.additionalInfo,
    builder: (column) => column,
  );

  Expression<T> devicesRefs<T extends Object>(
    Expression<T> Function($$DevicesTableAnnotationComposer a) f,
  ) {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableAnnotationComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> userRabbiPermissionsRefs<T extends Object>(
    Expression<T> Function($$UserRabbiPermissionsTableAnnotationComposer a) f,
  ) {
    final $$UserRabbiPermissionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.userRabbiPermissions,
          getReferencedColumn: (t) => t.userId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$UserRabbiPermissionsTableAnnotationComposer(
                $db: $db,
                $table: $db.userRabbiPermissions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> transfersRefs<T extends Object>(
    Expression<T> Function($$TransfersTableAnnotationComposer a) f,
  ) {
    final $$TransfersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableAnnotationComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> userAccountsRefs<T extends Object>(
    Expression<T> Function($$UserAccountsTableAnnotationComposer a) f,
  ) {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> permissionPoliciesRefs<T extends Object>(
    Expression<T> Function($$PermissionPoliciesTableAnnotationComposer a) f,
  ) {
    final $$PermissionPoliciesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.permissionPolicies,
          getReferencedColumn: (t) => t.userId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PermissionPoliciesTableAnnotationComposer(
                $db: $db,
                $table: $db.permissionPolicies,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, $$UsersTableReferences),
          User,
          PrefetchHooks Function({
            bool devicesRefs,
            bool userRabbiPermissionsRefs,
            bool transfersRefs,
            bool userAccountsRefs,
            bool permissionPoliciesRefs,
          })
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> additionalInfo = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                name: name,
                additionalInfo: additionalInfo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> additionalInfo = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                name: name,
                additionalInfo: additionalInfo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$UsersTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                devicesRefs = false,
                userRabbiPermissionsRefs = false,
                transfersRefs = false,
                userAccountsRefs = false,
                permissionPoliciesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (devicesRefs) db.devices,
                    if (userRabbiPermissionsRefs) db.userRabbiPermissions,
                    if (transfersRefs) db.transfers,
                    if (userAccountsRefs) db.userAccounts,
                    if (permissionPoliciesRefs) db.permissionPolicies,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (devicesRefs)
                        await $_getPrefetchedData<User, $UsersTable, Device>(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._devicesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(db, table, p0).devicesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (userRabbiPermissionsRefs)
                        await $_getPrefetchedData<
                          User,
                          $UsersTable,
                          UserRabbiPermission
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._userRabbiPermissionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).userRabbiPermissionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (transfersRefs)
                        await $_getPrefetchedData<User, $UsersTable, Transfer>(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._transfersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).transfersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (userAccountsRefs)
                        await $_getPrefetchedData<
                          User,
                          $UsersTable,
                          UserAccount
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._userAccountsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).userAccountsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (permissionPoliciesRefs)
                        await $_getPrefetchedData<
                          User,
                          $UsersTable,
                          PermissionPolicy
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._permissionPoliciesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).permissionPoliciesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, $$UsersTableReferences),
      User,
      PrefetchHooks Function({
        bool devicesRefs,
        bool userRabbiPermissionsRefs,
        bool transfersRefs,
        bool userAccountsRefs,
        bool permissionPoliciesRefs,
      })
    >;
typedef $$DevicesTableCreateCompanionBuilder =
    DevicesCompanion Function({
      Value<int> id,
      required int userId,
      required String serialNumber,
      required String sourcePath,
    });
typedef $$DevicesTableUpdateCompanionBuilder =
    DevicesCompanion Function({
      Value<int> id,
      Value<int> userId,
      Value<String> serialNumber,
      Value<String> sourcePath,
    });

final class $$DevicesTableReferences
    extends BaseReferences<_$AppDatabase, $DevicesTable, Device> {
  $$DevicesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users.createAlias(
    $_aliasNameGenerator(db.devices.userId, db.users.id),
  );

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DevicePoliciesTable, List<DevicePolicy>>
  _devicePoliciesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.devicePolicies,
    aliasName: $_aliasNameGenerator(db.devices.id, db.devicePolicies.deviceId),
  );

  $$DevicePoliciesTableProcessedTableManager get devicePoliciesRefs {
    final manager = $$DevicePoliciesTableTableManager(
      $_db,
      $_db.devicePolicies,
    ).filter((f) => f.deviceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_devicePoliciesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DevicesTableFilterComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> devicePoliciesRefs(
    Expression<bool> Function($$DevicePoliciesTableFilterComposer f) f,
  ) {
    final $$DevicePoliciesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.devicePolicies,
      getReferencedColumn: (t) => t.deviceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicePoliciesTableFilterComposer(
            $db: $db,
            $table: $db.devicePolicies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DevicesTableOrderingComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DevicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => column,
  );

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> devicePoliciesRefs<T extends Object>(
    Expression<T> Function($$DevicePoliciesTableAnnotationComposer a) f,
  ) {
    final $$DevicePoliciesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.devicePolicies,
      getReferencedColumn: (t) => t.deviceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicePoliciesTableAnnotationComposer(
            $db: $db,
            $table: $db.devicePolicies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DevicesTable,
          Device,
          $$DevicesTableFilterComposer,
          $$DevicesTableOrderingComposer,
          $$DevicesTableAnnotationComposer,
          $$DevicesTableCreateCompanionBuilder,
          $$DevicesTableUpdateCompanionBuilder,
          (Device, $$DevicesTableReferences),
          Device,
          PrefetchHooks Function({bool userId, bool devicePoliciesRefs})
        > {
  $$DevicesTableTableManager(_$AppDatabase db, $DevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<String> serialNumber = const Value.absent(),
                Value<String> sourcePath = const Value.absent(),
              }) => DevicesCompanion(
                id: id,
                userId: userId,
                serialNumber: serialNumber,
                sourcePath: sourcePath,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int userId,
                required String serialNumber,
                required String sourcePath,
              }) => DevicesCompanion.insert(
                id: id,
                userId: userId,
                serialNumber: serialNumber,
                sourcePath: sourcePath,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DevicesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({userId = false, devicePoliciesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (devicePoliciesRefs) db.devicePolicies,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (userId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.userId,
                                    referencedTable: $$DevicesTableReferences
                                        ._userIdTable(db),
                                    referencedColumn: $$DevicesTableReferences
                                        ._userIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (devicePoliciesRefs)
                        await $_getPrefetchedData<
                          Device,
                          $DevicesTable,
                          DevicePolicy
                        >(
                          currentTable: table,
                          referencedTable: $$DevicesTableReferences
                              ._devicePoliciesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DevicesTableReferences(
                                db,
                                table,
                                p0,
                              ).devicePoliciesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.deviceId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DevicesTable,
      Device,
      $$DevicesTableFilterComposer,
      $$DevicesTableOrderingComposer,
      $$DevicesTableAnnotationComposer,
      $$DevicesTableCreateCompanionBuilder,
      $$DevicesTableUpdateCompanionBuilder,
      (Device, $$DevicesTableReferences),
      Device,
      PrefetchHooks Function({bool userId, bool devicePoliciesRefs})
    >;
typedef $$RabbisTableCreateCompanionBuilder =
    RabbisCompanion Function({
      Value<int> id,
      required String name,
      required String targetPath,
    });
typedef $$RabbisTableUpdateCompanionBuilder =
    RabbisCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> targetPath,
    });

final class $$RabbisTableReferences
    extends BaseReferences<_$AppDatabase, $RabbisTable, Rabbi> {
  $$RabbisTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $UserRabbiPermissionsTable,
    List<UserRabbiPermission>
  >
  _userRabbiPermissionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.userRabbiPermissions,
        aliasName: $_aliasNameGenerator(
          db.rabbis.id,
          db.userRabbiPermissions.rabbiId,
        ),
      );

  $$UserRabbiPermissionsTableProcessedTableManager
  get userRabbiPermissionsRefs {
    final manager = $$UserRabbiPermissionsTableTableManager(
      $_db,
      $_db.userRabbiPermissions,
    ).filter((f) => f.rabbiId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _userRabbiPermissionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PermissionPoliciesTable, List<PermissionPolicy>>
  _permissionPoliciesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.permissionPolicies,
        aliasName: $_aliasNameGenerator(
          db.rabbis.id,
          db.permissionPolicies.rabbiId,
        ),
      );

  $$PermissionPoliciesTableProcessedTableManager get permissionPoliciesRefs {
    final manager = $$PermissionPoliciesTableTableManager(
      $_db,
      $_db.permissionPolicies,
    ).filter((f) => f.rabbiId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _permissionPoliciesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RabbisTableFilterComposer
    extends Composer<_$AppDatabase, $RabbisTable> {
  $$RabbisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetPath => $composableBuilder(
    column: $table.targetPath,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userRabbiPermissionsRefs(
    Expression<bool> Function($$UserRabbiPermissionsTableFilterComposer f) f,
  ) {
    final $$UserRabbiPermissionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userRabbiPermissions,
      getReferencedColumn: (t) => t.rabbiId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserRabbiPermissionsTableFilterComposer(
            $db: $db,
            $table: $db.userRabbiPermissions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> permissionPoliciesRefs(
    Expression<bool> Function($$PermissionPoliciesTableFilterComposer f) f,
  ) {
    final $$PermissionPoliciesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.permissionPolicies,
      getReferencedColumn: (t) => t.rabbiId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PermissionPoliciesTableFilterComposer(
            $db: $db,
            $table: $db.permissionPolicies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RabbisTableOrderingComposer
    extends Composer<_$AppDatabase, $RabbisTable> {
  $$RabbisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetPath => $composableBuilder(
    column: $table.targetPath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RabbisTableAnnotationComposer
    extends Composer<_$AppDatabase, $RabbisTable> {
  $$RabbisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get targetPath => $composableBuilder(
    column: $table.targetPath,
    builder: (column) => column,
  );

  Expression<T> userRabbiPermissionsRefs<T extends Object>(
    Expression<T> Function($$UserRabbiPermissionsTableAnnotationComposer a) f,
  ) {
    final $$UserRabbiPermissionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.userRabbiPermissions,
          getReferencedColumn: (t) => t.rabbiId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$UserRabbiPermissionsTableAnnotationComposer(
                $db: $db,
                $table: $db.userRabbiPermissions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> permissionPoliciesRefs<T extends Object>(
    Expression<T> Function($$PermissionPoliciesTableAnnotationComposer a) f,
  ) {
    final $$PermissionPoliciesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.permissionPolicies,
          getReferencedColumn: (t) => t.rabbiId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PermissionPoliciesTableAnnotationComposer(
                $db: $db,
                $table: $db.permissionPolicies,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RabbisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RabbisTable,
          Rabbi,
          $$RabbisTableFilterComposer,
          $$RabbisTableOrderingComposer,
          $$RabbisTableAnnotationComposer,
          $$RabbisTableCreateCompanionBuilder,
          $$RabbisTableUpdateCompanionBuilder,
          (Rabbi, $$RabbisTableReferences),
          Rabbi,
          PrefetchHooks Function({
            bool userRabbiPermissionsRefs,
            bool permissionPoliciesRefs,
          })
        > {
  $$RabbisTableTableManager(_$AppDatabase db, $RabbisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RabbisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RabbisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RabbisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> targetPath = const Value.absent(),
              }) => RabbisCompanion(id: id, name: name, targetPath: targetPath),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String targetPath,
              }) => RabbisCompanion.insert(
                id: id,
                name: name,
                targetPath: targetPath,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$RabbisTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userRabbiPermissionsRefs = false,
                permissionPoliciesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (userRabbiPermissionsRefs) db.userRabbiPermissions,
                    if (permissionPoliciesRefs) db.permissionPolicies,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (userRabbiPermissionsRefs)
                        await $_getPrefetchedData<
                          Rabbi,
                          $RabbisTable,
                          UserRabbiPermission
                        >(
                          currentTable: table,
                          referencedTable: $$RabbisTableReferences
                              ._userRabbiPermissionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RabbisTableReferences(
                                db,
                                table,
                                p0,
                              ).userRabbiPermissionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.rabbiId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (permissionPoliciesRefs)
                        await $_getPrefetchedData<
                          Rabbi,
                          $RabbisTable,
                          PermissionPolicy
                        >(
                          currentTable: table,
                          referencedTable: $$RabbisTableReferences
                              ._permissionPoliciesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RabbisTableReferences(
                                db,
                                table,
                                p0,
                              ).permissionPoliciesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.rabbiId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RabbisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RabbisTable,
      Rabbi,
      $$RabbisTableFilterComposer,
      $$RabbisTableOrderingComposer,
      $$RabbisTableAnnotationComposer,
      $$RabbisTableCreateCompanionBuilder,
      $$RabbisTableUpdateCompanionBuilder,
      (Rabbi, $$RabbisTableReferences),
      Rabbi,
      PrefetchHooks Function({
        bool userRabbiPermissionsRefs,
        bool permissionPoliciesRefs,
      })
    >;
typedef $$UserRabbiPermissionsTableCreateCompanionBuilder =
    UserRabbiPermissionsCompanion Function({
      required int userId,
      required int rabbiId,
      Value<String?> specificPath,
      Value<int> rowid,
    });
typedef $$UserRabbiPermissionsTableUpdateCompanionBuilder =
    UserRabbiPermissionsCompanion Function({
      Value<int> userId,
      Value<int> rabbiId,
      Value<String?> specificPath,
      Value<int> rowid,
    });

final class $$UserRabbiPermissionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $UserRabbiPermissionsTable,
          UserRabbiPermission
        > {
  $$UserRabbiPermissionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users.createAlias(
    $_aliasNameGenerator(db.userRabbiPermissions.userId, db.users.id),
  );

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RabbisTable _rabbiIdTable(_$AppDatabase db) => db.rabbis.createAlias(
    $_aliasNameGenerator(db.userRabbiPermissions.rabbiId, db.rabbis.id),
  );

  $$RabbisTableProcessedTableManager get rabbiId {
    final $_column = $_itemColumn<int>('rabbi_id')!;

    final manager = $$RabbisTableTableManager(
      $_db,
      $_db.rabbis,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rabbiIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserRabbiPermissionsTableFilterComposer
    extends Composer<_$AppDatabase, $UserRabbiPermissionsTable> {
  $$UserRabbiPermissionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get specificPath => $composableBuilder(
    column: $table.specificPath,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RabbisTableFilterComposer get rabbiId {
    final $$RabbisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rabbiId,
      referencedTable: $db.rabbis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RabbisTableFilterComposer(
            $db: $db,
            $table: $db.rabbis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserRabbiPermissionsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserRabbiPermissionsTable> {
  $$UserRabbiPermissionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get specificPath => $composableBuilder(
    column: $table.specificPath,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RabbisTableOrderingComposer get rabbiId {
    final $$RabbisTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rabbiId,
      referencedTable: $db.rabbis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RabbisTableOrderingComposer(
            $db: $db,
            $table: $db.rabbis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserRabbiPermissionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserRabbiPermissionsTable> {
  $$UserRabbiPermissionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get specificPath => $composableBuilder(
    column: $table.specificPath,
    builder: (column) => column,
  );

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RabbisTableAnnotationComposer get rabbiId {
    final $$RabbisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rabbiId,
      referencedTable: $db.rabbis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RabbisTableAnnotationComposer(
            $db: $db,
            $table: $db.rabbis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserRabbiPermissionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserRabbiPermissionsTable,
          UserRabbiPermission,
          $$UserRabbiPermissionsTableFilterComposer,
          $$UserRabbiPermissionsTableOrderingComposer,
          $$UserRabbiPermissionsTableAnnotationComposer,
          $$UserRabbiPermissionsTableCreateCompanionBuilder,
          $$UserRabbiPermissionsTableUpdateCompanionBuilder,
          (UserRabbiPermission, $$UserRabbiPermissionsTableReferences),
          UserRabbiPermission,
          PrefetchHooks Function({bool userId, bool rabbiId})
        > {
  $$UserRabbiPermissionsTableTableManager(
    _$AppDatabase db,
    $UserRabbiPermissionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserRabbiPermissionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserRabbiPermissionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserRabbiPermissionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                Value<int> rabbiId = const Value.absent(),
                Value<String?> specificPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserRabbiPermissionsCompanion(
                userId: userId,
                rabbiId: rabbiId,
                specificPath: specificPath,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int userId,
                required int rabbiId,
                Value<String?> specificPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserRabbiPermissionsCompanion.insert(
                userId: userId,
                rabbiId: rabbiId,
                specificPath: specificPath,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$UserRabbiPermissionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false, rabbiId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (userId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userId,
                                referencedTable:
                                    $$UserRabbiPermissionsTableReferences
                                        ._userIdTable(db),
                                referencedColumn:
                                    $$UserRabbiPermissionsTableReferences
                                        ._userIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (rabbiId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.rabbiId,
                                referencedTable:
                                    $$UserRabbiPermissionsTableReferences
                                        ._rabbiIdTable(db),
                                referencedColumn:
                                    $$UserRabbiPermissionsTableReferences
                                        ._rabbiIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UserRabbiPermissionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserRabbiPermissionsTable,
      UserRabbiPermission,
      $$UserRabbiPermissionsTableFilterComposer,
      $$UserRabbiPermissionsTableOrderingComposer,
      $$UserRabbiPermissionsTableAnnotationComposer,
      $$UserRabbiPermissionsTableCreateCompanionBuilder,
      $$UserRabbiPermissionsTableUpdateCompanionBuilder,
      (UserRabbiPermission, $$UserRabbiPermissionsTableReferences),
      UserRabbiPermission,
      PrefetchHooks Function({bool userId, bool rabbiId})
    >;
typedef $$TransfersTableCreateCompanionBuilder =
    TransfersCompanion Function({
      Value<int> id,
      required int userId,
      required String sourceFile,
      required String destinationFile,
      required DateTime timestamp,
    });
typedef $$TransfersTableUpdateCompanionBuilder =
    TransfersCompanion Function({
      Value<int> id,
      Value<int> userId,
      Value<String> sourceFile,
      Value<String> destinationFile,
      Value<DateTime> timestamp,
    });

final class $$TransfersTableReferences
    extends BaseReferences<_$AppDatabase, $TransfersTable, Transfer> {
  $$TransfersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users.createAlias(
    $_aliasNameGenerator(db.transfers.userId, db.users.id),
  );

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TransfersTableFilterComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationFile => $composableBuilder(
    column: $table.destinationFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransfersTableOrderingComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationFile => $composableBuilder(
    column: $table.destinationFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransfersTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get destinationFile => $composableBuilder(
    column: $table.destinationFile,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransfersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransfersTable,
          Transfer,
          $$TransfersTableFilterComposer,
          $$TransfersTableOrderingComposer,
          $$TransfersTableAnnotationComposer,
          $$TransfersTableCreateCompanionBuilder,
          $$TransfersTableUpdateCompanionBuilder,
          (Transfer, $$TransfersTableReferences),
          Transfer,
          PrefetchHooks Function({bool userId})
        > {
  $$TransfersTableTableManager(_$AppDatabase db, $TransfersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransfersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransfersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransfersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<String> sourceFile = const Value.absent(),
                Value<String> destinationFile = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
              }) => TransfersCompanion(
                id: id,
                userId: userId,
                sourceFile: sourceFile,
                destinationFile: destinationFile,
                timestamp: timestamp,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int userId,
                required String sourceFile,
                required String destinationFile,
                required DateTime timestamp,
              }) => TransfersCompanion.insert(
                id: id,
                userId: userId,
                sourceFile: sourceFile,
                destinationFile: destinationFile,
                timestamp: timestamp,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TransfersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (userId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userId,
                                referencedTable: $$TransfersTableReferences
                                    ._userIdTable(db),
                                referencedColumn: $$TransfersTableReferences
                                    ._userIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TransfersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransfersTable,
      Transfer,
      $$TransfersTableFilterComposer,
      $$TransfersTableOrderingComposer,
      $$TransfersTableAnnotationComposer,
      $$TransfersTableCreateCompanionBuilder,
      $$TransfersTableUpdateCompanionBuilder,
      (Transfer, $$TransfersTableReferences),
      Transfer,
      PrefetchHooks Function({bool userId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<bool> convertToMp3,
      Value<int> mp3Bitrate,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<bool> convertToMp3,
      Value<int> mp3Bitrate,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get convertToMp3 => $composableBuilder(
    column: $table.convertToMp3,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mp3Bitrate => $composableBuilder(
    column: $table.mp3Bitrate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get convertToMp3 => $composableBuilder(
    column: $table.convertToMp3,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mp3Bitrate => $composableBuilder(
    column: $table.mp3Bitrate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get convertToMp3 => $composableBuilder(
    column: $table.convertToMp3,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mp3Bitrate => $composableBuilder(
    column: $table.mp3Bitrate,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> convertToMp3 = const Value.absent(),
                Value<int> mp3Bitrate = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                convertToMp3: convertToMp3,
                mp3Bitrate: mp3Bitrate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> convertToMp3 = const Value.absent(),
                Value<int> mp3Bitrate = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                convertToMp3: convertToMp3,
                mp3Bitrate: mp3Bitrate,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$UserAccountsTableCreateCompanionBuilder =
    UserAccountsCompanion Function({
      Value<int> userId,
      Value<String?> loginName,
      Value<String?> passwordHash,
      Value<String> loginMethod,
      Value<bool> suspended,
      Value<bool> fullAccess,
    });
typedef $$UserAccountsTableUpdateCompanionBuilder =
    UserAccountsCompanion Function({
      Value<int> userId,
      Value<String?> loginName,
      Value<String?> passwordHash,
      Value<String> loginMethod,
      Value<bool> suspended,
      Value<bool> fullAccess,
    });

final class $$UserAccountsTableReferences
    extends BaseReferences<_$AppDatabase, $UserAccountsTable, UserAccount> {
  $$UserAccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users.createAlias(
    $_aliasNameGenerator(db.userAccounts.userId, db.users.id),
  );

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserAccountsTableFilterComposer
    extends Composer<_$AppDatabase, $UserAccountsTable> {
  $$UserAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get loginName => $composableBuilder(
    column: $table.loginName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loginMethod => $composableBuilder(
    column: $table.loginMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fullAccess => $composableBuilder(
    column: $table.fullAccess,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserAccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserAccountsTable> {
  $$UserAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get loginName => $composableBuilder(
    column: $table.loginName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginMethod => $composableBuilder(
    column: $table.loginMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fullAccess => $composableBuilder(
    column: $table.fullAccess,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserAccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserAccountsTable> {
  $$UserAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get loginName =>
      $composableBuilder(column: $table.loginName, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loginMethod => $composableBuilder(
    column: $table.loginMethod,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get suspended =>
      $composableBuilder(column: $table.suspended, builder: (column) => column);

  GeneratedColumn<bool> get fullAccess => $composableBuilder(
    column: $table.fullAccess,
    builder: (column) => column,
  );

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserAccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserAccountsTable,
          UserAccount,
          $$UserAccountsTableFilterComposer,
          $$UserAccountsTableOrderingComposer,
          $$UserAccountsTableAnnotationComposer,
          $$UserAccountsTableCreateCompanionBuilder,
          $$UserAccountsTableUpdateCompanionBuilder,
          (UserAccount, $$UserAccountsTableReferences),
          UserAccount,
          PrefetchHooks Function({bool userId})
        > {
  $$UserAccountsTableTableManager(_$AppDatabase db, $UserAccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                Value<String?> loginName = const Value.absent(),
                Value<String?> passwordHash = const Value.absent(),
                Value<String> loginMethod = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
                Value<bool> fullAccess = const Value.absent(),
              }) => UserAccountsCompanion(
                userId: userId,
                loginName: loginName,
                passwordHash: passwordHash,
                loginMethod: loginMethod,
                suspended: suspended,
                fullAccess: fullAccess,
              ),
          createCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                Value<String?> loginName = const Value.absent(),
                Value<String?> passwordHash = const Value.absent(),
                Value<String> loginMethod = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
                Value<bool> fullAccess = const Value.absent(),
              }) => UserAccountsCompanion.insert(
                userId: userId,
                loginName: loginName,
                passwordHash: passwordHash,
                loginMethod: loginMethod,
                suspended: suspended,
                fullAccess: fullAccess,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$UserAccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (userId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userId,
                                referencedTable: $$UserAccountsTableReferences
                                    ._userIdTable(db),
                                referencedColumn: $$UserAccountsTableReferences
                                    ._userIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UserAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserAccountsTable,
      UserAccount,
      $$UserAccountsTableFilterComposer,
      $$UserAccountsTableOrderingComposer,
      $$UserAccountsTableAnnotationComposer,
      $$UserAccountsTableCreateCompanionBuilder,
      $$UserAccountsTableUpdateCompanionBuilder,
      (UserAccount, $$UserAccountsTableReferences),
      UserAccount,
      PrefetchHooks Function({bool userId})
    >;
typedef $$DevicePoliciesTableCreateCompanionBuilder =
    DevicePoliciesCompanion Function({
      Value<int> deviceId,
      Value<bool> restrictSource,
      Value<bool> suspended,
    });
typedef $$DevicePoliciesTableUpdateCompanionBuilder =
    DevicePoliciesCompanion Function({
      Value<int> deviceId,
      Value<bool> restrictSource,
      Value<bool> suspended,
    });

final class $$DevicePoliciesTableReferences
    extends BaseReferences<_$AppDatabase, $DevicePoliciesTable, DevicePolicy> {
  $$DevicePoliciesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DevicesTable _deviceIdTable(_$AppDatabase db) =>
      db.devices.createAlias(
        $_aliasNameGenerator(db.devicePolicies.deviceId, db.devices.id),
      );

  $$DevicesTableProcessedTableManager get deviceId {
    final $_column = $_itemColumn<int>('device_id')!;

    final manager = $$DevicesTableTableManager(
      $_db,
      $_db.devices,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deviceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DevicePoliciesTableFilterComposer
    extends Composer<_$AppDatabase, $DevicePoliciesTable> {
  $$DevicePoliciesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get restrictSource => $composableBuilder(
    column: $table.restrictSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnFilters(column),
  );

  $$DevicesTableFilterComposer get deviceId {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deviceId,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableFilterComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DevicePoliciesTableOrderingComposer
    extends Composer<_$AppDatabase, $DevicePoliciesTable> {
  $$DevicePoliciesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get restrictSource => $composableBuilder(
    column: $table.restrictSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnOrderings(column),
  );

  $$DevicesTableOrderingComposer get deviceId {
    final $$DevicesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deviceId,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableOrderingComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DevicePoliciesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DevicePoliciesTable> {
  $$DevicePoliciesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get restrictSource => $composableBuilder(
    column: $table.restrictSource,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get suspended =>
      $composableBuilder(column: $table.suspended, builder: (column) => column);

  $$DevicesTableAnnotationComposer get deviceId {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deviceId,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableAnnotationComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DevicePoliciesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DevicePoliciesTable,
          DevicePolicy,
          $$DevicePoliciesTableFilterComposer,
          $$DevicePoliciesTableOrderingComposer,
          $$DevicePoliciesTableAnnotationComposer,
          $$DevicePoliciesTableCreateCompanionBuilder,
          $$DevicePoliciesTableUpdateCompanionBuilder,
          (DevicePolicy, $$DevicePoliciesTableReferences),
          DevicePolicy,
          PrefetchHooks Function({bool deviceId})
        > {
  $$DevicePoliciesTableTableManager(
    _$AppDatabase db,
    $DevicePoliciesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevicePoliciesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevicePoliciesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevicePoliciesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> deviceId = const Value.absent(),
                Value<bool> restrictSource = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
              }) => DevicePoliciesCompanion(
                deviceId: deviceId,
                restrictSource: restrictSource,
                suspended: suspended,
              ),
          createCompanionCallback:
              ({
                Value<int> deviceId = const Value.absent(),
                Value<bool> restrictSource = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
              }) => DevicePoliciesCompanion.insert(
                deviceId: deviceId,
                restrictSource: restrictSource,
                suspended: suspended,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DevicePoliciesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({deviceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (deviceId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.deviceId,
                                referencedTable: $$DevicePoliciesTableReferences
                                    ._deviceIdTable(db),
                                referencedColumn:
                                    $$DevicePoliciesTableReferences
                                        ._deviceIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DevicePoliciesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DevicePoliciesTable,
      DevicePolicy,
      $$DevicePoliciesTableFilterComposer,
      $$DevicePoliciesTableOrderingComposer,
      $$DevicePoliciesTableAnnotationComposer,
      $$DevicePoliciesTableCreateCompanionBuilder,
      $$DevicePoliciesTableUpdateCompanionBuilder,
      (DevicePolicy, $$DevicePoliciesTableReferences),
      DevicePolicy,
      PrefetchHooks Function({bool deviceId})
    >;
typedef $$PermissionPoliciesTableCreateCompanionBuilder =
    PermissionPoliciesCompanion Function({
      required int userId,
      required int rabbiId,
      Value<String> specificPath,
      Value<bool> canManage,
      Value<int> rowid,
    });
typedef $$PermissionPoliciesTableUpdateCompanionBuilder =
    PermissionPoliciesCompanion Function({
      Value<int> userId,
      Value<int> rabbiId,
      Value<String> specificPath,
      Value<bool> canManage,
      Value<int> rowid,
    });

final class $$PermissionPoliciesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PermissionPoliciesTable,
          PermissionPolicy
        > {
  $$PermissionPoliciesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users.createAlias(
    $_aliasNameGenerator(db.permissionPolicies.userId, db.users.id),
  );

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RabbisTable _rabbiIdTable(_$AppDatabase db) => db.rabbis.createAlias(
    $_aliasNameGenerator(db.permissionPolicies.rabbiId, db.rabbis.id),
  );

  $$RabbisTableProcessedTableManager get rabbiId {
    final $_column = $_itemColumn<int>('rabbi_id')!;

    final manager = $$RabbisTableTableManager(
      $_db,
      $_db.rabbis,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rabbiIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PermissionPoliciesTableFilterComposer
    extends Composer<_$AppDatabase, $PermissionPoliciesTable> {
  $$PermissionPoliciesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get specificPath => $composableBuilder(
    column: $table.specificPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get canManage => $composableBuilder(
    column: $table.canManage,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RabbisTableFilterComposer get rabbiId {
    final $$RabbisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rabbiId,
      referencedTable: $db.rabbis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RabbisTableFilterComposer(
            $db: $db,
            $table: $db.rabbis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PermissionPoliciesTableOrderingComposer
    extends Composer<_$AppDatabase, $PermissionPoliciesTable> {
  $$PermissionPoliciesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get specificPath => $composableBuilder(
    column: $table.specificPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get canManage => $composableBuilder(
    column: $table.canManage,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RabbisTableOrderingComposer get rabbiId {
    final $$RabbisTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rabbiId,
      referencedTable: $db.rabbis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RabbisTableOrderingComposer(
            $db: $db,
            $table: $db.rabbis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PermissionPoliciesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PermissionPoliciesTable> {
  $$PermissionPoliciesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get specificPath => $composableBuilder(
    column: $table.specificPath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get canManage =>
      $composableBuilder(column: $table.canManage, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RabbisTableAnnotationComposer get rabbiId {
    final $$RabbisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rabbiId,
      referencedTable: $db.rabbis,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RabbisTableAnnotationComposer(
            $db: $db,
            $table: $db.rabbis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PermissionPoliciesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PermissionPoliciesTable,
          PermissionPolicy,
          $$PermissionPoliciesTableFilterComposer,
          $$PermissionPoliciesTableOrderingComposer,
          $$PermissionPoliciesTableAnnotationComposer,
          $$PermissionPoliciesTableCreateCompanionBuilder,
          $$PermissionPoliciesTableUpdateCompanionBuilder,
          (PermissionPolicy, $$PermissionPoliciesTableReferences),
          PermissionPolicy,
          PrefetchHooks Function({bool userId, bool rabbiId})
        > {
  $$PermissionPoliciesTableTableManager(
    _$AppDatabase db,
    $PermissionPoliciesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PermissionPoliciesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PermissionPoliciesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PermissionPoliciesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                Value<int> rabbiId = const Value.absent(),
                Value<String> specificPath = const Value.absent(),
                Value<bool> canManage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PermissionPoliciesCompanion(
                userId: userId,
                rabbiId: rabbiId,
                specificPath: specificPath,
                canManage: canManage,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int userId,
                required int rabbiId,
                Value<String> specificPath = const Value.absent(),
                Value<bool> canManage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PermissionPoliciesCompanion.insert(
                userId: userId,
                rabbiId: rabbiId,
                specificPath: specificPath,
                canManage: canManage,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PermissionPoliciesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false, rabbiId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (userId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userId,
                                referencedTable:
                                    $$PermissionPoliciesTableReferences
                                        ._userIdTable(db),
                                referencedColumn:
                                    $$PermissionPoliciesTableReferences
                                        ._userIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (rabbiId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.rabbiId,
                                referencedTable:
                                    $$PermissionPoliciesTableReferences
                                        ._rabbiIdTable(db),
                                referencedColumn:
                                    $$PermissionPoliciesTableReferences
                                        ._rabbiIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PermissionPoliciesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PermissionPoliciesTable,
      PermissionPolicy,
      $$PermissionPoliciesTableFilterComposer,
      $$PermissionPoliciesTableOrderingComposer,
      $$PermissionPoliciesTableAnnotationComposer,
      $$PermissionPoliciesTableCreateCompanionBuilder,
      $$PermissionPoliciesTableUpdateCompanionBuilder,
      (PermissionPolicy, $$PermissionPoliciesTableReferences),
      PermissionPolicy,
      PrefetchHooks Function({bool userId, bool rabbiId})
    >;
typedef $$SecuritySettingsTableCreateCompanionBuilder =
    SecuritySettingsCompanion Function({
      Value<int> id,
      Value<String?> adminPasswordHash,
      Value<String?> moderatorPasswordHash,
      Value<bool> waitingRoomEnabled,
      Value<String?> waitingRoomRootPath,
      Value<bool> allowDocuments,
    });
typedef $$SecuritySettingsTableUpdateCompanionBuilder =
    SecuritySettingsCompanion Function({
      Value<int> id,
      Value<String?> adminPasswordHash,
      Value<String?> moderatorPasswordHash,
      Value<bool> waitingRoomEnabled,
      Value<String?> waitingRoomRootPath,
      Value<bool> allowDocuments,
    });

class $$SecuritySettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SecuritySettingsTable> {
  $$SecuritySettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adminPasswordHash => $composableBuilder(
    column: $table.adminPasswordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moderatorPasswordHash => $composableBuilder(
    column: $table.moderatorPasswordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get waitingRoomEnabled => $composableBuilder(
    column: $table.waitingRoomEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get waitingRoomRootPath => $composableBuilder(
    column: $table.waitingRoomRootPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowDocuments => $composableBuilder(
    column: $table.allowDocuments,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SecuritySettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SecuritySettingsTable> {
  $$SecuritySettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adminPasswordHash => $composableBuilder(
    column: $table.adminPasswordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moderatorPasswordHash => $composableBuilder(
    column: $table.moderatorPasswordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get waitingRoomEnabled => $composableBuilder(
    column: $table.waitingRoomEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waitingRoomRootPath => $composableBuilder(
    column: $table.waitingRoomRootPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowDocuments => $composableBuilder(
    column: $table.allowDocuments,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SecuritySettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SecuritySettingsTable> {
  $$SecuritySettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get adminPasswordHash => $composableBuilder(
    column: $table.adminPasswordHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get moderatorPasswordHash => $composableBuilder(
    column: $table.moderatorPasswordHash,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get waitingRoomEnabled => $composableBuilder(
    column: $table.waitingRoomEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get waitingRoomRootPath => $composableBuilder(
    column: $table.waitingRoomRootPath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get allowDocuments => $composableBuilder(
    column: $table.allowDocuments,
    builder: (column) => column,
  );
}

class $$SecuritySettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SecuritySettingsTable,
          SecuritySetting,
          $$SecuritySettingsTableFilterComposer,
          $$SecuritySettingsTableOrderingComposer,
          $$SecuritySettingsTableAnnotationComposer,
          $$SecuritySettingsTableCreateCompanionBuilder,
          $$SecuritySettingsTableUpdateCompanionBuilder,
          (
            SecuritySetting,
            BaseReferences<
              _$AppDatabase,
              $SecuritySettingsTable,
              SecuritySetting
            >,
          ),
          SecuritySetting,
          PrefetchHooks Function()
        > {
  $$SecuritySettingsTableTableManager(
    _$AppDatabase db,
    $SecuritySettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SecuritySettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SecuritySettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SecuritySettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> adminPasswordHash = const Value.absent(),
                Value<String?> moderatorPasswordHash = const Value.absent(),
                Value<bool> waitingRoomEnabled = const Value.absent(),
                Value<String?> waitingRoomRootPath = const Value.absent(),
                Value<bool> allowDocuments = const Value.absent(),
              }) => SecuritySettingsCompanion(
                id: id,
                adminPasswordHash: adminPasswordHash,
                moderatorPasswordHash: moderatorPasswordHash,
                waitingRoomEnabled: waitingRoomEnabled,
                waitingRoomRootPath: waitingRoomRootPath,
                allowDocuments: allowDocuments,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> adminPasswordHash = const Value.absent(),
                Value<String?> moderatorPasswordHash = const Value.absent(),
                Value<bool> waitingRoomEnabled = const Value.absent(),
                Value<String?> waitingRoomRootPath = const Value.absent(),
                Value<bool> allowDocuments = const Value.absent(),
              }) => SecuritySettingsCompanion.insert(
                id: id,
                adminPasswordHash: adminPasswordHash,
                moderatorPasswordHash: moderatorPasswordHash,
                waitingRoomEnabled: waitingRoomEnabled,
                waitingRoomRootPath: waitingRoomRootPath,
                allowDocuments: allowDocuments,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SecuritySettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SecuritySettingsTable,
      SecuritySetting,
      $$SecuritySettingsTableFilterComposer,
      $$SecuritySettingsTableOrderingComposer,
      $$SecuritySettingsTableAnnotationComposer,
      $$SecuritySettingsTableCreateCompanionBuilder,
      $$SecuritySettingsTableUpdateCompanionBuilder,
      (
        SecuritySetting,
        BaseReferences<_$AppDatabase, $SecuritySettingsTable, SecuritySetting>,
      ),
      SecuritySetting,
      PrefetchHooks Function()
    >;
typedef $$PendingUploadsTableCreateCompanionBuilder =
    PendingUploadsCompanion Function({
      Value<int> id,
      required String stagingPath,
      required String destinationDirectory,
      required String fileName,
      Value<String> note,
      required DateTime submittedAt,
      Value<String> state,
    });
typedef $$PendingUploadsTableUpdateCompanionBuilder =
    PendingUploadsCompanion Function({
      Value<int> id,
      Value<String> stagingPath,
      Value<String> destinationDirectory,
      Value<String> fileName,
      Value<String> note,
      Value<DateTime> submittedAt,
      Value<String> state,
    });

class $$PendingUploadsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingUploadsTable> {
  $$PendingUploadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stagingPath => $composableBuilder(
    column: $table.stagingPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationDirectory => $composableBuilder(
    column: $table.destinationDirectory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingUploadsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingUploadsTable> {
  $$PendingUploadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stagingPath => $composableBuilder(
    column: $table.stagingPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationDirectory => $composableBuilder(
    column: $table.destinationDirectory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingUploadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingUploadsTable> {
  $$PendingUploadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get stagingPath => $composableBuilder(
    column: $table.stagingPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get destinationDirectory => $composableBuilder(
    column: $table.destinationDirectory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);
}

class $$PendingUploadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingUploadsTable,
          PendingUpload,
          $$PendingUploadsTableFilterComposer,
          $$PendingUploadsTableOrderingComposer,
          $$PendingUploadsTableAnnotationComposer,
          $$PendingUploadsTableCreateCompanionBuilder,
          $$PendingUploadsTableUpdateCompanionBuilder,
          (
            PendingUpload,
            BaseReferences<_$AppDatabase, $PendingUploadsTable, PendingUpload>,
          ),
          PendingUpload,
          PrefetchHooks Function()
        > {
  $$PendingUploadsTableTableManager(
    _$AppDatabase db,
    $PendingUploadsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingUploadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingUploadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingUploadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> stagingPath = const Value.absent(),
                Value<String> destinationDirectory = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> submittedAt = const Value.absent(),
                Value<String> state = const Value.absent(),
              }) => PendingUploadsCompanion(
                id: id,
                stagingPath: stagingPath,
                destinationDirectory: destinationDirectory,
                fileName: fileName,
                note: note,
                submittedAt: submittedAt,
                state: state,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String stagingPath,
                required String destinationDirectory,
                required String fileName,
                Value<String> note = const Value.absent(),
                required DateTime submittedAt,
                Value<String> state = const Value.absent(),
              }) => PendingUploadsCompanion.insert(
                id: id,
                stagingPath: stagingPath,
                destinationDirectory: destinationDirectory,
                fileName: fileName,
                note: note,
                submittedAt: submittedAt,
                state: state,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingUploadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingUploadsTable,
      PendingUpload,
      $$PendingUploadsTableFilterComposer,
      $$PendingUploadsTableOrderingComposer,
      $$PendingUploadsTableAnnotationComposer,
      $$PendingUploadsTableCreateCompanionBuilder,
      $$PendingUploadsTableUpdateCompanionBuilder,
      (
        PendingUpload,
        BaseReferences<_$AppDatabase, $PendingUploadsTable, PendingUpload>,
      ),
      PendingUpload,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$DevicesTableTableManager get devices =>
      $$DevicesTableTableManager(_db, _db.devices);
  $$RabbisTableTableManager get rabbis =>
      $$RabbisTableTableManager(_db, _db.rabbis);
  $$UserRabbiPermissionsTableTableManager get userRabbiPermissions =>
      $$UserRabbiPermissionsTableTableManager(_db, _db.userRabbiPermissions);
  $$TransfersTableTableManager get transfers =>
      $$TransfersTableTableManager(_db, _db.transfers);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$UserAccountsTableTableManager get userAccounts =>
      $$UserAccountsTableTableManager(_db, _db.userAccounts);
  $$DevicePoliciesTableTableManager get devicePolicies =>
      $$DevicePoliciesTableTableManager(_db, _db.devicePolicies);
  $$PermissionPoliciesTableTableManager get permissionPolicies =>
      $$PermissionPoliciesTableTableManager(_db, _db.permissionPolicies);
  $$SecuritySettingsTableTableManager get securitySettings =>
      $$SecuritySettingsTableTableManager(_db, _db.securitySettings);
  $$PendingUploadsTableTableManager get pendingUploads =>
      $$PendingUploadsTableTableManager(_db, _db.pendingUploads);
}
