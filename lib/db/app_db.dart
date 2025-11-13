// app_db.dart

// import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_db.g.dart';

// ───────────────────────────────
// 1. Static Metadata Tables
// ───────────────────────────────

class UserTables extends Table {
  TextColumn get id => text()(); // internal UUID
  TextColumn get name => text().unique()(); // actual SQL table name
  TextColumn get tag => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class UserColumns extends Table {
  TextColumn get id => text()();
  TextColumn get tableId =>
      text().customConstraint('REFERENCES user_tables(id)')();
  TextColumn get name => text()();
  TextColumn get type => text()(); // "INTEGER", "REAL", "TEXT"
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
  BoolColumn get required => boolean().withDefault(const Constant(false))();
  TextColumn get optionsJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ───────────────────────────────
// 2. Main Drift Database
// ───────────────────────────────

@DriftDatabase(tables: [UserTables, UserColumns])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  @override
  int get schemaVersion => 1;

  // ───────────────────────────────
  // Drop-in Replacements
  // ───────────────────────────────

  /// Create a new logical user table and physically instantiate it in SQLite.
  Future<void> createUserTable(
    String id,
    String name,
    Map<String, String> columns,
  ) async {
    // 1️⃣ Insert metadata
    await into(userTables).insertOnConflictUpdate(
      UserTablesCompanion.insert(id: id, name: name, tag: const Value(null)),
    );

    final List<UserColumnsCompanion> colInserts = [];
    int i = 0;
    for (final entry in columns.entries) {
      final colName = entry.key.trim();
      final colType = entry.value.trim().toUpperCase();

      if (colName.isEmpty || colType.isEmpty) {
        throw Exception("Column names and types cannot be empty");
      }

      colInserts.add(
        UserColumnsCompanion.insert(
          id: '$id-${entry.key}',
          tableId: id,
          name: colName,
          type: colType,
          orderIndex: Value(i++),
        ),
      );
    }
    await batch((b) => b.insertAll(userColumns, colInserts));

    // 2️⃣ Build CREATE TABLE SQL
    final colDefs = columns.entries
        .map((e) => '${e.key} ${e.value.toUpperCase()}')
        .join(', ');
    final sql =
        'CREATE TABLE IF NOT EXISTS $name (id INTEGER PRIMARY KEY AUTOINCREMENT, $colDefs)';
    await customStatement(sql);
  }

  /// Insert a new row into a dynamic table
  Future<void> insertRow(String tableName, Map<String, dynamic> row) async {
    final cols = row.keys.join(', ');
    final placeholders = row.keys.map((_) => '?').join(', ');
    await customStatement(
      'INSERT INTO "$tableName" ($cols) VALUES ($placeholders)',
      row.values.toList(),
    );
  }

  Future<void> deleteRows(
    String tableName, {
    List<int>? ids,
    String? whereClause,
  }) async {
    if (ids != null && ids.isNotEmpty) {
      final placeholders = ids.map((_) => '?').join(', ');
      await customStatement(
        'DELETE FROM "$tableName" WHERE id IN ($placeholders)',
        ids,
      );
    } else if (whereClause != null && whereClause.isNotEmpty) {
      await customStatement('DELETE FROM "$tableName" WHERE $whereClause');
    }
  }

  /// Fetch all rows from a dynamic table
  Future<List<Map<String, dynamic>>> getTableRows(String tableName) async {
    final res = await customSelect('SELECT * FROM "$tableName"').get();
    return res.map((r) => r.data).toList();
  }

  /// Filter rows dynamically using SQL condition
  Future<List<Map<String, dynamic>>> filterTableRows(
    String tableName,
    String whereClause, [
    List<dynamic>? args,
  ]) async {
    final res = await customSelect(
      'SELECT * FROM "$tableName" WHERE $whereClause',
      variables: [
        if (args != null) ...args.map((v) => Variable.withString('$v')),
      ],
    ).get();
    return res.map((r) => r.data).toList();
  }

  /// Delete a table
  Future<void> deleteUserTable(String id, String tableName) async {
    await customStatement('DROP TABLE IF EXISTS "$tableName"');
    await (delete(userTables)..where((t) => t.id.equals(id))).go();
    await (delete(userColumns)..where((t) => t.tableId.equals(id))).go();
  }

  /// List all user-created tables
  Future<List<UserTable>> listUserTables() => select(userTables).get();

  /// Get column schema for a given table
  Future<List<UserColumn>> getColumnsForTable(String tableId) =>
      (select(userColumns)
            ..where((c) => c.tableId.equals(tableId))
            ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
          .get();

  Future<void> deleteColumn(
    String tableId,
    String tableName,
    String columnName,
  ) async {
    await customStatement('ALTER TABLE "$tableName" DROP COLUMN $columnName');
    await (delete(userColumns)
          ..where((c) => c.tableId.equals(tableId) & c.name.equals(columnName)))
        .go();
  }

  Future<void> addColumn(
    String tableId,
    String tableName,
    String columnName,
    String columnType,
  ) async {
    await customStatement(
      'ALTER TABLE "$tableName" ADD COLUMN $columnName $columnType',
    );
    await into(userColumns).insert(
      UserColumnsCompanion.insert(
        id: '$tableId-$columnName',
        tableId: tableId,
        name: columnName,
        type: columnType.toUpperCase(),
        orderIndex: const Value(999),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> renameColumn(
    String tableId,
    String tableName,
    String oldName,
    String newName,
  ) async {
    // SQLite 3.25+ supports RENAME COLUMN directly
    await customStatement(
      'ALTER TABLE "$tableName" RENAME COLUMN $oldName TO $newName',
    );

    // Update metadata
    await (update(userColumns)
          ..where((c) => c.tableId.equals(tableId) & c.name.equals(oldName)))
        .write(UserColumnsCompanion(name: Value(newName)));
  }

  Future<void> changeColumnType(
    String tableId,
    String tableName,
    String columnName,
    String newType,
  ) async {
    // 1️⃣ Fetch current column definitions
    final cols = await getColumnsForTable(tableId);
    final tempName = '${tableName}_temp';

    // 2️⃣ Fetch existing foreign keys, indexes, and triggers
    final metadata = await customSelect(
      '''
    SELECT type, name, sql FROM sqlite_master
    WHERE tbl_name = ? AND sql IS NOT NULL
    ''',
      variables: [Variable.withString(tableName)],
    ).get();

    // Separate them
    final foreignKeys = <String>[];
    final indexes = <String>[];
    final triggers = <String>[];

    for (final row in metadata) {
      final type = row.data['type'] as String;
      final sql = row.data['sql'] as String;
      if (type == 'index') {
        indexes.add(sql);
      } else if (type == 'trigger') {
        triggers.add(sql);
      } else if (type == 'table' && sql.contains('FOREIGN KEY')) {
        foreignKeys.add(sql);
      }
    }

    // 3️⃣ Build new table definition (with same foreign keys)
    final columnDefs = cols
        .map((c) {
          final type = (c.name == columnName) ? newType.toUpperCase() : c.type;
          return '${c.name} $type';
        })
        .join(', ');

    // Extract foreign key clauses if any
    final fkClauses = <String>[];
    for (final fkSql in foreignKeys) {
      final fkMatches = RegExp(
        r'FOREIGN KEY\s*\(.*?\).*?(?=\))',
        caseSensitive: false,
      ).allMatches(fkSql);
      fkClauses.addAll(fkMatches.map((m) => m.group(0)!));
    }

    final fkString = fkClauses.isNotEmpty ? ', ${fkClauses.join(', ')}' : '';
    final createTempSQL = 'CREATE TABLE $tempName ($columnDefs$fkString)';

    // 4️⃣ Create temp table
    await customStatement(createTempSQL);

    // 5️⃣ Copy data with casting
    final columnNames = cols.map((c) => c.name).join(', ');
    final selectExpr = cols
        .map((c) {
          if (c.name == columnName) {
            return 'CAST(${c.name} AS $newType)';
          } else {
            return c.name;
          }
        })
        .join(', ');

    await customStatement(
      'INSERT INTO $tempName ($columnNames) SELECT $selectExpr FROM "$tableName"',
    );

    // 6️⃣ Drop old table and rename
    await customStatement('DROP TABLE "$tableName"');
    await customStatement('ALTER TABLE $tempName RENAME TO "$tableName"');

    // 7️⃣ Recreate indexes
    for (final sql in indexes) {
      final fixedSQL = sql.replaceAll(
        RegExp(r'\b' + tableName + r'\b_temp'),
        tableName,
      );
      await customStatement(fixedSQL);
    }

    // 8️⃣ Recreate triggers
    for (final sql in triggers) {
      final fixedSQL = sql.replaceAll(
        RegExp(r'\b' + tableName + r'\b_temp'),
        tableName,
      );
      await customStatement(fixedSQL);
    }

    // 9️⃣ Update metadata
    await (update(userColumns)
          ..where((c) => c.tableId.equals(tableId) & c.name.equals(columnName)))
        .write(UserColumnsCompanion(type: Value(newType.toUpperCase())));
  }
}

// ───────────────────────────────
// 3. DB Connection
// ───────────────────────────────

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'tables.db');
    return NativeDatabase(File(path));
  });
}
