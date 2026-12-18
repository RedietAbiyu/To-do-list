import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models.dart';
import '../../../domain/todo_repository.dart';
import '../data/local_todo_repository.dart';

/// Overridden in `main.dart` with a [LocalTodoRepository] backed by
/// [SharedPreferences].
final todoRepoProvider = Provider<TodoRepository>(
  (ref) => InMemoryTodoRepository(),
);

/// Manages the ordered list of To-Do items and persists every mutation.
class TodoListNotifier extends Notifier<List<Todo>> {
  int _sequence = 0;

  @override
  List<Todo> build() {
    return ref.watch(todoRepoProvider).loadAll();
  }

  void addTodo({required String title, String description = ''}) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;

    final now = DateTime.now();
    _sequence += 1;
    final todo = Todo(
      id: '${now.microsecondsSinceEpoch}-$_sequence',
      title: cleanTitle,
      description: description.trim(),
      createdAt: now,
    );

    // Newly created items must appear at the top of the list.
    state = [todo, ...state];
    _persist();
  }

  void toggleCompleted(String id) {
    state = [
      for (final todo in state)
        if (todo.id == id)
          todo.copyWith(isCompleted: !todo.isCompleted)
        else
          todo,
    ];
    _persist();
  }

  void updateTodo({
    required String id,
    required String title,
    String description = '',
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;

    state = [
      for (final todo in state)
        if (todo.id == id)
          todo.copyWith(
            title: cleanTitle,
            description: description.trim(),
          )
        else
          todo,
    ];
    _persist();
  }

  /// Removes the item matching [id] and returns its previous index and value
  /// so the caller can restore it on Undo.
  ({int index, Todo todo})? deleteTodo(String id) {
    final index = state.indexWhere((t) => t.id == id);
    if (index == -1) return null;

    final removed = state[index];
    state = [
      ...state.sublist(0, index),
      ...state.sublist(index + 1),
    ];
    _persist();
    return (index: index, todo: removed);
  }

  void restoreTodo(int index, Todo todo) {
    if (state.any((t) => t.id == todo.id)) return;
    final targetIndex = index.clamp(0, state.length);
    final updated = List<Todo>.from(state)..insert(targetIndex, todo);
    state = updated;
    _persist();
  }

  void _persist() {
    unawaited(ref.read(todoRepoProvider).saveAll(state));
  }
}

final todoListProvider =
    NotifierProvider<TodoListNotifier, List<Todo>>(TodoListNotifier.new);

/// Looks up a single To-Do item by [id] from [todoListProvider].
final todoByIdProvider = Provider.family<Todo?, String>((ref, id) {
  final todos = ref.watch(todoListProvider);
  for (final todo in todos) {
    if (todo.id == id) return todo;
  }
  return null;
});
