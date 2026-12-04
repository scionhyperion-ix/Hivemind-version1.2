// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SystemTableTable extends SystemTable
    with TableInfo<$SystemTableTable, SystemTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SystemTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  @override
  late final GeneratedColumn<int> systemId = GeneratedColumn<int>(
    'system_id',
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
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    status,
    systemId,
    name,
    description,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'system_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SystemTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {systemId};
  @override
  SystemTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SystemTableData(
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}system_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SystemTableTable createAlias(String alias) {
    return $SystemTableTable(attachedDatabase, alias);
  }
}

class SystemTableData extends DataClass implements Insertable<SystemTableData> {
  final String? status;
  final int systemId;
  final String name;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SystemTableData({
    this.status,
    required this.systemId,
    required this.name,
    this.description,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    map['system_id'] = Variable<int>(systemId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SystemTableCompanion toCompanion(bool nullToAbsent) {
    return SystemTableCompanion(
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      systemId: Value(systemId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SystemTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SystemTableData(
      status: serializer.fromJson<String?>(json['status']),
      systemId: serializer.fromJson<int>(json['systemId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'status': serializer.toJson<String?>(status),
      'systemId': serializer.toJson<int>(systemId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SystemTableData copyWith({
    Value<String?> status = const Value.absent(),
    int? systemId,
    String? name,
    Value<String?> description = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SystemTableData(
    status: status.present ? status.value : this.status,
    systemId: systemId ?? this.systemId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SystemTableData copyWithCompanion(SystemTableCompanion data) {
    return SystemTableData(
      status: data.status.present ? data.status.value : this.status,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SystemTableData(')
          ..write('status: $status, ')
          ..write('systemId: $systemId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(status, systemId, name, description, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SystemTableData &&
          other.status == this.status &&
          other.systemId == this.systemId &&
          other.name == this.name &&
          other.description == this.description &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SystemTableCompanion extends UpdateCompanion<SystemTableData> {
  final Value<String?> status;
  final Value<int> systemId;
  final Value<String> name;
  final Value<String?> description;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SystemTableCompanion({
    this.status = const Value.absent(),
    this.systemId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SystemTableCompanion.insert({
    this.status = const Value.absent(),
    this.systemId = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<SystemTableData> custom({
    Expression<String>? status,
    Expression<int>? systemId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (status != null) 'status': status,
      if (systemId != null) 'system_id': systemId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SystemTableCompanion copyWith({
    Value<String?>? status,
    Value<int>? systemId,
    Value<String>? name,
    Value<String?>? description,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return SystemTableCompanion(
      status: status ?? this.status,
      systemId: systemId ?? this.systemId,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<int>(systemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SystemTableCompanion(')
          ..write('status: $status, ')
          ..write('systemId: $systemId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SubsystemsTable extends Subsystems
    with TableInfo<$SubsystemsTable, Subsystem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubsystemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _subsystemIdMeta = const VerificationMeta(
    'subsystemId',
  );
  @override
  late final GeneratedColumn<int> subsystemId = GeneratedColumn<int>(
    'subsystem_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  @override
  late final GeneratedColumn<int> systemId = GeneratedColumn<int>(
    'system_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES system_table (system_id)',
    ),
  );
  static const VerificationMeta _parentSubsystemIdMeta = const VerificationMeta(
    'parentSubsystemId',
  );
  @override
  late final GeneratedColumn<int> parentSubsystemId = GeneratedColumn<int>(
    'parent_subsystem_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES subsystems (subsystem_id)',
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
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<String> colour = GeneratedColumn<String>(
    'colour',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _profileTextMeta = const VerificationMeta(
    'profileText',
  );
  @override
  late final GeneratedColumn<String> profileText = GeneratedColumn<String>(
    'profile_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarPathMeta = const VerificationMeta(
    'avatarPath',
  );
  @override
  late final GeneratedColumn<String> avatarPath = GeneratedColumn<String>(
    'avatar_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bannerPathMeta = const VerificationMeta(
    'bannerPath',
  );
  @override
  late final GeneratedColumn<String> bannerPath = GeneratedColumn<String>(
    'banner_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _showOnMapMeta = const VerificationMeta(
    'showOnMap',
  );
  @override
  late final GeneratedColumn<bool> showOnMap = GeneratedColumn<bool>(
    'show_on_map',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_on_map" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    subsystemId,
    systemId,
    parentSubsystemId,
    name,
    description,
    colour,
    profileText,
    avatarPath,
    bannerPath,
    showOnMap,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subsystems';
  @override
  VerificationContext validateIntegrity(
    Insertable<Subsystem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('subsystem_id')) {
      context.handle(
        _subsystemIdMeta,
        subsystemId.isAcceptableOrUnknown(
          data['subsystem_id']!,
          _subsystemIdMeta,
        ),
      );
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_systemIdMeta);
    }
    if (data.containsKey('parent_subsystem_id')) {
      context.handle(
        _parentSubsystemIdMeta,
        parentSubsystemId.isAcceptableOrUnknown(
          data['parent_subsystem_id']!,
          _parentSubsystemIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    }
    if (data.containsKey('profile_text')) {
      context.handle(
        _profileTextMeta,
        profileText.isAcceptableOrUnknown(
          data['profile_text']!,
          _profileTextMeta,
        ),
      );
    }
    if (data.containsKey('avatar_path')) {
      context.handle(
        _avatarPathMeta,
        avatarPath.isAcceptableOrUnknown(data['avatar_path']!, _avatarPathMeta),
      );
    }
    if (data.containsKey('banner_path')) {
      context.handle(
        _bannerPathMeta,
        bannerPath.isAcceptableOrUnknown(data['banner_path']!, _bannerPathMeta),
      );
    }
    if (data.containsKey('show_on_map')) {
      context.handle(
        _showOnMapMeta,
        showOnMap.isAcceptableOrUnknown(data['show_on_map']!, _showOnMapMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {subsystemId};
  @override
  Subsystem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subsystem(
      subsystemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subsystem_id'],
      )!,
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}system_id'],
      )!,
      parentSubsystemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_subsystem_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colour'],
      ),
      profileText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_text'],
      ),
      avatarPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_path'],
      ),
      bannerPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_path'],
      ),
      showOnMap: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_on_map'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SubsystemsTable createAlias(String alias) {
    return $SubsystemsTable(attachedDatabase, alias);
  }
}

class Subsystem extends DataClass implements Insertable<Subsystem> {
  final int subsystemId;
  final int systemId;
  final int? parentSubsystemId;
  final String name;
  final String? description;
  final String? colour;
  final String? profileText;
  final String? avatarPath;
  final String? bannerPath;
  final bool showOnMap;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Subsystem({
    required this.subsystemId,
    required this.systemId,
    this.parentSubsystemId,
    required this.name,
    this.description,
    this.colour,
    this.profileText,
    this.avatarPath,
    this.bannerPath,
    required this.showOnMap,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['subsystem_id'] = Variable<int>(subsystemId);
    map['system_id'] = Variable<int>(systemId);
    if (!nullToAbsent || parentSubsystemId != null) {
      map['parent_subsystem_id'] = Variable<int>(parentSubsystemId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || colour != null) {
      map['colour'] = Variable<String>(colour);
    }
    if (!nullToAbsent || profileText != null) {
      map['profile_text'] = Variable<String>(profileText);
    }
    if (!nullToAbsent || avatarPath != null) {
      map['avatar_path'] = Variable<String>(avatarPath);
    }
    if (!nullToAbsent || bannerPath != null) {
      map['banner_path'] = Variable<String>(bannerPath);
    }
    map['show_on_map'] = Variable<bool>(showOnMap);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SubsystemsCompanion toCompanion(bool nullToAbsent) {
    return SubsystemsCompanion(
      subsystemId: Value(subsystemId),
      systemId: Value(systemId),
      parentSubsystemId: parentSubsystemId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentSubsystemId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      colour: colour == null && nullToAbsent
          ? const Value.absent()
          : Value(colour),
      profileText: profileText == null && nullToAbsent
          ? const Value.absent()
          : Value(profileText),
      avatarPath: avatarPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPath),
      bannerPath: bannerPath == null && nullToAbsent
          ? const Value.absent()
          : Value(bannerPath),
      showOnMap: Value(showOnMap),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Subsystem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Subsystem(
      subsystemId: serializer.fromJson<int>(json['subsystemId']),
      systemId: serializer.fromJson<int>(json['systemId']),
      parentSubsystemId: serializer.fromJson<int?>(json['parentSubsystemId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      colour: serializer.fromJson<String?>(json['colour']),
      profileText: serializer.fromJson<String?>(json['profileText']),
      avatarPath: serializer.fromJson<String?>(json['avatarPath']),
      bannerPath: serializer.fromJson<String?>(json['bannerPath']),
      showOnMap: serializer.fromJson<bool>(json['showOnMap']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'subsystemId': serializer.toJson<int>(subsystemId),
      'systemId': serializer.toJson<int>(systemId),
      'parentSubsystemId': serializer.toJson<int?>(parentSubsystemId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'colour': serializer.toJson<String?>(colour),
      'profileText': serializer.toJson<String?>(profileText),
      'avatarPath': serializer.toJson<String?>(avatarPath),
      'bannerPath': serializer.toJson<String?>(bannerPath),
      'showOnMap': serializer.toJson<bool>(showOnMap),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Subsystem copyWith({
    int? subsystemId,
    int? systemId,
    Value<int?> parentSubsystemId = const Value.absent(),
    String? name,
    Value<String?> description = const Value.absent(),
    Value<String?> colour = const Value.absent(),
    Value<String?> profileText = const Value.absent(),
    Value<String?> avatarPath = const Value.absent(),
    Value<String?> bannerPath = const Value.absent(),
    bool? showOnMap,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Subsystem(
    subsystemId: subsystemId ?? this.subsystemId,
    systemId: systemId ?? this.systemId,
    parentSubsystemId: parentSubsystemId.present
        ? parentSubsystemId.value
        : this.parentSubsystemId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    colour: colour.present ? colour.value : this.colour,
    profileText: profileText.present ? profileText.value : this.profileText,
    avatarPath: avatarPath.present ? avatarPath.value : this.avatarPath,
    bannerPath: bannerPath.present ? bannerPath.value : this.bannerPath,
    showOnMap: showOnMap ?? this.showOnMap,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Subsystem copyWithCompanion(SubsystemsCompanion data) {
    return Subsystem(
      subsystemId: data.subsystemId.present
          ? data.subsystemId.value
          : this.subsystemId,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      parentSubsystemId: data.parentSubsystemId.present
          ? data.parentSubsystemId.value
          : this.parentSubsystemId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      colour: data.colour.present ? data.colour.value : this.colour,
      profileText: data.profileText.present
          ? data.profileText.value
          : this.profileText,
      avatarPath: data.avatarPath.present
          ? data.avatarPath.value
          : this.avatarPath,
      bannerPath: data.bannerPath.present
          ? data.bannerPath.value
          : this.bannerPath,
      showOnMap: data.showOnMap.present ? data.showOnMap.value : this.showOnMap,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Subsystem(')
          ..write('subsystemId: $subsystemId, ')
          ..write('systemId: $systemId, ')
          ..write('parentSubsystemId: $parentSubsystemId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('colour: $colour, ')
          ..write('profileText: $profileText, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('bannerPath: $bannerPath, ')
          ..write('showOnMap: $showOnMap, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    subsystemId,
    systemId,
    parentSubsystemId,
    name,
    description,
    colour,
    profileText,
    avatarPath,
    bannerPath,
    showOnMap,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Subsystem &&
          other.subsystemId == this.subsystemId &&
          other.systemId == this.systemId &&
          other.parentSubsystemId == this.parentSubsystemId &&
          other.name == this.name &&
          other.description == this.description &&
          other.colour == this.colour &&
          other.profileText == this.profileText &&
          other.avatarPath == this.avatarPath &&
          other.bannerPath == this.bannerPath &&
          other.showOnMap == this.showOnMap &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SubsystemsCompanion extends UpdateCompanion<Subsystem> {
  final Value<int> subsystemId;
  final Value<int> systemId;
  final Value<int?> parentSubsystemId;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> colour;
  final Value<String?> profileText;
  final Value<String?> avatarPath;
  final Value<String?> bannerPath;
  final Value<bool> showOnMap;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SubsystemsCompanion({
    this.subsystemId = const Value.absent(),
    this.systemId = const Value.absent(),
    this.parentSubsystemId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.colour = const Value.absent(),
    this.profileText = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.bannerPath = const Value.absent(),
    this.showOnMap = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SubsystemsCompanion.insert({
    this.subsystemId = const Value.absent(),
    required int systemId,
    this.parentSubsystemId = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.colour = const Value.absent(),
    this.profileText = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.bannerPath = const Value.absent(),
    this.showOnMap = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : systemId = Value(systemId),
       name = Value(name);
  static Insertable<Subsystem> custom({
    Expression<int>? subsystemId,
    Expression<int>? systemId,
    Expression<int>? parentSubsystemId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? colour,
    Expression<String>? profileText,
    Expression<String>? avatarPath,
    Expression<String>? bannerPath,
    Expression<bool>? showOnMap,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (subsystemId != null) 'subsystem_id': subsystemId,
      if (systemId != null) 'system_id': systemId,
      if (parentSubsystemId != null) 'parent_subsystem_id': parentSubsystemId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (colour != null) 'colour': colour,
      if (profileText != null) 'profile_text': profileText,
      if (avatarPath != null) 'avatar_path': avatarPath,
      if (bannerPath != null) 'banner_path': bannerPath,
      if (showOnMap != null) 'show_on_map': showOnMap,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SubsystemsCompanion copyWith({
    Value<int>? subsystemId,
    Value<int>? systemId,
    Value<int?>? parentSubsystemId,
    Value<String>? name,
    Value<String?>? description,
    Value<String?>? colour,
    Value<String?>? profileText,
    Value<String?>? avatarPath,
    Value<String?>? bannerPath,
    Value<bool>? showOnMap,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return SubsystemsCompanion(
      subsystemId: subsystemId ?? this.subsystemId,
      systemId: systemId ?? this.systemId,
      parentSubsystemId: parentSubsystemId ?? this.parentSubsystemId,
      name: name ?? this.name,
      description: description ?? this.description,
      colour: colour ?? this.colour,
      profileText: profileText ?? this.profileText,
      avatarPath: avatarPath ?? this.avatarPath,
      bannerPath: bannerPath ?? this.bannerPath,
      showOnMap: showOnMap ?? this.showOnMap,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (subsystemId.present) {
      map['subsystem_id'] = Variable<int>(subsystemId.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<int>(systemId.value);
    }
    if (parentSubsystemId.present) {
      map['parent_subsystem_id'] = Variable<int>(parentSubsystemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (colour.present) {
      map['colour'] = Variable<String>(colour.value);
    }
    if (profileText.present) {
      map['profile_text'] = Variable<String>(profileText.value);
    }
    if (avatarPath.present) {
      map['avatar_path'] = Variable<String>(avatarPath.value);
    }
    if (bannerPath.present) {
      map['banner_path'] = Variable<String>(bannerPath.value);
    }
    if (showOnMap.present) {
      map['show_on_map'] = Variable<bool>(showOnMap.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubsystemsCompanion(')
          ..write('subsystemId: $subsystemId, ')
          ..write('systemId: $systemId, ')
          ..write('parentSubsystemId: $parentSubsystemId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('colour: $colour, ')
          ..write('profileText: $profileText, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('bannerPath: $bannerPath, ')
          ..write('showOnMap: $showOnMap, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AltersTable extends Alters with TableInfo<$AltersTable, Alter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AltersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _alterIdMeta = const VerificationMeta(
    'alterId',
  );
  @override
  late final GeneratedColumn<int> alterId = GeneratedColumn<int>(
    'alter_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  @override
  late final GeneratedColumn<int> systemId = GeneratedColumn<int>(
    'system_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES system_table (system_id)',
    ),
  );
  static const VerificationMeta _subsystemIdMeta = const VerificationMeta(
    'subsystemId',
  );
  @override
  late final GeneratedColumn<int> subsystemId = GeneratedColumn<int>(
    'subsystem_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES subsystems (subsystem_id)',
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
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pronounsMeta = const VerificationMeta(
    'pronouns',
  );
  @override
  late final GeneratedColumn<String> pronouns = GeneratedColumn<String>(
    'pronouns',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarPathMeta = const VerificationMeta(
    'avatarPath',
  );
  @override
  late final GeneratedColumn<String> avatarPath = GeneratedColumn<String>(
    'avatar_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bannerPathMeta = const VerificationMeta(
    'bannerPath',
  );
  @override
  late final GeneratedColumn<String> bannerPath = GeneratedColumn<String>(
    'banner_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bannerUrlMeta = const VerificationMeta(
    'bannerUrl',
  );
  @override
  late final GeneratedColumn<String> bannerUrl = GeneratedColumn<String>(
    'banner_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<String> colour = GeneratedColumn<String>(
    'colour',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    alterId,
    systemId,
    subsystemId,
    name,
    displayName,
    pronouns,
    description,
    avatarPath,
    avatarUrl,
    bannerPath,
    bannerUrl,
    colour,
    isArchived,
    isPinned,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Alter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('alter_id')) {
      context.handle(
        _alterIdMeta,
        alterId.isAcceptableOrUnknown(data['alter_id']!, _alterIdMeta),
      );
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_systemIdMeta);
    }
    if (data.containsKey('subsystem_id')) {
      context.handle(
        _subsystemIdMeta,
        subsystemId.isAcceptableOrUnknown(
          data['subsystem_id']!,
          _subsystemIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('pronouns')) {
      context.handle(
        _pronounsMeta,
        pronouns.isAcceptableOrUnknown(data['pronouns']!, _pronounsMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('avatar_path')) {
      context.handle(
        _avatarPathMeta,
        avatarPath.isAcceptableOrUnknown(data['avatar_path']!, _avatarPathMeta),
      );
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('banner_path')) {
      context.handle(
        _bannerPathMeta,
        bannerPath.isAcceptableOrUnknown(data['banner_path']!, _bannerPathMeta),
      );
    }
    if (data.containsKey('banner_url')) {
      context.handle(
        _bannerUrlMeta,
        bannerUrl.isAcceptableOrUnknown(data['banner_url']!, _bannerUrlMeta),
      );
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {alterId};
  @override
  Alter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Alter(
      alterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alter_id'],
      )!,
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}system_id'],
      )!,
      subsystemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subsystem_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      pronouns: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pronouns'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      avatarPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_path'],
      ),
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      bannerPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_path'],
      ),
      bannerUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_url'],
      ),
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colour'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AltersTable createAlias(String alias) {
    return $AltersTable(attachedDatabase, alias);
  }
}

class Alter extends DataClass implements Insertable<Alter> {
  final int alterId;
  final int systemId;
  final int? subsystemId;
  final String name;
  final String? displayName;
  final String? pronouns;
  final String? description;
  final String? avatarPath;
  final String? avatarUrl;
  final String? bannerPath;
  final String? bannerUrl;
  final String? colour;
  final bool isArchived;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Alter({
    required this.alterId,
    required this.systemId,
    this.subsystemId,
    required this.name,
    this.displayName,
    this.pronouns,
    this.description,
    this.avatarPath,
    this.avatarUrl,
    this.bannerPath,
    this.bannerUrl,
    this.colour,
    required this.isArchived,
    required this.isPinned,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['alter_id'] = Variable<int>(alterId);
    map['system_id'] = Variable<int>(systemId);
    if (!nullToAbsent || subsystemId != null) {
      map['subsystem_id'] = Variable<int>(subsystemId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || pronouns != null) {
      map['pronouns'] = Variable<String>(pronouns);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || avatarPath != null) {
      map['avatar_path'] = Variable<String>(avatarPath);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    if (!nullToAbsent || bannerPath != null) {
      map['banner_path'] = Variable<String>(bannerPath);
    }
    if (!nullToAbsent || bannerUrl != null) {
      map['banner_url'] = Variable<String>(bannerUrl);
    }
    if (!nullToAbsent || colour != null) {
      map['colour'] = Variable<String>(colour);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AltersCompanion toCompanion(bool nullToAbsent) {
    return AltersCompanion(
      alterId: Value(alterId),
      systemId: Value(systemId),
      subsystemId: subsystemId == null && nullToAbsent
          ? const Value.absent()
          : Value(subsystemId),
      name: Value(name),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      pronouns: pronouns == null && nullToAbsent
          ? const Value.absent()
          : Value(pronouns),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      avatarPath: avatarPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPath),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      bannerPath: bannerPath == null && nullToAbsent
          ? const Value.absent()
          : Value(bannerPath),
      bannerUrl: bannerUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(bannerUrl),
      colour: colour == null && nullToAbsent
          ? const Value.absent()
          : Value(colour),
      isArchived: Value(isArchived),
      isPinned: Value(isPinned),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Alter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Alter(
      alterId: serializer.fromJson<int>(json['alterId']),
      systemId: serializer.fromJson<int>(json['systemId']),
      subsystemId: serializer.fromJson<int?>(json['subsystemId']),
      name: serializer.fromJson<String>(json['name']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      pronouns: serializer.fromJson<String?>(json['pronouns']),
      description: serializer.fromJson<String?>(json['description']),
      avatarPath: serializer.fromJson<String?>(json['avatarPath']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      bannerPath: serializer.fromJson<String?>(json['bannerPath']),
      bannerUrl: serializer.fromJson<String?>(json['bannerUrl']),
      colour: serializer.fromJson<String?>(json['colour']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'alterId': serializer.toJson<int>(alterId),
      'systemId': serializer.toJson<int>(systemId),
      'subsystemId': serializer.toJson<int?>(subsystemId),
      'name': serializer.toJson<String>(name),
      'displayName': serializer.toJson<String?>(displayName),
      'pronouns': serializer.toJson<String?>(pronouns),
      'description': serializer.toJson<String?>(description),
      'avatarPath': serializer.toJson<String?>(avatarPath),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'bannerPath': serializer.toJson<String?>(bannerPath),
      'bannerUrl': serializer.toJson<String?>(bannerUrl),
      'colour': serializer.toJson<String?>(colour),
      'isArchived': serializer.toJson<bool>(isArchived),
      'isPinned': serializer.toJson<bool>(isPinned),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Alter copyWith({
    int? alterId,
    int? systemId,
    Value<int?> subsystemId = const Value.absent(),
    String? name,
    Value<String?> displayName = const Value.absent(),
    Value<String?> pronouns = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> avatarPath = const Value.absent(),
    Value<String?> avatarUrl = const Value.absent(),
    Value<String?> bannerPath = const Value.absent(),
    Value<String?> bannerUrl = const Value.absent(),
    Value<String?> colour = const Value.absent(),
    bool? isArchived,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Alter(
    alterId: alterId ?? this.alterId,
    systemId: systemId ?? this.systemId,
    subsystemId: subsystemId.present ? subsystemId.value : this.subsystemId,
    name: name ?? this.name,
    displayName: displayName.present ? displayName.value : this.displayName,
    pronouns: pronouns.present ? pronouns.value : this.pronouns,
    description: description.present ? description.value : this.description,
    avatarPath: avatarPath.present ? avatarPath.value : this.avatarPath,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    bannerPath: bannerPath.present ? bannerPath.value : this.bannerPath,
    bannerUrl: bannerUrl.present ? bannerUrl.value : this.bannerUrl,
    colour: colour.present ? colour.value : this.colour,
    isArchived: isArchived ?? this.isArchived,
    isPinned: isPinned ?? this.isPinned,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Alter copyWithCompanion(AltersCompanion data) {
    return Alter(
      alterId: data.alterId.present ? data.alterId.value : this.alterId,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      subsystemId: data.subsystemId.present
          ? data.subsystemId.value
          : this.subsystemId,
      name: data.name.present ? data.name.value : this.name,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      pronouns: data.pronouns.present ? data.pronouns.value : this.pronouns,
      description: data.description.present
          ? data.description.value
          : this.description,
      avatarPath: data.avatarPath.present
          ? data.avatarPath.value
          : this.avatarPath,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      bannerPath: data.bannerPath.present
          ? data.bannerPath.value
          : this.bannerPath,
      bannerUrl: data.bannerUrl.present ? data.bannerUrl.value : this.bannerUrl,
      colour: data.colour.present ? data.colour.value : this.colour,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Alter(')
          ..write('alterId: $alterId, ')
          ..write('systemId: $systemId, ')
          ..write('subsystemId: $subsystemId, ')
          ..write('name: $name, ')
          ..write('displayName: $displayName, ')
          ..write('pronouns: $pronouns, ')
          ..write('description: $description, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('bannerPath: $bannerPath, ')
          ..write('bannerUrl: $bannerUrl, ')
          ..write('colour: $colour, ')
          ..write('isArchived: $isArchived, ')
          ..write('isPinned: $isPinned, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    alterId,
    systemId,
    subsystemId,
    name,
    displayName,
    pronouns,
    description,
    avatarPath,
    avatarUrl,
    bannerPath,
    bannerUrl,
    colour,
    isArchived,
    isPinned,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Alter &&
          other.alterId == this.alterId &&
          other.systemId == this.systemId &&
          other.subsystemId == this.subsystemId &&
          other.name == this.name &&
          other.displayName == this.displayName &&
          other.pronouns == this.pronouns &&
          other.description == this.description &&
          other.avatarPath == this.avatarPath &&
          other.avatarUrl == this.avatarUrl &&
          other.bannerPath == this.bannerPath &&
          other.bannerUrl == this.bannerUrl &&
          other.colour == this.colour &&
          other.isArchived == this.isArchived &&
          other.isPinned == this.isPinned &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AltersCompanion extends UpdateCompanion<Alter> {
  final Value<int> alterId;
  final Value<int> systemId;
  final Value<int?> subsystemId;
  final Value<String> name;
  final Value<String?> displayName;
  final Value<String?> pronouns;
  final Value<String?> description;
  final Value<String?> avatarPath;
  final Value<String?> avatarUrl;
  final Value<String?> bannerPath;
  final Value<String?> bannerUrl;
  final Value<String?> colour;
  final Value<bool> isArchived;
  final Value<bool> isPinned;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const AltersCompanion({
    this.alterId = const Value.absent(),
    this.systemId = const Value.absent(),
    this.subsystemId = const Value.absent(),
    this.name = const Value.absent(),
    this.displayName = const Value.absent(),
    this.pronouns = const Value.absent(),
    this.description = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.bannerPath = const Value.absent(),
    this.bannerUrl = const Value.absent(),
    this.colour = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AltersCompanion.insert({
    this.alterId = const Value.absent(),
    required int systemId,
    this.subsystemId = const Value.absent(),
    required String name,
    this.displayName = const Value.absent(),
    this.pronouns = const Value.absent(),
    this.description = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.bannerPath = const Value.absent(),
    this.bannerUrl = const Value.absent(),
    this.colour = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : systemId = Value(systemId),
       name = Value(name);
  static Insertable<Alter> custom({
    Expression<int>? alterId,
    Expression<int>? systemId,
    Expression<int>? subsystemId,
    Expression<String>? name,
    Expression<String>? displayName,
    Expression<String>? pronouns,
    Expression<String>? description,
    Expression<String>? avatarPath,
    Expression<String>? avatarUrl,
    Expression<String>? bannerPath,
    Expression<String>? bannerUrl,
    Expression<String>? colour,
    Expression<bool>? isArchived,
    Expression<bool>? isPinned,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (alterId != null) 'alter_id': alterId,
      if (systemId != null) 'system_id': systemId,
      if (subsystemId != null) 'subsystem_id': subsystemId,
      if (name != null) 'name': name,
      if (displayName != null) 'display_name': displayName,
      if (pronouns != null) 'pronouns': pronouns,
      if (description != null) 'description': description,
      if (avatarPath != null) 'avatar_path': avatarPath,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (bannerPath != null) 'banner_path': bannerPath,
      if (bannerUrl != null) 'banner_url': bannerUrl,
      if (colour != null) 'colour': colour,
      if (isArchived != null) 'is_archived': isArchived,
      if (isPinned != null) 'is_pinned': isPinned,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AltersCompanion copyWith({
    Value<int>? alterId,
    Value<int>? systemId,
    Value<int?>? subsystemId,
    Value<String>? name,
    Value<String?>? displayName,
    Value<String?>? pronouns,
    Value<String?>? description,
    Value<String?>? avatarPath,
    Value<String?>? avatarUrl,
    Value<String?>? bannerPath,
    Value<String?>? bannerUrl,
    Value<String?>? colour,
    Value<bool>? isArchived,
    Value<bool>? isPinned,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return AltersCompanion(
      alterId: alterId ?? this.alterId,
      systemId: systemId ?? this.systemId,
      subsystemId: subsystemId ?? this.subsystemId,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      pronouns: pronouns ?? this.pronouns,
      description: description ?? this.description,
      avatarPath: avatarPath ?? this.avatarPath,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bannerPath: bannerPath ?? this.bannerPath,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      colour: colour ?? this.colour,
      isArchived: isArchived ?? this.isArchived,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (alterId.present) {
      map['alter_id'] = Variable<int>(alterId.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<int>(systemId.value);
    }
    if (subsystemId.present) {
      map['subsystem_id'] = Variable<int>(subsystemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (pronouns.present) {
      map['pronouns'] = Variable<String>(pronouns.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (avatarPath.present) {
      map['avatar_path'] = Variable<String>(avatarPath.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (bannerPath.present) {
      map['banner_path'] = Variable<String>(bannerPath.value);
    }
    if (bannerUrl.present) {
      map['banner_url'] = Variable<String>(bannerUrl.value);
    }
    if (colour.present) {
      map['colour'] = Variable<String>(colour.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AltersCompanion(')
          ..write('alterId: $alterId, ')
          ..write('systemId: $systemId, ')
          ..write('subsystemId: $subsystemId, ')
          ..write('name: $name, ')
          ..write('displayName: $displayName, ')
          ..write('pronouns: $pronouns, ')
          ..write('description: $description, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('bannerPath: $bannerPath, ')
          ..write('bannerUrl: $bannerUrl, ')
          ..write('colour: $colour, ')
          ..write('isArchived: $isArchived, ')
          ..write('isPinned: $isPinned, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  @override
  late final GeneratedColumn<int> systemId = GeneratedColumn<int>(
    'system_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES system_table (system_id)',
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
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<String> colour = GeneratedColumn<String>(
    'colour',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [tagId, systemId, name, colour];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_systemIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tagId};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}system_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colour'],
      ),
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final int tagId;
  final int systemId;
  final String name;
  final String? colour;
  const Tag({
    required this.tagId,
    required this.systemId,
    required this.name,
    this.colour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tag_id'] = Variable<int>(tagId);
    map['system_id'] = Variable<int>(systemId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || colour != null) {
      map['colour'] = Variable<String>(colour);
    }
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      tagId: Value(tagId),
      systemId: Value(systemId),
      name: Value(name),
      colour: colour == null && nullToAbsent
          ? const Value.absent()
          : Value(colour),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      tagId: serializer.fromJson<int>(json['tagId']),
      systemId: serializer.fromJson<int>(json['systemId']),
      name: serializer.fromJson<String>(json['name']),
      colour: serializer.fromJson<String?>(json['colour']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tagId': serializer.toJson<int>(tagId),
      'systemId': serializer.toJson<int>(systemId),
      'name': serializer.toJson<String>(name),
      'colour': serializer.toJson<String?>(colour),
    };
  }

  Tag copyWith({
    int? tagId,
    int? systemId,
    String? name,
    Value<String?> colour = const Value.absent(),
  }) => Tag(
    tagId: tagId ?? this.tagId,
    systemId: systemId ?? this.systemId,
    name: name ?? this.name,
    colour: colour.present ? colour.value : this.colour,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      name: data.name.present ? data.name.value : this.name,
      colour: data.colour.present ? data.colour.value : this.colour,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('tagId: $tagId, ')
          ..write('systemId: $systemId, ')
          ..write('name: $name, ')
          ..write('colour: $colour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tagId, systemId, name, colour);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.tagId == this.tagId &&
          other.systemId == this.systemId &&
          other.name == this.name &&
          other.colour == this.colour);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<int> tagId;
  final Value<int> systemId;
  final Value<String> name;
  final Value<String?> colour;
  const TagsCompanion({
    this.tagId = const Value.absent(),
    this.systemId = const Value.absent(),
    this.name = const Value.absent(),
    this.colour = const Value.absent(),
  });
  TagsCompanion.insert({
    this.tagId = const Value.absent(),
    required int systemId,
    required String name,
    this.colour = const Value.absent(),
  }) : systemId = Value(systemId),
       name = Value(name);
  static Insertable<Tag> custom({
    Expression<int>? tagId,
    Expression<int>? systemId,
    Expression<String>? name,
    Expression<String>? colour,
  }) {
    return RawValuesInsertable({
      if (tagId != null) 'tag_id': tagId,
      if (systemId != null) 'system_id': systemId,
      if (name != null) 'name': name,
      if (colour != null) 'colour': colour,
    });
  }

  TagsCompanion copyWith({
    Value<int>? tagId,
    Value<int>? systemId,
    Value<String>? name,
    Value<String?>? colour,
  }) {
    return TagsCompanion(
      tagId: tagId ?? this.tagId,
      systemId: systemId ?? this.systemId,
      name: name ?? this.name,
      colour: colour ?? this.colour,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<int>(systemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colour.present) {
      map['colour'] = Variable<String>(colour.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('tagId: $tagId, ')
          ..write('systemId: $systemId, ')
          ..write('name: $name, ')
          ..write('colour: $colour')
          ..write(')'))
        .toString();
  }
}

class $AlterTagsTable extends AlterTags
    with TableInfo<$AlterTagsTable, AlterTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlterTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _alterIdMeta = const VerificationMeta(
    'alterId',
  );
  @override
  late final GeneratedColumn<int> alterId = GeneratedColumn<int>(
    'alter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES alters (alter_id)',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (tag_id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [alterId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alter_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlterTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('alter_id')) {
      context.handle(
        _alterIdMeta,
        alterId.isAcceptableOrUnknown(data['alter_id']!, _alterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_alterIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {alterId, tagId};
  @override
  AlterTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlterTag(
      alterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alter_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $AlterTagsTable createAlias(String alias) {
    return $AlterTagsTable(attachedDatabase, alias);
  }
}

class AlterTag extends DataClass implements Insertable<AlterTag> {
  final int alterId;
  final int tagId;
  const AlterTag({required this.alterId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['alter_id'] = Variable<int>(alterId);
    map['tag_id'] = Variable<int>(tagId);
    return map;
  }

  AlterTagsCompanion toCompanion(bool nullToAbsent) {
    return AlterTagsCompanion(alterId: Value(alterId), tagId: Value(tagId));
  }

  factory AlterTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlterTag(
      alterId: serializer.fromJson<int>(json['alterId']),
      tagId: serializer.fromJson<int>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'alterId': serializer.toJson<int>(alterId),
      'tagId': serializer.toJson<int>(tagId),
    };
  }

  AlterTag copyWith({int? alterId, int? tagId}) =>
      AlterTag(alterId: alterId ?? this.alterId, tagId: tagId ?? this.tagId);
  AlterTag copyWithCompanion(AlterTagsCompanion data) {
    return AlterTag(
      alterId: data.alterId.present ? data.alterId.value : this.alterId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlterTag(')
          ..write('alterId: $alterId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(alterId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlterTag &&
          other.alterId == this.alterId &&
          other.tagId == this.tagId);
}

class AlterTagsCompanion extends UpdateCompanion<AlterTag> {
  final Value<int> alterId;
  final Value<int> tagId;
  final Value<int> rowid;
  const AlterTagsCompanion({
    this.alterId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlterTagsCompanion.insert({
    required int alterId,
    required int tagId,
    this.rowid = const Value.absent(),
  }) : alterId = Value(alterId),
       tagId = Value(tagId);
  static Insertable<AlterTag> custom({
    Expression<int>? alterId,
    Expression<int>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (alterId != null) 'alter_id': alterId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlterTagsCompanion copyWith({
    Value<int>? alterId,
    Value<int>? tagId,
    Value<int>? rowid,
  }) {
    return AlterTagsCompanion(
      alterId: alterId ?? this.alterId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (alterId.present) {
      map['alter_id'] = Variable<int>(alterId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlterTagsCompanion(')
          ..write('alterId: $alterId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlterSubsystemsTable extends AlterSubsystems
    with TableInfo<$AlterSubsystemsTable, AlterSubsystem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlterSubsystemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _alterIdMeta = const VerificationMeta(
    'alterId',
  );
  @override
  late final GeneratedColumn<int> alterId = GeneratedColumn<int>(
    'alter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES alters (alter_id)',
    ),
  );
  static const VerificationMeta _subsystemIdMeta = const VerificationMeta(
    'subsystemId',
  );
  @override
  late final GeneratedColumn<int> subsystemId = GeneratedColumn<int>(
    'subsystem_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES subsystems (subsystem_id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [alterId, subsystemId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alter_subsystems';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlterSubsystem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('alter_id')) {
      context.handle(
        _alterIdMeta,
        alterId.isAcceptableOrUnknown(data['alter_id']!, _alterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_alterIdMeta);
    }
    if (data.containsKey('subsystem_id')) {
      context.handle(
        _subsystemIdMeta,
        subsystemId.isAcceptableOrUnknown(
          data['subsystem_id']!,
          _subsystemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subsystemIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {alterId, subsystemId};
  @override
  AlterSubsystem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlterSubsystem(
      alterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alter_id'],
      )!,
      subsystemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subsystem_id'],
      )!,
    );
  }

  @override
  $AlterSubsystemsTable createAlias(String alias) {
    return $AlterSubsystemsTable(attachedDatabase, alias);
  }
}

class AlterSubsystem extends DataClass implements Insertable<AlterSubsystem> {
  final int alterId;
  final int subsystemId;
  const AlterSubsystem({required this.alterId, required this.subsystemId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['alter_id'] = Variable<int>(alterId);
    map['subsystem_id'] = Variable<int>(subsystemId);
    return map;
  }

  AlterSubsystemsCompanion toCompanion(bool nullToAbsent) {
    return AlterSubsystemsCompanion(
      alterId: Value(alterId),
      subsystemId: Value(subsystemId),
    );
  }

  factory AlterSubsystem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlterSubsystem(
      alterId: serializer.fromJson<int>(json['alterId']),
      subsystemId: serializer.fromJson<int>(json['subsystemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'alterId': serializer.toJson<int>(alterId),
      'subsystemId': serializer.toJson<int>(subsystemId),
    };
  }

  AlterSubsystem copyWith({int? alterId, int? subsystemId}) => AlterSubsystem(
    alterId: alterId ?? this.alterId,
    subsystemId: subsystemId ?? this.subsystemId,
  );
  AlterSubsystem copyWithCompanion(AlterSubsystemsCompanion data) {
    return AlterSubsystem(
      alterId: data.alterId.present ? data.alterId.value : this.alterId,
      subsystemId: data.subsystemId.present
          ? data.subsystemId.value
          : this.subsystemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlterSubsystem(')
          ..write('alterId: $alterId, ')
          ..write('subsystemId: $subsystemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(alterId, subsystemId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlterSubsystem &&
          other.alterId == this.alterId &&
          other.subsystemId == this.subsystemId);
}

class AlterSubsystemsCompanion extends UpdateCompanion<AlterSubsystem> {
  final Value<int> alterId;
  final Value<int> subsystemId;
  final Value<int> rowid;
  const AlterSubsystemsCompanion({
    this.alterId = const Value.absent(),
    this.subsystemId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlterSubsystemsCompanion.insert({
    required int alterId,
    required int subsystemId,
    this.rowid = const Value.absent(),
  }) : alterId = Value(alterId),
       subsystemId = Value(subsystemId);
  static Insertable<AlterSubsystem> custom({
    Expression<int>? alterId,
    Expression<int>? subsystemId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (alterId != null) 'alter_id': alterId,
      if (subsystemId != null) 'subsystem_id': subsystemId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlterSubsystemsCompanion copyWith({
    Value<int>? alterId,
    Value<int>? subsystemId,
    Value<int>? rowid,
  }) {
    return AlterSubsystemsCompanion(
      alterId: alterId ?? this.alterId,
      subsystemId: subsystemId ?? this.subsystemId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (alterId.present) {
      map['alter_id'] = Variable<int>(alterId.value);
    }
    if (subsystemId.present) {
      map['subsystem_id'] = Variable<int>(subsystemId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlterSubsystemsCompanion(')
          ..write('alterId: $alterId, ')
          ..write('subsystemId: $subsystemId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FrontEntriesTable extends FrontEntries
    with TableInfo<$FrontEntriesTable, FrontEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FrontEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
    'entry_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  @override
  late final GeneratedColumn<int> systemId = GeneratedColumn<int>(
    'system_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES system_table (system_id)',
    ),
  );
  static const VerificationMeta _alterIdMeta = const VerificationMeta(
    'alterId',
  );
  @override
  late final GeneratedColumn<int> alterId = GeneratedColumn<int>(
    'alter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES alters (alter_id)',
    ),
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
    'end_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isMainFronterMeta = const VerificationMeta(
    'isMainFronter',
  );
  @override
  late final GeneratedColumn<bool> isMainFronter = GeneratedColumn<bool>(
    'is_main_fronter',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_main_fronter" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<int> mood = GeneratedColumn<int>(
    'mood',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _energyMeta = const VerificationMeta('energy');
  @override
  late final GeneratedColumn<int> energy = GeneratedColumn<int>(
    'energy',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    entryId,
    systemId,
    alterId,
    startTime,
    endTime,
    isMainFronter,
    status,
    notes,
    mood,
    energy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'front_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FrontEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_systemIdMeta);
    }
    if (data.containsKey('alter_id')) {
      context.handle(
        _alterIdMeta,
        alterId.isAcceptableOrUnknown(data['alter_id']!, _alterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_alterIdMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    }
    if (data.containsKey('is_main_fronter')) {
      context.handle(
        _isMainFronterMeta,
        isMainFronter.isAcceptableOrUnknown(
          data['is_main_fronter']!,
          _isMainFronterMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('energy')) {
      context.handle(
        _energyMeta,
        energy.isAcceptableOrUnknown(data['energy']!, _energyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId};
  @override
  FrontEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FrontEntry(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_id'],
      )!,
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}system_id'],
      )!,
      alterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alter_id'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_time'],
      ),
      isMainFronter: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_main_fronter'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mood'],
      ),
      energy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy'],
      ),
    );
  }

  @override
  $FrontEntriesTable createAlias(String alias) {
    return $FrontEntriesTable(attachedDatabase, alias);
  }
}

class FrontEntry extends DataClass implements Insertable<FrontEntry> {
  final int entryId;
  final int systemId;
  final int alterId;
  final DateTime startTime;
  final DateTime? endTime;
  final bool isMainFronter;
  final String? status;
  final String? notes;
  final int? mood;
  final int? energy;
  const FrontEntry({
    required this.entryId,
    required this.systemId,
    required this.alterId,
    required this.startTime,
    this.endTime,
    required this.isMainFronter,
    this.status,
    this.notes,
    this.mood,
    this.energy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<int>(entryId);
    map['system_id'] = Variable<int>(systemId);
    map['alter_id'] = Variable<int>(alterId);
    map['start_time'] = Variable<DateTime>(startTime);
    if (!nullToAbsent || endTime != null) {
      map['end_time'] = Variable<DateTime>(endTime);
    }
    map['is_main_fronter'] = Variable<bool>(isMainFronter);
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<int>(mood);
    }
    if (!nullToAbsent || energy != null) {
      map['energy'] = Variable<int>(energy);
    }
    return map;
  }

  FrontEntriesCompanion toCompanion(bool nullToAbsent) {
    return FrontEntriesCompanion(
      entryId: Value(entryId),
      systemId: Value(systemId),
      alterId: Value(alterId),
      startTime: Value(startTime),
      endTime: endTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endTime),
      isMainFronter: Value(isMainFronter),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      energy: energy == null && nullToAbsent
          ? const Value.absent()
          : Value(energy),
    );
  }

  factory FrontEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FrontEntry(
      entryId: serializer.fromJson<int>(json['entryId']),
      systemId: serializer.fromJson<int>(json['systemId']),
      alterId: serializer.fromJson<int>(json['alterId']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime?>(json['endTime']),
      isMainFronter: serializer.fromJson<bool>(json['isMainFronter']),
      status: serializer.fromJson<String?>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      mood: serializer.fromJson<int?>(json['mood']),
      energy: serializer.fromJson<int?>(json['energy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<int>(entryId),
      'systemId': serializer.toJson<int>(systemId),
      'alterId': serializer.toJson<int>(alterId),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime?>(endTime),
      'isMainFronter': serializer.toJson<bool>(isMainFronter),
      'status': serializer.toJson<String?>(status),
      'notes': serializer.toJson<String?>(notes),
      'mood': serializer.toJson<int?>(mood),
      'energy': serializer.toJson<int?>(energy),
    };
  }

  FrontEntry copyWith({
    int? entryId,
    int? systemId,
    int? alterId,
    DateTime? startTime,
    Value<DateTime?> endTime = const Value.absent(),
    bool? isMainFronter,
    Value<String?> status = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<int?> mood = const Value.absent(),
    Value<int?> energy = const Value.absent(),
  }) => FrontEntry(
    entryId: entryId ?? this.entryId,
    systemId: systemId ?? this.systemId,
    alterId: alterId ?? this.alterId,
    startTime: startTime ?? this.startTime,
    endTime: endTime.present ? endTime.value : this.endTime,
    isMainFronter: isMainFronter ?? this.isMainFronter,
    status: status.present ? status.value : this.status,
    notes: notes.present ? notes.value : this.notes,
    mood: mood.present ? mood.value : this.mood,
    energy: energy.present ? energy.value : this.energy,
  );
  FrontEntry copyWithCompanion(FrontEntriesCompanion data) {
    return FrontEntry(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      alterId: data.alterId.present ? data.alterId.value : this.alterId,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      isMainFronter: data.isMainFronter.present
          ? data.isMainFronter.value
          : this.isMainFronter,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      mood: data.mood.present ? data.mood.value : this.mood,
      energy: data.energy.present ? data.energy.value : this.energy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FrontEntry(')
          ..write('entryId: $entryId, ')
          ..write('systemId: $systemId, ')
          ..write('alterId: $alterId, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('isMainFronter: $isMainFronter, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('mood: $mood, ')
          ..write('energy: $energy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    entryId,
    systemId,
    alterId,
    startTime,
    endTime,
    isMainFronter,
    status,
    notes,
    mood,
    energy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FrontEntry &&
          other.entryId == this.entryId &&
          other.systemId == this.systemId &&
          other.alterId == this.alterId &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.isMainFronter == this.isMainFronter &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.mood == this.mood &&
          other.energy == this.energy);
}

class FrontEntriesCompanion extends UpdateCompanion<FrontEntry> {
  final Value<int> entryId;
  final Value<int> systemId;
  final Value<int> alterId;
  final Value<DateTime> startTime;
  final Value<DateTime?> endTime;
  final Value<bool> isMainFronter;
  final Value<String?> status;
  final Value<String?> notes;
  final Value<int?> mood;
  final Value<int?> energy;
  const FrontEntriesCompanion({
    this.entryId = const Value.absent(),
    this.systemId = const Value.absent(),
    this.alterId = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.isMainFronter = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.mood = const Value.absent(),
    this.energy = const Value.absent(),
  });
  FrontEntriesCompanion.insert({
    this.entryId = const Value.absent(),
    required int systemId,
    required int alterId,
    required DateTime startTime,
    this.endTime = const Value.absent(),
    this.isMainFronter = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.mood = const Value.absent(),
    this.energy = const Value.absent(),
  }) : systemId = Value(systemId),
       alterId = Value(alterId),
       startTime = Value(startTime);
  static Insertable<FrontEntry> custom({
    Expression<int>? entryId,
    Expression<int>? systemId,
    Expression<int>? alterId,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<bool>? isMainFronter,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<int>? mood,
    Expression<int>? energy,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (systemId != null) 'system_id': systemId,
      if (alterId != null) 'alter_id': alterId,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (isMainFronter != null) 'is_main_fronter': isMainFronter,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (mood != null) 'mood': mood,
      if (energy != null) 'energy': energy,
    });
  }

  FrontEntriesCompanion copyWith({
    Value<int>? entryId,
    Value<int>? systemId,
    Value<int>? alterId,
    Value<DateTime>? startTime,
    Value<DateTime?>? endTime,
    Value<bool>? isMainFronter,
    Value<String?>? status,
    Value<String?>? notes,
    Value<int?>? mood,
    Value<int?>? energy,
  }) {
    return FrontEntriesCompanion(
      entryId: entryId ?? this.entryId,
      systemId: systemId ?? this.systemId,
      alterId: alterId ?? this.alterId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isMainFronter: isMainFronter ?? this.isMainFronter,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      mood: mood ?? this.mood,
      energy: energy ?? this.energy,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<int>(systemId.value);
    }
    if (alterId.present) {
      map['alter_id'] = Variable<int>(alterId.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (isMainFronter.present) {
      map['is_main_fronter'] = Variable<bool>(isMainFronter.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (mood.present) {
      map['mood'] = Variable<int>(mood.value);
    }
    if (energy.present) {
      map['energy'] = Variable<int>(energy.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FrontEntriesCompanion(')
          ..write('entryId: $entryId, ')
          ..write('systemId: $systemId, ')
          ..write('alterId: $alterId, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('isMainFronter: $isMainFronter, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('mood: $mood, ')
          ..write('energy: $energy')
          ..write(')'))
        .toString();
  }
}

class $JournalEntriesTable extends JournalEntries
    with TableInfo<$JournalEntriesTable, JournalEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _journalIdMeta = const VerificationMeta(
    'journalId',
  );
  @override
  late final GeneratedColumn<int> journalId = GeneratedColumn<int>(
    'journal_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  @override
  late final GeneratedColumn<int> systemId = GeneratedColumn<int>(
    'system_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES system_table (system_id)',
    ),
  );
  static const VerificationMeta _alterIdMeta = const VerificationMeta(
    'alterId',
  );
  @override
  late final GeneratedColumn<int> alterId = GeneratedColumn<int>(
    'alter_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES alters (alter_id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<Uint8List> content = GeneratedColumn<Uint8List>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentIvMeta = const VerificationMeta(
    'contentIv',
  );
  @override
  late final GeneratedColumn<Uint8List> contentIv = GeneratedColumn<Uint8List>(
    'content_iv',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isSystemJournalMeta = const VerificationMeta(
    'isSystemJournal',
  );
  @override
  late final GeneratedColumn<bool> isSystemJournal = GeneratedColumn<bool>(
    'is_system_journal',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_system_journal" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _contentWarningMeta = const VerificationMeta(
    'contentWarning',
  );
  @override
  late final GeneratedColumn<String> contentWarning = GeneratedColumn<String>(
    'content_warning',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    isPinned,
    journalId,
    systemId,
    alterId,
    title,
    content,
    contentIv,
    isPrivate,
    isSystemJournal,
    contentWarning,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('journal_id')) {
      context.handle(
        _journalIdMeta,
        journalId.isAcceptableOrUnknown(data['journal_id']!, _journalIdMeta),
      );
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_systemIdMeta);
    }
    if (data.containsKey('alter_id')) {
      context.handle(
        _alterIdMeta,
        alterId.isAcceptableOrUnknown(data['alter_id']!, _alterIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('content_iv')) {
      context.handle(
        _contentIvMeta,
        contentIv.isAcceptableOrUnknown(data['content_iv']!, _contentIvMeta),
      );
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
      );
    }
    if (data.containsKey('is_system_journal')) {
      context.handle(
        _isSystemJournalMeta,
        isSystemJournal.isAcceptableOrUnknown(
          data['is_system_journal']!,
          _isSystemJournalMeta,
        ),
      );
    }
    if (data.containsKey('content_warning')) {
      context.handle(
        _contentWarningMeta,
        contentWarning.isAcceptableOrUnknown(
          data['content_warning']!,
          _contentWarningMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {journalId};
  @override
  JournalEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalEntry(
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      journalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}journal_id'],
      )!,
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}system_id'],
      )!,
      alterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alter_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}content'],
      )!,
      contentIv: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}content_iv'],
      ),
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      isSystemJournal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_system_journal'],
      )!,
      contentWarning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_warning'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $JournalEntriesTable createAlias(String alias) {
    return $JournalEntriesTable(attachedDatabase, alias);
  }
}

class JournalEntry extends DataClass implements Insertable<JournalEntry> {
  final bool isPinned;
  final int journalId;
  final int systemId;
  final int? alterId;
  final String? title;
  final Uint8List content;
  final Uint8List? contentIv;
  final bool isPrivate;
  final bool isSystemJournal;
  final String? contentWarning;
  final DateTime createdAt;
  final DateTime updatedAt;
  const JournalEntry({
    required this.isPinned,
    required this.journalId,
    required this.systemId,
    this.alterId,
    this.title,
    required this.content,
    this.contentIv,
    required this.isPrivate,
    required this.isSystemJournal,
    this.contentWarning,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['is_pinned'] = Variable<bool>(isPinned);
    map['journal_id'] = Variable<int>(journalId);
    map['system_id'] = Variable<int>(systemId);
    if (!nullToAbsent || alterId != null) {
      map['alter_id'] = Variable<int>(alterId);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['content'] = Variable<Uint8List>(content);
    if (!nullToAbsent || contentIv != null) {
      map['content_iv'] = Variable<Uint8List>(contentIv);
    }
    map['is_private'] = Variable<bool>(isPrivate);
    map['is_system_journal'] = Variable<bool>(isSystemJournal);
    if (!nullToAbsent || contentWarning != null) {
      map['content_warning'] = Variable<String>(contentWarning);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  JournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return JournalEntriesCompanion(
      isPinned: Value(isPinned),
      journalId: Value(journalId),
      systemId: Value(systemId),
      alterId: alterId == null && nullToAbsent
          ? const Value.absent()
          : Value(alterId),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      content: Value(content),
      contentIv: contentIv == null && nullToAbsent
          ? const Value.absent()
          : Value(contentIv),
      isPrivate: Value(isPrivate),
      isSystemJournal: Value(isSystemJournal),
      contentWarning: contentWarning == null && nullToAbsent
          ? const Value.absent()
          : Value(contentWarning),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory JournalEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalEntry(
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      journalId: serializer.fromJson<int>(json['journalId']),
      systemId: serializer.fromJson<int>(json['systemId']),
      alterId: serializer.fromJson<int?>(json['alterId']),
      title: serializer.fromJson<String?>(json['title']),
      content: serializer.fromJson<Uint8List>(json['content']),
      contentIv: serializer.fromJson<Uint8List?>(json['contentIv']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      isSystemJournal: serializer.fromJson<bool>(json['isSystemJournal']),
      contentWarning: serializer.fromJson<String?>(json['contentWarning']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isPinned': serializer.toJson<bool>(isPinned),
      'journalId': serializer.toJson<int>(journalId),
      'systemId': serializer.toJson<int>(systemId),
      'alterId': serializer.toJson<int?>(alterId),
      'title': serializer.toJson<String?>(title),
      'content': serializer.toJson<Uint8List>(content),
      'contentIv': serializer.toJson<Uint8List?>(contentIv),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'isSystemJournal': serializer.toJson<bool>(isSystemJournal),
      'contentWarning': serializer.toJson<String?>(contentWarning),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  JournalEntry copyWith({
    bool? isPinned,
    int? journalId,
    int? systemId,
    Value<int?> alterId = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Uint8List? content,
    Value<Uint8List?> contentIv = const Value.absent(),
    bool? isPrivate,
    bool? isSystemJournal,
    Value<String?> contentWarning = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => JournalEntry(
    isPinned: isPinned ?? this.isPinned,
    journalId: journalId ?? this.journalId,
    systemId: systemId ?? this.systemId,
    alterId: alterId.present ? alterId.value : this.alterId,
    title: title.present ? title.value : this.title,
    content: content ?? this.content,
    contentIv: contentIv.present ? contentIv.value : this.contentIv,
    isPrivate: isPrivate ?? this.isPrivate,
    isSystemJournal: isSystemJournal ?? this.isSystemJournal,
    contentWarning: contentWarning.present
        ? contentWarning.value
        : this.contentWarning,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  JournalEntry copyWithCompanion(JournalEntriesCompanion data) {
    return JournalEntry(
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      journalId: data.journalId.present ? data.journalId.value : this.journalId,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      alterId: data.alterId.present ? data.alterId.value : this.alterId,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      contentIv: data.contentIv.present ? data.contentIv.value : this.contentIv,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      isSystemJournal: data.isSystemJournal.present
          ? data.isSystemJournal.value
          : this.isSystemJournal,
      contentWarning: data.contentWarning.present
          ? data.contentWarning.value
          : this.contentWarning,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntry(')
          ..write('isPinned: $isPinned, ')
          ..write('journalId: $journalId, ')
          ..write('systemId: $systemId, ')
          ..write('alterId: $alterId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('contentIv: $contentIv, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('isSystemJournal: $isSystemJournal, ')
          ..write('contentWarning: $contentWarning, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    isPinned,
    journalId,
    systemId,
    alterId,
    title,
    $driftBlobEquality.hash(content),
    $driftBlobEquality.hash(contentIv),
    isPrivate,
    isSystemJournal,
    contentWarning,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalEntry &&
          other.isPinned == this.isPinned &&
          other.journalId == this.journalId &&
          other.systemId == this.systemId &&
          other.alterId == this.alterId &&
          other.title == this.title &&
          $driftBlobEquality.equals(other.content, this.content) &&
          $driftBlobEquality.equals(other.contentIv, this.contentIv) &&
          other.isPrivate == this.isPrivate &&
          other.isSystemJournal == this.isSystemJournal &&
          other.contentWarning == this.contentWarning &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class JournalEntriesCompanion extends UpdateCompanion<JournalEntry> {
  final Value<bool> isPinned;
  final Value<int> journalId;
  final Value<int> systemId;
  final Value<int?> alterId;
  final Value<String?> title;
  final Value<Uint8List> content;
  final Value<Uint8List?> contentIv;
  final Value<bool> isPrivate;
  final Value<bool> isSystemJournal;
  final Value<String?> contentWarning;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const JournalEntriesCompanion({
    this.isPinned = const Value.absent(),
    this.journalId = const Value.absent(),
    this.systemId = const Value.absent(),
    this.alterId = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.contentIv = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.isSystemJournal = const Value.absent(),
    this.contentWarning = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  JournalEntriesCompanion.insert({
    this.isPinned = const Value.absent(),
    this.journalId = const Value.absent(),
    required int systemId,
    this.alterId = const Value.absent(),
    this.title = const Value.absent(),
    required Uint8List content,
    this.contentIv = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.isSystemJournal = const Value.absent(),
    this.contentWarning = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : systemId = Value(systemId),
       content = Value(content);
  static Insertable<JournalEntry> custom({
    Expression<bool>? isPinned,
    Expression<int>? journalId,
    Expression<int>? systemId,
    Expression<int>? alterId,
    Expression<String>? title,
    Expression<Uint8List>? content,
    Expression<Uint8List>? contentIv,
    Expression<bool>? isPrivate,
    Expression<bool>? isSystemJournal,
    Expression<String>? contentWarning,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (isPinned != null) 'is_pinned': isPinned,
      if (journalId != null) 'journal_id': journalId,
      if (systemId != null) 'system_id': systemId,
      if (alterId != null) 'alter_id': alterId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (contentIv != null) 'content_iv': contentIv,
      if (isPrivate != null) 'is_private': isPrivate,
      if (isSystemJournal != null) 'is_system_journal': isSystemJournal,
      if (contentWarning != null) 'content_warning': contentWarning,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  JournalEntriesCompanion copyWith({
    Value<bool>? isPinned,
    Value<int>? journalId,
    Value<int>? systemId,
    Value<int?>? alterId,
    Value<String?>? title,
    Value<Uint8List>? content,
    Value<Uint8List?>? contentIv,
    Value<bool>? isPrivate,
    Value<bool>? isSystemJournal,
    Value<String?>? contentWarning,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return JournalEntriesCompanion(
      isPinned: isPinned ?? this.isPinned,
      journalId: journalId ?? this.journalId,
      systemId: systemId ?? this.systemId,
      alterId: alterId ?? this.alterId,
      title: title ?? this.title,
      content: content ?? this.content,
      contentIv: contentIv ?? this.contentIv,
      isPrivate: isPrivate ?? this.isPrivate,
      isSystemJournal: isSystemJournal ?? this.isSystemJournal,
      contentWarning: contentWarning ?? this.contentWarning,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (journalId.present) {
      map['journal_id'] = Variable<int>(journalId.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<int>(systemId.value);
    }
    if (alterId.present) {
      map['alter_id'] = Variable<int>(alterId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<Uint8List>(content.value);
    }
    if (contentIv.present) {
      map['content_iv'] = Variable<Uint8List>(contentIv.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (isSystemJournal.present) {
      map['is_system_journal'] = Variable<bool>(isSystemJournal.value);
    }
    if (contentWarning.present) {
      map['content_warning'] = Variable<String>(contentWarning.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntriesCompanion(')
          ..write('isPinned: $isPinned, ')
          ..write('journalId: $journalId, ')
          ..write('systemId: $systemId, ')
          ..write('alterId: $alterId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('contentIv: $contentIv, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('isSystemJournal: $isSystemJournal, ')
          ..write('contentWarning: $contentWarning, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CustomFieldsTable extends CustomFields
    with TableInfo<$CustomFieldsTable, CustomField> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomFieldsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fieldIdMeta = const VerificationMeta(
    'fieldId',
  );
  @override
  late final GeneratedColumn<int> fieldId = GeneratedColumn<int>(
    'field_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _alterIdMeta = const VerificationMeta(
    'alterId',
  );
  @override
  late final GeneratedColumn<int> alterId = GeneratedColumn<int>(
    'alter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldNameMeta = const VerificationMeta(
    'fieldName',
  );
  @override
  late final GeneratedColumn<String> fieldName = GeneratedColumn<String>(
    'field_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldValueMeta = const VerificationMeta(
    'fieldValue',
  );
  @override
  late final GeneratedColumn<String> fieldValue = GeneratedColumn<String>(
    'field_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fieldTypeMeta = const VerificationMeta(
    'fieldType',
  );
  @override
  late final GeneratedColumn<String> fieldType = GeneratedColumn<String>(
    'field_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('text'),
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    fieldId,
    alterId,
    fieldName,
    fieldValue,
    fieldType,
    isPrivate,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_fields';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomField> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('field_id')) {
      context.handle(
        _fieldIdMeta,
        fieldId.isAcceptableOrUnknown(data['field_id']!, _fieldIdMeta),
      );
    }
    if (data.containsKey('alter_id')) {
      context.handle(
        _alterIdMeta,
        alterId.isAcceptableOrUnknown(data['alter_id']!, _alterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_alterIdMeta);
    }
    if (data.containsKey('field_name')) {
      context.handle(
        _fieldNameMeta,
        fieldName.isAcceptableOrUnknown(data['field_name']!, _fieldNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldNameMeta);
    }
    if (data.containsKey('field_value')) {
      context.handle(
        _fieldValueMeta,
        fieldValue.isAcceptableOrUnknown(data['field_value']!, _fieldValueMeta),
      );
    }
    if (data.containsKey('field_type')) {
      context.handle(
        _fieldTypeMeta,
        fieldType.isAcceptableOrUnknown(data['field_type']!, _fieldTypeMeta),
      );
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fieldId};
  @override
  CustomField map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomField(
      fieldId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}field_id'],
      )!,
      alterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alter_id'],
      )!,
      fieldName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_name'],
      )!,
      fieldValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_value'],
      ),
      fieldType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_type'],
      )!,
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $CustomFieldsTable createAlias(String alias) {
    return $CustomFieldsTable(attachedDatabase, alias);
  }
}

class CustomField extends DataClass implements Insertable<CustomField> {
  final int fieldId;
  final int alterId;
  final String fieldName;
  final String? fieldValue;
  final String fieldType;
  final bool isPrivate;
  final int sortOrder;
  const CustomField({
    required this.fieldId,
    required this.alterId,
    required this.fieldName,
    this.fieldValue,
    required this.fieldType,
    required this.isPrivate,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['field_id'] = Variable<int>(fieldId);
    map['alter_id'] = Variable<int>(alterId);
    map['field_name'] = Variable<String>(fieldName);
    if (!nullToAbsent || fieldValue != null) {
      map['field_value'] = Variable<String>(fieldValue);
    }
    map['field_type'] = Variable<String>(fieldType);
    map['is_private'] = Variable<bool>(isPrivate);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  CustomFieldsCompanion toCompanion(bool nullToAbsent) {
    return CustomFieldsCompanion(
      fieldId: Value(fieldId),
      alterId: Value(alterId),
      fieldName: Value(fieldName),
      fieldValue: fieldValue == null && nullToAbsent
          ? const Value.absent()
          : Value(fieldValue),
      fieldType: Value(fieldType),
      isPrivate: Value(isPrivate),
      sortOrder: Value(sortOrder),
    );
  }

  factory CustomField.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomField(
      fieldId: serializer.fromJson<int>(json['fieldId']),
      alterId: serializer.fromJson<int>(json['alterId']),
      fieldName: serializer.fromJson<String>(json['fieldName']),
      fieldValue: serializer.fromJson<String?>(json['fieldValue']),
      fieldType: serializer.fromJson<String>(json['fieldType']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fieldId': serializer.toJson<int>(fieldId),
      'alterId': serializer.toJson<int>(alterId),
      'fieldName': serializer.toJson<String>(fieldName),
      'fieldValue': serializer.toJson<String?>(fieldValue),
      'fieldType': serializer.toJson<String>(fieldType),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  CustomField copyWith({
    int? fieldId,
    int? alterId,
    String? fieldName,
    Value<String?> fieldValue = const Value.absent(),
    String? fieldType,
    bool? isPrivate,
    int? sortOrder,
  }) => CustomField(
    fieldId: fieldId ?? this.fieldId,
    alterId: alterId ?? this.alterId,
    fieldName: fieldName ?? this.fieldName,
    fieldValue: fieldValue.present ? fieldValue.value : this.fieldValue,
    fieldType: fieldType ?? this.fieldType,
    isPrivate: isPrivate ?? this.isPrivate,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  CustomField copyWithCompanion(CustomFieldsCompanion data) {
    return CustomField(
      fieldId: data.fieldId.present ? data.fieldId.value : this.fieldId,
      alterId: data.alterId.present ? data.alterId.value : this.alterId,
      fieldName: data.fieldName.present ? data.fieldName.value : this.fieldName,
      fieldValue: data.fieldValue.present
          ? data.fieldValue.value
          : this.fieldValue,
      fieldType: data.fieldType.present ? data.fieldType.value : this.fieldType,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomField(')
          ..write('fieldId: $fieldId, ')
          ..write('alterId: $alterId, ')
          ..write('fieldName: $fieldName, ')
          ..write('fieldValue: $fieldValue, ')
          ..write('fieldType: $fieldType, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    fieldId,
    alterId,
    fieldName,
    fieldValue,
    fieldType,
    isPrivate,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomField &&
          other.fieldId == this.fieldId &&
          other.alterId == this.alterId &&
          other.fieldName == this.fieldName &&
          other.fieldValue == this.fieldValue &&
          other.fieldType == this.fieldType &&
          other.isPrivate == this.isPrivate &&
          other.sortOrder == this.sortOrder);
}

class CustomFieldsCompanion extends UpdateCompanion<CustomField> {
  final Value<int> fieldId;
  final Value<int> alterId;
  final Value<String> fieldName;
  final Value<String?> fieldValue;
  final Value<String> fieldType;
  final Value<bool> isPrivate;
  final Value<int> sortOrder;
  const CustomFieldsCompanion({
    this.fieldId = const Value.absent(),
    this.alterId = const Value.absent(),
    this.fieldName = const Value.absent(),
    this.fieldValue = const Value.absent(),
    this.fieldType = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  CustomFieldsCompanion.insert({
    this.fieldId = const Value.absent(),
    required int alterId,
    required String fieldName,
    this.fieldValue = const Value.absent(),
    this.fieldType = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : alterId = Value(alterId),
       fieldName = Value(fieldName);
  static Insertable<CustomField> custom({
    Expression<int>? fieldId,
    Expression<int>? alterId,
    Expression<String>? fieldName,
    Expression<String>? fieldValue,
    Expression<String>? fieldType,
    Expression<bool>? isPrivate,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (fieldId != null) 'field_id': fieldId,
      if (alterId != null) 'alter_id': alterId,
      if (fieldName != null) 'field_name': fieldName,
      if (fieldValue != null) 'field_value': fieldValue,
      if (fieldType != null) 'field_type': fieldType,
      if (isPrivate != null) 'is_private': isPrivate,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  CustomFieldsCompanion copyWith({
    Value<int>? fieldId,
    Value<int>? alterId,
    Value<String>? fieldName,
    Value<String?>? fieldValue,
    Value<String>? fieldType,
    Value<bool>? isPrivate,
    Value<int>? sortOrder,
  }) {
    return CustomFieldsCompanion(
      fieldId: fieldId ?? this.fieldId,
      alterId: alterId ?? this.alterId,
      fieldName: fieldName ?? this.fieldName,
      fieldValue: fieldValue ?? this.fieldValue,
      fieldType: fieldType ?? this.fieldType,
      isPrivate: isPrivate ?? this.isPrivate,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fieldId.present) {
      map['field_id'] = Variable<int>(fieldId.value);
    }
    if (alterId.present) {
      map['alter_id'] = Variable<int>(alterId.value);
    }
    if (fieldName.present) {
      map['field_name'] = Variable<String>(fieldName.value);
    }
    if (fieldValue.present) {
      map['field_value'] = Variable<String>(fieldValue.value);
    }
    if (fieldType.present) {
      map['field_type'] = Variable<String>(fieldType.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomFieldsCompanion(')
          ..write('fieldId: $fieldId, ')
          ..write('alterId: $alterId, ')
          ..write('fieldName: $fieldName, ')
          ..write('fieldValue: $fieldValue, ')
          ..write('fieldType: $fieldType, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $JournalTagsTable extends JournalTags
    with TableInfo<$JournalTagsTable, JournalTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _journalIdMeta = const VerificationMeta(
    'journalId',
  );
  @override
  late final GeneratedColumn<int> journalId = GeneratedColumn<int>(
    'journal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES journal_entries (journal_id)',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (tag_id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [journalId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('journal_id')) {
      context.handle(
        _journalIdMeta,
        journalId.isAcceptableOrUnknown(data['journal_id']!, _journalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_journalIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {journalId, tagId};
  @override
  JournalTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalTag(
      journalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}journal_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $JournalTagsTable createAlias(String alias) {
    return $JournalTagsTable(attachedDatabase, alias);
  }
}

class JournalTag extends DataClass implements Insertable<JournalTag> {
  final int journalId;
  final int tagId;
  const JournalTag({required this.journalId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['journal_id'] = Variable<int>(journalId);
    map['tag_id'] = Variable<int>(tagId);
    return map;
  }

  JournalTagsCompanion toCompanion(bool nullToAbsent) {
    return JournalTagsCompanion(
      journalId: Value(journalId),
      tagId: Value(tagId),
    );
  }

  factory JournalTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalTag(
      journalId: serializer.fromJson<int>(json['journalId']),
      tagId: serializer.fromJson<int>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'journalId': serializer.toJson<int>(journalId),
      'tagId': serializer.toJson<int>(tagId),
    };
  }

  JournalTag copyWith({int? journalId, int? tagId}) => JournalTag(
    journalId: journalId ?? this.journalId,
    tagId: tagId ?? this.tagId,
  );
  JournalTag copyWithCompanion(JournalTagsCompanion data) {
    return JournalTag(
      journalId: data.journalId.present ? data.journalId.value : this.journalId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalTag(')
          ..write('journalId: $journalId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(journalId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalTag &&
          other.journalId == this.journalId &&
          other.tagId == this.tagId);
}

class JournalTagsCompanion extends UpdateCompanion<JournalTag> {
  final Value<int> journalId;
  final Value<int> tagId;
  final Value<int> rowid;
  const JournalTagsCompanion({
    this.journalId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalTagsCompanion.insert({
    required int journalId,
    required int tagId,
    this.rowid = const Value.absent(),
  }) : journalId = Value(journalId),
       tagId = Value(tagId);
  static Insertable<JournalTag> custom({
    Expression<int>? journalId,
    Expression<int>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (journalId != null) 'journal_id': journalId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalTagsCompanion copyWith({
    Value<int>? journalId,
    Value<int>? tagId,
    Value<int>? rowid,
  }) {
    return JournalTagsCompanion(
      journalId: journalId ?? this.journalId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (journalId.present) {
      map['journal_id'] = Variable<int>(journalId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalTagsCompanion(')
          ..write('journalId: $journalId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RelationshipGroupsTable extends RelationshipGroups
    with TableInfo<$RelationshipGroupsTable, RelationshipGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelationshipGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _relationshipGroupIdMeta =
      const VerificationMeta('relationshipGroupId');
  @override
  late final GeneratedColumn<int> relationshipGroupId = GeneratedColumn<int>(
    'relationship_group_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  @override
  late final GeneratedColumn<int> systemId = GeneratedColumn<int>(
    'system_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<String> colour = GeneratedColumn<String>(
    'colour',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarPathMeta = const VerificationMeta(
    'avatarPath',
  );
  @override
  late final GeneratedColumn<String> avatarPath = GeneratedColumn<String>(
    'avatar_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bannerPathMeta = const VerificationMeta(
    'bannerPath',
  );
  @override
  late final GeneratedColumn<String> bannerPath = GeneratedColumn<String>(
    'banner_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bannerUrlMeta = const VerificationMeta(
    'bannerUrl',
  );
  @override
  late final GeneratedColumn<String> bannerUrl = GeneratedColumn<String>(
    'banner_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    relationshipGroupId,
    systemId,
    name,
    label,
    colour,
    description,
    avatarPath,
    avatarUrl,
    bannerPath,
    bannerUrl,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relationship_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<RelationshipGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('relationship_group_id')) {
      context.handle(
        _relationshipGroupIdMeta,
        relationshipGroupId.isAcceptableOrUnknown(
          data['relationship_group_id']!,
          _relationshipGroupIdMeta,
        ),
      );
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('avatar_path')) {
      context.handle(
        _avatarPathMeta,
        avatarPath.isAcceptableOrUnknown(data['avatar_path']!, _avatarPathMeta),
      );
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('banner_path')) {
      context.handle(
        _bannerPathMeta,
        bannerPath.isAcceptableOrUnknown(data['banner_path']!, _bannerPathMeta),
      );
    }
    if (data.containsKey('banner_url')) {
      context.handle(
        _bannerUrlMeta,
        bannerUrl.isAcceptableOrUnknown(data['banner_url']!, _bannerUrlMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {relationshipGroupId};
  @override
  RelationshipGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RelationshipGroup(
      relationshipGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relationship_group_id'],
      )!,
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}system_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colour'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      avatarPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_path'],
      ),
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      bannerPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_path'],
      ),
      bannerUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_url'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RelationshipGroupsTable createAlias(String alias) {
    return $RelationshipGroupsTable(attachedDatabase, alias);
  }
}

class RelationshipGroup extends DataClass
    implements Insertable<RelationshipGroup> {
  final int relationshipGroupId;
  final int systemId;
  final String name;
  final String? label;
  final String? colour;
  final String? description;
  final String? avatarPath;
  final String? avatarUrl;
  final String? bannerPath;
  final String? bannerUrl;
  final DateTime createdAt;
  const RelationshipGroup({
    required this.relationshipGroupId,
    required this.systemId,
    required this.name,
    this.label,
    this.colour,
    this.description,
    this.avatarPath,
    this.avatarUrl,
    this.bannerPath,
    this.bannerUrl,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['relationship_group_id'] = Variable<int>(relationshipGroupId);
    map['system_id'] = Variable<int>(systemId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || colour != null) {
      map['colour'] = Variable<String>(colour);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || avatarPath != null) {
      map['avatar_path'] = Variable<String>(avatarPath);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    if (!nullToAbsent || bannerPath != null) {
      map['banner_path'] = Variable<String>(bannerPath);
    }
    if (!nullToAbsent || bannerUrl != null) {
      map['banner_url'] = Variable<String>(bannerUrl);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RelationshipGroupsCompanion toCompanion(bool nullToAbsent) {
    return RelationshipGroupsCompanion(
      relationshipGroupId: Value(relationshipGroupId),
      systemId: Value(systemId),
      name: Value(name),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      colour: colour == null && nullToAbsent
          ? const Value.absent()
          : Value(colour),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      avatarPath: avatarPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPath),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      bannerPath: bannerPath == null && nullToAbsent
          ? const Value.absent()
          : Value(bannerPath),
      bannerUrl: bannerUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(bannerUrl),
      createdAt: Value(createdAt),
    );
  }

  factory RelationshipGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RelationshipGroup(
      relationshipGroupId: serializer.fromJson<int>(
        json['relationshipGroupId'],
      ),
      systemId: serializer.fromJson<int>(json['systemId']),
      name: serializer.fromJson<String>(json['name']),
      label: serializer.fromJson<String?>(json['label']),
      colour: serializer.fromJson<String?>(json['colour']),
      description: serializer.fromJson<String?>(json['description']),
      avatarPath: serializer.fromJson<String?>(json['avatarPath']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      bannerPath: serializer.fromJson<String?>(json['bannerPath']),
      bannerUrl: serializer.fromJson<String?>(json['bannerUrl']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'relationshipGroupId': serializer.toJson<int>(relationshipGroupId),
      'systemId': serializer.toJson<int>(systemId),
      'name': serializer.toJson<String>(name),
      'label': serializer.toJson<String?>(label),
      'colour': serializer.toJson<String?>(colour),
      'description': serializer.toJson<String?>(description),
      'avatarPath': serializer.toJson<String?>(avatarPath),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'bannerPath': serializer.toJson<String?>(bannerPath),
      'bannerUrl': serializer.toJson<String?>(bannerUrl),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RelationshipGroup copyWith({
    int? relationshipGroupId,
    int? systemId,
    String? name,
    Value<String?> label = const Value.absent(),
    Value<String?> colour = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> avatarPath = const Value.absent(),
    Value<String?> avatarUrl = const Value.absent(),
    Value<String?> bannerPath = const Value.absent(),
    Value<String?> bannerUrl = const Value.absent(),
    DateTime? createdAt,
  }) => RelationshipGroup(
    relationshipGroupId: relationshipGroupId ?? this.relationshipGroupId,
    systemId: systemId ?? this.systemId,
    name: name ?? this.name,
    label: label.present ? label.value : this.label,
    colour: colour.present ? colour.value : this.colour,
    description: description.present ? description.value : this.description,
    avatarPath: avatarPath.present ? avatarPath.value : this.avatarPath,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    bannerPath: bannerPath.present ? bannerPath.value : this.bannerPath,
    bannerUrl: bannerUrl.present ? bannerUrl.value : this.bannerUrl,
    createdAt: createdAt ?? this.createdAt,
  );
  RelationshipGroup copyWithCompanion(RelationshipGroupsCompanion data) {
    return RelationshipGroup(
      relationshipGroupId: data.relationshipGroupId.present
          ? data.relationshipGroupId.value
          : this.relationshipGroupId,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      name: data.name.present ? data.name.value : this.name,
      label: data.label.present ? data.label.value : this.label,
      colour: data.colour.present ? data.colour.value : this.colour,
      description: data.description.present
          ? data.description.value
          : this.description,
      avatarPath: data.avatarPath.present
          ? data.avatarPath.value
          : this.avatarPath,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      bannerPath: data.bannerPath.present
          ? data.bannerPath.value
          : this.bannerPath,
      bannerUrl: data.bannerUrl.present ? data.bannerUrl.value : this.bannerUrl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipGroup(')
          ..write('relationshipGroupId: $relationshipGroupId, ')
          ..write('systemId: $systemId, ')
          ..write('name: $name, ')
          ..write('label: $label, ')
          ..write('colour: $colour, ')
          ..write('description: $description, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('bannerPath: $bannerPath, ')
          ..write('bannerUrl: $bannerUrl, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    relationshipGroupId,
    systemId,
    name,
    label,
    colour,
    description,
    avatarPath,
    avatarUrl,
    bannerPath,
    bannerUrl,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RelationshipGroup &&
          other.relationshipGroupId == this.relationshipGroupId &&
          other.systemId == this.systemId &&
          other.name == this.name &&
          other.label == this.label &&
          other.colour == this.colour &&
          other.description == this.description &&
          other.avatarPath == this.avatarPath &&
          other.avatarUrl == this.avatarUrl &&
          other.bannerPath == this.bannerPath &&
          other.bannerUrl == this.bannerUrl &&
          other.createdAt == this.createdAt);
}

class RelationshipGroupsCompanion extends UpdateCompanion<RelationshipGroup> {
  final Value<int> relationshipGroupId;
  final Value<int> systemId;
  final Value<String> name;
  final Value<String?> label;
  final Value<String?> colour;
  final Value<String?> description;
  final Value<String?> avatarPath;
  final Value<String?> avatarUrl;
  final Value<String?> bannerPath;
  final Value<String?> bannerUrl;
  final Value<DateTime> createdAt;
  const RelationshipGroupsCompanion({
    this.relationshipGroupId = const Value.absent(),
    this.systemId = const Value.absent(),
    this.name = const Value.absent(),
    this.label = const Value.absent(),
    this.colour = const Value.absent(),
    this.description = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.bannerPath = const Value.absent(),
    this.bannerUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RelationshipGroupsCompanion.insert({
    this.relationshipGroupId = const Value.absent(),
    this.systemId = const Value.absent(),
    required String name,
    this.label = const Value.absent(),
    this.colour = const Value.absent(),
    this.description = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.bannerPath = const Value.absent(),
    this.bannerUrl = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<RelationshipGroup> custom({
    Expression<int>? relationshipGroupId,
    Expression<int>? systemId,
    Expression<String>? name,
    Expression<String>? label,
    Expression<String>? colour,
    Expression<String>? description,
    Expression<String>? avatarPath,
    Expression<String>? avatarUrl,
    Expression<String>? bannerPath,
    Expression<String>? bannerUrl,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (relationshipGroupId != null)
        'relationship_group_id': relationshipGroupId,
      if (systemId != null) 'system_id': systemId,
      if (name != null) 'name': name,
      if (label != null) 'label': label,
      if (colour != null) 'colour': colour,
      if (description != null) 'description': description,
      if (avatarPath != null) 'avatar_path': avatarPath,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (bannerPath != null) 'banner_path': bannerPath,
      if (bannerUrl != null) 'banner_url': bannerUrl,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RelationshipGroupsCompanion copyWith({
    Value<int>? relationshipGroupId,
    Value<int>? systemId,
    Value<String>? name,
    Value<String?>? label,
    Value<String?>? colour,
    Value<String?>? description,
    Value<String?>? avatarPath,
    Value<String?>? avatarUrl,
    Value<String?>? bannerPath,
    Value<String?>? bannerUrl,
    Value<DateTime>? createdAt,
  }) {
    return RelationshipGroupsCompanion(
      relationshipGroupId: relationshipGroupId ?? this.relationshipGroupId,
      systemId: systemId ?? this.systemId,
      name: name ?? this.name,
      label: label ?? this.label,
      colour: colour ?? this.colour,
      description: description ?? this.description,
      avatarPath: avatarPath ?? this.avatarPath,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bannerPath: bannerPath ?? this.bannerPath,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (relationshipGroupId.present) {
      map['relationship_group_id'] = Variable<int>(relationshipGroupId.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<int>(systemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (colour.present) {
      map['colour'] = Variable<String>(colour.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (avatarPath.present) {
      map['avatar_path'] = Variable<String>(avatarPath.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (bannerPath.present) {
      map['banner_path'] = Variable<String>(bannerPath.value);
    }
    if (bannerUrl.present) {
      map['banner_url'] = Variable<String>(bannerUrl.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipGroupsCompanion(')
          ..write('relationshipGroupId: $relationshipGroupId, ')
          ..write('systemId: $systemId, ')
          ..write('name: $name, ')
          ..write('label: $label, ')
          ..write('colour: $colour, ')
          ..write('description: $description, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('bannerPath: $bannerPath, ')
          ..write('bannerUrl: $bannerUrl, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RelationshipMembersTable extends RelationshipMembers
    with TableInfo<$RelationshipMembersTable, RelationshipMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelationshipMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
    'member_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alterIdMeta = const VerificationMeta(
    'alterId',
  );
  @override
  late final GeneratedColumn<int> alterId = GeneratedColumn<int>(
    'alter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [memberId, groupId, alterId, role];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relationship_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<RelationshipMember> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('alter_id')) {
      context.handle(
        _alterIdMeta,
        alterId.isAcceptableOrUnknown(data['alter_id']!, _alterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_alterIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {memberId};
  @override
  RelationshipMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RelationshipMember(
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      alterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alter_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      ),
    );
  }

  @override
  $RelationshipMembersTable createAlias(String alias) {
    return $RelationshipMembersTable(attachedDatabase, alias);
  }
}

class RelationshipMember extends DataClass
    implements Insertable<RelationshipMember> {
  final int memberId;
  final int groupId;
  final int alterId;
  final String? role;
  const RelationshipMember({
    required this.memberId,
    required this.groupId,
    required this.alterId,
    this.role,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['member_id'] = Variable<int>(memberId);
    map['group_id'] = Variable<int>(groupId);
    map['alter_id'] = Variable<int>(alterId);
    if (!nullToAbsent || role != null) {
      map['role'] = Variable<String>(role);
    }
    return map;
  }

  RelationshipMembersCompanion toCompanion(bool nullToAbsent) {
    return RelationshipMembersCompanion(
      memberId: Value(memberId),
      groupId: Value(groupId),
      alterId: Value(alterId),
      role: role == null && nullToAbsent ? const Value.absent() : Value(role),
    );
  }

  factory RelationshipMember.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RelationshipMember(
      memberId: serializer.fromJson<int>(json['memberId']),
      groupId: serializer.fromJson<int>(json['groupId']),
      alterId: serializer.fromJson<int>(json['alterId']),
      role: serializer.fromJson<String?>(json['role']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'memberId': serializer.toJson<int>(memberId),
      'groupId': serializer.toJson<int>(groupId),
      'alterId': serializer.toJson<int>(alterId),
      'role': serializer.toJson<String?>(role),
    };
  }

  RelationshipMember copyWith({
    int? memberId,
    int? groupId,
    int? alterId,
    Value<String?> role = const Value.absent(),
  }) => RelationshipMember(
    memberId: memberId ?? this.memberId,
    groupId: groupId ?? this.groupId,
    alterId: alterId ?? this.alterId,
    role: role.present ? role.value : this.role,
  );
  RelationshipMember copyWithCompanion(RelationshipMembersCompanion data) {
    return RelationshipMember(
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      alterId: data.alterId.present ? data.alterId.value : this.alterId,
      role: data.role.present ? data.role.value : this.role,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipMember(')
          ..write('memberId: $memberId, ')
          ..write('groupId: $groupId, ')
          ..write('alterId: $alterId, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(memberId, groupId, alterId, role);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RelationshipMember &&
          other.memberId == this.memberId &&
          other.groupId == this.groupId &&
          other.alterId == this.alterId &&
          other.role == this.role);
}

class RelationshipMembersCompanion extends UpdateCompanion<RelationshipMember> {
  final Value<int> memberId;
  final Value<int> groupId;
  final Value<int> alterId;
  final Value<String?> role;
  const RelationshipMembersCompanion({
    this.memberId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.alterId = const Value.absent(),
    this.role = const Value.absent(),
  });
  RelationshipMembersCompanion.insert({
    this.memberId = const Value.absent(),
    required int groupId,
    required int alterId,
    this.role = const Value.absent(),
  }) : groupId = Value(groupId),
       alterId = Value(alterId);
  static Insertable<RelationshipMember> custom({
    Expression<int>? memberId,
    Expression<int>? groupId,
    Expression<int>? alterId,
    Expression<String>? role,
  }) {
    return RawValuesInsertable({
      if (memberId != null) 'member_id': memberId,
      if (groupId != null) 'group_id': groupId,
      if (alterId != null) 'alter_id': alterId,
      if (role != null) 'role': role,
    });
  }

  RelationshipMembersCompanion copyWith({
    Value<int>? memberId,
    Value<int>? groupId,
    Value<int>? alterId,
    Value<String?>? role,
  }) {
    return RelationshipMembersCompanion(
      memberId: memberId ?? this.memberId,
      groupId: groupId ?? this.groupId,
      alterId: alterId ?? this.alterId,
      role: role ?? this.role,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (alterId.present) {
      map['alter_id'] = Variable<int>(alterId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipMembersCompanion(')
          ..write('memberId: $memberId, ')
          ..write('groupId: $groupId, ')
          ..write('alterId: $alterId, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }
}

class $RelationshipNotesTable extends RelationshipNotes
    with TableInfo<$RelationshipNotesTable, RelationshipNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelationshipNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [noteId, groupId, content, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relationship_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RelationshipNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId};
  @override
  RelationshipNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RelationshipNote(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RelationshipNotesTable createAlias(String alias) {
    return $RelationshipNotesTable(attachedDatabase, alias);
  }
}

class RelationshipNote extends DataClass
    implements Insertable<RelationshipNote> {
  final int noteId;
  final int groupId;
  final String content;
  final DateTime createdAt;
  const RelationshipNote({
    required this.noteId,
    required this.groupId,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<int>(noteId);
    map['group_id'] = Variable<int>(groupId);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RelationshipNotesCompanion toCompanion(bool nullToAbsent) {
    return RelationshipNotesCompanion(
      noteId: Value(noteId),
      groupId: Value(groupId),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory RelationshipNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RelationshipNote(
      noteId: serializer.fromJson<int>(json['noteId']),
      groupId: serializer.fromJson<int>(json['groupId']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<int>(noteId),
      'groupId': serializer.toJson<int>(groupId),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RelationshipNote copyWith({
    int? noteId,
    int? groupId,
    String? content,
    DateTime? createdAt,
  }) => RelationshipNote(
    noteId: noteId ?? this.noteId,
    groupId: groupId ?? this.groupId,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  RelationshipNote copyWithCompanion(RelationshipNotesCompanion data) {
    return RelationshipNote(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipNote(')
          ..write('noteId: $noteId, ')
          ..write('groupId: $groupId, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(noteId, groupId, content, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RelationshipNote &&
          other.noteId == this.noteId &&
          other.groupId == this.groupId &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class RelationshipNotesCompanion extends UpdateCompanion<RelationshipNote> {
  final Value<int> noteId;
  final Value<int> groupId;
  final Value<String> content;
  final Value<DateTime> createdAt;
  const RelationshipNotesCompanion({
    this.noteId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RelationshipNotesCompanion.insert({
    this.noteId = const Value.absent(),
    required int groupId,
    required String content,
    required DateTime createdAt,
  }) : groupId = Value(groupId),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<RelationshipNote> custom({
    Expression<int>? noteId,
    Expression<int>? groupId,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (groupId != null) 'group_id': groupId,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RelationshipNotesCompanion copyWith({
    Value<int>? noteId,
    Value<int>? groupId,
    Value<String>? content,
    Value<DateTime>? createdAt,
  }) {
    return RelationshipNotesCompanion(
      noteId: noteId ?? this.noteId,
      groupId: groupId ?? this.groupId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipNotesCompanion(')
          ..write('noteId: $noteId, ')
          ..write('groupId: $groupId, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DirectRelationshipsTable extends DirectRelationships
    with TableInfo<$DirectRelationshipsTable, DirectRelationship> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DirectRelationshipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _relationshipIdMeta = const VerificationMeta(
    'relationshipId',
  );
  @override
  late final GeneratedColumn<int> relationshipId = GeneratedColumn<int>(
    'relationship_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  @override
  late final GeneratedColumn<int> systemId = GeneratedColumn<int>(
    'system_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES system_table (system_id)',
    ),
  );
  static const VerificationMeta _fromAlterIdMeta = const VerificationMeta(
    'fromAlterId',
  );
  @override
  late final GeneratedColumn<int> fromAlterId = GeneratedColumn<int>(
    'from_alter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES alters (alter_id)',
    ),
  );
  static const VerificationMeta _toAlterIdMeta = const VerificationMeta(
    'toAlterId',
  );
  @override
  late final GeneratedColumn<int> toAlterId = GeneratedColumn<int>(
    'to_alter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES alters (alter_id)',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mutualMeta = const VerificationMeta('mutual');
  @override
  late final GeneratedColumn<bool> mutual = GeneratedColumn<bool>(
    'mutual',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("mutual" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    relationshipId,
    systemId,
    fromAlterId,
    toAlterId,
    label,
    mutual,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'direct_relationships';
  @override
  VerificationContext validateIntegrity(
    Insertable<DirectRelationship> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('relationship_id')) {
      context.handle(
        _relationshipIdMeta,
        relationshipId.isAcceptableOrUnknown(
          data['relationship_id']!,
          _relationshipIdMeta,
        ),
      );
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_systemIdMeta);
    }
    if (data.containsKey('from_alter_id')) {
      context.handle(
        _fromAlterIdMeta,
        fromAlterId.isAcceptableOrUnknown(
          data['from_alter_id']!,
          _fromAlterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromAlterIdMeta);
    }
    if (data.containsKey('to_alter_id')) {
      context.handle(
        _toAlterIdMeta,
        toAlterId.isAcceptableOrUnknown(data['to_alter_id']!, _toAlterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_toAlterIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('mutual')) {
      context.handle(
        _mutualMeta,
        mutual.isAcceptableOrUnknown(data['mutual']!, _mutualMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {relationshipId};
  @override
  DirectRelationship map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DirectRelationship(
      relationshipId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relationship_id'],
      )!,
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}system_id'],
      )!,
      fromAlterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_alter_id'],
      )!,
      toAlterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_alter_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      mutual: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}mutual'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DirectRelationshipsTable createAlias(String alias) {
    return $DirectRelationshipsTable(attachedDatabase, alias);
  }
}

class DirectRelationship extends DataClass
    implements Insertable<DirectRelationship> {
  final int relationshipId;
  final int systemId;
  final int fromAlterId;
  final int toAlterId;
  final String label;
  final bool mutual;
  final String? notes;
  final DateTime createdAt;
  const DirectRelationship({
    required this.relationshipId,
    required this.systemId,
    required this.fromAlterId,
    required this.toAlterId,
    required this.label,
    required this.mutual,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['relationship_id'] = Variable<int>(relationshipId);
    map['system_id'] = Variable<int>(systemId);
    map['from_alter_id'] = Variable<int>(fromAlterId);
    map['to_alter_id'] = Variable<int>(toAlterId);
    map['label'] = Variable<String>(label);
    map['mutual'] = Variable<bool>(mutual);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DirectRelationshipsCompanion toCompanion(bool nullToAbsent) {
    return DirectRelationshipsCompanion(
      relationshipId: Value(relationshipId),
      systemId: Value(systemId),
      fromAlterId: Value(fromAlterId),
      toAlterId: Value(toAlterId),
      label: Value(label),
      mutual: Value(mutual),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory DirectRelationship.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DirectRelationship(
      relationshipId: serializer.fromJson<int>(json['relationshipId']),
      systemId: serializer.fromJson<int>(json['systemId']),
      fromAlterId: serializer.fromJson<int>(json['fromAlterId']),
      toAlterId: serializer.fromJson<int>(json['toAlterId']),
      label: serializer.fromJson<String>(json['label']),
      mutual: serializer.fromJson<bool>(json['mutual']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'relationshipId': serializer.toJson<int>(relationshipId),
      'systemId': serializer.toJson<int>(systemId),
      'fromAlterId': serializer.toJson<int>(fromAlterId),
      'toAlterId': serializer.toJson<int>(toAlterId),
      'label': serializer.toJson<String>(label),
      'mutual': serializer.toJson<bool>(mutual),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DirectRelationship copyWith({
    int? relationshipId,
    int? systemId,
    int? fromAlterId,
    int? toAlterId,
    String? label,
    bool? mutual,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => DirectRelationship(
    relationshipId: relationshipId ?? this.relationshipId,
    systemId: systemId ?? this.systemId,
    fromAlterId: fromAlterId ?? this.fromAlterId,
    toAlterId: toAlterId ?? this.toAlterId,
    label: label ?? this.label,
    mutual: mutual ?? this.mutual,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  DirectRelationship copyWithCompanion(DirectRelationshipsCompanion data) {
    return DirectRelationship(
      relationshipId: data.relationshipId.present
          ? data.relationshipId.value
          : this.relationshipId,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      fromAlterId: data.fromAlterId.present
          ? data.fromAlterId.value
          : this.fromAlterId,
      toAlterId: data.toAlterId.present ? data.toAlterId.value : this.toAlterId,
      label: data.label.present ? data.label.value : this.label,
      mutual: data.mutual.present ? data.mutual.value : this.mutual,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DirectRelationship(')
          ..write('relationshipId: $relationshipId, ')
          ..write('systemId: $systemId, ')
          ..write('fromAlterId: $fromAlterId, ')
          ..write('toAlterId: $toAlterId, ')
          ..write('label: $label, ')
          ..write('mutual: $mutual, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    relationshipId,
    systemId,
    fromAlterId,
    toAlterId,
    label,
    mutual,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DirectRelationship &&
          other.relationshipId == this.relationshipId &&
          other.systemId == this.systemId &&
          other.fromAlterId == this.fromAlterId &&
          other.toAlterId == this.toAlterId &&
          other.label == this.label &&
          other.mutual == this.mutual &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class DirectRelationshipsCompanion extends UpdateCompanion<DirectRelationship> {
  final Value<int> relationshipId;
  final Value<int> systemId;
  final Value<int> fromAlterId;
  final Value<int> toAlterId;
  final Value<String> label;
  final Value<bool> mutual;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const DirectRelationshipsCompanion({
    this.relationshipId = const Value.absent(),
    this.systemId = const Value.absent(),
    this.fromAlterId = const Value.absent(),
    this.toAlterId = const Value.absent(),
    this.label = const Value.absent(),
    this.mutual = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DirectRelationshipsCompanion.insert({
    this.relationshipId = const Value.absent(),
    required int systemId,
    required int fromAlterId,
    required int toAlterId,
    required String label,
    this.mutual = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : systemId = Value(systemId),
       fromAlterId = Value(fromAlterId),
       toAlterId = Value(toAlterId),
       label = Value(label);
  static Insertable<DirectRelationship> custom({
    Expression<int>? relationshipId,
    Expression<int>? systemId,
    Expression<int>? fromAlterId,
    Expression<int>? toAlterId,
    Expression<String>? label,
    Expression<bool>? mutual,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (relationshipId != null) 'relationship_id': relationshipId,
      if (systemId != null) 'system_id': systemId,
      if (fromAlterId != null) 'from_alter_id': fromAlterId,
      if (toAlterId != null) 'to_alter_id': toAlterId,
      if (label != null) 'label': label,
      if (mutual != null) 'mutual': mutual,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DirectRelationshipsCompanion copyWith({
    Value<int>? relationshipId,
    Value<int>? systemId,
    Value<int>? fromAlterId,
    Value<int>? toAlterId,
    Value<String>? label,
    Value<bool>? mutual,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
  }) {
    return DirectRelationshipsCompanion(
      relationshipId: relationshipId ?? this.relationshipId,
      systemId: systemId ?? this.systemId,
      fromAlterId: fromAlterId ?? this.fromAlterId,
      toAlterId: toAlterId ?? this.toAlterId,
      label: label ?? this.label,
      mutual: mutual ?? this.mutual,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (relationshipId.present) {
      map['relationship_id'] = Variable<int>(relationshipId.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<int>(systemId.value);
    }
    if (fromAlterId.present) {
      map['from_alter_id'] = Variable<int>(fromAlterId.value);
    }
    if (toAlterId.present) {
      map['to_alter_id'] = Variable<int>(toAlterId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (mutual.present) {
      map['mutual'] = Variable<bool>(mutual.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DirectRelationshipsCompanion(')
          ..write('relationshipId: $relationshipId, ')
          ..write('systemId: $systemId, ')
          ..write('fromAlterId: $fromAlterId, ')
          ..write('toAlterId: $toAlterId, ')
          ..write('label: $label, ')
          ..write('mutual: $mutual, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ChatRoomsTable extends ChatRooms
    with TableInfo<$ChatRoomsTable, ChatRoom> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatRoomsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _roomIdMeta = const VerificationMeta('roomId');
  @override
  late final GeneratedColumn<int> roomId = GeneratedColumn<int>(
    'room_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  @override
  late final GeneratedColumn<int> systemId = GeneratedColumn<int>(
    'system_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES system_table (system_id)',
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
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    roomId,
    systemId,
    name,
    emoji,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_rooms';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatRoom> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('room_id')) {
      context.handle(
        _roomIdMeta,
        roomId.isAcceptableOrUnknown(data['room_id']!, _roomIdMeta),
      );
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_systemIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {roomId};
  @override
  ChatRoom map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatRoom(
      roomId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}room_id'],
      )!,
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}system_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChatRoomsTable createAlias(String alias) {
    return $ChatRoomsTable(attachedDatabase, alias);
  }
}

class ChatRoom extends DataClass implements Insertable<ChatRoom> {
  final int roomId;
  final int systemId;
  final String name;
  final String? emoji;
  final DateTime createdAt;
  const ChatRoom({
    required this.roomId,
    required this.systemId,
    required this.name,
    this.emoji,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['room_id'] = Variable<int>(roomId);
    map['system_id'] = Variable<int>(systemId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || emoji != null) {
      map['emoji'] = Variable<String>(emoji);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChatRoomsCompanion toCompanion(bool nullToAbsent) {
    return ChatRoomsCompanion(
      roomId: Value(roomId),
      systemId: Value(systemId),
      name: Value(name),
      emoji: emoji == null && nullToAbsent
          ? const Value.absent()
          : Value(emoji),
      createdAt: Value(createdAt),
    );
  }

  factory ChatRoom.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatRoom(
      roomId: serializer.fromJson<int>(json['roomId']),
      systemId: serializer.fromJson<int>(json['systemId']),
      name: serializer.fromJson<String>(json['name']),
      emoji: serializer.fromJson<String?>(json['emoji']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'roomId': serializer.toJson<int>(roomId),
      'systemId': serializer.toJson<int>(systemId),
      'name': serializer.toJson<String>(name),
      'emoji': serializer.toJson<String?>(emoji),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChatRoom copyWith({
    int? roomId,
    int? systemId,
    String? name,
    Value<String?> emoji = const Value.absent(),
    DateTime? createdAt,
  }) => ChatRoom(
    roomId: roomId ?? this.roomId,
    systemId: systemId ?? this.systemId,
    name: name ?? this.name,
    emoji: emoji.present ? emoji.value : this.emoji,
    createdAt: createdAt ?? this.createdAt,
  );
  ChatRoom copyWithCompanion(ChatRoomsCompanion data) {
    return ChatRoom(
      roomId: data.roomId.present ? data.roomId.value : this.roomId,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      name: data.name.present ? data.name.value : this.name,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatRoom(')
          ..write('roomId: $roomId, ')
          ..write('systemId: $systemId, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(roomId, systemId, name, emoji, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatRoom &&
          other.roomId == this.roomId &&
          other.systemId == this.systemId &&
          other.name == this.name &&
          other.emoji == this.emoji &&
          other.createdAt == this.createdAt);
}

class ChatRoomsCompanion extends UpdateCompanion<ChatRoom> {
  final Value<int> roomId;
  final Value<int> systemId;
  final Value<String> name;
  final Value<String?> emoji;
  final Value<DateTime> createdAt;
  const ChatRoomsCompanion({
    this.roomId = const Value.absent(),
    this.systemId = const Value.absent(),
    this.name = const Value.absent(),
    this.emoji = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChatRoomsCompanion.insert({
    this.roomId = const Value.absent(),
    required int systemId,
    required String name,
    this.emoji = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : systemId = Value(systemId),
       name = Value(name);
  static Insertable<ChatRoom> custom({
    Expression<int>? roomId,
    Expression<int>? systemId,
    Expression<String>? name,
    Expression<String>? emoji,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (roomId != null) 'room_id': roomId,
      if (systemId != null) 'system_id': systemId,
      if (name != null) 'name': name,
      if (emoji != null) 'emoji': emoji,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChatRoomsCompanion copyWith({
    Value<int>? roomId,
    Value<int>? systemId,
    Value<String>? name,
    Value<String?>? emoji,
    Value<DateTime>? createdAt,
  }) {
    return ChatRoomsCompanion(
      roomId: roomId ?? this.roomId,
      systemId: systemId ?? this.systemId,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (roomId.present) {
      map['room_id'] = Variable<int>(roomId.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<int>(systemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatRoomsCompanion(')
          ..write('roomId: $roomId, ')
          ..write('systemId: $systemId, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ChatMessagesTable extends ChatMessages
    with TableInfo<$ChatMessagesTable, ChatMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<int> messageId = GeneratedColumn<int>(
    'message_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  @override
  late final GeneratedColumn<int> systemId = GeneratedColumn<int>(
    'system_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES system_table (system_id)',
    ),
  );
  static const VerificationMeta _roomIdMeta = const VerificationMeta('roomId');
  @override
  late final GeneratedColumn<int> roomId = GeneratedColumn<int>(
    'room_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chat_rooms (room_id)',
    ),
  );
  static const VerificationMeta _alterIdMeta = const VerificationMeta(
    'alterId',
  );
  @override
  late final GeneratedColumn<int> alterId = GeneratedColumn<int>(
    'alter_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES alters (alter_id)',
    ),
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    messageId,
    systemId,
    roomId,
    alterId,
    content,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatMessage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_systemIdMeta);
    }
    if (data.containsKey('room_id')) {
      context.handle(
        _roomIdMeta,
        roomId.isAcceptableOrUnknown(data['room_id']!, _roomIdMeta),
      );
    }
    if (data.containsKey('alter_id')) {
      context.handle(
        _alterIdMeta,
        alterId.isAcceptableOrUnknown(data['alter_id']!, _alterIdMeta),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {messageId};
  @override
  ChatMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatMessage(
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}message_id'],
      )!,
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}system_id'],
      )!,
      roomId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}room_id'],
      ),
      alterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alter_id'],
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChatMessagesTable createAlias(String alias) {
    return $ChatMessagesTable(attachedDatabase, alias);
  }
}

class ChatMessage extends DataClass implements Insertable<ChatMessage> {
  final int messageId;
  final int systemId;
  final int? roomId;
  final int? alterId;
  final String content;
  final DateTime createdAt;
  const ChatMessage({
    required this.messageId,
    required this.systemId,
    this.roomId,
    this.alterId,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['message_id'] = Variable<int>(messageId);
    map['system_id'] = Variable<int>(systemId);
    if (!nullToAbsent || roomId != null) {
      map['room_id'] = Variable<int>(roomId);
    }
    if (!nullToAbsent || alterId != null) {
      map['alter_id'] = Variable<int>(alterId);
    }
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChatMessagesCompanion toCompanion(bool nullToAbsent) {
    return ChatMessagesCompanion(
      messageId: Value(messageId),
      systemId: Value(systemId),
      roomId: roomId == null && nullToAbsent
          ? const Value.absent()
          : Value(roomId),
      alterId: alterId == null && nullToAbsent
          ? const Value.absent()
          : Value(alterId),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory ChatMessage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatMessage(
      messageId: serializer.fromJson<int>(json['messageId']),
      systemId: serializer.fromJson<int>(json['systemId']),
      roomId: serializer.fromJson<int?>(json['roomId']),
      alterId: serializer.fromJson<int?>(json['alterId']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'messageId': serializer.toJson<int>(messageId),
      'systemId': serializer.toJson<int>(systemId),
      'roomId': serializer.toJson<int?>(roomId),
      'alterId': serializer.toJson<int?>(alterId),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChatMessage copyWith({
    int? messageId,
    int? systemId,
    Value<int?> roomId = const Value.absent(),
    Value<int?> alterId = const Value.absent(),
    String? content,
    DateTime? createdAt,
  }) => ChatMessage(
    messageId: messageId ?? this.messageId,
    systemId: systemId ?? this.systemId,
    roomId: roomId.present ? roomId.value : this.roomId,
    alterId: alterId.present ? alterId.value : this.alterId,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  ChatMessage copyWithCompanion(ChatMessagesCompanion data) {
    return ChatMessage(
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      roomId: data.roomId.present ? data.roomId.value : this.roomId,
      alterId: data.alterId.present ? data.alterId.value : this.alterId,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessage(')
          ..write('messageId: $messageId, ')
          ..write('systemId: $systemId, ')
          ..write('roomId: $roomId, ')
          ..write('alterId: $alterId, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(messageId, systemId, roomId, alterId, content, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatMessage &&
          other.messageId == this.messageId &&
          other.systemId == this.systemId &&
          other.roomId == this.roomId &&
          other.alterId == this.alterId &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class ChatMessagesCompanion extends UpdateCompanion<ChatMessage> {
  final Value<int> messageId;
  final Value<int> systemId;
  final Value<int?> roomId;
  final Value<int?> alterId;
  final Value<String> content;
  final Value<DateTime> createdAt;
  const ChatMessagesCompanion({
    this.messageId = const Value.absent(),
    this.systemId = const Value.absent(),
    this.roomId = const Value.absent(),
    this.alterId = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChatMessagesCompanion.insert({
    this.messageId = const Value.absent(),
    required int systemId,
    this.roomId = const Value.absent(),
    this.alterId = const Value.absent(),
    required String content,
    this.createdAt = const Value.absent(),
  }) : systemId = Value(systemId),
       content = Value(content);
  static Insertable<ChatMessage> custom({
    Expression<int>? messageId,
    Expression<int>? systemId,
    Expression<int>? roomId,
    Expression<int>? alterId,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (messageId != null) 'message_id': messageId,
      if (systemId != null) 'system_id': systemId,
      if (roomId != null) 'room_id': roomId,
      if (alterId != null) 'alter_id': alterId,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChatMessagesCompanion copyWith({
    Value<int>? messageId,
    Value<int>? systemId,
    Value<int?>? roomId,
    Value<int?>? alterId,
    Value<String>? content,
    Value<DateTime>? createdAt,
  }) {
    return ChatMessagesCompanion(
      messageId: messageId ?? this.messageId,
      systemId: systemId ?? this.systemId,
      roomId: roomId ?? this.roomId,
      alterId: alterId ?? this.alterId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (messageId.present) {
      map['message_id'] = Variable<int>(messageId.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<int>(systemId.value);
    }
    if (roomId.present) {
      map['room_id'] = Variable<int>(roomId.value);
    }
    if (alterId.present) {
      map['alter_id'] = Variable<int>(alterId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessagesCompanion(')
          ..write('messageId: $messageId, ')
          ..write('systemId: $systemId, ')
          ..write('roomId: $roomId, ')
          ..write('alterId: $alterId, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AlterTemplatesTable extends AlterTemplates
    with TableInfo<$AlterTemplatesTable, AlterTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlterTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _templateNameMeta = const VerificationMeta(
    'templateName',
  );
  @override
  late final GeneratedColumn<String> templateName = GeneratedColumn<String>(
    'template_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pronounsMeta = const VerificationMeta(
    'pronouns',
  );
  @override
  late final GeneratedColumn<String> pronouns = GeneratedColumn<String>(
    'pronouns',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<String> colour = GeneratedColumn<String>(
    'colour',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customFieldsJsonMeta = const VerificationMeta(
    'customFieldsJson',
  );
  @override
  late final GeneratedColumn<String> customFieldsJson = GeneratedColumn<String>(
    'custom_fields_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    templateId,
    templateName,
    role,
    pronouns,
    description,
    colour,
    customFieldsJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alter_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlterTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('template_name')) {
      context.handle(
        _templateNameMeta,
        templateName.isAcceptableOrUnknown(
          data['template_name']!,
          _templateNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_templateNameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('pronouns')) {
      context.handle(
        _pronounsMeta,
        pronouns.isAcceptableOrUnknown(data['pronouns']!, _pronounsMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    }
    if (data.containsKey('custom_fields_json')) {
      context.handle(
        _customFieldsJsonMeta,
        customFieldsJson.isAcceptableOrUnknown(
          data['custom_fields_json']!,
          _customFieldsJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {templateId};
  @override
  AlterTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlterTemplate(
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      )!,
      templateName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      ),
      pronouns: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pronouns'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colour'],
      ),
      customFieldsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_fields_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AlterTemplatesTable createAlias(String alias) {
    return $AlterTemplatesTable(attachedDatabase, alias);
  }
}

class AlterTemplate extends DataClass implements Insertable<AlterTemplate> {
  final int templateId;
  final String templateName;
  final String? role;
  final String? pronouns;
  final String? description;
  final String? colour;
  final String? customFieldsJson;
  final DateTime createdAt;
  const AlterTemplate({
    required this.templateId,
    required this.templateName,
    this.role,
    this.pronouns,
    this.description,
    this.colour,
    this.customFieldsJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['template_id'] = Variable<int>(templateId);
    map['template_name'] = Variable<String>(templateName);
    if (!nullToAbsent || role != null) {
      map['role'] = Variable<String>(role);
    }
    if (!nullToAbsent || pronouns != null) {
      map['pronouns'] = Variable<String>(pronouns);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || colour != null) {
      map['colour'] = Variable<String>(colour);
    }
    if (!nullToAbsent || customFieldsJson != null) {
      map['custom_fields_json'] = Variable<String>(customFieldsJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AlterTemplatesCompanion toCompanion(bool nullToAbsent) {
    return AlterTemplatesCompanion(
      templateId: Value(templateId),
      templateName: Value(templateName),
      role: role == null && nullToAbsent ? const Value.absent() : Value(role),
      pronouns: pronouns == null && nullToAbsent
          ? const Value.absent()
          : Value(pronouns),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      colour: colour == null && nullToAbsent
          ? const Value.absent()
          : Value(colour),
      customFieldsJson: customFieldsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(customFieldsJson),
      createdAt: Value(createdAt),
    );
  }

  factory AlterTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlterTemplate(
      templateId: serializer.fromJson<int>(json['templateId']),
      templateName: serializer.fromJson<String>(json['templateName']),
      role: serializer.fromJson<String?>(json['role']),
      pronouns: serializer.fromJson<String?>(json['pronouns']),
      description: serializer.fromJson<String?>(json['description']),
      colour: serializer.fromJson<String?>(json['colour']),
      customFieldsJson: serializer.fromJson<String?>(json['customFieldsJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'templateId': serializer.toJson<int>(templateId),
      'templateName': serializer.toJson<String>(templateName),
      'role': serializer.toJson<String?>(role),
      'pronouns': serializer.toJson<String?>(pronouns),
      'description': serializer.toJson<String?>(description),
      'colour': serializer.toJson<String?>(colour),
      'customFieldsJson': serializer.toJson<String?>(customFieldsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AlterTemplate copyWith({
    int? templateId,
    String? templateName,
    Value<String?> role = const Value.absent(),
    Value<String?> pronouns = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> colour = const Value.absent(),
    Value<String?> customFieldsJson = const Value.absent(),
    DateTime? createdAt,
  }) => AlterTemplate(
    templateId: templateId ?? this.templateId,
    templateName: templateName ?? this.templateName,
    role: role.present ? role.value : this.role,
    pronouns: pronouns.present ? pronouns.value : this.pronouns,
    description: description.present ? description.value : this.description,
    colour: colour.present ? colour.value : this.colour,
    customFieldsJson: customFieldsJson.present
        ? customFieldsJson.value
        : this.customFieldsJson,
    createdAt: createdAt ?? this.createdAt,
  );
  AlterTemplate copyWithCompanion(AlterTemplatesCompanion data) {
    return AlterTemplate(
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      templateName: data.templateName.present
          ? data.templateName.value
          : this.templateName,
      role: data.role.present ? data.role.value : this.role,
      pronouns: data.pronouns.present ? data.pronouns.value : this.pronouns,
      description: data.description.present
          ? data.description.value
          : this.description,
      colour: data.colour.present ? data.colour.value : this.colour,
      customFieldsJson: data.customFieldsJson.present
          ? data.customFieldsJson.value
          : this.customFieldsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlterTemplate(')
          ..write('templateId: $templateId, ')
          ..write('templateName: $templateName, ')
          ..write('role: $role, ')
          ..write('pronouns: $pronouns, ')
          ..write('description: $description, ')
          ..write('colour: $colour, ')
          ..write('customFieldsJson: $customFieldsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    templateId,
    templateName,
    role,
    pronouns,
    description,
    colour,
    customFieldsJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlterTemplate &&
          other.templateId == this.templateId &&
          other.templateName == this.templateName &&
          other.role == this.role &&
          other.pronouns == this.pronouns &&
          other.description == this.description &&
          other.colour == this.colour &&
          other.customFieldsJson == this.customFieldsJson &&
          other.createdAt == this.createdAt);
}

class AlterTemplatesCompanion extends UpdateCompanion<AlterTemplate> {
  final Value<int> templateId;
  final Value<String> templateName;
  final Value<String?> role;
  final Value<String?> pronouns;
  final Value<String?> description;
  final Value<String?> colour;
  final Value<String?> customFieldsJson;
  final Value<DateTime> createdAt;
  const AlterTemplatesCompanion({
    this.templateId = const Value.absent(),
    this.templateName = const Value.absent(),
    this.role = const Value.absent(),
    this.pronouns = const Value.absent(),
    this.description = const Value.absent(),
    this.colour = const Value.absent(),
    this.customFieldsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AlterTemplatesCompanion.insert({
    this.templateId = const Value.absent(),
    required String templateName,
    this.role = const Value.absent(),
    this.pronouns = const Value.absent(),
    this.description = const Value.absent(),
    this.colour = const Value.absent(),
    this.customFieldsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : templateName = Value(templateName);
  static Insertable<AlterTemplate> custom({
    Expression<int>? templateId,
    Expression<String>? templateName,
    Expression<String>? role,
    Expression<String>? pronouns,
    Expression<String>? description,
    Expression<String>? colour,
    Expression<String>? customFieldsJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (templateId != null) 'template_id': templateId,
      if (templateName != null) 'template_name': templateName,
      if (role != null) 'role': role,
      if (pronouns != null) 'pronouns': pronouns,
      if (description != null) 'description': description,
      if (colour != null) 'colour': colour,
      if (customFieldsJson != null) 'custom_fields_json': customFieldsJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AlterTemplatesCompanion copyWith({
    Value<int>? templateId,
    Value<String>? templateName,
    Value<String?>? role,
    Value<String?>? pronouns,
    Value<String?>? description,
    Value<String?>? colour,
    Value<String?>? customFieldsJson,
    Value<DateTime>? createdAt,
  }) {
    return AlterTemplatesCompanion(
      templateId: templateId ?? this.templateId,
      templateName: templateName ?? this.templateName,
      role: role ?? this.role,
      pronouns: pronouns ?? this.pronouns,
      description: description ?? this.description,
      colour: colour ?? this.colour,
      customFieldsJson: customFieldsJson ?? this.customFieldsJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (templateName.present) {
      map['template_name'] = Variable<String>(templateName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (pronouns.present) {
      map['pronouns'] = Variable<String>(pronouns.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (colour.present) {
      map['colour'] = Variable<String>(colour.value);
    }
    if (customFieldsJson.present) {
      map['custom_fields_json'] = Variable<String>(customFieldsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlterTemplatesCompanion(')
          ..write('templateId: $templateId, ')
          ..write('templateName: $templateName, ')
          ..write('role: $role, ')
          ..write('pronouns: $pronouns, ')
          ..write('description: $description, ')
          ..write('colour: $colour, ')
          ..write('customFieldsJson: $customFieldsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TextTemplatesTable extends TextTemplates
    with TableInfo<$TextTemplatesTable, TextTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TextTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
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
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [templateId, name, content, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'text_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<TextTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {templateId};
  @override
  TextTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TextTemplate(
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TextTemplatesTable createAlias(String alias) {
    return $TextTemplatesTable(attachedDatabase, alias);
  }
}

class TextTemplate extends DataClass implements Insertable<TextTemplate> {
  final int templateId;
  final String name;
  final String content;
  final DateTime createdAt;
  const TextTemplate({
    required this.templateId,
    required this.name,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['template_id'] = Variable<int>(templateId);
    map['name'] = Variable<String>(name);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TextTemplatesCompanion toCompanion(bool nullToAbsent) {
    return TextTemplatesCompanion(
      templateId: Value(templateId),
      name: Value(name),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory TextTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TextTemplate(
      templateId: serializer.fromJson<int>(json['templateId']),
      name: serializer.fromJson<String>(json['name']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'templateId': serializer.toJson<int>(templateId),
      'name': serializer.toJson<String>(name),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TextTemplate copyWith({
    int? templateId,
    String? name,
    String? content,
    DateTime? createdAt,
  }) => TextTemplate(
    templateId: templateId ?? this.templateId,
    name: name ?? this.name,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  TextTemplate copyWithCompanion(TextTemplatesCompanion data) {
    return TextTemplate(
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      name: data.name.present ? data.name.value : this.name,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TextTemplate(')
          ..write('templateId: $templateId, ')
          ..write('name: $name, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(templateId, name, content, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TextTemplate &&
          other.templateId == this.templateId &&
          other.name == this.name &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class TextTemplatesCompanion extends UpdateCompanion<TextTemplate> {
  final Value<int> templateId;
  final Value<String> name;
  final Value<String> content;
  final Value<DateTime> createdAt;
  const TextTemplatesCompanion({
    this.templateId = const Value.absent(),
    this.name = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TextTemplatesCompanion.insert({
    this.templateId = const Value.absent(),
    required String name,
    required String content,
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       content = Value(content);
  static Insertable<TextTemplate> custom({
    Expression<int>? templateId,
    Expression<String>? name,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (templateId != null) 'template_id': templateId,
      if (name != null) 'name': name,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TextTemplatesCompanion copyWith({
    Value<int>? templateId,
    Value<String>? name,
    Value<String>? content,
    Value<DateTime>? createdAt,
  }) {
    return TextTemplatesCompanion(
      templateId: templateId ?? this.templateId,
      name: name ?? this.name,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TextTemplatesCompanion(')
          ..write('templateId: $templateId, ')
          ..write('name: $name, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $FrontChangesTable extends FrontChanges
    with TableInfo<$FrontChangesTable, FrontChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FrontChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _changeIdMeta = const VerificationMeta(
    'changeId',
  );
  @override
  late final GeneratedColumn<int> changeId = GeneratedColumn<int>(
    'change_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES front_entries (entry_id)',
    ),
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _initialMeta = const VerificationMeta(
    'initial',
  );
  @override
  late final GeneratedColumn<bool> initial = GeneratedColumn<bool>(
    'initial',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("initial" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _previousStatusMeta = const VerificationMeta(
    'previousStatus',
  );
  @override
  late final GeneratedColumn<String> previousStatus = GeneratedColumn<String>(
    'previous_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousMoodMeta = const VerificationMeta(
    'previousMood',
  );
  @override
  late final GeneratedColumn<int> previousMood = GeneratedColumn<int>(
    'previous_mood',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousEnergyMeta = const VerificationMeta(
    'previousEnergy',
  );
  @override
  late final GeneratedColumn<int> previousEnergy = GeneratedColumn<int>(
    'previous_energy',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<int> mood = GeneratedColumn<int>(
    'mood',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _energyMeta = const VerificationMeta('energy');
  @override
  late final GeneratedColumn<int> energy = GeneratedColumn<int>(
    'energy',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    changeId,
    entryId,
    recordedAt,
    initial,
    previousStatus,
    previousMood,
    previousEnergy,
    status,
    mood,
    energy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'front_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<FrontChange> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('change_id')) {
      context.handle(
        _changeIdMeta,
        changeId.isAcceptableOrUnknown(data['change_id']!, _changeIdMeta),
      );
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    }
    if (data.containsKey('initial')) {
      context.handle(
        _initialMeta,
        initial.isAcceptableOrUnknown(data['initial']!, _initialMeta),
      );
    }
    if (data.containsKey('previous_status')) {
      context.handle(
        _previousStatusMeta,
        previousStatus.isAcceptableOrUnknown(
          data['previous_status']!,
          _previousStatusMeta,
        ),
      );
    }
    if (data.containsKey('previous_mood')) {
      context.handle(
        _previousMoodMeta,
        previousMood.isAcceptableOrUnknown(
          data['previous_mood']!,
          _previousMoodMeta,
        ),
      );
    }
    if (data.containsKey('previous_energy')) {
      context.handle(
        _previousEnergyMeta,
        previousEnergy.isAcceptableOrUnknown(
          data['previous_energy']!,
          _previousEnergyMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('energy')) {
      context.handle(
        _energyMeta,
        energy.isAcceptableOrUnknown(data['energy']!, _energyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {changeId};
  @override
  FrontChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FrontChange(
      changeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}change_id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_id'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      initial: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}initial'],
      )!,
      previousStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_status'],
      ),
      previousMood: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_mood'],
      ),
      previousEnergy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_energy'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mood'],
      ),
      energy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy'],
      ),
    );
  }

  @override
  $FrontChangesTable createAlias(String alias) {
    return $FrontChangesTable(attachedDatabase, alias);
  }
}

class FrontChange extends DataClass implements Insertable<FrontChange> {
  final int changeId;
  final int entryId;
  final DateTime recordedAt;
  final bool initial;
  final String? previousStatus;
  final int? previousMood;
  final int? previousEnergy;
  final String? status;
  final int? mood;
  final int? energy;
  const FrontChange({
    required this.changeId,
    required this.entryId,
    required this.recordedAt,
    required this.initial,
    this.previousStatus,
    this.previousMood,
    this.previousEnergy,
    this.status,
    this.mood,
    this.energy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['change_id'] = Variable<int>(changeId);
    map['entry_id'] = Variable<int>(entryId);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['initial'] = Variable<bool>(initial);
    if (!nullToAbsent || previousStatus != null) {
      map['previous_status'] = Variable<String>(previousStatus);
    }
    if (!nullToAbsent || previousMood != null) {
      map['previous_mood'] = Variable<int>(previousMood);
    }
    if (!nullToAbsent || previousEnergy != null) {
      map['previous_energy'] = Variable<int>(previousEnergy);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<int>(mood);
    }
    if (!nullToAbsent || energy != null) {
      map['energy'] = Variable<int>(energy);
    }
    return map;
  }

  FrontChangesCompanion toCompanion(bool nullToAbsent) {
    return FrontChangesCompanion(
      changeId: Value(changeId),
      entryId: Value(entryId),
      recordedAt: Value(recordedAt),
      initial: Value(initial),
      previousStatus: previousStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(previousStatus),
      previousMood: previousMood == null && nullToAbsent
          ? const Value.absent()
          : Value(previousMood),
      previousEnergy: previousEnergy == null && nullToAbsent
          ? const Value.absent()
          : Value(previousEnergy),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      energy: energy == null && nullToAbsent
          ? const Value.absent()
          : Value(energy),
    );
  }

  factory FrontChange.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FrontChange(
      changeId: serializer.fromJson<int>(json['changeId']),
      entryId: serializer.fromJson<int>(json['entryId']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      initial: serializer.fromJson<bool>(json['initial']),
      previousStatus: serializer.fromJson<String?>(json['previousStatus']),
      previousMood: serializer.fromJson<int?>(json['previousMood']),
      previousEnergy: serializer.fromJson<int?>(json['previousEnergy']),
      status: serializer.fromJson<String?>(json['status']),
      mood: serializer.fromJson<int?>(json['mood']),
      energy: serializer.fromJson<int?>(json['energy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'changeId': serializer.toJson<int>(changeId),
      'entryId': serializer.toJson<int>(entryId),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'initial': serializer.toJson<bool>(initial),
      'previousStatus': serializer.toJson<String?>(previousStatus),
      'previousMood': serializer.toJson<int?>(previousMood),
      'previousEnergy': serializer.toJson<int?>(previousEnergy),
      'status': serializer.toJson<String?>(status),
      'mood': serializer.toJson<int?>(mood),
      'energy': serializer.toJson<int?>(energy),
    };
  }

  FrontChange copyWith({
    int? changeId,
    int? entryId,
    DateTime? recordedAt,
    bool? initial,
    Value<String?> previousStatus = const Value.absent(),
    Value<int?> previousMood = const Value.absent(),
    Value<int?> previousEnergy = const Value.absent(),
    Value<String?> status = const Value.absent(),
    Value<int?> mood = const Value.absent(),
    Value<int?> energy = const Value.absent(),
  }) => FrontChange(
    changeId: changeId ?? this.changeId,
    entryId: entryId ?? this.entryId,
    recordedAt: recordedAt ?? this.recordedAt,
    initial: initial ?? this.initial,
    previousStatus: previousStatus.present
        ? previousStatus.value
        : this.previousStatus,
    previousMood: previousMood.present ? previousMood.value : this.previousMood,
    previousEnergy: previousEnergy.present
        ? previousEnergy.value
        : this.previousEnergy,
    status: status.present ? status.value : this.status,
    mood: mood.present ? mood.value : this.mood,
    energy: energy.present ? energy.value : this.energy,
  );
  FrontChange copyWithCompanion(FrontChangesCompanion data) {
    return FrontChange(
      changeId: data.changeId.present ? data.changeId.value : this.changeId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      initial: data.initial.present ? data.initial.value : this.initial,
      previousStatus: data.previousStatus.present
          ? data.previousStatus.value
          : this.previousStatus,
      previousMood: data.previousMood.present
          ? data.previousMood.value
          : this.previousMood,
      previousEnergy: data.previousEnergy.present
          ? data.previousEnergy.value
          : this.previousEnergy,
      status: data.status.present ? data.status.value : this.status,
      mood: data.mood.present ? data.mood.value : this.mood,
      energy: data.energy.present ? data.energy.value : this.energy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FrontChange(')
          ..write('changeId: $changeId, ')
          ..write('entryId: $entryId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('initial: $initial, ')
          ..write('previousStatus: $previousStatus, ')
          ..write('previousMood: $previousMood, ')
          ..write('previousEnergy: $previousEnergy, ')
          ..write('status: $status, ')
          ..write('mood: $mood, ')
          ..write('energy: $energy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    changeId,
    entryId,
    recordedAt,
    initial,
    previousStatus,
    previousMood,
    previousEnergy,
    status,
    mood,
    energy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FrontChange &&
          other.changeId == this.changeId &&
          other.entryId == this.entryId &&
          other.recordedAt == this.recordedAt &&
          other.initial == this.initial &&
          other.previousStatus == this.previousStatus &&
          other.previousMood == this.previousMood &&
          other.previousEnergy == this.previousEnergy &&
          other.status == this.status &&
          other.mood == this.mood &&
          other.energy == this.energy);
}

class FrontChangesCompanion extends UpdateCompanion<FrontChange> {
  final Value<int> changeId;
  final Value<int> entryId;
  final Value<DateTime> recordedAt;
  final Value<bool> initial;
  final Value<String?> previousStatus;
  final Value<int?> previousMood;
  final Value<int?> previousEnergy;
  final Value<String?> status;
  final Value<int?> mood;
  final Value<int?> energy;
  const FrontChangesCompanion({
    this.changeId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.initial = const Value.absent(),
    this.previousStatus = const Value.absent(),
    this.previousMood = const Value.absent(),
    this.previousEnergy = const Value.absent(),
    this.status = const Value.absent(),
    this.mood = const Value.absent(),
    this.energy = const Value.absent(),
  });
  FrontChangesCompanion.insert({
    this.changeId = const Value.absent(),
    required int entryId,
    this.recordedAt = const Value.absent(),
    this.initial = const Value.absent(),
    this.previousStatus = const Value.absent(),
    this.previousMood = const Value.absent(),
    this.previousEnergy = const Value.absent(),
    this.status = const Value.absent(),
    this.mood = const Value.absent(),
    this.energy = const Value.absent(),
  }) : entryId = Value(entryId);
  static Insertable<FrontChange> custom({
    Expression<int>? changeId,
    Expression<int>? entryId,
    Expression<DateTime>? recordedAt,
    Expression<bool>? initial,
    Expression<String>? previousStatus,
    Expression<int>? previousMood,
    Expression<int>? previousEnergy,
    Expression<String>? status,
    Expression<int>? mood,
    Expression<int>? energy,
  }) {
    return RawValuesInsertable({
      if (changeId != null) 'change_id': changeId,
      if (entryId != null) 'entry_id': entryId,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (initial != null) 'initial': initial,
      if (previousStatus != null) 'previous_status': previousStatus,
      if (previousMood != null) 'previous_mood': previousMood,
      if (previousEnergy != null) 'previous_energy': previousEnergy,
      if (status != null) 'status': status,
      if (mood != null) 'mood': mood,
      if (energy != null) 'energy': energy,
    });
  }

  FrontChangesCompanion copyWith({
    Value<int>? changeId,
    Value<int>? entryId,
    Value<DateTime>? recordedAt,
    Value<bool>? initial,
    Value<String?>? previousStatus,
    Value<int?>? previousMood,
    Value<int?>? previousEnergy,
    Value<String?>? status,
    Value<int?>? mood,
    Value<int?>? energy,
  }) {
    return FrontChangesCompanion(
      changeId: changeId ?? this.changeId,
      entryId: entryId ?? this.entryId,
      recordedAt: recordedAt ?? this.recordedAt,
      initial: initial ?? this.initial,
      previousStatus: previousStatus ?? this.previousStatus,
      previousMood: previousMood ?? this.previousMood,
      previousEnergy: previousEnergy ?? this.previousEnergy,
      status: status ?? this.status,
      mood: mood ?? this.mood,
      energy: energy ?? this.energy,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (changeId.present) {
      map['change_id'] = Variable<int>(changeId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (initial.present) {
      map['initial'] = Variable<bool>(initial.value);
    }
    if (previousStatus.present) {
      map['previous_status'] = Variable<String>(previousStatus.value);
    }
    if (previousMood.present) {
      map['previous_mood'] = Variable<int>(previousMood.value);
    }
    if (previousEnergy.present) {
      map['previous_energy'] = Variable<int>(previousEnergy.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (mood.present) {
      map['mood'] = Variable<int>(mood.value);
    }
    if (energy.present) {
      map['energy'] = Variable<int>(energy.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FrontChangesCompanion(')
          ..write('changeId: $changeId, ')
          ..write('entryId: $entryId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('initial: $initial, ')
          ..write('previousStatus: $previousStatus, ')
          ..write('previousMood: $previousMood, ')
          ..write('previousEnergy: $previousEnergy, ')
          ..write('status: $status, ')
          ..write('mood: $mood, ')
          ..write('energy: $energy')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SystemTableTable systemTable = $SystemTableTable(this);
  late final $SubsystemsTable subsystems = $SubsystemsTable(this);
  late final $AltersTable alters = $AltersTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $AlterTagsTable alterTags = $AlterTagsTable(this);
  late final $AlterSubsystemsTable alterSubsystems = $AlterSubsystemsTable(
    this,
  );
  late final $FrontEntriesTable frontEntries = $FrontEntriesTable(this);
  late final $JournalEntriesTable journalEntries = $JournalEntriesTable(this);
  late final $CustomFieldsTable customFields = $CustomFieldsTable(this);
  late final $JournalTagsTable journalTags = $JournalTagsTable(this);
  late final $RelationshipGroupsTable relationshipGroups =
      $RelationshipGroupsTable(this);
  late final $RelationshipMembersTable relationshipMembers =
      $RelationshipMembersTable(this);
  late final $RelationshipNotesTable relationshipNotes =
      $RelationshipNotesTable(this);
  late final $DirectRelationshipsTable directRelationships =
      $DirectRelationshipsTable(this);
  late final $ChatRoomsTable chatRooms = $ChatRoomsTable(this);
  late final $ChatMessagesTable chatMessages = $ChatMessagesTable(this);
  late final $AlterTemplatesTable alterTemplates = $AlterTemplatesTable(this);
  late final $TextTemplatesTable textTemplates = $TextTemplatesTable(this);
  late final $FrontChangesTable frontChanges = $FrontChangesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    systemTable,
    subsystems,
    alters,
    tags,
    alterTags,
    alterSubsystems,
    frontEntries,
    journalEntries,
    customFields,
    journalTags,
    relationshipGroups,
    relationshipMembers,
    relationshipNotes,
    directRelationships,
    chatRooms,
    chatMessages,
    alterTemplates,
    textTemplates,
    frontChanges,
  ];
}

typedef $$SystemTableTableCreateCompanionBuilder =
    SystemTableCompanion Function({
      Value<String?> status,
      Value<int> systemId,
      required String name,
      Value<String?> description,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$SystemTableTableUpdateCompanionBuilder =
    SystemTableCompanion Function({
      Value<String?> status,
      Value<int> systemId,
      Value<String> name,
      Value<String?> description,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$SystemTableTableReferences
    extends BaseReferences<_$AppDatabase, $SystemTableTable, SystemTableData> {
  $$SystemTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SubsystemsTable, List<Subsystem>>
  _subsystemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subsystems,
    aliasName: $_aliasNameGenerator(
      db.systemTable.systemId,
      db.subsystems.systemId,
    ),
  );

  $$SubsystemsTableProcessedTableManager get subsystemsRefs {
    final manager = $$SubsystemsTableTableManager($_db, $_db.subsystems).filter(
      (f) => f.systemId.systemId.sqlEquals($_itemColumn<int>('system_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_subsystemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AltersTable, List<Alter>> _altersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.alters,
    aliasName: $_aliasNameGenerator(
      db.systemTable.systemId,
      db.alters.systemId,
    ),
  );

  $$AltersTableProcessedTableManager get altersRefs {
    final manager = $$AltersTableTableManager($_db, $_db.alters).filter(
      (f) => f.systemId.systemId.sqlEquals($_itemColumn<int>('system_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_altersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TagsTable, List<Tag>> _tagsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tags,
    aliasName: $_aliasNameGenerator(db.systemTable.systemId, db.tags.systemId),
  );

  $$TagsTableProcessedTableManager get tagsRefs {
    final manager = $$TagsTableTableManager($_db, $_db.tags).filter(
      (f) => f.systemId.systemId.sqlEquals($_itemColumn<int>('system_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_tagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FrontEntriesTable, List<FrontEntry>>
  _frontEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.frontEntries,
    aliasName: $_aliasNameGenerator(
      db.systemTable.systemId,
      db.frontEntries.systemId,
    ),
  );

  $$FrontEntriesTableProcessedTableManager get frontEntriesRefs {
    final manager = $$FrontEntriesTableTableManager($_db, $_db.frontEntries)
        .filter(
          (f) => f.systemId.systemId.sqlEquals($_itemColumn<int>('system_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_frontEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$JournalEntriesTable, List<JournalEntry>>
  _journalEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.journalEntries,
    aliasName: $_aliasNameGenerator(
      db.systemTable.systemId,
      db.journalEntries.systemId,
    ),
  );

  $$JournalEntriesTableProcessedTableManager get journalEntriesRefs {
    final manager = $$JournalEntriesTableTableManager($_db, $_db.journalEntries)
        .filter(
          (f) => f.systemId.systemId.sqlEquals($_itemColumn<int>('system_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_journalEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DirectRelationshipsTable,
    List<DirectRelationship>
  >
  _directRelationshipsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.directRelationships,
        aliasName: $_aliasNameGenerator(
          db.systemTable.systemId,
          db.directRelationships.systemId,
        ),
      );

  $$DirectRelationshipsTableProcessedTableManager get directRelationshipsRefs {
    final manager =
        $$DirectRelationshipsTableTableManager(
          $_db,
          $_db.directRelationships,
        ).filter(
          (f) => f.systemId.systemId.sqlEquals($_itemColumn<int>('system_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _directRelationshipsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChatRoomsTable, List<ChatRoom>>
  _chatRoomsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chatRooms,
    aliasName: $_aliasNameGenerator(
      db.systemTable.systemId,
      db.chatRooms.systemId,
    ),
  );

  $$ChatRoomsTableProcessedTableManager get chatRoomsRefs {
    final manager = $$ChatRoomsTableTableManager($_db, $_db.chatRooms).filter(
      (f) => f.systemId.systemId.sqlEquals($_itemColumn<int>('system_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_chatRoomsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChatMessagesTable, List<ChatMessage>>
  _chatMessagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chatMessages,
    aliasName: $_aliasNameGenerator(
      db.systemTable.systemId,
      db.chatMessages.systemId,
    ),
  );

  $$ChatMessagesTableProcessedTableManager get chatMessagesRefs {
    final manager = $$ChatMessagesTableTableManager($_db, $_db.chatMessages)
        .filter(
          (f) => f.systemId.systemId.sqlEquals($_itemColumn<int>('system_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_chatMessagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SystemTableTableFilterComposer
    extends Composer<_$AppDatabase, $SystemTableTable> {
  $$SystemTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get systemId => $composableBuilder(
    column: $table.systemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> subsystemsRefs(
    Expression<bool> Function($$SubsystemsTableFilterComposer f) f,
  ) {
    final $$SubsystemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.subsystems,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubsystemsTableFilterComposer(
            $db: $db,
            $table: $db.subsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> altersRefs(
    Expression<bool> Function($$AltersTableFilterComposer f) f,
  ) {
    final $$AltersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableFilterComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tagsRefs(
    Expression<bool> Function($$TagsTableFilterComposer f) f,
  ) {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> frontEntriesRefs(
    Expression<bool> Function($$FrontEntriesTableFilterComposer f) f,
  ) {
    final $$FrontEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.frontEntries,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FrontEntriesTableFilterComposer(
            $db: $db,
            $table: $db.frontEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> journalEntriesRefs(
    Expression<bool> Function($$JournalEntriesTableFilterComposer f) f,
  ) {
    final $$JournalEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.journalEntries,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalEntriesTableFilterComposer(
            $db: $db,
            $table: $db.journalEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> directRelationshipsRefs(
    Expression<bool> Function($$DirectRelationshipsTableFilterComposer f) f,
  ) {
    final $$DirectRelationshipsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.directRelationships,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DirectRelationshipsTableFilterComposer(
            $db: $db,
            $table: $db.directRelationships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> chatRoomsRefs(
    Expression<bool> Function($$ChatRoomsTableFilterComposer f) f,
  ) {
    final $$ChatRoomsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.chatRooms,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatRoomsTableFilterComposer(
            $db: $db,
            $table: $db.chatRooms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> chatMessagesRefs(
    Expression<bool> Function($$ChatMessagesTableFilterComposer f) f,
  ) {
    final $$ChatMessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.chatMessages,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatMessagesTableFilterComposer(
            $db: $db,
            $table: $db.chatMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SystemTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SystemTableTable> {
  $$SystemTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get systemId => $composableBuilder(
    column: $table.systemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SystemTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SystemTableTable> {
  $$SystemTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get systemId =>
      $composableBuilder(column: $table.systemId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> subsystemsRefs<T extends Object>(
    Expression<T> Function($$SubsystemsTableAnnotationComposer a) f,
  ) {
    final $$SubsystemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.subsystems,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubsystemsTableAnnotationComposer(
            $db: $db,
            $table: $db.subsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> altersRefs<T extends Object>(
    Expression<T> Function($$AltersTableAnnotationComposer a) f,
  ) {
    final $$AltersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableAnnotationComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tagsRefs<T extends Object>(
    Expression<T> Function($$TagsTableAnnotationComposer a) f,
  ) {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> frontEntriesRefs<T extends Object>(
    Expression<T> Function($$FrontEntriesTableAnnotationComposer a) f,
  ) {
    final $$FrontEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.frontEntries,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FrontEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.frontEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> journalEntriesRefs<T extends Object>(
    Expression<T> Function($$JournalEntriesTableAnnotationComposer a) f,
  ) {
    final $$JournalEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.journalEntries,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.journalEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> directRelationshipsRefs<T extends Object>(
    Expression<T> Function($$DirectRelationshipsTableAnnotationComposer a) f,
  ) {
    final $$DirectRelationshipsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.systemId,
          referencedTable: $db.directRelationships,
          getReferencedColumn: (t) => t.systemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DirectRelationshipsTableAnnotationComposer(
                $db: $db,
                $table: $db.directRelationships,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> chatRoomsRefs<T extends Object>(
    Expression<T> Function($$ChatRoomsTableAnnotationComposer a) f,
  ) {
    final $$ChatRoomsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.chatRooms,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatRoomsTableAnnotationComposer(
            $db: $db,
            $table: $db.chatRooms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> chatMessagesRefs<T extends Object>(
    Expression<T> Function($$ChatMessagesTableAnnotationComposer a) f,
  ) {
    final $$ChatMessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.chatMessages,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatMessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.chatMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SystemTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SystemTableTable,
          SystemTableData,
          $$SystemTableTableFilterComposer,
          $$SystemTableTableOrderingComposer,
          $$SystemTableTableAnnotationComposer,
          $$SystemTableTableCreateCompanionBuilder,
          $$SystemTableTableUpdateCompanionBuilder,
          (SystemTableData, $$SystemTableTableReferences),
          SystemTableData,
          PrefetchHooks Function({
            bool subsystemsRefs,
            bool altersRefs,
            bool tagsRefs,
            bool frontEntriesRefs,
            bool journalEntriesRefs,
            bool directRelationshipsRefs,
            bool chatRoomsRefs,
            bool chatMessagesRefs,
          })
        > {
  $$SystemTableTableTableManager(_$AppDatabase db, $SystemTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SystemTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SystemTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SystemTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> status = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SystemTableCompanion(
                status: status,
                systemId: systemId,
                name: name,
                description: description,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<String?> status = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SystemTableCompanion.insert(
                status: status,
                systemId: systemId,
                name: name,
                description: description,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SystemTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                subsystemsRefs = false,
                altersRefs = false,
                tagsRefs = false,
                frontEntriesRefs = false,
                journalEntriesRefs = false,
                directRelationshipsRefs = false,
                chatRoomsRefs = false,
                chatMessagesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (subsystemsRefs) db.subsystems,
                    if (altersRefs) db.alters,
                    if (tagsRefs) db.tags,
                    if (frontEntriesRefs) db.frontEntries,
                    if (journalEntriesRefs) db.journalEntries,
                    if (directRelationshipsRefs) db.directRelationships,
                    if (chatRoomsRefs) db.chatRooms,
                    if (chatMessagesRefs) db.chatMessages,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (subsystemsRefs)
                        await $_getPrefetchedData<
                          SystemTableData,
                          $SystemTableTable,
                          Subsystem
                        >(
                          currentTable: table,
                          referencedTable: $$SystemTableTableReferences
                              ._subsystemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SystemTableTableReferences(
                                db,
                                table,
                                p0,
                              ).subsystemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.systemId == item.systemId,
                              ),
                          typedResults: items,
                        ),
                      if (altersRefs)
                        await $_getPrefetchedData<
                          SystemTableData,
                          $SystemTableTable,
                          Alter
                        >(
                          currentTable: table,
                          referencedTable: $$SystemTableTableReferences
                              ._altersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SystemTableTableReferences(
                                db,
                                table,
                                p0,
                              ).altersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.systemId == item.systemId,
                              ),
                          typedResults: items,
                        ),
                      if (tagsRefs)
                        await $_getPrefetchedData<
                          SystemTableData,
                          $SystemTableTable,
                          Tag
                        >(
                          currentTable: table,
                          referencedTable: $$SystemTableTableReferences
                              ._tagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SystemTableTableReferences(
                                db,
                                table,
                                p0,
                              ).tagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.systemId == item.systemId,
                              ),
                          typedResults: items,
                        ),
                      if (frontEntriesRefs)
                        await $_getPrefetchedData<
                          SystemTableData,
                          $SystemTableTable,
                          FrontEntry
                        >(
                          currentTable: table,
                          referencedTable: $$SystemTableTableReferences
                              ._frontEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SystemTableTableReferences(
                                db,
                                table,
                                p0,
                              ).frontEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.systemId == item.systemId,
                              ),
                          typedResults: items,
                        ),
                      if (journalEntriesRefs)
                        await $_getPrefetchedData<
                          SystemTableData,
                          $SystemTableTable,
                          JournalEntry
                        >(
                          currentTable: table,
                          referencedTable: $$SystemTableTableReferences
                              ._journalEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SystemTableTableReferences(
                                db,
                                table,
                                p0,
                              ).journalEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.systemId == item.systemId,
                              ),
                          typedResults: items,
                        ),
                      if (directRelationshipsRefs)
                        await $_getPrefetchedData<
                          SystemTableData,
                          $SystemTableTable,
                          DirectRelationship
                        >(
                          currentTable: table,
                          referencedTable: $$SystemTableTableReferences
                              ._directRelationshipsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SystemTableTableReferences(
                                db,
                                table,
                                p0,
                              ).directRelationshipsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.systemId == item.systemId,
                              ),
                          typedResults: items,
                        ),
                      if (chatRoomsRefs)
                        await $_getPrefetchedData<
                          SystemTableData,
                          $SystemTableTable,
                          ChatRoom
                        >(
                          currentTable: table,
                          referencedTable: $$SystemTableTableReferences
                              ._chatRoomsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SystemTableTableReferences(
                                db,
                                table,
                                p0,
                              ).chatRoomsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.systemId == item.systemId,
                              ),
                          typedResults: items,
                        ),
                      if (chatMessagesRefs)
                        await $_getPrefetchedData<
                          SystemTableData,
                          $SystemTableTable,
                          ChatMessage
                        >(
                          currentTable: table,
                          referencedTable: $$SystemTableTableReferences
                              ._chatMessagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SystemTableTableReferences(
                                db,
                                table,
                                p0,
                              ).chatMessagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.systemId == item.systemId,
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

typedef $$SystemTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SystemTableTable,
      SystemTableData,
      $$SystemTableTableFilterComposer,
      $$SystemTableTableOrderingComposer,
      $$SystemTableTableAnnotationComposer,
      $$SystemTableTableCreateCompanionBuilder,
      $$SystemTableTableUpdateCompanionBuilder,
      (SystemTableData, $$SystemTableTableReferences),
      SystemTableData,
      PrefetchHooks Function({
        bool subsystemsRefs,
        bool altersRefs,
        bool tagsRefs,
        bool frontEntriesRefs,
        bool journalEntriesRefs,
        bool directRelationshipsRefs,
        bool chatRoomsRefs,
        bool chatMessagesRefs,
      })
    >;
typedef $$SubsystemsTableCreateCompanionBuilder =
    SubsystemsCompanion Function({
      Value<int> subsystemId,
      required int systemId,
      Value<int?> parentSubsystemId,
      required String name,
      Value<String?> description,
      Value<String?> colour,
      Value<String?> profileText,
      Value<String?> avatarPath,
      Value<String?> bannerPath,
      Value<bool> showOnMap,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$SubsystemsTableUpdateCompanionBuilder =
    SubsystemsCompanion Function({
      Value<int> subsystemId,
      Value<int> systemId,
      Value<int?> parentSubsystemId,
      Value<String> name,
      Value<String?> description,
      Value<String?> colour,
      Value<String?> profileText,
      Value<String?> avatarPath,
      Value<String?> bannerPath,
      Value<bool> showOnMap,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$SubsystemsTableReferences
    extends BaseReferences<_$AppDatabase, $SubsystemsTable, Subsystem> {
  $$SubsystemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SystemTableTable _systemIdTable(_$AppDatabase db) =>
      db.systemTable.createAlias(
        $_aliasNameGenerator(db.subsystems.systemId, db.systemTable.systemId),
      );

  $$SystemTableTableProcessedTableManager get systemId {
    final $_column = $_itemColumn<int>('system_id')!;

    final manager = $$SystemTableTableTableManager(
      $_db,
      $_db.systemTable,
    ).filter((f) => f.systemId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_systemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SubsystemsTable _parentSubsystemIdTable(_$AppDatabase db) =>
      db.subsystems.createAlias(
        $_aliasNameGenerator(
          db.subsystems.parentSubsystemId,
          db.subsystems.subsystemId,
        ),
      );

  $$SubsystemsTableProcessedTableManager? get parentSubsystemId {
    final $_column = $_itemColumn<int>('parent_subsystem_id');
    if ($_column == null) return null;
    final manager = $$SubsystemsTableTableManager(
      $_db,
      $_db.subsystems,
    ).filter((f) => f.subsystemId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentSubsystemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AltersTable, List<Alter>> _altersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.alters,
    aliasName: $_aliasNameGenerator(
      db.subsystems.subsystemId,
      db.alters.subsystemId,
    ),
  );

  $$AltersTableProcessedTableManager get altersRefs {
    final manager = $$AltersTableTableManager($_db, $_db.alters).filter(
      (f) => f.subsystemId.subsystemId.sqlEquals(
        $_itemColumn<int>('subsystem_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_altersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlterSubsystemsTable, List<AlterSubsystem>>
  _alterSubsystemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.alterSubsystems,
    aliasName: $_aliasNameGenerator(
      db.subsystems.subsystemId,
      db.alterSubsystems.subsystemId,
    ),
  );

  $$AlterSubsystemsTableProcessedTableManager get alterSubsystemsRefs {
    final manager =
        $$AlterSubsystemsTableTableManager($_db, $_db.alterSubsystems).filter(
          (f) => f.subsystemId.subsystemId.sqlEquals(
            $_itemColumn<int>('subsystem_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _alterSubsystemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SubsystemsTableFilterComposer
    extends Composer<_$AppDatabase, $SubsystemsTable> {
  $$SubsystemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get subsystemId => $composableBuilder(
    column: $table.subsystemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileText => $composableBuilder(
    column: $table.profileText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showOnMap => $composableBuilder(
    column: $table.showOnMap,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SystemTableTableFilterComposer get systemId {
    final $$SystemTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableFilterComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubsystemsTableFilterComposer get parentSubsystemId {
    final $$SubsystemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentSubsystemId,
      referencedTable: $db.subsystems,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubsystemsTableFilterComposer(
            $db: $db,
            $table: $db.subsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> altersRefs(
    Expression<bool> Function($$AltersTableFilterComposer f) f,
  ) {
    final $$AltersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subsystemId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableFilterComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alterSubsystemsRefs(
    Expression<bool> Function($$AlterSubsystemsTableFilterComposer f) f,
  ) {
    final $$AlterSubsystemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subsystemId,
      referencedTable: $db.alterSubsystems,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlterSubsystemsTableFilterComposer(
            $db: $db,
            $table: $db.alterSubsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubsystemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubsystemsTable> {
  $$SubsystemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get subsystemId => $composableBuilder(
    column: $table.subsystemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileText => $composableBuilder(
    column: $table.profileText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showOnMap => $composableBuilder(
    column: $table.showOnMap,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SystemTableTableOrderingComposer get systemId {
    final $$SystemTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableOrderingComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubsystemsTableOrderingComposer get parentSubsystemId {
    final $$SubsystemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentSubsystemId,
      referencedTable: $db.subsystems,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubsystemsTableOrderingComposer(
            $db: $db,
            $table: $db.subsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubsystemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubsystemsTable> {
  $$SubsystemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get subsystemId => $composableBuilder(
    column: $table.subsystemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<String> get profileText => $composableBuilder(
    column: $table.profileText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showOnMap =>
      $composableBuilder(column: $table.showOnMap, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SystemTableTableAnnotationComposer get systemId {
    final $$SystemTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableAnnotationComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubsystemsTableAnnotationComposer get parentSubsystemId {
    final $$SubsystemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentSubsystemId,
      referencedTable: $db.subsystems,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubsystemsTableAnnotationComposer(
            $db: $db,
            $table: $db.subsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> altersRefs<T extends Object>(
    Expression<T> Function($$AltersTableAnnotationComposer a) f,
  ) {
    final $$AltersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subsystemId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableAnnotationComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> alterSubsystemsRefs<T extends Object>(
    Expression<T> Function($$AlterSubsystemsTableAnnotationComposer a) f,
  ) {
    final $$AlterSubsystemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subsystemId,
      referencedTable: $db.alterSubsystems,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlterSubsystemsTableAnnotationComposer(
            $db: $db,
            $table: $db.alterSubsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubsystemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubsystemsTable,
          Subsystem,
          $$SubsystemsTableFilterComposer,
          $$SubsystemsTableOrderingComposer,
          $$SubsystemsTableAnnotationComposer,
          $$SubsystemsTableCreateCompanionBuilder,
          $$SubsystemsTableUpdateCompanionBuilder,
          (Subsystem, $$SubsystemsTableReferences),
          Subsystem,
          PrefetchHooks Function({
            bool systemId,
            bool parentSubsystemId,
            bool altersRefs,
            bool alterSubsystemsRefs,
          })
        > {
  $$SubsystemsTableTableManager(_$AppDatabase db, $SubsystemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubsystemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubsystemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubsystemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> subsystemId = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                Value<int?> parentSubsystemId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> colour = const Value.absent(),
                Value<String?> profileText = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<String?> bannerPath = const Value.absent(),
                Value<bool> showOnMap = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SubsystemsCompanion(
                subsystemId: subsystemId,
                systemId: systemId,
                parentSubsystemId: parentSubsystemId,
                name: name,
                description: description,
                colour: colour,
                profileText: profileText,
                avatarPath: avatarPath,
                bannerPath: bannerPath,
                showOnMap: showOnMap,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> subsystemId = const Value.absent(),
                required int systemId,
                Value<int?> parentSubsystemId = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String?> colour = const Value.absent(),
                Value<String?> profileText = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<String?> bannerPath = const Value.absent(),
                Value<bool> showOnMap = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SubsystemsCompanion.insert(
                subsystemId: subsystemId,
                systemId: systemId,
                parentSubsystemId: parentSubsystemId,
                name: name,
                description: description,
                colour: colour,
                profileText: profileText,
                avatarPath: avatarPath,
                bannerPath: bannerPath,
                showOnMap: showOnMap,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SubsystemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                systemId = false,
                parentSubsystemId = false,
                altersRefs = false,
                alterSubsystemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (altersRefs) db.alters,
                    if (alterSubsystemsRefs) db.alterSubsystems,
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
                        if (systemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.systemId,
                                    referencedTable: $$SubsystemsTableReferences
                                        ._systemIdTable(db),
                                    referencedColumn:
                                        $$SubsystemsTableReferences
                                            ._systemIdTable(db)
                                            .systemId,
                                  )
                                  as T;
                        }
                        if (parentSubsystemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.parentSubsystemId,
                                    referencedTable: $$SubsystemsTableReferences
                                        ._parentSubsystemIdTable(db),
                                    referencedColumn:
                                        $$SubsystemsTableReferences
                                            ._parentSubsystemIdTable(db)
                                            .subsystemId,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (altersRefs)
                        await $_getPrefetchedData<
                          Subsystem,
                          $SubsystemsTable,
                          Alter
                        >(
                          currentTable: table,
                          referencedTable: $$SubsystemsTableReferences
                              ._altersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubsystemsTableReferences(
                                db,
                                table,
                                p0,
                              ).altersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.subsystemId == item.subsystemId,
                              ),
                          typedResults: items,
                        ),
                      if (alterSubsystemsRefs)
                        await $_getPrefetchedData<
                          Subsystem,
                          $SubsystemsTable,
                          AlterSubsystem
                        >(
                          currentTable: table,
                          referencedTable: $$SubsystemsTableReferences
                              ._alterSubsystemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubsystemsTableReferences(
                                db,
                                table,
                                p0,
                              ).alterSubsystemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.subsystemId == item.subsystemId,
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

typedef $$SubsystemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubsystemsTable,
      Subsystem,
      $$SubsystemsTableFilterComposer,
      $$SubsystemsTableOrderingComposer,
      $$SubsystemsTableAnnotationComposer,
      $$SubsystemsTableCreateCompanionBuilder,
      $$SubsystemsTableUpdateCompanionBuilder,
      (Subsystem, $$SubsystemsTableReferences),
      Subsystem,
      PrefetchHooks Function({
        bool systemId,
        bool parentSubsystemId,
        bool altersRefs,
        bool alterSubsystemsRefs,
      })
    >;
typedef $$AltersTableCreateCompanionBuilder =
    AltersCompanion Function({
      Value<int> alterId,
      required int systemId,
      Value<int?> subsystemId,
      required String name,
      Value<String?> displayName,
      Value<String?> pronouns,
      Value<String?> description,
      Value<String?> avatarPath,
      Value<String?> avatarUrl,
      Value<String?> bannerPath,
      Value<String?> bannerUrl,
      Value<String?> colour,
      Value<bool> isArchived,
      Value<bool> isPinned,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$AltersTableUpdateCompanionBuilder =
    AltersCompanion Function({
      Value<int> alterId,
      Value<int> systemId,
      Value<int?> subsystemId,
      Value<String> name,
      Value<String?> displayName,
      Value<String?> pronouns,
      Value<String?> description,
      Value<String?> avatarPath,
      Value<String?> avatarUrl,
      Value<String?> bannerPath,
      Value<String?> bannerUrl,
      Value<String?> colour,
      Value<bool> isArchived,
      Value<bool> isPinned,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$AltersTableReferences
    extends BaseReferences<_$AppDatabase, $AltersTable, Alter> {
  $$AltersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SystemTableTable _systemIdTable(_$AppDatabase db) =>
      db.systemTable.createAlias(
        $_aliasNameGenerator(db.alters.systemId, db.systemTable.systemId),
      );

  $$SystemTableTableProcessedTableManager get systemId {
    final $_column = $_itemColumn<int>('system_id')!;

    final manager = $$SystemTableTableTableManager(
      $_db,
      $_db.systemTable,
    ).filter((f) => f.systemId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_systemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SubsystemsTable _subsystemIdTable(_$AppDatabase db) =>
      db.subsystems.createAlias(
        $_aliasNameGenerator(db.alters.subsystemId, db.subsystems.subsystemId),
      );

  $$SubsystemsTableProcessedTableManager? get subsystemId {
    final $_column = $_itemColumn<int>('subsystem_id');
    if ($_column == null) return null;
    final manager = $$SubsystemsTableTableManager(
      $_db,
      $_db.subsystems,
    ).filter((f) => f.subsystemId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subsystemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AlterTagsTable, List<AlterTag>>
  _alterTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.alterTags,
    aliasName: $_aliasNameGenerator(db.alters.alterId, db.alterTags.alterId),
  );

  $$AlterTagsTableProcessedTableManager get alterTagsRefs {
    final manager = $$AlterTagsTableTableManager($_db, $_db.alterTags).filter(
      (f) => f.alterId.alterId.sqlEquals($_itemColumn<int>('alter_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_alterTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlterSubsystemsTable, List<AlterSubsystem>>
  _alterSubsystemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.alterSubsystems,
    aliasName: $_aliasNameGenerator(
      db.alters.alterId,
      db.alterSubsystems.alterId,
    ),
  );

  $$AlterSubsystemsTableProcessedTableManager get alterSubsystemsRefs {
    final manager =
        $$AlterSubsystemsTableTableManager($_db, $_db.alterSubsystems).filter(
          (f) => f.alterId.alterId.sqlEquals($_itemColumn<int>('alter_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _alterSubsystemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FrontEntriesTable, List<FrontEntry>>
  _frontEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.frontEntries,
    aliasName: $_aliasNameGenerator(db.alters.alterId, db.frontEntries.alterId),
  );

  $$FrontEntriesTableProcessedTableManager get frontEntriesRefs {
    final manager = $$FrontEntriesTableTableManager($_db, $_db.frontEntries)
        .filter(
          (f) => f.alterId.alterId.sqlEquals($_itemColumn<int>('alter_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_frontEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$JournalEntriesTable, List<JournalEntry>>
  _journalEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.journalEntries,
    aliasName: $_aliasNameGenerator(
      db.alters.alterId,
      db.journalEntries.alterId,
    ),
  );

  $$JournalEntriesTableProcessedTableManager get journalEntriesRefs {
    final manager = $$JournalEntriesTableTableManager($_db, $_db.journalEntries)
        .filter(
          (f) => f.alterId.alterId.sqlEquals($_itemColumn<int>('alter_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_journalEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DirectRelationshipsTable,
    List<DirectRelationship>
  >
  _outgoingRelationshipsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.directRelationships,
        aliasName: $_aliasNameGenerator(
          db.alters.alterId,
          db.directRelationships.fromAlterId,
        ),
      );

  $$DirectRelationshipsTableProcessedTableManager get outgoingRelationships {
    final manager =
        $$DirectRelationshipsTableTableManager(
          $_db,
          $_db.directRelationships,
        ).filter(
          (f) =>
              f.fromAlterId.alterId.sqlEquals($_itemColumn<int>('alter_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _outgoingRelationshipsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DirectRelationshipsTable,
    List<DirectRelationship>
  >
  _incomingRelationshipsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.directRelationships,
        aliasName: $_aliasNameGenerator(
          db.alters.alterId,
          db.directRelationships.toAlterId,
        ),
      );

  $$DirectRelationshipsTableProcessedTableManager get incomingRelationships {
    final manager =
        $$DirectRelationshipsTableTableManager(
          $_db,
          $_db.directRelationships,
        ).filter(
          (f) => f.toAlterId.alterId.sqlEquals($_itemColumn<int>('alter_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _incomingRelationshipsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChatMessagesTable, List<ChatMessage>>
  _chatMessagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chatMessages,
    aliasName: $_aliasNameGenerator(db.alters.alterId, db.chatMessages.alterId),
  );

  $$ChatMessagesTableProcessedTableManager get chatMessagesRefs {
    final manager = $$ChatMessagesTableTableManager($_db, $_db.chatMessages)
        .filter(
          (f) => f.alterId.alterId.sqlEquals($_itemColumn<int>('alter_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_chatMessagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AltersTableFilterComposer
    extends Composer<_$AppDatabase, $AltersTable> {
  $$AltersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get alterId => $composableBuilder(
    column: $table.alterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pronouns => $composableBuilder(
    column: $table.pronouns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerUrl => $composableBuilder(
    column: $table.bannerUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SystemTableTableFilterComposer get systemId {
    final $$SystemTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableFilterComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubsystemsTableFilterComposer get subsystemId {
    final $$SubsystemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subsystemId,
      referencedTable: $db.subsystems,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubsystemsTableFilterComposer(
            $db: $db,
            $table: $db.subsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> alterTagsRefs(
    Expression<bool> Function($$AlterTagsTableFilterComposer f) f,
  ) {
    final $$AlterTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alterTags,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlterTagsTableFilterComposer(
            $db: $db,
            $table: $db.alterTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alterSubsystemsRefs(
    Expression<bool> Function($$AlterSubsystemsTableFilterComposer f) f,
  ) {
    final $$AlterSubsystemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alterSubsystems,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlterSubsystemsTableFilterComposer(
            $db: $db,
            $table: $db.alterSubsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> frontEntriesRefs(
    Expression<bool> Function($$FrontEntriesTableFilterComposer f) f,
  ) {
    final $$FrontEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.frontEntries,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FrontEntriesTableFilterComposer(
            $db: $db,
            $table: $db.frontEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> journalEntriesRefs(
    Expression<bool> Function($$JournalEntriesTableFilterComposer f) f,
  ) {
    final $$JournalEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.journalEntries,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalEntriesTableFilterComposer(
            $db: $db,
            $table: $db.journalEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outgoingRelationships(
    Expression<bool> Function($$DirectRelationshipsTableFilterComposer f) f,
  ) {
    final $$DirectRelationshipsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.directRelationships,
      getReferencedColumn: (t) => t.fromAlterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DirectRelationshipsTableFilterComposer(
            $db: $db,
            $table: $db.directRelationships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomingRelationships(
    Expression<bool> Function($$DirectRelationshipsTableFilterComposer f) f,
  ) {
    final $$DirectRelationshipsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.directRelationships,
      getReferencedColumn: (t) => t.toAlterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DirectRelationshipsTableFilterComposer(
            $db: $db,
            $table: $db.directRelationships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> chatMessagesRefs(
    Expression<bool> Function($$ChatMessagesTableFilterComposer f) f,
  ) {
    final $$ChatMessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.chatMessages,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatMessagesTableFilterComposer(
            $db: $db,
            $table: $db.chatMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AltersTableOrderingComposer
    extends Composer<_$AppDatabase, $AltersTable> {
  $$AltersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get alterId => $composableBuilder(
    column: $table.alterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pronouns => $composableBuilder(
    column: $table.pronouns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerUrl => $composableBuilder(
    column: $table.bannerUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SystemTableTableOrderingComposer get systemId {
    final $$SystemTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableOrderingComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubsystemsTableOrderingComposer get subsystemId {
    final $$SubsystemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subsystemId,
      referencedTable: $db.subsystems,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubsystemsTableOrderingComposer(
            $db: $db,
            $table: $db.subsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AltersTableAnnotationComposer
    extends Composer<_$AppDatabase, $AltersTable> {
  $$AltersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get alterId =>
      $composableBuilder(column: $table.alterId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pronouns =>
      $composableBuilder(column: $table.pronouns, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bannerUrl =>
      $composableBuilder(column: $table.bannerUrl, builder: (column) => column);

  GeneratedColumn<String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SystemTableTableAnnotationComposer get systemId {
    final $$SystemTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableAnnotationComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubsystemsTableAnnotationComposer get subsystemId {
    final $$SubsystemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subsystemId,
      referencedTable: $db.subsystems,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubsystemsTableAnnotationComposer(
            $db: $db,
            $table: $db.subsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> alterTagsRefs<T extends Object>(
    Expression<T> Function($$AlterTagsTableAnnotationComposer a) f,
  ) {
    final $$AlterTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alterTags,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlterTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.alterTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> alterSubsystemsRefs<T extends Object>(
    Expression<T> Function($$AlterSubsystemsTableAnnotationComposer a) f,
  ) {
    final $$AlterSubsystemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alterSubsystems,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlterSubsystemsTableAnnotationComposer(
            $db: $db,
            $table: $db.alterSubsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> frontEntriesRefs<T extends Object>(
    Expression<T> Function($$FrontEntriesTableAnnotationComposer a) f,
  ) {
    final $$FrontEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.frontEntries,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FrontEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.frontEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> journalEntriesRefs<T extends Object>(
    Expression<T> Function($$JournalEntriesTableAnnotationComposer a) f,
  ) {
    final $$JournalEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.journalEntries,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.journalEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outgoingRelationships<T extends Object>(
    Expression<T> Function($$DirectRelationshipsTableAnnotationComposer a) f,
  ) {
    final $$DirectRelationshipsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.alterId,
          referencedTable: $db.directRelationships,
          getReferencedColumn: (t) => t.fromAlterId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DirectRelationshipsTableAnnotationComposer(
                $db: $db,
                $table: $db.directRelationships,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> incomingRelationships<T extends Object>(
    Expression<T> Function($$DirectRelationshipsTableAnnotationComposer a) f,
  ) {
    final $$DirectRelationshipsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.alterId,
          referencedTable: $db.directRelationships,
          getReferencedColumn: (t) => t.toAlterId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DirectRelationshipsTableAnnotationComposer(
                $db: $db,
                $table: $db.directRelationships,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> chatMessagesRefs<T extends Object>(
    Expression<T> Function($$ChatMessagesTableAnnotationComposer a) f,
  ) {
    final $$ChatMessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.chatMessages,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatMessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.chatMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AltersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AltersTable,
          Alter,
          $$AltersTableFilterComposer,
          $$AltersTableOrderingComposer,
          $$AltersTableAnnotationComposer,
          $$AltersTableCreateCompanionBuilder,
          $$AltersTableUpdateCompanionBuilder,
          (Alter, $$AltersTableReferences),
          Alter,
          PrefetchHooks Function({
            bool systemId,
            bool subsystemId,
            bool alterTagsRefs,
            bool alterSubsystemsRefs,
            bool frontEntriesRefs,
            bool journalEntriesRefs,
            bool outgoingRelationships,
            bool incomingRelationships,
            bool chatMessagesRefs,
          })
        > {
  $$AltersTableTableManager(_$AppDatabase db, $AltersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AltersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AltersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AltersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> alterId = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                Value<int?> subsystemId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> pronouns = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> bannerPath = const Value.absent(),
                Value<String?> bannerUrl = const Value.absent(),
                Value<String?> colour = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AltersCompanion(
                alterId: alterId,
                systemId: systemId,
                subsystemId: subsystemId,
                name: name,
                displayName: displayName,
                pronouns: pronouns,
                description: description,
                avatarPath: avatarPath,
                avatarUrl: avatarUrl,
                bannerPath: bannerPath,
                bannerUrl: bannerUrl,
                colour: colour,
                isArchived: isArchived,
                isPinned: isPinned,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> alterId = const Value.absent(),
                required int systemId,
                Value<int?> subsystemId = const Value.absent(),
                required String name,
                Value<String?> displayName = const Value.absent(),
                Value<String?> pronouns = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> bannerPath = const Value.absent(),
                Value<String?> bannerUrl = const Value.absent(),
                Value<String?> colour = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AltersCompanion.insert(
                alterId: alterId,
                systemId: systemId,
                subsystemId: subsystemId,
                name: name,
                displayName: displayName,
                pronouns: pronouns,
                description: description,
                avatarPath: avatarPath,
                avatarUrl: avatarUrl,
                bannerPath: bannerPath,
                bannerUrl: bannerUrl,
                colour: colour,
                isArchived: isArchived,
                isPinned: isPinned,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$AltersTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                systemId = false,
                subsystemId = false,
                alterTagsRefs = false,
                alterSubsystemsRefs = false,
                frontEntriesRefs = false,
                journalEntriesRefs = false,
                outgoingRelationships = false,
                incomingRelationships = false,
                chatMessagesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (alterTagsRefs) db.alterTags,
                    if (alterSubsystemsRefs) db.alterSubsystems,
                    if (frontEntriesRefs) db.frontEntries,
                    if (journalEntriesRefs) db.journalEntries,
                    if (outgoingRelationships) db.directRelationships,
                    if (incomingRelationships) db.directRelationships,
                    if (chatMessagesRefs) db.chatMessages,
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
                        if (systemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.systemId,
                                    referencedTable: $$AltersTableReferences
                                        ._systemIdTable(db),
                                    referencedColumn: $$AltersTableReferences
                                        ._systemIdTable(db)
                                        .systemId,
                                  )
                                  as T;
                        }
                        if (subsystemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.subsystemId,
                                    referencedTable: $$AltersTableReferences
                                        ._subsystemIdTable(db),
                                    referencedColumn: $$AltersTableReferences
                                        ._subsystemIdTable(db)
                                        .subsystemId,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (alterTagsRefs)
                        await $_getPrefetchedData<
                          Alter,
                          $AltersTable,
                          AlterTag
                        >(
                          currentTable: table,
                          referencedTable: $$AltersTableReferences
                              ._alterTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AltersTableReferences(
                                db,
                                table,
                                p0,
                              ).alterTagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.alterId == item.alterId,
                              ),
                          typedResults: items,
                        ),
                      if (alterSubsystemsRefs)
                        await $_getPrefetchedData<
                          Alter,
                          $AltersTable,
                          AlterSubsystem
                        >(
                          currentTable: table,
                          referencedTable: $$AltersTableReferences
                              ._alterSubsystemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AltersTableReferences(
                                db,
                                table,
                                p0,
                              ).alterSubsystemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.alterId == item.alterId,
                              ),
                          typedResults: items,
                        ),
                      if (frontEntriesRefs)
                        await $_getPrefetchedData<
                          Alter,
                          $AltersTable,
                          FrontEntry
                        >(
                          currentTable: table,
                          referencedTable: $$AltersTableReferences
                              ._frontEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AltersTableReferences(
                                db,
                                table,
                                p0,
                              ).frontEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.alterId == item.alterId,
                              ),
                          typedResults: items,
                        ),
                      if (journalEntriesRefs)
                        await $_getPrefetchedData<
                          Alter,
                          $AltersTable,
                          JournalEntry
                        >(
                          currentTable: table,
                          referencedTable: $$AltersTableReferences
                              ._journalEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AltersTableReferences(
                                db,
                                table,
                                p0,
                              ).journalEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.alterId == item.alterId,
                              ),
                          typedResults: items,
                        ),
                      if (outgoingRelationships)
                        await $_getPrefetchedData<
                          Alter,
                          $AltersTable,
                          DirectRelationship
                        >(
                          currentTable: table,
                          referencedTable: $$AltersTableReferences
                              ._outgoingRelationshipsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AltersTableReferences(
                                db,
                                table,
                                p0,
                              ).outgoingRelationships,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.fromAlterId == item.alterId,
                              ),
                          typedResults: items,
                        ),
                      if (incomingRelationships)
                        await $_getPrefetchedData<
                          Alter,
                          $AltersTable,
                          DirectRelationship
                        >(
                          currentTable: table,
                          referencedTable: $$AltersTableReferences
                              ._incomingRelationshipsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AltersTableReferences(
                                db,
                                table,
                                p0,
                              ).incomingRelationships,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.toAlterId == item.alterId,
                              ),
                          typedResults: items,
                        ),
                      if (chatMessagesRefs)
                        await $_getPrefetchedData<
                          Alter,
                          $AltersTable,
                          ChatMessage
                        >(
                          currentTable: table,
                          referencedTable: $$AltersTableReferences
                              ._chatMessagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AltersTableReferences(
                                db,
                                table,
                                p0,
                              ).chatMessagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.alterId == item.alterId,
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

typedef $$AltersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AltersTable,
      Alter,
      $$AltersTableFilterComposer,
      $$AltersTableOrderingComposer,
      $$AltersTableAnnotationComposer,
      $$AltersTableCreateCompanionBuilder,
      $$AltersTableUpdateCompanionBuilder,
      (Alter, $$AltersTableReferences),
      Alter,
      PrefetchHooks Function({
        bool systemId,
        bool subsystemId,
        bool alterTagsRefs,
        bool alterSubsystemsRefs,
        bool frontEntriesRefs,
        bool journalEntriesRefs,
        bool outgoingRelationships,
        bool incomingRelationships,
        bool chatMessagesRefs,
      })
    >;
typedef $$TagsTableCreateCompanionBuilder =
    TagsCompanion Function({
      Value<int> tagId,
      required int systemId,
      required String name,
      Value<String?> colour,
    });
typedef $$TagsTableUpdateCompanionBuilder =
    TagsCompanion Function({
      Value<int> tagId,
      Value<int> systemId,
      Value<String> name,
      Value<String?> colour,
    });

final class $$TagsTableReferences
    extends BaseReferences<_$AppDatabase, $TagsTable, Tag> {
  $$TagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SystemTableTable _systemIdTable(_$AppDatabase db) =>
      db.systemTable.createAlias(
        $_aliasNameGenerator(db.tags.systemId, db.systemTable.systemId),
      );

  $$SystemTableTableProcessedTableManager get systemId {
    final $_column = $_itemColumn<int>('system_id')!;

    final manager = $$SystemTableTableTableManager(
      $_db,
      $_db.systemTable,
    ).filter((f) => f.systemId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_systemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AlterTagsTable, List<AlterTag>>
  _alterTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.alterTags,
    aliasName: $_aliasNameGenerator(db.tags.tagId, db.alterTags.tagId),
  );

  $$AlterTagsTableProcessedTableManager get alterTagsRefs {
    final manager = $$AlterTagsTableTableManager(
      $_db,
      $_db.alterTags,
    ).filter((f) => f.tagId.tagId.sqlEquals($_itemColumn<int>('tag_id')!));

    final cache = $_typedResult.readTableOrNull(_alterTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$JournalTagsTable, List<JournalTag>>
  _journalTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.journalTags,
    aliasName: $_aliasNameGenerator(db.tags.tagId, db.journalTags.tagId),
  );

  $$JournalTagsTableProcessedTableManager get journalTagsRefs {
    final manager = $$JournalTagsTableTableManager(
      $_db,
      $_db.journalTags,
    ).filter((f) => f.tagId.tagId.sqlEquals($_itemColumn<int>('tag_id')!));

    final cache = $_typedResult.readTableOrNull(_journalTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  $$SystemTableTableFilterComposer get systemId {
    final $$SystemTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableFilterComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> alterTagsRefs(
    Expression<bool> Function($$AlterTagsTableFilterComposer f) f,
  ) {
    final $$AlterTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.alterTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlterTagsTableFilterComposer(
            $db: $db,
            $table: $db.alterTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> journalTagsRefs(
    Expression<bool> Function($$JournalTagsTableFilterComposer f) f,
  ) {
    final $$JournalTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.journalTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalTagsTableFilterComposer(
            $db: $db,
            $table: $db.journalTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  $$SystemTableTableOrderingComposer get systemId {
    final $$SystemTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableOrderingComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  $$SystemTableTableAnnotationComposer get systemId {
    final $$SystemTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableAnnotationComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> alterTagsRefs<T extends Object>(
    Expression<T> Function($$AlterTagsTableAnnotationComposer a) f,
  ) {
    final $$AlterTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.alterTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlterTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.alterTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> journalTagsRefs<T extends Object>(
    Expression<T> Function($$JournalTagsTableAnnotationComposer a) f,
  ) {
    final $$JournalTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.journalTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.journalTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, $$TagsTableReferences),
          Tag,
          PrefetchHooks Function({
            bool systemId,
            bool alterTagsRefs,
            bool journalTagsRefs,
          })
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> tagId = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> colour = const Value.absent(),
              }) => TagsCompanion(
                tagId: tagId,
                systemId: systemId,
                name: name,
                colour: colour,
              ),
          createCompanionCallback:
              ({
                Value<int> tagId = const Value.absent(),
                required int systemId,
                required String name,
                Value<String?> colour = const Value.absent(),
              }) => TagsCompanion.insert(
                tagId: tagId,
                systemId: systemId,
                name: name,
                colour: colour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$TagsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                systemId = false,
                alterTagsRefs = false,
                journalTagsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (alterTagsRefs) db.alterTags,
                    if (journalTagsRefs) db.journalTags,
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
                        if (systemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.systemId,
                                    referencedTable: $$TagsTableReferences
                                        ._systemIdTable(db),
                                    referencedColumn: $$TagsTableReferences
                                        ._systemIdTable(db)
                                        .systemId,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (alterTagsRefs)
                        await $_getPrefetchedData<Tag, $TagsTable, AlterTag>(
                          currentTable: table,
                          referencedTable: $$TagsTableReferences
                              ._alterTagsRefsTable(db),
                          managerFromTypedResult: (p0) => $$TagsTableReferences(
                            db,
                            table,
                            p0,
                          ).alterTagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.tagId == item.tagId,
                              ),
                          typedResults: items,
                        ),
                      if (journalTagsRefs)
                        await $_getPrefetchedData<Tag, $TagsTable, JournalTag>(
                          currentTable: table,
                          referencedTable: $$TagsTableReferences
                              ._journalTagsRefsTable(db),
                          managerFromTypedResult: (p0) => $$TagsTableReferences(
                            db,
                            table,
                            p0,
                          ).journalTagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.tagId == item.tagId,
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

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, $$TagsTableReferences),
      Tag,
      PrefetchHooks Function({
        bool systemId,
        bool alterTagsRefs,
        bool journalTagsRefs,
      })
    >;
typedef $$AlterTagsTableCreateCompanionBuilder =
    AlterTagsCompanion Function({
      required int alterId,
      required int tagId,
      Value<int> rowid,
    });
typedef $$AlterTagsTableUpdateCompanionBuilder =
    AlterTagsCompanion Function({
      Value<int> alterId,
      Value<int> tagId,
      Value<int> rowid,
    });

final class $$AlterTagsTableReferences
    extends BaseReferences<_$AppDatabase, $AlterTagsTable, AlterTag> {
  $$AlterTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AltersTable _alterIdTable(_$AppDatabase db) => db.alters.createAlias(
    $_aliasNameGenerator(db.alterTags.alterId, db.alters.alterId),
  );

  $$AltersTableProcessedTableManager get alterId {
    final $_column = $_itemColumn<int>('alter_id')!;

    final manager = $$AltersTableTableManager(
      $_db,
      $_db.alters,
    ).filter((f) => f.alterId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_alterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagsTable _tagIdTable(_$AppDatabase db) => db.tags.createAlias(
    $_aliasNameGenerator(db.alterTags.tagId, db.tags.tagId),
  );

  $$TagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.tagId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlterTagsTableFilterComposer
    extends Composer<_$AppDatabase, $AlterTagsTable> {
  $$AlterTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AltersTableFilterComposer get alterId {
    final $$AltersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableFilterComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlterTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlterTagsTable> {
  $$AlterTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AltersTableOrderingComposer get alterId {
    final $$AltersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableOrderingComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlterTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlterTagsTable> {
  $$AlterTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AltersTableAnnotationComposer get alterId {
    final $$AltersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableAnnotationComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlterTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlterTagsTable,
          AlterTag,
          $$AlterTagsTableFilterComposer,
          $$AlterTagsTableOrderingComposer,
          $$AlterTagsTableAnnotationComposer,
          $$AlterTagsTableCreateCompanionBuilder,
          $$AlterTagsTableUpdateCompanionBuilder,
          (AlterTag, $$AlterTagsTableReferences),
          AlterTag,
          PrefetchHooks Function({bool alterId, bool tagId})
        > {
  $$AlterTagsTableTableManager(_$AppDatabase db, $AlterTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlterTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlterTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlterTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> alterId = const Value.absent(),
                Value<int> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlterTagsCompanion(
                alterId: alterId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int alterId,
                required int tagId,
                Value<int> rowid = const Value.absent(),
              }) => AlterTagsCompanion.insert(
                alterId: alterId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AlterTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({alterId = false, tagId = false}) {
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
                    if (alterId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.alterId,
                                referencedTable: $$AlterTagsTableReferences
                                    ._alterIdTable(db),
                                referencedColumn: $$AlterTagsTableReferences
                                    ._alterIdTable(db)
                                    .alterId,
                              )
                              as T;
                    }
                    if (tagId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagId,
                                referencedTable: $$AlterTagsTableReferences
                                    ._tagIdTable(db),
                                referencedColumn: $$AlterTagsTableReferences
                                    ._tagIdTable(db)
                                    .tagId,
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

typedef $$AlterTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlterTagsTable,
      AlterTag,
      $$AlterTagsTableFilterComposer,
      $$AlterTagsTableOrderingComposer,
      $$AlterTagsTableAnnotationComposer,
      $$AlterTagsTableCreateCompanionBuilder,
      $$AlterTagsTableUpdateCompanionBuilder,
      (AlterTag, $$AlterTagsTableReferences),
      AlterTag,
      PrefetchHooks Function({bool alterId, bool tagId})
    >;
typedef $$AlterSubsystemsTableCreateCompanionBuilder =
    AlterSubsystemsCompanion Function({
      required int alterId,
      required int subsystemId,
      Value<int> rowid,
    });
typedef $$AlterSubsystemsTableUpdateCompanionBuilder =
    AlterSubsystemsCompanion Function({
      Value<int> alterId,
      Value<int> subsystemId,
      Value<int> rowid,
    });

final class $$AlterSubsystemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $AlterSubsystemsTable, AlterSubsystem> {
  $$AlterSubsystemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AltersTable _alterIdTable(_$AppDatabase db) => db.alters.createAlias(
    $_aliasNameGenerator(db.alterSubsystems.alterId, db.alters.alterId),
  );

  $$AltersTableProcessedTableManager get alterId {
    final $_column = $_itemColumn<int>('alter_id')!;

    final manager = $$AltersTableTableManager(
      $_db,
      $_db.alters,
    ).filter((f) => f.alterId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_alterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SubsystemsTable _subsystemIdTable(_$AppDatabase db) =>
      db.subsystems.createAlias(
        $_aliasNameGenerator(
          db.alterSubsystems.subsystemId,
          db.subsystems.subsystemId,
        ),
      );

  $$SubsystemsTableProcessedTableManager get subsystemId {
    final $_column = $_itemColumn<int>('subsystem_id')!;

    final manager = $$SubsystemsTableTableManager(
      $_db,
      $_db.subsystems,
    ).filter((f) => f.subsystemId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subsystemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlterSubsystemsTableFilterComposer
    extends Composer<_$AppDatabase, $AlterSubsystemsTable> {
  $$AlterSubsystemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AltersTableFilterComposer get alterId {
    final $$AltersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableFilterComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubsystemsTableFilterComposer get subsystemId {
    final $$SubsystemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subsystemId,
      referencedTable: $db.subsystems,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubsystemsTableFilterComposer(
            $db: $db,
            $table: $db.subsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlterSubsystemsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlterSubsystemsTable> {
  $$AlterSubsystemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AltersTableOrderingComposer get alterId {
    final $$AltersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableOrderingComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubsystemsTableOrderingComposer get subsystemId {
    final $$SubsystemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subsystemId,
      referencedTable: $db.subsystems,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubsystemsTableOrderingComposer(
            $db: $db,
            $table: $db.subsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlterSubsystemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlterSubsystemsTable> {
  $$AlterSubsystemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AltersTableAnnotationComposer get alterId {
    final $$AltersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableAnnotationComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubsystemsTableAnnotationComposer get subsystemId {
    final $$SubsystemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subsystemId,
      referencedTable: $db.subsystems,
      getReferencedColumn: (t) => t.subsystemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubsystemsTableAnnotationComposer(
            $db: $db,
            $table: $db.subsystems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlterSubsystemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlterSubsystemsTable,
          AlterSubsystem,
          $$AlterSubsystemsTableFilterComposer,
          $$AlterSubsystemsTableOrderingComposer,
          $$AlterSubsystemsTableAnnotationComposer,
          $$AlterSubsystemsTableCreateCompanionBuilder,
          $$AlterSubsystemsTableUpdateCompanionBuilder,
          (AlterSubsystem, $$AlterSubsystemsTableReferences),
          AlterSubsystem,
          PrefetchHooks Function({bool alterId, bool subsystemId})
        > {
  $$AlterSubsystemsTableTableManager(
    _$AppDatabase db,
    $AlterSubsystemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlterSubsystemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlterSubsystemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlterSubsystemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> alterId = const Value.absent(),
                Value<int> subsystemId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlterSubsystemsCompanion(
                alterId: alterId,
                subsystemId: subsystemId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int alterId,
                required int subsystemId,
                Value<int> rowid = const Value.absent(),
              }) => AlterSubsystemsCompanion.insert(
                alterId: alterId,
                subsystemId: subsystemId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AlterSubsystemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({alterId = false, subsystemId = false}) {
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
                    if (alterId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.alterId,
                                referencedTable:
                                    $$AlterSubsystemsTableReferences
                                        ._alterIdTable(db),
                                referencedColumn:
                                    $$AlterSubsystemsTableReferences
                                        ._alterIdTable(db)
                                        .alterId,
                              )
                              as T;
                    }
                    if (subsystemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.subsystemId,
                                referencedTable:
                                    $$AlterSubsystemsTableReferences
                                        ._subsystemIdTable(db),
                                referencedColumn:
                                    $$AlterSubsystemsTableReferences
                                        ._subsystemIdTable(db)
                                        .subsystemId,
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

typedef $$AlterSubsystemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlterSubsystemsTable,
      AlterSubsystem,
      $$AlterSubsystemsTableFilterComposer,
      $$AlterSubsystemsTableOrderingComposer,
      $$AlterSubsystemsTableAnnotationComposer,
      $$AlterSubsystemsTableCreateCompanionBuilder,
      $$AlterSubsystemsTableUpdateCompanionBuilder,
      (AlterSubsystem, $$AlterSubsystemsTableReferences),
      AlterSubsystem,
      PrefetchHooks Function({bool alterId, bool subsystemId})
    >;
typedef $$FrontEntriesTableCreateCompanionBuilder =
    FrontEntriesCompanion Function({
      Value<int> entryId,
      required int systemId,
      required int alterId,
      required DateTime startTime,
      Value<DateTime?> endTime,
      Value<bool> isMainFronter,
      Value<String?> status,
      Value<String?> notes,
      Value<int?> mood,
      Value<int?> energy,
    });
typedef $$FrontEntriesTableUpdateCompanionBuilder =
    FrontEntriesCompanion Function({
      Value<int> entryId,
      Value<int> systemId,
      Value<int> alterId,
      Value<DateTime> startTime,
      Value<DateTime?> endTime,
      Value<bool> isMainFronter,
      Value<String?> status,
      Value<String?> notes,
      Value<int?> mood,
      Value<int?> energy,
    });

final class $$FrontEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $FrontEntriesTable, FrontEntry> {
  $$FrontEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SystemTableTable _systemIdTable(_$AppDatabase db) =>
      db.systemTable.createAlias(
        $_aliasNameGenerator(db.frontEntries.systemId, db.systemTable.systemId),
      );

  $$SystemTableTableProcessedTableManager get systemId {
    final $_column = $_itemColumn<int>('system_id')!;

    final manager = $$SystemTableTableTableManager(
      $_db,
      $_db.systemTable,
    ).filter((f) => f.systemId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_systemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AltersTable _alterIdTable(_$AppDatabase db) => db.alters.createAlias(
    $_aliasNameGenerator(db.frontEntries.alterId, db.alters.alterId),
  );

  $$AltersTableProcessedTableManager get alterId {
    final $_column = $_itemColumn<int>('alter_id')!;

    final manager = $$AltersTableTableManager(
      $_db,
      $_db.alters,
    ).filter((f) => f.alterId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_alterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$FrontChangesTable, List<FrontChange>>
  _frontChangesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.frontChanges,
    aliasName: $_aliasNameGenerator(
      db.frontEntries.entryId,
      db.frontChanges.entryId,
    ),
  );

  $$FrontChangesTableProcessedTableManager get frontChangesRefs {
    final manager = $$FrontChangesTableTableManager($_db, $_db.frontChanges)
        .filter(
          (f) => f.entryId.entryId.sqlEquals($_itemColumn<int>('entry_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_frontChangesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FrontEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FrontEntriesTable> {
  $$FrontEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMainFronter => $composableBuilder(
    column: $table.isMainFronter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnFilters(column),
  );

  $$SystemTableTableFilterComposer get systemId {
    final $$SystemTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableFilterComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableFilterComposer get alterId {
    final $$AltersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableFilterComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> frontChangesRefs(
    Expression<bool> Function($$FrontChangesTableFilterComposer f) f,
  ) {
    final $$FrontChangesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.frontChanges,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FrontChangesTableFilterComposer(
            $db: $db,
            $table: $db.frontChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FrontEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FrontEntriesTable> {
  $$FrontEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMainFronter => $composableBuilder(
    column: $table.isMainFronter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnOrderings(column),
  );

  $$SystemTableTableOrderingComposer get systemId {
    final $$SystemTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableOrderingComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableOrderingComposer get alterId {
    final $$AltersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableOrderingComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FrontEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FrontEntriesTable> {
  $$FrontEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<bool> get isMainFronter => $composableBuilder(
    column: $table.isMainFronter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<int> get energy =>
      $composableBuilder(column: $table.energy, builder: (column) => column);

  $$SystemTableTableAnnotationComposer get systemId {
    final $$SystemTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableAnnotationComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableAnnotationComposer get alterId {
    final $$AltersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableAnnotationComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> frontChangesRefs<T extends Object>(
    Expression<T> Function($$FrontChangesTableAnnotationComposer a) f,
  ) {
    final $$FrontChangesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.frontChanges,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FrontChangesTableAnnotationComposer(
            $db: $db,
            $table: $db.frontChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FrontEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FrontEntriesTable,
          FrontEntry,
          $$FrontEntriesTableFilterComposer,
          $$FrontEntriesTableOrderingComposer,
          $$FrontEntriesTableAnnotationComposer,
          $$FrontEntriesTableCreateCompanionBuilder,
          $$FrontEntriesTableUpdateCompanionBuilder,
          (FrontEntry, $$FrontEntriesTableReferences),
          FrontEntry,
          PrefetchHooks Function({
            bool systemId,
            bool alterId,
            bool frontChangesRefs,
          })
        > {
  $$FrontEntriesTableTableManager(_$AppDatabase db, $FrontEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FrontEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FrontEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FrontEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> entryId = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                Value<int> alterId = const Value.absent(),
                Value<DateTime> startTime = const Value.absent(),
                Value<DateTime?> endTime = const Value.absent(),
                Value<bool> isMainFronter = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<int?> energy = const Value.absent(),
              }) => FrontEntriesCompanion(
                entryId: entryId,
                systemId: systemId,
                alterId: alterId,
                startTime: startTime,
                endTime: endTime,
                isMainFronter: isMainFronter,
                status: status,
                notes: notes,
                mood: mood,
                energy: energy,
              ),
          createCompanionCallback:
              ({
                Value<int> entryId = const Value.absent(),
                required int systemId,
                required int alterId,
                required DateTime startTime,
                Value<DateTime?> endTime = const Value.absent(),
                Value<bool> isMainFronter = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<int?> energy = const Value.absent(),
              }) => FrontEntriesCompanion.insert(
                entryId: entryId,
                systemId: systemId,
                alterId: alterId,
                startTime: startTime,
                endTime: endTime,
                isMainFronter: isMainFronter,
                status: status,
                notes: notes,
                mood: mood,
                energy: energy,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FrontEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({systemId = false, alterId = false, frontChangesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (frontChangesRefs) db.frontChanges,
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
                        if (systemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.systemId,
                                    referencedTable:
                                        $$FrontEntriesTableReferences
                                            ._systemIdTable(db),
                                    referencedColumn:
                                        $$FrontEntriesTableReferences
                                            ._systemIdTable(db)
                                            .systemId,
                                  )
                                  as T;
                        }
                        if (alterId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.alterId,
                                    referencedTable:
                                        $$FrontEntriesTableReferences
                                            ._alterIdTable(db),
                                    referencedColumn:
                                        $$FrontEntriesTableReferences
                                            ._alterIdTable(db)
                                            .alterId,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (frontChangesRefs)
                        await $_getPrefetchedData<
                          FrontEntry,
                          $FrontEntriesTable,
                          FrontChange
                        >(
                          currentTable: table,
                          referencedTable: $$FrontEntriesTableReferences
                              ._frontChangesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FrontEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).frontChangesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.entryId == item.entryId,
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

typedef $$FrontEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FrontEntriesTable,
      FrontEntry,
      $$FrontEntriesTableFilterComposer,
      $$FrontEntriesTableOrderingComposer,
      $$FrontEntriesTableAnnotationComposer,
      $$FrontEntriesTableCreateCompanionBuilder,
      $$FrontEntriesTableUpdateCompanionBuilder,
      (FrontEntry, $$FrontEntriesTableReferences),
      FrontEntry,
      PrefetchHooks Function({
        bool systemId,
        bool alterId,
        bool frontChangesRefs,
      })
    >;
typedef $$JournalEntriesTableCreateCompanionBuilder =
    JournalEntriesCompanion Function({
      Value<bool> isPinned,
      Value<int> journalId,
      required int systemId,
      Value<int?> alterId,
      Value<String?> title,
      required Uint8List content,
      Value<Uint8List?> contentIv,
      Value<bool> isPrivate,
      Value<bool> isSystemJournal,
      Value<String?> contentWarning,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$JournalEntriesTableUpdateCompanionBuilder =
    JournalEntriesCompanion Function({
      Value<bool> isPinned,
      Value<int> journalId,
      Value<int> systemId,
      Value<int?> alterId,
      Value<String?> title,
      Value<Uint8List> content,
      Value<Uint8List?> contentIv,
      Value<bool> isPrivate,
      Value<bool> isSystemJournal,
      Value<String?> contentWarning,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$JournalEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $JournalEntriesTable, JournalEntry> {
  $$JournalEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SystemTableTable _systemIdTable(_$AppDatabase db) =>
      db.systemTable.createAlias(
        $_aliasNameGenerator(
          db.journalEntries.systemId,
          db.systemTable.systemId,
        ),
      );

  $$SystemTableTableProcessedTableManager get systemId {
    final $_column = $_itemColumn<int>('system_id')!;

    final manager = $$SystemTableTableTableManager(
      $_db,
      $_db.systemTable,
    ).filter((f) => f.systemId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_systemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AltersTable _alterIdTable(_$AppDatabase db) => db.alters.createAlias(
    $_aliasNameGenerator(db.journalEntries.alterId, db.alters.alterId),
  );

  $$AltersTableProcessedTableManager? get alterId {
    final $_column = $_itemColumn<int>('alter_id');
    if ($_column == null) return null;
    final manager = $$AltersTableTableManager(
      $_db,
      $_db.alters,
    ).filter((f) => f.alterId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_alterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$JournalTagsTable, List<JournalTag>>
  _journalTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.journalTags,
    aliasName: $_aliasNameGenerator(
      db.journalEntries.journalId,
      db.journalTags.journalId,
    ),
  );

  $$JournalTagsTableProcessedTableManager get journalTagsRefs {
    final manager = $$JournalTagsTableTableManager($_db, $_db.journalTags)
        .filter(
          (f) =>
              f.journalId.journalId.sqlEquals($_itemColumn<int>('journal_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_journalTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$JournalEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get journalId => $composableBuilder(
    column: $table.journalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get contentIv => $composableBuilder(
    column: $table.contentIv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSystemJournal => $composableBuilder(
    column: $table.isSystemJournal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentWarning => $composableBuilder(
    column: $table.contentWarning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SystemTableTableFilterComposer get systemId {
    final $$SystemTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableFilterComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableFilterComposer get alterId {
    final $$AltersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableFilterComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> journalTagsRefs(
    Expression<bool> Function($$JournalTagsTableFilterComposer f) f,
  ) {
    final $$JournalTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journalId,
      referencedTable: $db.journalTags,
      getReferencedColumn: (t) => t.journalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalTagsTableFilterComposer(
            $db: $db,
            $table: $db.journalTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JournalEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get journalId => $composableBuilder(
    column: $table.journalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get contentIv => $composableBuilder(
    column: $table.contentIv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSystemJournal => $composableBuilder(
    column: $table.isSystemJournal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentWarning => $composableBuilder(
    column: $table.contentWarning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SystemTableTableOrderingComposer get systemId {
    final $$SystemTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableOrderingComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableOrderingComposer get alterId {
    final $$AltersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableOrderingComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JournalEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<int> get journalId =>
      $composableBuilder(column: $table.journalId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<Uint8List> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<Uint8List> get contentIv =>
      $composableBuilder(column: $table.contentIv, builder: (column) => column);

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<bool> get isSystemJournal => $composableBuilder(
    column: $table.isSystemJournal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentWarning => $composableBuilder(
    column: $table.contentWarning,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SystemTableTableAnnotationComposer get systemId {
    final $$SystemTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableAnnotationComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableAnnotationComposer get alterId {
    final $$AltersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableAnnotationComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> journalTagsRefs<T extends Object>(
    Expression<T> Function($$JournalTagsTableAnnotationComposer a) f,
  ) {
    final $$JournalTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journalId,
      referencedTable: $db.journalTags,
      getReferencedColumn: (t) => t.journalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.journalTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JournalEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalEntriesTable,
          JournalEntry,
          $$JournalEntriesTableFilterComposer,
          $$JournalEntriesTableOrderingComposer,
          $$JournalEntriesTableAnnotationComposer,
          $$JournalEntriesTableCreateCompanionBuilder,
          $$JournalEntriesTableUpdateCompanionBuilder,
          (JournalEntry, $$JournalEntriesTableReferences),
          JournalEntry,
          PrefetchHooks Function({
            bool systemId,
            bool alterId,
            bool journalTagsRefs,
          })
        > {
  $$JournalEntriesTableTableManager(
    _$AppDatabase db,
    $JournalEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> isPinned = const Value.absent(),
                Value<int> journalId = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                Value<int?> alterId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<Uint8List> content = const Value.absent(),
                Value<Uint8List?> contentIv = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<bool> isSystemJournal = const Value.absent(),
                Value<String?> contentWarning = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => JournalEntriesCompanion(
                isPinned: isPinned,
                journalId: journalId,
                systemId: systemId,
                alterId: alterId,
                title: title,
                content: content,
                contentIv: contentIv,
                isPrivate: isPrivate,
                isSystemJournal: isSystemJournal,
                contentWarning: contentWarning,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<bool> isPinned = const Value.absent(),
                Value<int> journalId = const Value.absent(),
                required int systemId,
                Value<int?> alterId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                required Uint8List content,
                Value<Uint8List?> contentIv = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<bool> isSystemJournal = const Value.absent(),
                Value<String?> contentWarning = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => JournalEntriesCompanion.insert(
                isPinned: isPinned,
                journalId: journalId,
                systemId: systemId,
                alterId: alterId,
                title: title,
                content: content,
                contentIv: contentIv,
                isPrivate: isPrivate,
                isSystemJournal: isSystemJournal,
                contentWarning: contentWarning,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$JournalEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({systemId = false, alterId = false, journalTagsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (journalTagsRefs) db.journalTags,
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
                        if (systemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.systemId,
                                    referencedTable:
                                        $$JournalEntriesTableReferences
                                            ._systemIdTable(db),
                                    referencedColumn:
                                        $$JournalEntriesTableReferences
                                            ._systemIdTable(db)
                                            .systemId,
                                  )
                                  as T;
                        }
                        if (alterId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.alterId,
                                    referencedTable:
                                        $$JournalEntriesTableReferences
                                            ._alterIdTable(db),
                                    referencedColumn:
                                        $$JournalEntriesTableReferences
                                            ._alterIdTable(db)
                                            .alterId,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (journalTagsRefs)
                        await $_getPrefetchedData<
                          JournalEntry,
                          $JournalEntriesTable,
                          JournalTag
                        >(
                          currentTable: table,
                          referencedTable: $$JournalEntriesTableReferences
                              ._journalTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$JournalEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).journalTagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.journalId == item.journalId,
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

typedef $$JournalEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalEntriesTable,
      JournalEntry,
      $$JournalEntriesTableFilterComposer,
      $$JournalEntriesTableOrderingComposer,
      $$JournalEntriesTableAnnotationComposer,
      $$JournalEntriesTableCreateCompanionBuilder,
      $$JournalEntriesTableUpdateCompanionBuilder,
      (JournalEntry, $$JournalEntriesTableReferences),
      JournalEntry,
      PrefetchHooks Function({
        bool systemId,
        bool alterId,
        bool journalTagsRefs,
      })
    >;
typedef $$CustomFieldsTableCreateCompanionBuilder =
    CustomFieldsCompanion Function({
      Value<int> fieldId,
      required int alterId,
      required String fieldName,
      Value<String?> fieldValue,
      Value<String> fieldType,
      Value<bool> isPrivate,
      Value<int> sortOrder,
    });
typedef $$CustomFieldsTableUpdateCompanionBuilder =
    CustomFieldsCompanion Function({
      Value<int> fieldId,
      Value<int> alterId,
      Value<String> fieldName,
      Value<String?> fieldValue,
      Value<String> fieldType,
      Value<bool> isPrivate,
      Value<int> sortOrder,
    });

class $$CustomFieldsTableFilterComposer
    extends Composer<_$AppDatabase, $CustomFieldsTable> {
  $$CustomFieldsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get fieldId => $composableBuilder(
    column: $table.fieldId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get alterId => $composableBuilder(
    column: $table.alterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldValue => $composableBuilder(
    column: $table.fieldValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldType => $composableBuilder(
    column: $table.fieldType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomFieldsTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomFieldsTable> {
  $$CustomFieldsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get fieldId => $composableBuilder(
    column: $table.fieldId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get alterId => $composableBuilder(
    column: $table.alterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldValue => $composableBuilder(
    column: $table.fieldValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldType => $composableBuilder(
    column: $table.fieldType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomFieldsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomFieldsTable> {
  $$CustomFieldsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get fieldId =>
      $composableBuilder(column: $table.fieldId, builder: (column) => column);

  GeneratedColumn<int> get alterId =>
      $composableBuilder(column: $table.alterId, builder: (column) => column);

  GeneratedColumn<String> get fieldName =>
      $composableBuilder(column: $table.fieldName, builder: (column) => column);

  GeneratedColumn<String> get fieldValue => $composableBuilder(
    column: $table.fieldValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fieldType =>
      $composableBuilder(column: $table.fieldType, builder: (column) => column);

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$CustomFieldsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomFieldsTable,
          CustomField,
          $$CustomFieldsTableFilterComposer,
          $$CustomFieldsTableOrderingComposer,
          $$CustomFieldsTableAnnotationComposer,
          $$CustomFieldsTableCreateCompanionBuilder,
          $$CustomFieldsTableUpdateCompanionBuilder,
          (
            CustomField,
            BaseReferences<_$AppDatabase, $CustomFieldsTable, CustomField>,
          ),
          CustomField,
          PrefetchHooks Function()
        > {
  $$CustomFieldsTableTableManager(_$AppDatabase db, $CustomFieldsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomFieldsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomFieldsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomFieldsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> fieldId = const Value.absent(),
                Value<int> alterId = const Value.absent(),
                Value<String> fieldName = const Value.absent(),
                Value<String?> fieldValue = const Value.absent(),
                Value<String> fieldType = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => CustomFieldsCompanion(
                fieldId: fieldId,
                alterId: alterId,
                fieldName: fieldName,
                fieldValue: fieldValue,
                fieldType: fieldType,
                isPrivate: isPrivate,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> fieldId = const Value.absent(),
                required int alterId,
                required String fieldName,
                Value<String?> fieldValue = const Value.absent(),
                Value<String> fieldType = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => CustomFieldsCompanion.insert(
                fieldId: fieldId,
                alterId: alterId,
                fieldName: fieldName,
                fieldValue: fieldValue,
                fieldType: fieldType,
                isPrivate: isPrivate,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomFieldsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomFieldsTable,
      CustomField,
      $$CustomFieldsTableFilterComposer,
      $$CustomFieldsTableOrderingComposer,
      $$CustomFieldsTableAnnotationComposer,
      $$CustomFieldsTableCreateCompanionBuilder,
      $$CustomFieldsTableUpdateCompanionBuilder,
      (
        CustomField,
        BaseReferences<_$AppDatabase, $CustomFieldsTable, CustomField>,
      ),
      CustomField,
      PrefetchHooks Function()
    >;
typedef $$JournalTagsTableCreateCompanionBuilder =
    JournalTagsCompanion Function({
      required int journalId,
      required int tagId,
      Value<int> rowid,
    });
typedef $$JournalTagsTableUpdateCompanionBuilder =
    JournalTagsCompanion Function({
      Value<int> journalId,
      Value<int> tagId,
      Value<int> rowid,
    });

final class $$JournalTagsTableReferences
    extends BaseReferences<_$AppDatabase, $JournalTagsTable, JournalTag> {
  $$JournalTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JournalEntriesTable _journalIdTable(_$AppDatabase db) =>
      db.journalEntries.createAlias(
        $_aliasNameGenerator(
          db.journalTags.journalId,
          db.journalEntries.journalId,
        ),
      );

  $$JournalEntriesTableProcessedTableManager get journalId {
    final $_column = $_itemColumn<int>('journal_id')!;

    final manager = $$JournalEntriesTableTableManager(
      $_db,
      $_db.journalEntries,
    ).filter((f) => f.journalId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_journalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagsTable _tagIdTable(_$AppDatabase db) => db.tags.createAlias(
    $_aliasNameGenerator(db.journalTags.tagId, db.tags.tagId),
  );

  $$TagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.tagId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$JournalTagsTableFilterComposer
    extends Composer<_$AppDatabase, $JournalTagsTable> {
  $$JournalTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$JournalEntriesTableFilterComposer get journalId {
    final $$JournalEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journalId,
      referencedTable: $db.journalEntries,
      getReferencedColumn: (t) => t.journalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalEntriesTableFilterComposer(
            $db: $db,
            $table: $db.journalEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JournalTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalTagsTable> {
  $$JournalTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$JournalEntriesTableOrderingComposer get journalId {
    final $$JournalEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journalId,
      referencedTable: $db.journalEntries,
      getReferencedColumn: (t) => t.journalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.journalEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JournalTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalTagsTable> {
  $$JournalTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$JournalEntriesTableAnnotationComposer get journalId {
    final $$JournalEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journalId,
      referencedTable: $db.journalEntries,
      getReferencedColumn: (t) => t.journalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.journalEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JournalTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalTagsTable,
          JournalTag,
          $$JournalTagsTableFilterComposer,
          $$JournalTagsTableOrderingComposer,
          $$JournalTagsTableAnnotationComposer,
          $$JournalTagsTableCreateCompanionBuilder,
          $$JournalTagsTableUpdateCompanionBuilder,
          (JournalTag, $$JournalTagsTableReferences),
          JournalTag,
          PrefetchHooks Function({bool journalId, bool tagId})
        > {
  $$JournalTagsTableTableManager(_$AppDatabase db, $JournalTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> journalId = const Value.absent(),
                Value<int> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalTagsCompanion(
                journalId: journalId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int journalId,
                required int tagId,
                Value<int> rowid = const Value.absent(),
              }) => JournalTagsCompanion.insert(
                journalId: journalId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$JournalTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({journalId = false, tagId = false}) {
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
                    if (journalId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.journalId,
                                referencedTable: $$JournalTagsTableReferences
                                    ._journalIdTable(db),
                                referencedColumn: $$JournalTagsTableReferences
                                    ._journalIdTable(db)
                                    .journalId,
                              )
                              as T;
                    }
                    if (tagId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagId,
                                referencedTable: $$JournalTagsTableReferences
                                    ._tagIdTable(db),
                                referencedColumn: $$JournalTagsTableReferences
                                    ._tagIdTable(db)
                                    .tagId,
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

typedef $$JournalTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalTagsTable,
      JournalTag,
      $$JournalTagsTableFilterComposer,
      $$JournalTagsTableOrderingComposer,
      $$JournalTagsTableAnnotationComposer,
      $$JournalTagsTableCreateCompanionBuilder,
      $$JournalTagsTableUpdateCompanionBuilder,
      (JournalTag, $$JournalTagsTableReferences),
      JournalTag,
      PrefetchHooks Function({bool journalId, bool tagId})
    >;
typedef $$RelationshipGroupsTableCreateCompanionBuilder =
    RelationshipGroupsCompanion Function({
      Value<int> relationshipGroupId,
      Value<int> systemId,
      required String name,
      Value<String?> label,
      Value<String?> colour,
      Value<String?> description,
      Value<String?> avatarPath,
      Value<String?> avatarUrl,
      Value<String?> bannerPath,
      Value<String?> bannerUrl,
      required DateTime createdAt,
    });
typedef $$RelationshipGroupsTableUpdateCompanionBuilder =
    RelationshipGroupsCompanion Function({
      Value<int> relationshipGroupId,
      Value<int> systemId,
      Value<String> name,
      Value<String?> label,
      Value<String?> colour,
      Value<String?> description,
      Value<String?> avatarPath,
      Value<String?> avatarUrl,
      Value<String?> bannerPath,
      Value<String?> bannerUrl,
      Value<DateTime> createdAt,
    });

class $$RelationshipGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $RelationshipGroupsTable> {
  $$RelationshipGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get relationshipGroupId => $composableBuilder(
    column: $table.relationshipGroupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get systemId => $composableBuilder(
    column: $table.systemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerUrl => $composableBuilder(
    column: $table.bannerUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RelationshipGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $RelationshipGroupsTable> {
  $$RelationshipGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get relationshipGroupId => $composableBuilder(
    column: $table.relationshipGroupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get systemId => $composableBuilder(
    column: $table.systemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerUrl => $composableBuilder(
    column: $table.bannerUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RelationshipGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelationshipGroupsTable> {
  $$RelationshipGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get relationshipGroupId => $composableBuilder(
    column: $table.relationshipGroupId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get systemId =>
      $composableBuilder(column: $table.systemId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bannerUrl =>
      $composableBuilder(column: $table.bannerUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RelationshipGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RelationshipGroupsTable,
          RelationshipGroup,
          $$RelationshipGroupsTableFilterComposer,
          $$RelationshipGroupsTableOrderingComposer,
          $$RelationshipGroupsTableAnnotationComposer,
          $$RelationshipGroupsTableCreateCompanionBuilder,
          $$RelationshipGroupsTableUpdateCompanionBuilder,
          (
            RelationshipGroup,
            BaseReferences<
              _$AppDatabase,
              $RelationshipGroupsTable,
              RelationshipGroup
            >,
          ),
          RelationshipGroup,
          PrefetchHooks Function()
        > {
  $$RelationshipGroupsTableTableManager(
    _$AppDatabase db,
    $RelationshipGroupsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelationshipGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelationshipGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RelationshipGroupsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> relationshipGroupId = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> colour = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> bannerPath = const Value.absent(),
                Value<String?> bannerUrl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RelationshipGroupsCompanion(
                relationshipGroupId: relationshipGroupId,
                systemId: systemId,
                name: name,
                label: label,
                colour: colour,
                description: description,
                avatarPath: avatarPath,
                avatarUrl: avatarUrl,
                bannerPath: bannerPath,
                bannerUrl: bannerUrl,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> relationshipGroupId = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                required String name,
                Value<String?> label = const Value.absent(),
                Value<String?> colour = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> bannerPath = const Value.absent(),
                Value<String?> bannerUrl = const Value.absent(),
                required DateTime createdAt,
              }) => RelationshipGroupsCompanion.insert(
                relationshipGroupId: relationshipGroupId,
                systemId: systemId,
                name: name,
                label: label,
                colour: colour,
                description: description,
                avatarPath: avatarPath,
                avatarUrl: avatarUrl,
                bannerPath: bannerPath,
                bannerUrl: bannerUrl,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RelationshipGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RelationshipGroupsTable,
      RelationshipGroup,
      $$RelationshipGroupsTableFilterComposer,
      $$RelationshipGroupsTableOrderingComposer,
      $$RelationshipGroupsTableAnnotationComposer,
      $$RelationshipGroupsTableCreateCompanionBuilder,
      $$RelationshipGroupsTableUpdateCompanionBuilder,
      (
        RelationshipGroup,
        BaseReferences<
          _$AppDatabase,
          $RelationshipGroupsTable,
          RelationshipGroup
        >,
      ),
      RelationshipGroup,
      PrefetchHooks Function()
    >;
typedef $$RelationshipMembersTableCreateCompanionBuilder =
    RelationshipMembersCompanion Function({
      Value<int> memberId,
      required int groupId,
      required int alterId,
      Value<String?> role,
    });
typedef $$RelationshipMembersTableUpdateCompanionBuilder =
    RelationshipMembersCompanion Function({
      Value<int> memberId,
      Value<int> groupId,
      Value<int> alterId,
      Value<String?> role,
    });

class $$RelationshipMembersTableFilterComposer
    extends Composer<_$AppDatabase, $RelationshipMembersTable> {
  $$RelationshipMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get alterId => $composableBuilder(
    column: $table.alterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RelationshipMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $RelationshipMembersTable> {
  $$RelationshipMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get alterId => $composableBuilder(
    column: $table.alterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RelationshipMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelationshipMembersTable> {
  $$RelationshipMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<int> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<int> get alterId =>
      $composableBuilder(column: $table.alterId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);
}

class $$RelationshipMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RelationshipMembersTable,
          RelationshipMember,
          $$RelationshipMembersTableFilterComposer,
          $$RelationshipMembersTableOrderingComposer,
          $$RelationshipMembersTableAnnotationComposer,
          $$RelationshipMembersTableCreateCompanionBuilder,
          $$RelationshipMembersTableUpdateCompanionBuilder,
          (
            RelationshipMember,
            BaseReferences<
              _$AppDatabase,
              $RelationshipMembersTable,
              RelationshipMember
            >,
          ),
          RelationshipMember,
          PrefetchHooks Function()
        > {
  $$RelationshipMembersTableTableManager(
    _$AppDatabase db,
    $RelationshipMembersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelationshipMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelationshipMembersTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RelationshipMembersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> memberId = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<int> alterId = const Value.absent(),
                Value<String?> role = const Value.absent(),
              }) => RelationshipMembersCompanion(
                memberId: memberId,
                groupId: groupId,
                alterId: alterId,
                role: role,
              ),
          createCompanionCallback:
              ({
                Value<int> memberId = const Value.absent(),
                required int groupId,
                required int alterId,
                Value<String?> role = const Value.absent(),
              }) => RelationshipMembersCompanion.insert(
                memberId: memberId,
                groupId: groupId,
                alterId: alterId,
                role: role,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RelationshipMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RelationshipMembersTable,
      RelationshipMember,
      $$RelationshipMembersTableFilterComposer,
      $$RelationshipMembersTableOrderingComposer,
      $$RelationshipMembersTableAnnotationComposer,
      $$RelationshipMembersTableCreateCompanionBuilder,
      $$RelationshipMembersTableUpdateCompanionBuilder,
      (
        RelationshipMember,
        BaseReferences<
          _$AppDatabase,
          $RelationshipMembersTable,
          RelationshipMember
        >,
      ),
      RelationshipMember,
      PrefetchHooks Function()
    >;
typedef $$RelationshipNotesTableCreateCompanionBuilder =
    RelationshipNotesCompanion Function({
      Value<int> noteId,
      required int groupId,
      required String content,
      required DateTime createdAt,
    });
typedef $$RelationshipNotesTableUpdateCompanionBuilder =
    RelationshipNotesCompanion Function({
      Value<int> noteId,
      Value<int> groupId,
      Value<String> content,
      Value<DateTime> createdAt,
    });

class $$RelationshipNotesTableFilterComposer
    extends Composer<_$AppDatabase, $RelationshipNotesTable> {
  $$RelationshipNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RelationshipNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $RelationshipNotesTable> {
  $$RelationshipNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RelationshipNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelationshipNotesTable> {
  $$RelationshipNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<int> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RelationshipNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RelationshipNotesTable,
          RelationshipNote,
          $$RelationshipNotesTableFilterComposer,
          $$RelationshipNotesTableOrderingComposer,
          $$RelationshipNotesTableAnnotationComposer,
          $$RelationshipNotesTableCreateCompanionBuilder,
          $$RelationshipNotesTableUpdateCompanionBuilder,
          (
            RelationshipNote,
            BaseReferences<
              _$AppDatabase,
              $RelationshipNotesTable,
              RelationshipNote
            >,
          ),
          RelationshipNote,
          PrefetchHooks Function()
        > {
  $$RelationshipNotesTableTableManager(
    _$AppDatabase db,
    $RelationshipNotesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelationshipNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelationshipNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RelationshipNotesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> noteId = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RelationshipNotesCompanion(
                noteId: noteId,
                groupId: groupId,
                content: content,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> noteId = const Value.absent(),
                required int groupId,
                required String content,
                required DateTime createdAt,
              }) => RelationshipNotesCompanion.insert(
                noteId: noteId,
                groupId: groupId,
                content: content,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RelationshipNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RelationshipNotesTable,
      RelationshipNote,
      $$RelationshipNotesTableFilterComposer,
      $$RelationshipNotesTableOrderingComposer,
      $$RelationshipNotesTableAnnotationComposer,
      $$RelationshipNotesTableCreateCompanionBuilder,
      $$RelationshipNotesTableUpdateCompanionBuilder,
      (
        RelationshipNote,
        BaseReferences<
          _$AppDatabase,
          $RelationshipNotesTable,
          RelationshipNote
        >,
      ),
      RelationshipNote,
      PrefetchHooks Function()
    >;
typedef $$DirectRelationshipsTableCreateCompanionBuilder =
    DirectRelationshipsCompanion Function({
      Value<int> relationshipId,
      required int systemId,
      required int fromAlterId,
      required int toAlterId,
      required String label,
      Value<bool> mutual,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });
typedef $$DirectRelationshipsTableUpdateCompanionBuilder =
    DirectRelationshipsCompanion Function({
      Value<int> relationshipId,
      Value<int> systemId,
      Value<int> fromAlterId,
      Value<int> toAlterId,
      Value<String> label,
      Value<bool> mutual,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });

final class $$DirectRelationshipsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DirectRelationshipsTable,
          DirectRelationship
        > {
  $$DirectRelationshipsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SystemTableTable _systemIdTable(_$AppDatabase db) =>
      db.systemTable.createAlias(
        $_aliasNameGenerator(
          db.directRelationships.systemId,
          db.systemTable.systemId,
        ),
      );

  $$SystemTableTableProcessedTableManager get systemId {
    final $_column = $_itemColumn<int>('system_id')!;

    final manager = $$SystemTableTableTableManager(
      $_db,
      $_db.systemTable,
    ).filter((f) => f.systemId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_systemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AltersTable _fromAlterIdTable(_$AppDatabase db) =>
      db.alters.createAlias(
        $_aliasNameGenerator(
          db.directRelationships.fromAlterId,
          db.alters.alterId,
        ),
      );

  $$AltersTableProcessedTableManager get fromAlterId {
    final $_column = $_itemColumn<int>('from_alter_id')!;

    final manager = $$AltersTableTableManager(
      $_db,
      $_db.alters,
    ).filter((f) => f.alterId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fromAlterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AltersTable _toAlterIdTable(_$AppDatabase db) =>
      db.alters.createAlias(
        $_aliasNameGenerator(
          db.directRelationships.toAlterId,
          db.alters.alterId,
        ),
      );

  $$AltersTableProcessedTableManager get toAlterId {
    final $_column = $_itemColumn<int>('to_alter_id')!;

    final manager = $$AltersTableTableManager(
      $_db,
      $_db.alters,
    ).filter((f) => f.alterId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toAlterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DirectRelationshipsTableFilterComposer
    extends Composer<_$AppDatabase, $DirectRelationshipsTable> {
  $$DirectRelationshipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get relationshipId => $composableBuilder(
    column: $table.relationshipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get mutual => $composableBuilder(
    column: $table.mutual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SystemTableTableFilterComposer get systemId {
    final $$SystemTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableFilterComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableFilterComposer get fromAlterId {
    final $$AltersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromAlterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableFilterComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableFilterComposer get toAlterId {
    final $$AltersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAlterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableFilterComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DirectRelationshipsTableOrderingComposer
    extends Composer<_$AppDatabase, $DirectRelationshipsTable> {
  $$DirectRelationshipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get relationshipId => $composableBuilder(
    column: $table.relationshipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mutual => $composableBuilder(
    column: $table.mutual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SystemTableTableOrderingComposer get systemId {
    final $$SystemTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableOrderingComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableOrderingComposer get fromAlterId {
    final $$AltersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromAlterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableOrderingComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableOrderingComposer get toAlterId {
    final $$AltersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAlterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableOrderingComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DirectRelationshipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DirectRelationshipsTable> {
  $$DirectRelationshipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get relationshipId => $composableBuilder(
    column: $table.relationshipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<bool> get mutual =>
      $composableBuilder(column: $table.mutual, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$SystemTableTableAnnotationComposer get systemId {
    final $$SystemTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableAnnotationComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableAnnotationComposer get fromAlterId {
    final $$AltersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromAlterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableAnnotationComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableAnnotationComposer get toAlterId {
    final $$AltersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAlterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableAnnotationComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DirectRelationshipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DirectRelationshipsTable,
          DirectRelationship,
          $$DirectRelationshipsTableFilterComposer,
          $$DirectRelationshipsTableOrderingComposer,
          $$DirectRelationshipsTableAnnotationComposer,
          $$DirectRelationshipsTableCreateCompanionBuilder,
          $$DirectRelationshipsTableUpdateCompanionBuilder,
          (DirectRelationship, $$DirectRelationshipsTableReferences),
          DirectRelationship,
          PrefetchHooks Function({
            bool systemId,
            bool fromAlterId,
            bool toAlterId,
          })
        > {
  $$DirectRelationshipsTableTableManager(
    _$AppDatabase db,
    $DirectRelationshipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DirectRelationshipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DirectRelationshipsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DirectRelationshipsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> relationshipId = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                Value<int> fromAlterId = const Value.absent(),
                Value<int> toAlterId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<bool> mutual = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DirectRelationshipsCompanion(
                relationshipId: relationshipId,
                systemId: systemId,
                fromAlterId: fromAlterId,
                toAlterId: toAlterId,
                label: label,
                mutual: mutual,
                notes: notes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> relationshipId = const Value.absent(),
                required int systemId,
                required int fromAlterId,
                required int toAlterId,
                required String label,
                Value<bool> mutual = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DirectRelationshipsCompanion.insert(
                relationshipId: relationshipId,
                systemId: systemId,
                fromAlterId: fromAlterId,
                toAlterId: toAlterId,
                label: label,
                mutual: mutual,
                notes: notes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DirectRelationshipsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({systemId = false, fromAlterId = false, toAlterId = false}) {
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
                        if (systemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.systemId,
                                    referencedTable:
                                        $$DirectRelationshipsTableReferences
                                            ._systemIdTable(db),
                                    referencedColumn:
                                        $$DirectRelationshipsTableReferences
                                            ._systemIdTable(db)
                                            .systemId,
                                  )
                                  as T;
                        }
                        if (fromAlterId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.fromAlterId,
                                    referencedTable:
                                        $$DirectRelationshipsTableReferences
                                            ._fromAlterIdTable(db),
                                    referencedColumn:
                                        $$DirectRelationshipsTableReferences
                                            ._fromAlterIdTable(db)
                                            .alterId,
                                  )
                                  as T;
                        }
                        if (toAlterId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.toAlterId,
                                    referencedTable:
                                        $$DirectRelationshipsTableReferences
                                            ._toAlterIdTable(db),
                                    referencedColumn:
                                        $$DirectRelationshipsTableReferences
                                            ._toAlterIdTable(db)
                                            .alterId,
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

typedef $$DirectRelationshipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DirectRelationshipsTable,
      DirectRelationship,
      $$DirectRelationshipsTableFilterComposer,
      $$DirectRelationshipsTableOrderingComposer,
      $$DirectRelationshipsTableAnnotationComposer,
      $$DirectRelationshipsTableCreateCompanionBuilder,
      $$DirectRelationshipsTableUpdateCompanionBuilder,
      (DirectRelationship, $$DirectRelationshipsTableReferences),
      DirectRelationship,
      PrefetchHooks Function({bool systemId, bool fromAlterId, bool toAlterId})
    >;
typedef $$ChatRoomsTableCreateCompanionBuilder =
    ChatRoomsCompanion Function({
      Value<int> roomId,
      required int systemId,
      required String name,
      Value<String?> emoji,
      Value<DateTime> createdAt,
    });
typedef $$ChatRoomsTableUpdateCompanionBuilder =
    ChatRoomsCompanion Function({
      Value<int> roomId,
      Value<int> systemId,
      Value<String> name,
      Value<String?> emoji,
      Value<DateTime> createdAt,
    });

final class $$ChatRoomsTableReferences
    extends BaseReferences<_$AppDatabase, $ChatRoomsTable, ChatRoom> {
  $$ChatRoomsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SystemTableTable _systemIdTable(_$AppDatabase db) =>
      db.systemTable.createAlias(
        $_aliasNameGenerator(db.chatRooms.systemId, db.systemTable.systemId),
      );

  $$SystemTableTableProcessedTableManager get systemId {
    final $_column = $_itemColumn<int>('system_id')!;

    final manager = $$SystemTableTableTableManager(
      $_db,
      $_db.systemTable,
    ).filter((f) => f.systemId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_systemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ChatMessagesTable, List<ChatMessage>>
  _chatMessagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chatMessages,
    aliasName: $_aliasNameGenerator(
      db.chatRooms.roomId,
      db.chatMessages.roomId,
    ),
  );

  $$ChatMessagesTableProcessedTableManager get chatMessagesRefs {
    final manager = $$ChatMessagesTableTableManager(
      $_db,
      $_db.chatMessages,
    ).filter((f) => f.roomId.roomId.sqlEquals($_itemColumn<int>('room_id')!));

    final cache = $_typedResult.readTableOrNull(_chatMessagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChatRoomsTableFilterComposer
    extends Composer<_$AppDatabase, $ChatRoomsTable> {
  $$ChatRoomsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SystemTableTableFilterComposer get systemId {
    final $$SystemTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableFilterComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> chatMessagesRefs(
    Expression<bool> Function($$ChatMessagesTableFilterComposer f) f,
  ) {
    final $$ChatMessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roomId,
      referencedTable: $db.chatMessages,
      getReferencedColumn: (t) => t.roomId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatMessagesTableFilterComposer(
            $db: $db,
            $table: $db.chatMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChatRoomsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatRoomsTable> {
  $$ChatRoomsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SystemTableTableOrderingComposer get systemId {
    final $$SystemTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableOrderingComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatRoomsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatRoomsTable> {
  $$ChatRoomsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get roomId =>
      $composableBuilder(column: $table.roomId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$SystemTableTableAnnotationComposer get systemId {
    final $$SystemTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableAnnotationComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> chatMessagesRefs<T extends Object>(
    Expression<T> Function($$ChatMessagesTableAnnotationComposer a) f,
  ) {
    final $$ChatMessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roomId,
      referencedTable: $db.chatMessages,
      getReferencedColumn: (t) => t.roomId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatMessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.chatMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChatRoomsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatRoomsTable,
          ChatRoom,
          $$ChatRoomsTableFilterComposer,
          $$ChatRoomsTableOrderingComposer,
          $$ChatRoomsTableAnnotationComposer,
          $$ChatRoomsTableCreateCompanionBuilder,
          $$ChatRoomsTableUpdateCompanionBuilder,
          (ChatRoom, $$ChatRoomsTableReferences),
          ChatRoom,
          PrefetchHooks Function({bool systemId, bool chatMessagesRefs})
        > {
  $$ChatRoomsTableTableManager(_$AppDatabase db, $ChatRoomsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatRoomsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatRoomsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatRoomsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> roomId = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> emoji = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChatRoomsCompanion(
                roomId: roomId,
                systemId: systemId,
                name: name,
                emoji: emoji,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> roomId = const Value.absent(),
                required int systemId,
                required String name,
                Value<String?> emoji = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChatRoomsCompanion.insert(
                roomId: roomId,
                systemId: systemId,
                name: name,
                emoji: emoji,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChatRoomsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({systemId = false, chatMessagesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (chatMessagesRefs) db.chatMessages,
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
                        if (systemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.systemId,
                                    referencedTable: $$ChatRoomsTableReferences
                                        ._systemIdTable(db),
                                    referencedColumn: $$ChatRoomsTableReferences
                                        ._systemIdTable(db)
                                        .systemId,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (chatMessagesRefs)
                        await $_getPrefetchedData<
                          ChatRoom,
                          $ChatRoomsTable,
                          ChatMessage
                        >(
                          currentTable: table,
                          referencedTable: $$ChatRoomsTableReferences
                              ._chatMessagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChatRoomsTableReferences(
                                db,
                                table,
                                p0,
                              ).chatMessagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.roomId == item.roomId,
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

typedef $$ChatRoomsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatRoomsTable,
      ChatRoom,
      $$ChatRoomsTableFilterComposer,
      $$ChatRoomsTableOrderingComposer,
      $$ChatRoomsTableAnnotationComposer,
      $$ChatRoomsTableCreateCompanionBuilder,
      $$ChatRoomsTableUpdateCompanionBuilder,
      (ChatRoom, $$ChatRoomsTableReferences),
      ChatRoom,
      PrefetchHooks Function({bool systemId, bool chatMessagesRefs})
    >;
typedef $$ChatMessagesTableCreateCompanionBuilder =
    ChatMessagesCompanion Function({
      Value<int> messageId,
      required int systemId,
      Value<int?> roomId,
      Value<int?> alterId,
      required String content,
      Value<DateTime> createdAt,
    });
typedef $$ChatMessagesTableUpdateCompanionBuilder =
    ChatMessagesCompanion Function({
      Value<int> messageId,
      Value<int> systemId,
      Value<int?> roomId,
      Value<int?> alterId,
      Value<String> content,
      Value<DateTime> createdAt,
    });

final class $$ChatMessagesTableReferences
    extends BaseReferences<_$AppDatabase, $ChatMessagesTable, ChatMessage> {
  $$ChatMessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SystemTableTable _systemIdTable(_$AppDatabase db) =>
      db.systemTable.createAlias(
        $_aliasNameGenerator(db.chatMessages.systemId, db.systemTable.systemId),
      );

  $$SystemTableTableProcessedTableManager get systemId {
    final $_column = $_itemColumn<int>('system_id')!;

    final manager = $$SystemTableTableTableManager(
      $_db,
      $_db.systemTable,
    ).filter((f) => f.systemId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_systemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ChatRoomsTable _roomIdTable(_$AppDatabase db) =>
      db.chatRooms.createAlias(
        $_aliasNameGenerator(db.chatMessages.roomId, db.chatRooms.roomId),
      );

  $$ChatRoomsTableProcessedTableManager? get roomId {
    final $_column = $_itemColumn<int>('room_id');
    if ($_column == null) return null;
    final manager = $$ChatRoomsTableTableManager(
      $_db,
      $_db.chatRooms,
    ).filter((f) => f.roomId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_roomIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AltersTable _alterIdTable(_$AppDatabase db) => db.alters.createAlias(
    $_aliasNameGenerator(db.chatMessages.alterId, db.alters.alterId),
  );

  $$AltersTableProcessedTableManager? get alterId {
    final $_column = $_itemColumn<int>('alter_id');
    if ($_column == null) return null;
    final manager = $$AltersTableTableManager(
      $_db,
      $_db.alters,
    ).filter((f) => f.alterId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_alterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChatMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SystemTableTableFilterComposer get systemId {
    final $$SystemTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableFilterComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChatRoomsTableFilterComposer get roomId {
    final $$ChatRoomsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roomId,
      referencedTable: $db.chatRooms,
      getReferencedColumn: (t) => t.roomId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatRoomsTableFilterComposer(
            $db: $db,
            $table: $db.chatRooms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableFilterComposer get alterId {
    final $$AltersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableFilterComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SystemTableTableOrderingComposer get systemId {
    final $$SystemTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableOrderingComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChatRoomsTableOrderingComposer get roomId {
    final $$ChatRoomsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roomId,
      referencedTable: $db.chatRooms,
      getReferencedColumn: (t) => t.roomId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatRoomsTableOrderingComposer(
            $db: $db,
            $table: $db.chatRooms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableOrderingComposer get alterId {
    final $$AltersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableOrderingComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$SystemTableTableAnnotationComposer get systemId {
    final $$SystemTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.systemId,
      referencedTable: $db.systemTable,
      getReferencedColumn: (t) => t.systemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemTableTableAnnotationComposer(
            $db: $db,
            $table: $db.systemTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChatRoomsTableAnnotationComposer get roomId {
    final $$ChatRoomsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roomId,
      referencedTable: $db.chatRooms,
      getReferencedColumn: (t) => t.roomId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatRoomsTableAnnotationComposer(
            $db: $db,
            $table: $db.chatRooms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AltersTableAnnotationComposer get alterId {
    final $$AltersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alterId,
      referencedTable: $db.alters,
      getReferencedColumn: (t) => t.alterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AltersTableAnnotationComposer(
            $db: $db,
            $table: $db.alters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatMessagesTable,
          ChatMessage,
          $$ChatMessagesTableFilterComposer,
          $$ChatMessagesTableOrderingComposer,
          $$ChatMessagesTableAnnotationComposer,
          $$ChatMessagesTableCreateCompanionBuilder,
          $$ChatMessagesTableUpdateCompanionBuilder,
          (ChatMessage, $$ChatMessagesTableReferences),
          ChatMessage,
          PrefetchHooks Function({bool systemId, bool roomId, bool alterId})
        > {
  $$ChatMessagesTableTableManager(_$AppDatabase db, $ChatMessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> messageId = const Value.absent(),
                Value<int> systemId = const Value.absent(),
                Value<int?> roomId = const Value.absent(),
                Value<int?> alterId = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChatMessagesCompanion(
                messageId: messageId,
                systemId: systemId,
                roomId: roomId,
                alterId: alterId,
                content: content,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> messageId = const Value.absent(),
                required int systemId,
                Value<int?> roomId = const Value.absent(),
                Value<int?> alterId = const Value.absent(),
                required String content,
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChatMessagesCompanion.insert(
                messageId: messageId,
                systemId: systemId,
                roomId: roomId,
                alterId: alterId,
                content: content,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChatMessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({systemId = false, roomId = false, alterId = false}) {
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
                        if (systemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.systemId,
                                    referencedTable:
                                        $$ChatMessagesTableReferences
                                            ._systemIdTable(db),
                                    referencedColumn:
                                        $$ChatMessagesTableReferences
                                            ._systemIdTable(db)
                                            .systemId,
                                  )
                                  as T;
                        }
                        if (roomId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.roomId,
                                    referencedTable:
                                        $$ChatMessagesTableReferences
                                            ._roomIdTable(db),
                                    referencedColumn:
                                        $$ChatMessagesTableReferences
                                            ._roomIdTable(db)
                                            .roomId,
                                  )
                                  as T;
                        }
                        if (alterId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.alterId,
                                    referencedTable:
                                        $$ChatMessagesTableReferences
                                            ._alterIdTable(db),
                                    referencedColumn:
                                        $$ChatMessagesTableReferences
                                            ._alterIdTable(db)
                                            .alterId,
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

typedef $$ChatMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatMessagesTable,
      ChatMessage,
      $$ChatMessagesTableFilterComposer,
      $$ChatMessagesTableOrderingComposer,
      $$ChatMessagesTableAnnotationComposer,
      $$ChatMessagesTableCreateCompanionBuilder,
      $$ChatMessagesTableUpdateCompanionBuilder,
      (ChatMessage, $$ChatMessagesTableReferences),
      ChatMessage,
      PrefetchHooks Function({bool systemId, bool roomId, bool alterId})
    >;
typedef $$AlterTemplatesTableCreateCompanionBuilder =
    AlterTemplatesCompanion Function({
      Value<int> templateId,
      required String templateName,
      Value<String?> role,
      Value<String?> pronouns,
      Value<String?> description,
      Value<String?> colour,
      Value<String?> customFieldsJson,
      Value<DateTime> createdAt,
    });
typedef $$AlterTemplatesTableUpdateCompanionBuilder =
    AlterTemplatesCompanion Function({
      Value<int> templateId,
      Value<String> templateName,
      Value<String?> role,
      Value<String?> pronouns,
      Value<String?> description,
      Value<String?> colour,
      Value<String?> customFieldsJson,
      Value<DateTime> createdAt,
    });

class $$AlterTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $AlterTemplatesTable> {
  $$AlterTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateName => $composableBuilder(
    column: $table.templateName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pronouns => $composableBuilder(
    column: $table.pronouns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customFieldsJson => $composableBuilder(
    column: $table.customFieldsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlterTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $AlterTemplatesTable> {
  $$AlterTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateName => $composableBuilder(
    column: $table.templateName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pronouns => $composableBuilder(
    column: $table.pronouns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customFieldsJson => $composableBuilder(
    column: $table.customFieldsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlterTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlterTemplatesTable> {
  $$AlterTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get templateName => $composableBuilder(
    column: $table.templateName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get pronouns =>
      $composableBuilder(column: $table.pronouns, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<String> get customFieldsJson => $composableBuilder(
    column: $table.customFieldsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AlterTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlterTemplatesTable,
          AlterTemplate,
          $$AlterTemplatesTableFilterComposer,
          $$AlterTemplatesTableOrderingComposer,
          $$AlterTemplatesTableAnnotationComposer,
          $$AlterTemplatesTableCreateCompanionBuilder,
          $$AlterTemplatesTableUpdateCompanionBuilder,
          (
            AlterTemplate,
            BaseReferences<_$AppDatabase, $AlterTemplatesTable, AlterTemplate>,
          ),
          AlterTemplate,
          PrefetchHooks Function()
        > {
  $$AlterTemplatesTableTableManager(
    _$AppDatabase db,
    $AlterTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlterTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlterTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlterTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> templateId = const Value.absent(),
                Value<String> templateName = const Value.absent(),
                Value<String?> role = const Value.absent(),
                Value<String?> pronouns = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> colour = const Value.absent(),
                Value<String?> customFieldsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AlterTemplatesCompanion(
                templateId: templateId,
                templateName: templateName,
                role: role,
                pronouns: pronouns,
                description: description,
                colour: colour,
                customFieldsJson: customFieldsJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> templateId = const Value.absent(),
                required String templateName,
                Value<String?> role = const Value.absent(),
                Value<String?> pronouns = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> colour = const Value.absent(),
                Value<String?> customFieldsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AlterTemplatesCompanion.insert(
                templateId: templateId,
                templateName: templateName,
                role: role,
                pronouns: pronouns,
                description: description,
                colour: colour,
                customFieldsJson: customFieldsJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlterTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlterTemplatesTable,
      AlterTemplate,
      $$AlterTemplatesTableFilterComposer,
      $$AlterTemplatesTableOrderingComposer,
      $$AlterTemplatesTableAnnotationComposer,
      $$AlterTemplatesTableCreateCompanionBuilder,
      $$AlterTemplatesTableUpdateCompanionBuilder,
      (
        AlterTemplate,
        BaseReferences<_$AppDatabase, $AlterTemplatesTable, AlterTemplate>,
      ),
      AlterTemplate,
      PrefetchHooks Function()
    >;
typedef $$TextTemplatesTableCreateCompanionBuilder =
    TextTemplatesCompanion Function({
      Value<int> templateId,
      required String name,
      required String content,
      Value<DateTime> createdAt,
    });
typedef $$TextTemplatesTableUpdateCompanionBuilder =
    TextTemplatesCompanion Function({
      Value<int> templateId,
      Value<String> name,
      Value<String> content,
      Value<DateTime> createdAt,
    });

class $$TextTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $TextTemplatesTable> {
  $$TextTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TextTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $TextTemplatesTable> {
  $$TextTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TextTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TextTemplatesTable> {
  $$TextTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TextTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TextTemplatesTable,
          TextTemplate,
          $$TextTemplatesTableFilterComposer,
          $$TextTemplatesTableOrderingComposer,
          $$TextTemplatesTableAnnotationComposer,
          $$TextTemplatesTableCreateCompanionBuilder,
          $$TextTemplatesTableUpdateCompanionBuilder,
          (
            TextTemplate,
            BaseReferences<_$AppDatabase, $TextTemplatesTable, TextTemplate>,
          ),
          TextTemplate,
          PrefetchHooks Function()
        > {
  $$TextTemplatesTableTableManager(_$AppDatabase db, $TextTemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TextTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TextTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TextTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> templateId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TextTemplatesCompanion(
                templateId: templateId,
                name: name,
                content: content,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> templateId = const Value.absent(),
                required String name,
                required String content,
                Value<DateTime> createdAt = const Value.absent(),
              }) => TextTemplatesCompanion.insert(
                templateId: templateId,
                name: name,
                content: content,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TextTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TextTemplatesTable,
      TextTemplate,
      $$TextTemplatesTableFilterComposer,
      $$TextTemplatesTableOrderingComposer,
      $$TextTemplatesTableAnnotationComposer,
      $$TextTemplatesTableCreateCompanionBuilder,
      $$TextTemplatesTableUpdateCompanionBuilder,
      (
        TextTemplate,
        BaseReferences<_$AppDatabase, $TextTemplatesTable, TextTemplate>,
      ),
      TextTemplate,
      PrefetchHooks Function()
    >;
typedef $$FrontChangesTableCreateCompanionBuilder =
    FrontChangesCompanion Function({
      Value<int> changeId,
      required int entryId,
      Value<DateTime> recordedAt,
      Value<bool> initial,
      Value<String?> previousStatus,
      Value<int?> previousMood,
      Value<int?> previousEnergy,
      Value<String?> status,
      Value<int?> mood,
      Value<int?> energy,
    });
typedef $$FrontChangesTableUpdateCompanionBuilder =
    FrontChangesCompanion Function({
      Value<int> changeId,
      Value<int> entryId,
      Value<DateTime> recordedAt,
      Value<bool> initial,
      Value<String?> previousStatus,
      Value<int?> previousMood,
      Value<int?> previousEnergy,
      Value<String?> status,
      Value<int?> mood,
      Value<int?> energy,
    });

final class $$FrontChangesTableReferences
    extends BaseReferences<_$AppDatabase, $FrontChangesTable, FrontChange> {
  $$FrontChangesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FrontEntriesTable _entryIdTable(_$AppDatabase db) =>
      db.frontEntries.createAlias(
        $_aliasNameGenerator(db.frontChanges.entryId, db.frontEntries.entryId),
      );

  $$FrontEntriesTableProcessedTableManager get entryId {
    final $_column = $_itemColumn<int>('entry_id')!;

    final manager = $$FrontEntriesTableTableManager(
      $_db,
      $_db.frontEntries,
    ).filter((f) => f.entryId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FrontChangesTableFilterComposer
    extends Composer<_$AppDatabase, $FrontChangesTable> {
  $$FrontChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get initial => $composableBuilder(
    column: $table.initial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousStatus => $composableBuilder(
    column: $table.previousStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousMood => $composableBuilder(
    column: $table.previousMood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousEnergy => $composableBuilder(
    column: $table.previousEnergy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnFilters(column),
  );

  $$FrontEntriesTableFilterComposer get entryId {
    final $$FrontEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.frontEntries,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FrontEntriesTableFilterComposer(
            $db: $db,
            $table: $db.frontEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FrontChangesTableOrderingComposer
    extends Composer<_$AppDatabase, $FrontChangesTable> {
  $$FrontChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get initial => $composableBuilder(
    column: $table.initial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousStatus => $composableBuilder(
    column: $table.previousStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousMood => $composableBuilder(
    column: $table.previousMood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousEnergy => $composableBuilder(
    column: $table.previousEnergy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnOrderings(column),
  );

  $$FrontEntriesTableOrderingComposer get entryId {
    final $$FrontEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.frontEntries,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FrontEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.frontEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FrontChangesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FrontChangesTable> {
  $$FrontChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get changeId =>
      $composableBuilder(column: $table.changeId, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get initial =>
      $composableBuilder(column: $table.initial, builder: (column) => column);

  GeneratedColumn<String> get previousStatus => $composableBuilder(
    column: $table.previousStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousMood => $composableBuilder(
    column: $table.previousMood,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousEnergy => $composableBuilder(
    column: $table.previousEnergy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<int> get energy =>
      $composableBuilder(column: $table.energy, builder: (column) => column);

  $$FrontEntriesTableAnnotationComposer get entryId {
    final $$FrontEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.frontEntries,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FrontEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.frontEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FrontChangesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FrontChangesTable,
          FrontChange,
          $$FrontChangesTableFilterComposer,
          $$FrontChangesTableOrderingComposer,
          $$FrontChangesTableAnnotationComposer,
          $$FrontChangesTableCreateCompanionBuilder,
          $$FrontChangesTableUpdateCompanionBuilder,
          (FrontChange, $$FrontChangesTableReferences),
          FrontChange,
          PrefetchHooks Function({bool entryId})
        > {
  $$FrontChangesTableTableManager(_$AppDatabase db, $FrontChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FrontChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FrontChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FrontChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> changeId = const Value.absent(),
                Value<int> entryId = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<bool> initial = const Value.absent(),
                Value<String?> previousStatus = const Value.absent(),
                Value<int?> previousMood = const Value.absent(),
                Value<int?> previousEnergy = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<int?> energy = const Value.absent(),
              }) => FrontChangesCompanion(
                changeId: changeId,
                entryId: entryId,
                recordedAt: recordedAt,
                initial: initial,
                previousStatus: previousStatus,
                previousMood: previousMood,
                previousEnergy: previousEnergy,
                status: status,
                mood: mood,
                energy: energy,
              ),
          createCompanionCallback:
              ({
                Value<int> changeId = const Value.absent(),
                required int entryId,
                Value<DateTime> recordedAt = const Value.absent(),
                Value<bool> initial = const Value.absent(),
                Value<String?> previousStatus = const Value.absent(),
                Value<int?> previousMood = const Value.absent(),
                Value<int?> previousEnergy = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<int?> energy = const Value.absent(),
              }) => FrontChangesCompanion.insert(
                changeId: changeId,
                entryId: entryId,
                recordedAt: recordedAt,
                initial: initial,
                previousStatus: previousStatus,
                previousMood: previousMood,
                previousEnergy: previousEnergy,
                status: status,
                mood: mood,
                energy: energy,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FrontChangesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false}) {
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
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $$FrontChangesTableReferences
                                    ._entryIdTable(db),
                                referencedColumn: $$FrontChangesTableReferences
                                    ._entryIdTable(db)
                                    .entryId,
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

typedef $$FrontChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FrontChangesTable,
      FrontChange,
      $$FrontChangesTableFilterComposer,
      $$FrontChangesTableOrderingComposer,
      $$FrontChangesTableAnnotationComposer,
      $$FrontChangesTableCreateCompanionBuilder,
      $$FrontChangesTableUpdateCompanionBuilder,
      (FrontChange, $$FrontChangesTableReferences),
      FrontChange,
      PrefetchHooks Function({bool entryId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SystemTableTableTableManager get systemTable =>
      $$SystemTableTableTableManager(_db, _db.systemTable);
  $$SubsystemsTableTableManager get subsystems =>
      $$SubsystemsTableTableManager(_db, _db.subsystems);
  $$AltersTableTableManager get alters =>
      $$AltersTableTableManager(_db, _db.alters);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$AlterTagsTableTableManager get alterTags =>
      $$AlterTagsTableTableManager(_db, _db.alterTags);
  $$AlterSubsystemsTableTableManager get alterSubsystems =>
      $$AlterSubsystemsTableTableManager(_db, _db.alterSubsystems);
  $$FrontEntriesTableTableManager get frontEntries =>
      $$FrontEntriesTableTableManager(_db, _db.frontEntries);
  $$JournalEntriesTableTableManager get journalEntries =>
      $$JournalEntriesTableTableManager(_db, _db.journalEntries);
  $$CustomFieldsTableTableManager get customFields =>
      $$CustomFieldsTableTableManager(_db, _db.customFields);
  $$JournalTagsTableTableManager get journalTags =>
      $$JournalTagsTableTableManager(_db, _db.journalTags);
  $$RelationshipGroupsTableTableManager get relationshipGroups =>
      $$RelationshipGroupsTableTableManager(_db, _db.relationshipGroups);
  $$RelationshipMembersTableTableManager get relationshipMembers =>
      $$RelationshipMembersTableTableManager(_db, _db.relationshipMembers);
  $$RelationshipNotesTableTableManager get relationshipNotes =>
      $$RelationshipNotesTableTableManager(_db, _db.relationshipNotes);
  $$DirectRelationshipsTableTableManager get directRelationships =>
      $$DirectRelationshipsTableTableManager(_db, _db.directRelationships);
  $$ChatRoomsTableTableManager get chatRooms =>
      $$ChatRoomsTableTableManager(_db, _db.chatRooms);
  $$ChatMessagesTableTableManager get chatMessages =>
      $$ChatMessagesTableTableManager(_db, _db.chatMessages);
  $$AlterTemplatesTableTableManager get alterTemplates =>
      $$AlterTemplatesTableTableManager(_db, _db.alterTemplates);
  $$TextTemplatesTableTableManager get textTemplates =>
      $$TextTemplatesTableTableManager(_db, _db.textTemplates);
  $$FrontChangesTableTableManager get frontChanges =>
      $$FrontChangesTableTableManager(_db, _db.frontChanges);
}
