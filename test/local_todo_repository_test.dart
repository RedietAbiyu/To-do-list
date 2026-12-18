import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/domain/models.dart';
import 'package:todo_app/features/todos/data/local_todo_repository.dart';

void main() {
  test('LocalTodoRepository persists and reloads todos via SharedPreferences',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = LocalTodoRepository(prefs);

    // Starts empty when nothing is stored yet.
    final initial = repo.loadAll();
    expect(initial, isEmpty);

    // Saving an updated list survives a reload from SharedPreferences.
    final custom = [
      Todo(
        id: '101',
        title: 'Persisted task',
        description: 'Should survive reload',
        isCompleted: true,
        createdAt: DateTime(2026, 12, 17, 12, 30),
      ),
    ];
    await repo.saveAll(custom);

    final reloaded = LocalTodoRepository(prefs).loadAll();
    expect(reloaded, hasLength(1));
    expect(reloaded.first.id, '101');
    expect(reloaded.first.title, 'Persisted task');
    expect(reloaded.first.description, 'Should survive reload');
    expect(reloaded.first.isCompleted, isTrue);
  });
}
