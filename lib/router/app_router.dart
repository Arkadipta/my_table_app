import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../screens/table_list_screen.dart';
import '../screens/create_table_screen.dart';
import '../screens/table_editor_screen.dart';

final routerKeyProvider = Provider((ref) => GlobalKey<NavigatorState>());

final goRouterProvider = Provider<GoRouter>((ref) {
  final navigatorKey = ref.read(routerKeyProvider);

  return GoRouter(
    navigatorKey: navigatorKey,

    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (_, _) => const TablesListScreen(),
      ),
      GoRoute(
        path: '/create',
        name: 'create',
        builder: (_, _) => const CreateTableScreen(),
      ),
      GoRoute(
        path: '/editor/:id/:name',
        name: 'editor',
        builder: (_, state) {
          final id = state.pathParameters['id']!;
          final name = state.pathParameters['name']!;
          return TableEditorScreen(tableId: id, tableName: name);
        },
      ),
    ],
  );
});
