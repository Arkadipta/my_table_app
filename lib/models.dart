// lib/models.dart
class ColumnType {
  static const textType = 'TEXT';
  static const intType = 'INTEGER';
  static const floatType = 'REAL';
  static const dateType = 'DATE';
  static const timeType = 'TIME';
  static const datetimeType = 'DATETIME';
  static const boolType = 'BOOLEAN';
  static const tagsType = 'MULTI_CHOICE'; // same as your logical type
  static const singleChoiceType = 'SINGLE_CHOICE';
}

/// Optional: A class to represent rows in user-created tables.
/// Useful if you want type safety in the UI or repository layer.
class TableRowModel {
  final int? id; // rows in user tables use INTEGER PRIMARY KEY AUTOINCREMENT
  final String tableName;
  final Map<String, dynamic> data;

  TableRowModel({
    this.id,
    required this.tableName,
    required this.data,
  });
}