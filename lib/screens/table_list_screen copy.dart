import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/table_repository.dart';
import 'table_editor_screen.dart';
import 'create_table_screen.dart';

class TablesListScreen extends ConsumerWidget {
  const TablesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(tableRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tables'),
        centerTitle: true,
      ),
      body: FutureBuilder(
        future: repo.getAllTables(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final tables = snapshot.data ?? [];

          if (tables.isEmpty) {
            return const Center(
              child: Text(
                'No tables yet.\nTap + to create one.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.separated(
            itemCount: tables.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, idx) {
              final t = tables[idx];
              return ListTile(
                title: Text(
                  t.name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: t.tag != null ? Text(t.tag!) : null,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete table?'),
                        content: Text('Are you sure you want to delete "${t.name}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await repo.deleteTable(t.id, t.name);
                      // Refresh UI
                      (context as Element).reassemble();
                    }
                  },
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TableEditorScreen(
                        tableId: t.id,
                        tableName: t.name,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () => _createNewTable(context, ref),
      //   tooltip: 'Create Table',
      //   child: const Icon(Icons.add),
      // ),
     floatingActionButton: FloatingActionButton(
  onPressed: () async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CreateTableScreen(),
      ),
    );
    // After returning from CreateTableScreen, rebuild to refresh the table list
    (context as Element).reassemble();
  },
  tooltip: 'Create Table',
  child: const Icon(Icons.add),
), 
    );
  }
}