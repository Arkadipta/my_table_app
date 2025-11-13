import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models.dart';
import '../repositories/table_repository.dart';
import 'package:uuid/uuid.dart';
import '../db/app_db.dart';
import 'package:drift/drift.dart' show Value;


class CreateTableScreen extends ConsumerStatefulWidget {
  const CreateTableScreen({super.key});

  @override
  ConsumerState<CreateTableScreen> createState() => _CreateTableScreenState();
}

class _CreateTableScreenState extends ConsumerState<CreateTableScreen> {
  final _formKey = GlobalKey<FormState>();
  String _tableName = '';
  final List<UserColumn> _columns = [];

  void _addColumn() {
    setState(() {
      _columns.add(
        UserColumn(
          id: Uuid().v4(),
          name: '',
          type: ColumnType.textType,
          tableId: _tableName,
          orderIndex: _columns.length,
          required: false, 
        ),
      );
    });
  }

  void _removeColumn(int index) {
    setState(() {
      _columns.removeAt(index);
    });
  }

  void _saveTable() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final repo = ref.read(tableRepositoryProvider);
      // await repo.createTable(_tableName, _columns);
      await repo.createTable(
  _tableName,
  _columns.map((c) {
    return UserColumnsCompanion.insert(
      id: c.id,
      tableId: c.tableId,
      name: c.name,
      type: c.type,
      orderIndex: Value(c.orderIndex),
      required: Value(c.required),
      optionsJson: const Value(null),
    );
  }).toList(),
);
      Navigator.of(context).pop();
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
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a table name';
                  }
                  return null;
                },
                onSaved: (value) {
                  _tableName = value!;
                },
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
              Expanded(
                child: ListView.builder(
                  itemCount: _columns.length,
                  itemBuilder: (context, index) {
                    final column = _columns[index];
                    return Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: column.name,
                            decoration: const InputDecoration(
                              labelText: 'Column Name',
                            ),
                            onChanged: (value) {
                              _columns[index] = UserColumn(
                                id: column.id,
                                name: value,
                                type: column.type,
                                tableId: _tableName,
                                orderIndex: _columns.length,
                                required: false, 
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: column.type,
                          items: const [
                            DropdownMenuItem(
                              value: ColumnType.textType,
                              child: Text('Text'),
                            ),
                            DropdownMenuItem(
                              value: ColumnType.intType,
                              child: Text('Integer'),
                            ),
                            DropdownMenuItem(
                              value: ColumnType.floatType,
                              child: Text('Float'),
                            ),
                            DropdownMenuItem(
                              value: ColumnType.dateType,
                              child: Text('Date'),
                            ),
                            DropdownMenuItem(
                              value: ColumnType.timeType,
                              child: Text('Time'),
                            ),
                            DropdownMenuItem(
                              value: ColumnType.datetimeType,
                              child: Text('DateTime'),
                            ),
                            DropdownMenuItem(
                              value: ColumnType.boolType,
                              child: Text('Boolean'),
                            ),
                            DropdownMenuItem(
                              value: ColumnType.tagsType,
                              child: Text('Tags'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _columns[index] = UserColumn(
                                id: column.id,
                                name: column.name,
                                type: value!,
                                tableId: _tableName,
                                orderIndex: _columns.length,
                                required: false, 
                              );
                            });
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.remove_circle),
                          onPressed: () => _removeColumn(index),
                        ),
                      ],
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
