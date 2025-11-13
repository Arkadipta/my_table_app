// lib/repository/table_repository.dart

import 'package:drift/drift.dart' show Value, InsertMode;
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../db/app_db.dart';

// Use UUID for unique table and column IDs
final uuid = Uuid();

/// Provide a singleton AppDatabase instance using Riverpod
final appDbProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// Expose a repository for use throughout the app
final tableRepositoryProvider = Provider<TableRepository>((ref) {
  final db = ref.read(appDbProvider);
  return TableRepository(db);
});

/// The main repository class
class TableRepository {
  final AppDatabase db;
  TableRepository(this.db);

  // ───────────────────────────────
  // 1️⃣ Logical Type Mapping
  // ───────────────────────────────

  /// Maps a logical data type (used in metadata/UI) to a valid SQLite type.
  String _mapToSqliteType(String logicalType) {
    switch (logicalType.toUpperCase()) {
      case 'INTEGER':
      case 'INT':
        return 'INTEGER';
      case 'REAL':
      case 'FLOAT':
      case 'DOUBLE':
        return 'REAL';
      case 'TEXT':
      case 'STRING':
      case 'DATE':
      case 'TIME':
      case 'DATETIME':
      case 'SINGLE_CHOICE':
      case 'MULTI_CHOICE':
        return 'TEXT';
      default:
        return 'TEXT';
    }
  }

  // ───────────────────────────────
  // 2️⃣ Table Operations
  // ───────────────────────────────

  Future<void> createTable(
    String name,
    List<UserColumnsCompanion> columns, {
    String? tag,
  }) async {
    final tableId = uuid.v4();

    // Insert into metadata (UserTables)
    await db
        .into(db.userTables)
        .insertOnConflictUpdate(
          UserTablesCompanion.insert(id: tableId, name: name, tag: Value(tag)),
        );

    print(columns);
    // Insert columns metadata
    final colDefs = <String>[];
    int order = 0;
    for (final col in columns) {
      final logicalType = col.type.value;
      final sqlType = _mapToSqliteType(logicalType);
      final opts = col.optionsJson.present
          ? col.optionsJson.value
          : (col.optionsJson.value ?? '');

      final insertCol = UserColumnsCompanion.insert(
        id: '$tableId-${col.name.value}',
        tableId: tableId,
        name: col.name.value,
        type: Value(logicalType.toUpperCase()).toString(),
        orderIndex: Value(order++),
        required: col.required,
        optionsJson: Value(opts),
      );
      await db.into(db.userColumns).insert(insertCol);
      colDefs.add('${col.name.value} $sqlType');
    }

    // Physically create the SQLite table
    final sql = colDefs.isEmpty
        ? 'CREATE TABLE IF NOT EXISTS "$name" (id INTEGER PRIMARY KEY AUTOINCREMENT)'
        : 'CREATE TABLE IF NOT EXISTS "$name" (id INTEGER PRIMARY KEY AUTOINCREMENT, ${colDefs.join(', ')})';
    await db.customStatement(sql);
  }

  Future<void> deleteTable(String tableId, String tableName) async {
    await db.deleteUserTable(tableId, tableName);
  }

  Future<List<UserTable>> getAllTables() async {
    return db.listUserTables();
  }

  // ───────────────────────────────
  // 3️⃣ Column Operations
  // ───────────────────────────────

  Future<List<UserColumn>> getColumnsForTable(String tableId) async {
    return db.getColumnsForTable(tableId);
  }

  Future<void> addColumn(
    String tableId,
    String tableName,
    String columnName,
    String logicalType, {
    List<String>? options,
    bool required = false,
  }) async {
    final sqlType = _mapToSqliteType(logicalType);
    await db.addColumn(tableId, tableName, columnName, sqlType);
    await db
        .into(db.userColumns)
        .insert(
          UserColumnsCompanion.insert(
            id: '$tableId-$columnName',
            tableId: tableId,
            name: columnName,
            type: Value(logicalType.toUpperCase()).toString(),
            optionsJson: Value(options != null ? jsonEncode(options) : null),
            required: Value(required),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> renameColumn(
    String tableId,
    String tableName,
    String oldName,
    String newName,
  ) => db.renameColumn(tableId, tableName, oldName, newName);

  Future<void> deleteColumn(
    String tableId,
    String tableName,
    String columnName,
  ) => db.deleteColumn(tableId, tableName, columnName);

  Future<void> changeColumnType(
    String tableId,
    String tableName,
    String columnName,
    String newLogicalType,
  ) async {
    final sqlType = _mapToSqliteType(newLogicalType);
    await db.changeColumnType(tableId, tableName, columnName, sqlType);
  }

  // ───────────────────────────────
  // 4️⃣ Row Operations
  // ───────────────────────────────

  Future<void> insertRow(String tableName, Map<String, dynamic> row) async {
    // Convert logical values to SQLite-storable types
    final normalized = row.map(
      (key, value) => MapEntry(key, _serializeValue(value)),
    );
    await db.insertRow(tableName, normalized);
  }

  Future<List<Map<String, dynamic>>> getRows(String tableName) async {
    final res = await db.getTableRows(tableName);
    return res
        .map((r) => r.map((k, v) => MapEntry(k, _deserializeValue(v))))
        .toList();
  }

  Future<void> deleteRows(String tableName, {List<int>? ids, String? where}) =>
      db.deleteRows(tableName, ids: ids, whereClause: where);

  // ───────────────────────────────
  // 5️⃣ Value Serialization Helpers
  // ───────────────────────────────

  dynamic _serializeValue(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value.toIso8601String();
    if (value is List<String>) return jsonEncode(value);
    return value;
  }

  dynamic _deserializeValue(dynamic value) {
    if (value is String) {
      // Try parse DateTime
      if (RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(value)) {
        try {
          return DateTime.parse(value);
        } catch (_) {}
      }
      // Try parse JSON array (for multi-choice)
      if (value.trim().startsWith('[') && value.trim().endsWith(']')) {
        try {
          return List<String>.from(jsonDecode(value));
        } catch (_) {}
      }
    }
    return value;
  }
}
