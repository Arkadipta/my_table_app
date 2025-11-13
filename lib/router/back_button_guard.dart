import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_router.dart';

// Modern Riverpod 3.x Notifier
class UnsavedChangesNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setDirty(bool value) => state = value;
}

final unsavedChangesProvider = NotifierProvider<UnsavedChangesNotifier, bool>(
  () {
    return UnsavedChangesNotifier();
  },
);

// Future<bool> handleGlobalBackButton(BuildContext context, WidgetRef ref) async {
//   final router = ref.read(goRouterProvider);

//   // 1. Guard: Unsaved changes
//   final hasUnsaved = ref.read(unsavedChangesProvider);
//   if (hasUnsaved) {
//     final discard = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Discard changes?"),
//         content: const Text("You have unsaved edits. Leave this page?"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text("Cancel"),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text("Discard"),
//           ),
//         ],
//       ),
//     );
//     if (discard != true) return false;

//     ref.read(unsavedChangesProvider.notifier).setDirty(false);
//     return true;
//   }

//   // 2. Normal pop
//   if (router.canPop()) {
//     router.pop();
//     return false;
//   }

//   // 3. Exit app on home
//   final exit = await showDialog<bool>(
//     context: context,
//     builder: (_) => AlertDialog(
//       title: const Text("Exit app?"),
//       content: const Text("Do you want to quit TableNotes?"),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context, false),
//           child: const Text("Cancel"),
//         ),
//         TextButton(
//           onPressed: () => Navigator.pop(context, true),
//           child: const Text("Exit"),
//         ),
//       ],
//     ),
//   );

//   return exit == true;
// }

Future<bool> handleGlobalBackButton(BuildContext context, WidgetRef ref) async {
  final router = ref.read(goRouterProvider);

  // 1. Unsaved changes → show dialog
  final hasUnsaved = ref.read(unsavedChangesProvider);
  if (hasUnsaved) {
    final discard = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Discard changes?"),
        content: const Text("You have unsaved edits. Leave this page?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text("Discard")),
        ],
      ),
    );

    if (discard == true) {
      ref.read(unsavedChangesProvider.notifier).setDirty(false);
      router.pop();           // You pop manually
      return false;           // Tell system: don't pop again!
    }

    return false;             // User cancelled
  }

  // 2. Normal pop
  if (router.canPop()) {
    router.pop();             // Pop once
    return false;             // Don't allow system pop
  }

  // 3. Final screen → ask exit
  final exit = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Exit app?"),
      content: const Text("Do you want to quit TableNotes?"),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false),
                   child: const Text("Cancel")),
        TextButton(onPressed: () => Navigator.pop(context, true),
                   child: const Text("Exit")),
      ],
    ),
  );

  return exit == true;      // Allow system back only when exiting
}