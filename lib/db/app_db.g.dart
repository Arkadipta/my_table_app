// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_db.dart';

// ignore_for_file: type=lint
class $UserTablesTable extends UserTables
    with TableInfo<$UserTablesTable, UserTable> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserTablesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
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
  List<GeneratedColumn> get $columns => [id, name, tag, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_tables';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserTable> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserTable map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserTable(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UserTablesTable createAlias(String alias) {
    return $UserTablesTable(attachedDatabase, alias);
  }
}

class UserTable extends DataClass implements Insertable<UserTable> {
  final String id;
  final String name;
  final String? tag;
  final DateTime createdAt;
  const UserTable({
    required this.id,
    required this.name,
    this.tag,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || tag != null) {
      map['tag'] = Variable<String>(tag);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UserTablesCompanion toCompanion(bool nullToAbsent) {
    return UserTablesCompanion(
      id: Value(id),
      name: Value(name),
      tag: tag == null && nullToAbsent ? const Value.absent() : Value(tag),
      createdAt: Value(createdAt),
    );
  }

  factory UserTable.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserTable(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      tag: serializer.fromJson<String?>(json['tag']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'tag': serializer.toJson<String?>(tag),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  UserTable copyWith({
    String? id,
    String? name,
    Value<String?> tag = const Value.absent(),
    DateTime? createdAt,
  }) => UserTable(
    id: id ?? this.id,
    name: name ?? this.name,
    tag: tag.present ? tag.value : this.tag,
    createdAt: createdAt ?? this.createdAt,
  );
  UserTable copyWithCompanion(UserTablesCompanion data) {
    return UserTable(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      tag: data.tag.present ? data.tag.value : this.tag,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserTable(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('tag: $tag, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, tag, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserTable &&
          other.id == this.id &&
          other.name == this.name &&
          other.tag == this.tag &&
          other.createdAt == this.createdAt);
}

class UserTablesCompanion extends UpdateCompanion<UserTable> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> tag;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const UserTablesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.tag = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserTablesCompanion.insert({
    required String id,
    required String name,
    this.tag = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<UserTable> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? tag,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (tag != null) 'tag': tag,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserTablesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? tag,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return UserTablesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      tag: tag ?? this.tag,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserTablesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('tag: $tag, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserColumnsTable extends UserColumns
    with TableInfo<$UserColumnsTable, UserColumn> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserColumnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tableIdMeta = const VerificationMeta(
    'tableId',
  );
  @override
  late final GeneratedColumn<String> tableId = GeneratedColumn<String>(
    'table_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES user_tables(id)',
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
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _requiredMeta = const VerificationMeta(
    'required',
  );
  @override
  late final GeneratedColumn<bool> required = GeneratedColumn<bool>(
    'required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("required" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tableId,
    name,
    type,
    orderIndex,
    required,
    optionsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_columns';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserColumn> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('table_id')) {
      context.handle(
        _tableIdMeta,
        tableId.isAcceptableOrUnknown(data['table_id']!, _tableIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tableIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    }
    if (data.containsKey('required')) {
      context.handle(
        _requiredMeta,
        required.isAcceptableOrUnknown(data['required']!, _requiredMeta),
      );
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserColumn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserColumn(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tableId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      required: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}required'],
      )!,
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      ),
    );
  }

  @override
  $UserColumnsTable createAlias(String alias) {
    return $UserColumnsTable(attachedDatabase, alias);
  }
}

class UserColumn extends DataClass implements Insertable<UserColumn> {
  final String id;
  final String tableId;
  final String name;
  final String type;
  final int orderIndex;
  final bool required;
  final String? optionsJson;
  const UserColumn({
    required this.id,
    required this.tableId,
    required this.name,
    required this.type,
    required this.orderIndex,
    required this.required,
    this.optionsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['table_id'] = Variable<String>(tableId);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['order_index'] = Variable<int>(orderIndex);
    map['required'] = Variable<bool>(required);
    if (!nullToAbsent || optionsJson != null) {
      map['options_json'] = Variable<String>(optionsJson);
    }
    return map;
  }

  UserColumnsCompanion toCompanion(bool nullToAbsent) {
    return UserColumnsCompanion(
      id: Value(id),
      tableId: Value(tableId),
      name: Value(name),
      type: Value(type),
      orderIndex: Value(orderIndex),
      required: Value(required),
      optionsJson: optionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(optionsJson),
    );
  }

  factory UserColumn.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserColumn(
      id: serializer.fromJson<String>(json['id']),
      tableId: serializer.fromJson<String>(json['tableId']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      required: serializer.fromJson<bool>(json['required']),
      optionsJson: serializer.fromJson<String?>(json['optionsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tableId': serializer.toJson<String>(tableId),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'required': serializer.toJson<bool>(required),
      'optionsJson': serializer.toJson<String?>(optionsJson),
    };
  }

  UserColumn copyWith({
    String? id,
    String? tableId,
    String? name,
    String? type,
    int? orderIndex,
    bool? required,
    Value<String?> optionsJson = const Value.absent(),
  }) => UserColumn(
    id: id ?? this.id,
    tableId: tableId ?? this.tableId,
    name: name ?? this.name,
    type: type ?? this.type,
    orderIndex: orderIndex ?? this.orderIndex,
    required: required ?? this.required,
    optionsJson: optionsJson.present ? optionsJson.value : this.optionsJson,
  );
  UserColumn copyWithCompanion(UserColumnsCompanion data) {
    return UserColumn(
      id: data.id.present ? data.id.value : this.id,
      tableId: data.tableId.present ? data.tableId.value : this.tableId,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      required: data.required.present ? data.required.value : this.required,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserColumn(')
          ..write('id: $id, ')
          ..write('tableId: $tableId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('required: $required, ')
          ..write('optionsJson: $optionsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, tableId, name, type, orderIndex, required, optionsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserColumn &&
          other.id == this.id &&
          other.tableId == this.tableId &&
          other.name == this.name &&
          other.type == this.type &&
          other.orderIndex == this.orderIndex &&
          other.required == this.required &&
          other.optionsJson == this.optionsJson);
}

class UserColumnsCompanion extends UpdateCompanion<UserColumn> {
  final Value<String> id;
  final Value<String> tableId;
  final Value<String> name;
  final Value<String> type;
  final Value<int> orderIndex;
  final Value<bool> required;
  final Value<String?> optionsJson;
  final Value<int> rowid;
  const UserColumnsCompanion({
    this.id = const Value.absent(),
    this.tableId = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.required = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserColumnsCompanion.insert({
    required String id,
    required String tableId,
    required String name,
    required String type,
    this.orderIndex = const Value.absent(),
    this.required = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tableId = Value(tableId),
       name = Value(name),
       type = Value(type);
  static Insertable<UserColumn> custom({
    Expression<String>? id,
    Expression<String>? tableId,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? orderIndex,
    Expression<bool>? required,
    Expression<String>? optionsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tableId != null) 'table_id': tableId,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (orderIndex != null) 'order_index': orderIndex,
      if (required != null) 'required': required,
      if (optionsJson != null) 'options_json': optionsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserColumnsCompanion copyWith({
    Value<String>? id,
    Value<String>? tableId,
    Value<String>? name,
    Value<String>? type,
    Value<int>? orderIndex,
    Value<bool>? required,
    Value<String?>? optionsJson,
    Value<int>? rowid,
  }) {
    return UserColumnsCompanion(
      id: id ?? this.id,
      tableId: tableId ?? this.tableId,
      name: name ?? this.name,
      type: type ?? this.type,
      orderIndex: orderIndex ?? this.orderIndex,
      required: required ?? this.required,
      optionsJson: optionsJson ?? this.optionsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tableId.present) {
      map['table_id'] = Variable<String>(tableId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (required.present) {
      map['required'] = Variable<bool>(required.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserColumnsCompanion(')
          ..write('id: $id, ')
          ..write('tableId: $tableId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('required: $required, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserTablesTable userTables = $UserTablesTable(this);
  late final $UserColumnsTable userColumns = $UserColumnsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [userTables, userColumns];
}

typedef $$UserTablesTableCreateCompanionBuilder =
    UserTablesCompanion Function({
      required String id,
      required String name,
      Value<String?> tag,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$UserTablesTableUpdateCompanionBuilder =
    UserTablesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> tag,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$UserTablesTableReferences
    extends BaseReferences<_$AppDatabase, $UserTablesTable, UserTable> {
  $$UserTablesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UserColumnsTable, List<UserColumn>>
  _userColumnsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.userColumns,
    aliasName: $_aliasNameGenerator(db.userTables.id, db.userColumns.tableId),
  );

  $$UserColumnsTableProcessedTableManager get userColumnsRefs {
    final manager = $$UserColumnsTableTableManager(
      $_db,
      $_db.userColumns,
    ).filter((f) => f.tableId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_userColumnsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UserTablesTableFilterComposer
    extends Composer<_$AppDatabase, $UserTablesTable> {
  $$UserTablesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userColumnsRefs(
    Expression<bool> Function($$UserColumnsTableFilterComposer f) f,
  ) {
    final $$UserColumnsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userColumns,
      getReferencedColumn: (t) => t.tableId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserColumnsTableFilterComposer(
            $db: $db,
            $table: $db.userColumns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UserTablesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserTablesTable> {
  $$UserTablesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserTablesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserTablesTable> {
  $$UserTablesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> userColumnsRefs<T extends Object>(
    Expression<T> Function($$UserColumnsTableAnnotationComposer a) f,
  ) {
    final $$UserColumnsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userColumns,
      getReferencedColumn: (t) => t.tableId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserColumnsTableAnnotationComposer(
            $db: $db,
            $table: $db.userColumns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UserTablesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserTablesTable,
          UserTable,
          $$UserTablesTableFilterComposer,
          $$UserTablesTableOrderingComposer,
          $$UserTablesTableAnnotationComposer,
          $$UserTablesTableCreateCompanionBuilder,
          $$UserTablesTableUpdateCompanionBuilder,
          (UserTable, $$UserTablesTableReferences),
          UserTable,
          PrefetchHooks Function({bool userColumnsRefs})
        > {
  $$UserTablesTableTableManager(_$AppDatabase db, $UserTablesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserTablesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserTablesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserTablesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserTablesCompanion(
                id: id,
                name: name,
                tag: tag,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> tag = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserTablesCompanion.insert(
                id: id,
                name: name,
                tag: tag,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$UserTablesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userColumnsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (userColumnsRefs) db.userColumns],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (userColumnsRefs)
                    await $_getPrefetchedData<
                      UserTable,
                      $UserTablesTable,
                      UserColumn
                    >(
                      currentTable: table,
                      referencedTable: $$UserTablesTableReferences
                          ._userColumnsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$UserTablesTableReferences(
                            db,
                            table,
                            p0,
                          ).userColumnsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.tableId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$UserTablesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserTablesTable,
      UserTable,
      $$UserTablesTableFilterComposer,
      $$UserTablesTableOrderingComposer,
      $$UserTablesTableAnnotationComposer,
      $$UserTablesTableCreateCompanionBuilder,
      $$UserTablesTableUpdateCompanionBuilder,
      (UserTable, $$UserTablesTableReferences),
      UserTable,
      PrefetchHooks Function({bool userColumnsRefs})
    >;
typedef $$UserColumnsTableCreateCompanionBuilder =
    UserColumnsCompanion Function({
      required String id,
      required String tableId,
      required String name,
      required String type,
      Value<int> orderIndex,
      Value<bool> required,
      Value<String?> optionsJson,
      Value<int> rowid,
    });
typedef $$UserColumnsTableUpdateCompanionBuilder =
    UserColumnsCompanion Function({
      Value<String> id,
      Value<String> tableId,
      Value<String> name,
      Value<String> type,
      Value<int> orderIndex,
      Value<bool> required,
      Value<String?> optionsJson,
      Value<int> rowid,
    });

final class $$UserColumnsTableReferences
    extends BaseReferences<_$AppDatabase, $UserColumnsTable, UserColumn> {
  $$UserColumnsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserTablesTable _tableIdTable(_$AppDatabase db) =>
      db.userTables.createAlias(
        $_aliasNameGenerator(db.userColumns.tableId, db.userTables.id),
      );

  $$UserTablesTableProcessedTableManager get tableId {
    final $_column = $_itemColumn<String>('table_id')!;

    final manager = $$UserTablesTableTableManager(
      $_db,
      $_db.userTables,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tableIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserColumnsTableFilterComposer
    extends Composer<_$AppDatabase, $UserColumnsTable> {
  $$UserColumnsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get required => $composableBuilder(
    column: $table.required,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$UserTablesTableFilterComposer get tableId {
    final $$UserTablesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tableId,
      referencedTable: $db.userTables,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserTablesTableFilterComposer(
            $db: $db,
            $table: $db.userTables,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserColumnsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserColumnsTable> {
  $$UserColumnsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get required => $composableBuilder(
    column: $table.required,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserTablesTableOrderingComposer get tableId {
    final $$UserTablesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tableId,
      referencedTable: $db.userTables,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserTablesTableOrderingComposer(
            $db: $db,
            $table: $db.userTables,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserColumnsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserColumnsTable> {
  $$UserColumnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get required =>
      $composableBuilder(column: $table.required, builder: (column) => column);

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  $$UserTablesTableAnnotationComposer get tableId {
    final $$UserTablesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tableId,
      referencedTable: $db.userTables,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserTablesTableAnnotationComposer(
            $db: $db,
            $table: $db.userTables,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserColumnsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserColumnsTable,
          UserColumn,
          $$UserColumnsTableFilterComposer,
          $$UserColumnsTableOrderingComposer,
          $$UserColumnsTableAnnotationComposer,
          $$UserColumnsTableCreateCompanionBuilder,
          $$UserColumnsTableUpdateCompanionBuilder,
          (UserColumn, $$UserColumnsTableReferences),
          UserColumn,
          PrefetchHooks Function({bool tableId})
        > {
  $$UserColumnsTableTableManager(_$AppDatabase db, $UserColumnsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserColumnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserColumnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserColumnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tableId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<bool> required = const Value.absent(),
                Value<String?> optionsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserColumnsCompanion(
                id: id,
                tableId: tableId,
                name: name,
                type: type,
                orderIndex: orderIndex,
                required: required,
                optionsJson: optionsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tableId,
                required String name,
                required String type,
                Value<int> orderIndex = const Value.absent(),
                Value<bool> required = const Value.absent(),
                Value<String?> optionsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserColumnsCompanion.insert(
                id: id,
                tableId: tableId,
                name: name,
                type: type,
                orderIndex: orderIndex,
                required: required,
                optionsJson: optionsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$UserColumnsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tableId = false}) {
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
                    if (tableId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tableId,
                                referencedTable: $$UserColumnsTableReferences
                                    ._tableIdTable(db),
                                referencedColumn: $$UserColumnsTableReferences
                                    ._tableIdTable(db)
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

typedef $$UserColumnsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserColumnsTable,
      UserColumn,
      $$UserColumnsTableFilterComposer,
      $$UserColumnsTableOrderingComposer,
      $$UserColumnsTableAnnotationComposer,
      $$UserColumnsTableCreateCompanionBuilder,
      $$UserColumnsTableUpdateCompanionBuilder,
      (UserColumn, $$UserColumnsTableReferences),
      UserColumn,
      PrefetchHooks Function({bool tableId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserTablesTableTableManager get userTables =>
      $$UserTablesTableTableManager(_db, _db.userTables);
  $$UserColumnsTableTableManager get userColumns =>
      $$UserColumnsTableTableManager(_db, _db.userColumns);
}
