import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import '../models.dart';
import '../db/app_db.dart';
import 'dart:convert';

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
                final initial = widget.initialData != null
                    ? widget.initialData![col.id]
                    : null;
                switch (col.type) {
                  case ColumnType.intType:
                    return FormBuilderTextField(
                      name: col.id,
                      initialValue: initial?.toString(),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: col.name),
                    );
                  case ColumnType.floatType:
                    return FormBuilderTextField(
                      name: col.id,
                      initialValue: initial?.toString(),
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(labelText: col.name),
                    );
                  case ColumnType.dateType:
                    return FormBuilderDateTimePicker(
                      name: col.id,
                      initialValue: initial != null
                          ? DateTime.parse(initial as String)
                          : null,
                      inputType: InputType.date,
                      decoration: InputDecoration(labelText: col.name),
                    );
                  case ColumnType.timeType:
                    return FormBuilderDateTimePicker(
                      name: col.id,
                      initialValue: initial != null
                          ? DateTime.parse(initial as String)
                          : null,
                      inputType: InputType.time,
                      decoration: InputDecoration(labelText: col.name),
                    );
                  case ColumnType.datetimeType:
                    return FormBuilderDateTimePicker(
                      name: col.id,
                      initialValue: initial != null
                          ? DateTime.parse(initial as String)
                          : null,
                      inputType: InputType.both,
                      decoration: InputDecoration(labelText: col.name),
                    );
                  case ColumnType.boolType:
                    return FormBuilderCheckbox(
                      name: col.id,
                      initialValue: initial ?? false,
                      title: Text(col.name),
                    );
                  case ColumnType.tagsType:
                    return FormBuilderFilterChips(
                      name: col.name, // use name instead of id in new schema
                      options: _decodeOptions(
                        col.optionsJson,
                      ).map((o) => FormBuilderChipOption(value: o)).toList(),
                      initialValue: initial != null
                          ? List<String>.from(initial as List)
                          : [],
                      decoration: InputDecoration(labelText: col.name),
                    );
                  default:
                    return SizedBox.shrink();
                }
              }),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState?.saveAndValidate() ?? false) {
                    final raw = _formKey.currentState!.value;
                    final typed = <String, dynamic>{};
                    for (final col in widget.columns) {
                      final v = raw[col.id];
                      switch (col.type) {
                        case ColumnType.intType:
                          typed[col.id] = v == null
                              ? null
                              : int.tryParse(v.toString());
                          break;
                        case ColumnType.floatType:
                          typed[col.id] = v == null
                              ? null
                              : double.tryParse(v.toString());
                          break;
                        case ColumnType.dateType:
                        case ColumnType.timeType:
                        case ColumnType.datetimeType:
                          typed[col.id] = v == null
                              ? null
                              : (v as DateTime).toIso8601String();
                          break;
                        case ColumnType.boolType:
                          typed[col.id] = v == null ? false : v as bool;
                          break;
                        case ColumnType.tagsType:
                          typed[col.id] =
                              (v as List<dynamic>?)?.cast<String>() ?? [];
                          break;
                        default:
                          typed[col.id] = v;
                      }
                    }
                    widget.onSave(typed);
                    Navigator.of(context).pop();
                  }
                },
                child: Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
