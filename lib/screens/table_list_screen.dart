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
      appBar: AppBar(
        title: const Text(
          'My Tables',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 3,
      ),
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

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: CashewAnimatedTableList(tables: tables, ref: ref)
                // child: ListView.separated(
                //   itemCount: tables.length,
                //   separatorBuilder: (_, __) => const SizedBox(height: 12),
                //   itemBuilder: (context, idx) {
                //     final t = tables[idx];
                //     return Card(
                //       elevation: 1,
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(16),
                //       ),
                //       child: ListTile(
                //         contentPadding: const EdgeInsets.symmetric(
                //           horizontal: 20,
                //           vertical: 12,
                //         ),
                //         title: Text(
                //           t.name,
                //           style: const TextStyle(
                //             fontWeight: FontWeight.w600,
                //             fontSize: 17,
                //           ),
                //         ),
                //         subtitle: t.tag != null
                //             ? Text(
                //                 t.tag!,
                //                 style: TextStyle(
                //                   color: Theme.of(
                //                     context,
                //                   ).colorScheme.onSurfaceVariant,
                //                 ),
                //               )
                //             : null,
                //         leading: CircleAvatar(
                //           radius: 20,
                //           child: Text(
                //             t.name.isNotEmpty ? t.name[0].toUpperCase() : '?',
                //           ),
                //         ),
                //         trailing: IconButton(
                //           icon: const Icon(Icons.delete_outline),
                //           onPressed: () async {
                //             final confirm = await showDialog<bool>(
                //               context: context,
                //               builder: (ctx) => AlertDialog(
                //                 title: const Text('Delete table?'),
                //                 content: Text(
                //                   'Are you sure you want to delete "${t.name}"?',
                //                 ),
                //                 actions: [
                //                   TextButton(
                //                     onPressed: () =>
                //                         Navigator.of(ctx).pop(false),
                //                     child: const Text('Cancel'),
                //                   ),
                //                   FilledButton(
                //                     onPressed: () =>
                //                         Navigator.of(ctx).pop(true),
                //                     child: const Text('Delete'),
                //                   ),
                //                 ],
                //               ),
                //             );
                //             if (confirm == true) {
                //               await ref
                //                   .read(tableRepositoryProvider)
                //                   .deleteTable(t.id, t.name);
                //               ref.invalidate(tablesProvider);
                //             }
                //           },
                //         ),
                //         onTap: () {
                //           Navigator.of(context).push(
                //             MaterialPageRoute(
                //               builder: (_) => TableEditorScreen(
                //                 tableId: t.id,
                //                 tableName: t.name,
                //               ),
                //             ),
                //           );
                //         },
                //       ),
                //     );
                //   },
                // ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const CreateTableScreen()));
          ref.invalidate(tablesProvider);
        },
        label: const Text('New Table'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

// -------------------------
// Cashew-style animated list widgets
// -------------------------

class CashewAnimatedTableList extends StatelessWidget {
  final List<dynamic> tables; // expects same table objects as before
  final WidgetRef ref;
  const CashewAnimatedTableList({
    required this.tables,
    required this.ref,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListView.separated(
        itemCount: tables.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, idx) {
          final t = tables[idx];
          return _CashewTableListItem(
            key: ValueKey('table-item-${t.id}'),
            table: t,
            index: idx,
            onDelete: () async {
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
                    FilledButton(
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
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      TableEditorScreen(tableId: t.id, tableName: t.name),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CashewTableListItem extends StatefulWidget {
  final dynamic table;
  final int index;
  final VoidCallback onTap;
  final Future<void> Function()? onDelete;

  const _CashewTableListItem({
    required Key key,
    required this.table,
    required this.index,
    required this.onTap,
    this.onDelete,
  }) : super(key: key);

  @override
  State<_CashewTableListItem> createState() => _CashewTableListItemState();
}

class _CashewTableListItemState extends State<_CashewTableListItem>
    with SingleTickerProviderStateMixin {
  bool _visible = false;
  late final AnimationController _pressController;

  @override
  void initState() {
    super.initState();
    // simple stagger: make each item appear a bit after the previous one
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(Duration(milliseconds: widget.index * 70), () {
        if (mounted) setState(() => _visible = true);
      });
    });

    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.0,
      upperBound: 0.06,
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) => _pressController.forward();
  void _onTapCancel() => _pressController.reverse();
  void _onTapUp(TapUpDetails _) {
    _pressController.reverse();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.table;
    return Dismissible(
      key: ValueKey('dismiss-${t.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) async {
        if (widget.onDelete != null) await widget.onDelete!();
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 350),
        opacity: _visible ? 1.0 : 0.0,
        curve: Curves.easeOutQuint,
        child: Transform.translate(
          offset: Offset(0, _visible ? 0 : 10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 0),
            child: Material(
              elevation: _visible ? 1 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTapDown: _onTapDown,
                onTapCancel: _onTapCancel,
                onTap: () {},
                onLongPress: () {},
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: _onTapDown,
                  onTapCancel: _onTapCancel,
                  onTapUp: _onTapUp,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Hero(
                          tag: 'table-avatar-${t.id}',
                          child: CircleAvatar(
                            radius: 22,
                            child: Text(
                              t.name.isNotEmpty ? t.name[0].toUpperCase() : '?',
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (t.tag != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  t.tag!,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.more_vert),
                          onPressed: () async {
                            final sel = await showMenu<String>(
                              context: context,
                              position: RelativeRect.fromLTRB(1000, 100, 0, 0),
                              items: [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            );
                            if (sel == 'delete' && widget.onDelete != null)
                              await widget.onDelete!();
                            if (sel == 'edit') widget.onTap();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
