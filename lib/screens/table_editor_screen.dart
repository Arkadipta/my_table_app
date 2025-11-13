import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pluto_grid/pluto_grid.dart';
import '../repositories/table_repository.dart';
import '../models.dart';
import '../db/app_db.dart';
import '../widgets/dynamic_row_form.dart';

class TableEditorScreen extends ConsumerStatefulWidget {
  final String tableId;
  final String tableName;

  const TableEditorScreen({
    required this.tableId,
    required this.tableName,
    super.key,
  });

  @override
  ConsumerState<TableEditorScreen> createState() => _TableEditorScreenState();
}

class _TableEditorScreenState extends ConsumerState<TableEditorScreen> {
  List<UserColumn> columns = [];
  List<Map<String, dynamic>> rows = [];
  List<PlutoColumn> plutoCols = [];
  List<PlutoRow> plutoRows = [];

  // ───────────────────────────────
  // Load table schema + rows
  // ───────────────────────────────
  Future<void> _load() async {
    final repo = ref.read(tableRepositoryProvider);
    final cols = await repo.getColumnsForTable(widget.tableId);
    final rws = await repo.getRows(widget.tableName);

    setState(() {
      columns = cols;
      rows = rws;

      // Define PlutoGrid columns
      plutoCols = columns.map((c) {
        PlutoColumnType pType = PlutoColumnType.text();

        final type = c.type.toUpperCase();

        if (type == ColumnType.intType ||
            type == ColumnType.floatType ||
            type == 'INTEGER' ||
            type == 'REAL') {
          pType = PlutoColumnType.number();
        } else if (type == ColumnType.dateType ||
            type == ColumnType.datetimeType) {
          pType = PlutoColumnType.date();
        }

        return PlutoColumn(
          title: c.name,
          field: c.name, // use column name, not id
          type: pType,
        );
      }).toList();

      // Populate PlutoGrid rows
      plutoRows = rows.map((row) {
        final cells = <String, PlutoCell>{};
        for (final col in columns) {
          final val = row[col.name];
          cells[col.name] = PlutoCell(value: val ?? '');
        }
        return PlutoRow(cells: cells);
      }).toList();
    });
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ───────────────────────────────
  // Add Row
  // ───────────────────────────────
  void _openAddRow() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: DynamicRowForm(
          columns: columns,
          onSave: (data) async {
            final repo = ref.read(tableRepositoryProvider);
            await repo.insertRow(widget.tableName, data);
            await _load();
            if (mounted) Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  // ───────────────────────────────
  // Edit Row (optional)
  // ───────────────────────────────
  void _openEditRow(PlutoRow row, int rowIdx) {
    final initial = <String, dynamic>{};
    for (final c in columns) {
      initial[c.name] = row.cells[c.name]?.value;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: DynamicRowForm(
          columns: columns,
          initialData: initial,
          onSave: (data) async {
            // You can implement repo.updateRow() later.
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  // ───────────────────────────────
  // Build UI
  // ───────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tableName),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: columns.isEmpty
          ? const Center(
              child: Text(
                'No columns defined.\nAdd columns via schema editor.',
                textAlign: TextAlign.center,
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(8.0),
              child: PlutoGrid(
                columns: plutoCols,
                rows: plutoRows,
                onRowDoubleTap: (event) {
                  _openEditRow(event.row, event.rowIdx);
                },
                configuration: const PlutoGridConfiguration(),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddRow,
        tooltip: 'Add Row',
        child: const Icon(Icons.add),
      ),
    );
  }
}