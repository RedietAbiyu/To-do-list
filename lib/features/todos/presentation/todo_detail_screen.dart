import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../domain/models.dart';
import 'todos_providers.dart';
import 'widgets/todo_form_sheet.dart';

/// Second screen opened via `/todos/:id` showing the item's title, full
/// description, status toggle, edit action, and delete-with-undo.
class TodoDetailScreen extends ConsumerWidget {
  const TodoDetailScreen({super.key, required this.id});

  final String id;

  Future<void> _openEditSheet(
    BuildContext context,
    WidgetRef ref,
    Todo todo,
  ) async {
    final result = await showTodoFormSheet(context, initialTodo: todo);
    if (result == null) return;
    ref.read(todoListProvider.notifier).updateTodo(
          id: todo.id,
          title: result.title,
          description: result.description,
        );
  }

  void _deleteAndReturn(BuildContext context, WidgetRef ref, Todo todo) {
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(todoListProvider.notifier);
    final removed = notifier.deleteTodo(todo.id);
    context.pop();

    if (removed == null) return;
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
    final todo = ref.watch(todoByIdProvider(id));
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 220);

    if (todo == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('To-Do Details')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_off_rounded, size: 48, color: cs.outline),
                const SizedBox(height: AppSpacing.m),
                Text('To-do item not found.', style: tt.titleMedium),
                const SizedBox(height: AppSpacing.m),
                FilledButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Back to list'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do Details'),
        actions: [
          IconButton(
            tooltip: 'Edit to-do',
            onPressed: () => _openEditSheet(context, ref, todo),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete to-do',
            onPressed: () => _deleteAndReturn(context, ref, todo),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AnimatedSwitcher(
              duration: duration,
              child: Chip(
                key: ValueKey(todo.isCompleted),
                avatar: Icon(
                  todo.isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.pending_outlined,
                  size: 18,
                  color: todo.isCompleted
                      ? cs.onPrimaryContainer
                      : cs.onSurfaceVariant,
                ),
                label: Text(todo.isCompleted ? 'Completed' : 'Pending'),
                backgroundColor: todo.isCompleted
                    ? cs.primaryContainer
                    : cs.surfaceContainerHighest,
                side: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          AnimatedDefaultTextStyle(
            duration: duration,
            style: (tt.headlineSmall ?? const TextStyle()).copyWith(
              color: todo.isCompleted ? cs.onSurfaceVariant : cs.onSurface,
              decoration: todo.isCompleted
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              fontWeight: FontWeight.w600,
            ),
            child: Text(todo.title),
          ),
          const SizedBox(height: AppSpacing.s),
          Row(
            children: [
              Icon(Icons.schedule_outlined,
                  size: 16, color: cs.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Created ${_formatDateTime(todo.createdAt)}',
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          Text(
            'Description',
            style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.s),
          Card(
            color: cs.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: Text(
                todo.description.isEmpty
                    ? 'No description provided.'
                    : todo.description,
                style: tt.bodyLarge?.copyWith(
                  color:
                      todo.description.isEmpty ? cs.onSurfaceVariant : cs.onSurface,
                  fontStyle: todo.description.isEmpty
                      ? FontStyle.italic
                      : FontStyle.normal,
                  height: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => ref
                      .read(todoListProvider.notifier)
                      .toggleCompleted(todo.id),
                  icon: Icon(
                    todo.isCompleted
                        ? Icons.undo_rounded
                        : Icons.check_circle_outline_rounded,
                  ),
                  label: Text(
                    todo.isCompleted ? 'Mark Pending' : 'Mark Completed',
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              OutlinedButton.icon(
                onPressed: () => _openEditSheet(context, ref, todo),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _formatDateTime(DateTime dt) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final month = months[dt.month - 1];
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour >= 12 ? 'PM' : 'AM';
  return '$month ${dt.day}, ${dt.year} · $hour12:$minute $period';
}
