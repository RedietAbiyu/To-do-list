import 'models.dart';

/// Contract for loading and persisting To-Do items.
abstract interface class TodoRepository {
  List<Todo> loadAll();
  Future<void> saveAll(List<Todo> todos);
}
