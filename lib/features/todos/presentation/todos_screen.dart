import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../app/theme_provider.dart';
import '../../../domain/models.dart';
import 'todos_providers.dart';
import 'widgets/empty_todos_view.dart';
import 'widgets/todo_form_sheet.dart';
import 'widgets/todo_summary_header.dart';
import 'widgets/todo_tile.dart';

/// Home screen displaying all To-Do items and providing quick add, toggle,
/// delete-with-undo, and navigation to the details screen.
class TodosScreen extends ConsumerWidget {
  const TodosScreen({super.key});

  Future<void> _openAddSheet(BuildContext context, WidgetRef ref) async {
    final result = await showTodoFormSheet(context);
    if (result == null) return;
    ref.read(todoListProvider.notifier).addTodo(
          title: result.title,
          description: result.description,
        );
  }

  void _deleteWithUndo(BuildContext context, WidgetRef ref, Todo todo) {
    final notifier = ref.read(todoListProvider.notifier);
    final removed = notifier.deleteTodo(todo.id);
    if (removed == null) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${removed.todo.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => notifier.restoreTodo(removed.index, removed.todo),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todoListProvider);
    final themeMode = ref.watch(themeModeProvider);
    final completedCount = todos.where((t) => t.isCompleted).length;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final themeIcon = switch (themeMode) {
      ThemeMode.system => Icons.brightness_auto_outlined,
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('My To-Dos'),
        actions: [
          IconButton(
            tooltip: 'Switch theme (${themeMode.name})',
            onPressed: () => ref.read(themeModeProvider.notifier).cycle(),
            icon: Icon(themeIcon),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 250),
        child: todos.isEmpty
            ? const EmptyTodosView(key: ValueKey('empty'))
            : Column(
                key: const ValueKey('list'),
                children: [
                  TodoSummaryHeader(
                    total: todos.length,
                    completed: completedCount,
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xl * 3),
                      itemCount: todos.length,
                      itemBuilder: (context, index) {
                        final todo = todos[index];
                        return TodoTile(
                          key: ValueKey(todo.id),
                          todo: todo,
                          onTap: () => context.push('/todos/${todo.id}'),
                          onToggle: () => ref
                              .read(todoListProvider.notifier)
                              .toggleCompleted(todo.id),
                          onDelete: () => _deleteWithUndo(context, ref, todo),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSheet(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add To-Do'),
      ),
    );
  }
}
