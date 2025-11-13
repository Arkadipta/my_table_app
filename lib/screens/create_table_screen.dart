import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/table_repository.dart';
import '../models.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' show Value;
import '../db/app_db.dart';
import 'package:go_router/go_router.dart';
import '../router/back_button_guard.dart';

class CreateTableScreen extends ConsumerStatefulWidget {
  const CreateTableScreen({super.key});

  @override
  ConsumerState<CreateTableScreen> createState() => _CreateTableScreenState();
}

class _CreateTableScreenState extends ConsumerState<CreateTableScreen> {
  final _formKey = GlobalKey<FormState>();

  String _tableName = '';

  /// A clean struct for holding the fields while editing
  final List<({String name, String type})> _columns = [];

  // bool _dirty = false;

  void _addColumn() {
    setState(() {
      _columns.add((name: '', type: ColumnType.textType));
    });
    ref.read(unsavedChangesProvider.notifier).setDirty(true);
  }

  void _removeColumn(int index) {
    setState(() {
      _columns.removeAt(index);
    });
    ref.read(unsavedChangesProvider.notifier).setDirty(true);
  }

  void _saveTable() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    // Validate column names are not empty
    for (final c in _columns) {
      if (c.name.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Column names cannot be empty')),
        );
        return;
      }
    }

    final repo = ref.read(tableRepositoryProvider);

    // Convert UI struct → Drift companion models
    final metadataColumns = _columns.map((c) {
      return UserColumnsCompanion.insert(
        id: const Uuid().v4(), // temporary; repo will replace tableId properly
        tableId: '', // repo will override
        name: c.name.trim(),
        type: c.type, // logical type
        orderIndex: Value(_columns.indexOf(c)),
      );
    }).toList();

    await repo.createTable(_tableName, metadataColumns);

    if (mounted) {
      ref.read(unsavedChangesProvider.notifier).setDirty(false);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Table'),
        actions: [
          IconButton(onPressed: _saveTable, icon: const Icon(Icons.save)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Table Name'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
                onSaved: (v) => _tableName = v!.trim(),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Columns'),
                  ElevatedButton(
                    onPressed: _addColumn,
                    child: const Text('Add Column'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _columns.length,
                  itemBuilder: (context, index) {
                    final c = _columns[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: c.name,
                              decoration: const InputDecoration(
                                labelText: 'Column Name',
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Required'
                                  : null,
                              onChanged: (v) {
                                setState(() {
                                  _columns[index] = (
                                    name: v.trim(),
                                    type: c.type,
                                  );
                                });
                                ref
                                    .read(unsavedChangesProvider.notifier)
                                    .setDirty(true);
                                // _dirty = true;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          DropdownButton<String>(
                            value: c.type,
                            onChanged: (value) {
                              setState(() {
                                _columns[index] = (name: c.name, type: value!);
                              });
                              ref
                                  .read(unsavedChangesProvider.notifier)
                                  .setDirty(true);
                              // _dirty = true;
                            },
                            items: const [
                              DropdownMenuItem(
                                value: ColumnType.textType,
                                child: Text("Text"),
                              ),
                              DropdownMenuItem(
                                value: ColumnType.intType,
                                child: Text("Integer"),
                              ),
                              DropdownMenuItem(
                                value: ColumnType.floatType,
                                child: Text("Float"),
                              ),
                              DropdownMenuItem(
                                value: ColumnType.dateType,
                                child: Text("Date"),
                              ),
                              DropdownMenuItem(
                                value: ColumnType.timeType,
                                child: Text("Time"),
                              ),
                              DropdownMenuItem(
                                value: ColumnType.datetimeType,
                                child: Text("DateTime"),
                              ),
                              DropdownMenuItem(
                                value: ColumnType.boolType,
                                child: Text("Boolean"),
                              ),
                              DropdownMenuItem(
                                value: ColumnType.tagsType,
                                child: Text("Tags"),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle),
                            onPressed: () => _removeColumn(index),
                            color: Colors.red,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
