import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/table_repository.dart';
import 'table_editor_screen.dart';
import 'create_table_screen.dart';
import '../db/app_db.dart';

final tablesProvider = FutureProvider<List<UserTable>>((ref) {
  final repo = ref.read(tableRepositoryProvider);
  return repo.getAllTables();
});

class TablesListScreen extends ConsumerWidget {
  const TablesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final repo = ref.read(tableRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Tables'), centerTitle: true),
      body: Consumer(
        builder: (context, ref, _) {
          final asyncTables = ref.watch(tablesProvider);

          return asyncTables.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error: $err')),
            data: (tables) {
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
                            content: Text(
                              'Are you sure you want to delete "${t.name}"?',
                            ),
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
                          await ref
                              .read(tableRepositoryProvider)
                              .deleteTable(t.id, t.name);
                          ref.invalidate(tablesProvider);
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
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const CreateTableScreen()));
          // After returning from CreateTableScreen, refresh the table list
          ref.invalidate(tablesProvider);
        },
        tooltip: 'Create Table',
        child: const Icon(Icons.add),
      ),
    );
  }
}
