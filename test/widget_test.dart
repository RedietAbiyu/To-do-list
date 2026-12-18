import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/domain/models.dart';
import 'package:todo_app/features/todos/data/local_todo_repository.dart';
import 'package:todo_app/features/todos/presentation/todos_providers.dart';
import 'package:todo_app/main.dart';

void main() {
  List<Todo> seedTodos() => [
        Todo(
          id: 't1',
          title: 'Initial task',
          description: 'First seeded task description',
          createdAt: DateTime(2026, 12, 17, 10, 0),
        ),
        Todo(
          id: 't2',
          title: 'Second task',
          description: '',
          isCompleted: true,
          createdAt: DateTime(2026, 12, 17, 9, 0),
        ),
      ];

  Widget buildTestApp(List<Todo> initialTodos) {
    final repo = InMemoryTodoRepository(initialTodos);
    return ProviderScope(
      overrides: [todoRepoProvider.overrideWithValue(repo)],
      child: const TodoApp(),
    );
  }

  testWidgets('displays home screen first with existing items', (tester) async {
    await tester.pumpWidget(buildTestApp(seedTodos()));
    await tester.pumpAndSettle();

    expect(find.text('My To-Dos'), findsOneWidget);
    expect(find.text('Initial task'), findsOneWidget);
    expect(find.text('Second task'), findsOneWidget);
    expect(find.text('1 of 2 completed'), findsOneWidget);
  });

  testWidgets('validates title and inserts newly added item at the top',
      (tester) async {
    await tester.pumpWidget(buildTestApp(seedTodos()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add To-Do'));
    await tester.pumpAndSettle();

    // Try submitting without a title.
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a title'), findsOneWidget);

    // Fill title + optional description and submit.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title *'),
      'Buy groceries',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description (optional)'),
      'Milk, coffee, and fruit',
    );
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    expect(find.text('Buy groceries'), findsOneWidget);

    // Newly created item must appear above 'Initial task'.
    final newY = tester.getTopLeft(find.text('Buy groceries')).dy;
    final oldY = tester.getTopLeft(find.text('Initial task')).dy;
    expect(newY, lessThan(oldY));
  });

  testWidgets('marks item as completed with strikethrough styling',
      (tester) async {
    await tester.pumpWidget(buildTestApp(seedTodos()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mark as completed').first);
    await tester.pumpAndSettle();

    expect(find.text('All tasks completed!'), findsOneWidget);
    final titleText = tester.widget<Text>(find.text('Initial task'));
    final defaultStyle = DefaultTextStyle.of(
      tester.element(find.text('Initial task')),
    ).style;
    expect(
      titleText.style?.decoration ?? defaultStyle.decoration,
      TextDecoration.lineThrough,
    );
  });

  testWidgets('deletes item and restores it when tapping Undo', (tester) async {
    await tester.pumpWidget(buildTestApp(seedTodos()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete to-do').first);
    await tester.pumpAndSettle();

    expect(find.text('Initial task'), findsNothing);
    expect(find.text('Deleted "Initial task"'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.text('Initial task'), findsOneWidget);
    final restoredY = tester.getTopLeft(find.text('Initial task')).dy;
    final secondY = tester.getTopLeft(find.text('Second task')).dy;
    expect(restoredY, lessThan(secondY));
  });

  testWidgets('navigates to details screen and edits existing item',
      (tester) async {
    await tester.pumpWidget(buildTestApp(seedTodos()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Initial task'));
    await tester.pumpAndSettle();

    expect(find.text('To-Do Details'), findsOneWidget);
    expect(find.text('First seeded task description'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title *'),
      'Updated task title',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description (optional)'),
      'Updated full description',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Updated task title'), findsOneWidget);
    expect(find.text('Updated full description'), findsOneWidget);

    // Return to Home screen and verify updated item is shown.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('My To-Dos'), findsOneWidget);
    expect(find.text('Updated task title'), findsOneWidget);
  });
}
