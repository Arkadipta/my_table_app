import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/table_list_screen.dart';

void main() {
  runApp(ProviderScope(child: TableNotesApp()));
}

class TableNotesApp extends StatelessWidget {
  const TableNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TableNotes',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: TablesListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
