import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo_practice/main.dart';

void main() {
  testWidgets('add, complete, delete, undo and edit a todo', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add todo'));
    await tester.pumpAndSettle();
    expect(find.text('New todo'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
          .onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextField).first, 'Study Flutter');
    await tester.enterText(find.byType(TextField).last, 'Read chapter one');
    await tester.tap(find.text('Choose due date (optional)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Save'), 250,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Study Flutter'), findsOneWidget);
    expect(find.textContaining('Due '), findsNWidgets(2));

    final card = find.ancestor(
      of: find.text('Study Flutter'),
      matching: find.byType(TodoCard),
    );
    await tester.tap(
      find.descendant(of: card, matching: find.byType(Checkbox)),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Checkbox>(
            find.descendant(of: card, matching: find.byType(Checkbox)),
          )
          .value,
      isTrue,
    );
    expect(
      tester.widget<Text>(find.text('Study Flutter')).style?.decoration,
      TextDecoration.lineThrough,
    );

    await tester.tap(
      find.descendant(of: card, matching: find.byTooltip('Delete todo')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Study Flutter'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Study Flutter'), findsOneWidget);

    await tester.tap(find.text('Study Flutter'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Study routing');
    await tester.scrollUntilVisible(find.text('Save'), 250,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Study routing'), findsOneWidget);

    await tester.tap(find.text('Study routing'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Delete'), 250,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Study routing'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Study routing'), findsOneWidget);
  });

  testWidgets('unknown ID and empty list show the required states', (
    tester,
  ) async {
    await tester.pumpWidget(const TodoApp());
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(TodoListScreen));
    Navigator.of(context).pushNamed('/todo/999');
    await tester.pumpAndSettle();
    expect(find.text('Todo not found'), findsOneWidget);
    await tester.tap(find.text('Back to list'));
    await tester.pumpAndSettle();

    while (find.byTooltip('Delete todo').evaluate().isNotEmpty) {
      await tester.tap(find.byTooltip('Delete todo').first);
      await tester.pumpAndSettle();
    }
    expect(find.text('Your todo list is empty.'), findsOneWidget);
    await tester.tap(find.text('Add your first todo'));
    await tester.pumpAndSettle();
    expect(find.text('New todo'), findsOneWidget);
  });

  testWidgets('appearance and task filters', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.tap(find.text('Ocean'));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(TodoListScreen));
    expect(Theme.of(context).brightness, Brightness.dark);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Flutter themes'), findsOneWidget);
    expect(find.text('Plan the week'), findsNothing);
  });
}
