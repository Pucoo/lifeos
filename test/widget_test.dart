// Smoke test: the app shell starts on the Today tab with the bottom
// navigation for all four MVP sections.
import 'package:flutter_test/flutter_test.dart';

import 'features/tasks/domain/fake_task_repository.dart';
import 'features/tasks/presentation/task_test_app.dart';

void main() {
  testWidgets('App starts on the Today tab with full bottom navigation', (
    WidgetTester tester,
  ) async {
    await pumpTaskApp(tester, FakeTaskRepository());

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('Review'), findsOneWidget);
    expect(find.text("Today's tasks"), findsOneWidget);
    expect(find.text('View All Tasks'), findsOneWidget);
  });

  testWidgets('Tapping a tab navigates to its screen', (
    WidgetTester tester,
  ) async {
    await pumpTaskApp(tester, FakeTaskRepository());

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();

    expect(find.text('Habit tracking coming soon.'), findsOneWidget);
  });
}
