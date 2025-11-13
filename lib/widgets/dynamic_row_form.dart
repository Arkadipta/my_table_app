import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import '../models.dart';
import 'dart:convert';
import '../db/app_db.dart';

class DynamicRowForm extends StatefulWidget {
  final List<UserColumn> columns;
  final Map<String, dynamic>? initialData;
  final void Function(Map<String, dynamic>) onSave;

  const DynamicRowForm({
    required this.columns,
    this.initialData,
    required this.onSave,
    super.key,
  });

  @override
  State<DynamicRowForm> createState() => _DynamicRowFormState();
}

class _DynamicRowFormState extends State<DynamicRowForm> {
  final _formKey = GlobalKey<FormBuilderState>();

  List<String> _decodeOptions(String? jsonStr) {
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      return List<String>.from(jsonDecode(jsonStr));
    } catch (_) {
      return [];
    }
  }

  bool _isDateType(String t) =>
      t == ColumnType.dateType ||
      t == ColumnType.timeType ||
      t == ColumnType.datetimeType;

  bool _isNumericType(String t) =>
      t == ColumnType.intType || t == ColumnType.floatType ||
      t.toUpperCase() == 'INTEGER' || t.toUpperCase() == 'REAL';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FormBuilder(
          key: _formKey,
          child: Column(
            children: [
              ...widget.columns.map((col) {
                print(col);
                final name = col.name;           // FIX: always use column name
                final type = col.type.toUpperCase();
                final initial = widget.initialData?[name];

                // -------------------------------
                // Numeric types
                // -------------------------------
                if (_isNumericType(type)) {
                  return FormBuilderTextField(
                    name: name,
                    initialValue: initial?.toString(),
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: type == ColumnType.floatType || type == 'REAL',
                    ),
                    decoration: InputDecoration(labelText: col.name),
                  );
                }

                // -------------------------------
                // Date/time/datetime
                // -------------------------------
                if (_isDateType(type)) {
                  return FormBuilderDateTimePicker(
                    name: name,
                    initialValue:
                        initial != null ? DateTime.tryParse(initial) : null,
                    inputType: type == ColumnType.dateType
                        ? InputType.date
                        : type == ColumnType.timeType
                            ? InputType.time
                            : InputType.both,
                    decoration: InputDecoration(labelText: col.name),
                  );
                }

                // -------------------------------
                // Boolean
                // -------------------------------
                if (type == ColumnType.boolType) {
                  return FormBuilderCheckbox(
                    name: name,
                    initialValue: initial ?? false,
                    title: Text(col.name),
                  );
                }

                // -------------------------------
                // Tags / Multi-select chips
                // -------------------------------
                if (type == ColumnType.tagsType) {
                  return FormBuilderFilterChips(
                    name: name,
                    options: _decodeOptions(col.optionsJson)
                        .map((o) => FormBuilderChipOption(value: o))
                        .toList(),
                    initialValue:
                        initial != null ? List<String>.from(initial) : [],
                    decoration: InputDecoration(labelText: col.name),
                  );
                }

                // -------------------------------
                // Default text
                // -------------------------------
                return FormBuilderTextField(
                  name: name,
                  initialValue: initial?.toString(),
                  decoration: InputDecoration(labelText: col.name),
                );
              }),

              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState?.saveAndValidate() ?? false) {
                    final raw = _formKey.currentState!.value;
                    final typed = <String, dynamic>{};

                    for (final col in widget.columns) {
                      final name = col.name;
                      final type = col.type.toUpperCase();
                      final v = raw[name];

                      if (_isNumericType(type)) {
                        typed[name] = v == null ? null : num.tryParse(v.toString());
                        continue;
                      }

                      if (_isDateType(type)) {
                        typed[name] = v == null
                            ? null
                            : (v as DateTime).toIso8601String();
                        continue;
                      }

                      if (type == ColumnType.boolType) {
                        typed[name] = v ?? false;
                        continue;
                      }

                      if (type == ColumnType.tagsType) {
                        typed[name] =
                            (v as List<dynamic>? ?? []).cast<String>();
                        continue;
                      }

                      typed[name] = v; // default text
                    }

                    widget.onSave(typed);
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}