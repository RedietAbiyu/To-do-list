import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/models.dart';
import '../../../domain/todo_repository.dart';

/// Persists To-Do items as a JSON string inside [SharedPreferences].
class LocalTodoRepository implements TodoRepository {
  LocalTodoRepository(this._prefs);

  static const storageKey = 'todos_v1';
  final SharedPreferences _prefs;

  @override
  List<Todo> loadAll() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) {
      return [];
    }
    try {
      return Todo.decodeList(raw);
    } on FormatException {
      return [];
    }
  }

  @override
  Future<void> saveAll(List<Todo> todos) async {
    await _prefs.setString(storageKey, Todo.encodeList(todos));
  }
}

/// Lightweight in-memory repository useful for isolated unit and widget tests.
class InMemoryTodoRepository implements TodoRepository {
  InMemoryTodoRepository([List<Todo>? seed])
      : _items = List<Todo>.from(seed ?? const []);

  List<Todo> _items;

  @override
  List<Todo> loadAll() => List<Todo>.unmodifiable(_items);

  @override
  Future<void> saveAll(List<Todo> todos) async {
    _items = List<Todo>.from(todos);
  }
}
