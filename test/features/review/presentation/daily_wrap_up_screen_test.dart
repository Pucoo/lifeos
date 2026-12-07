import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';

import '../../../support/app_harness.dart';
import '../../tasks/domain/fake_task_repository.dart';
import '../domain/fake_daily_review_repository.dart';

void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Task _task(
  String id,
  String title, {
  DateTime? due,
  TaskStatus status = TaskStatus.todo,
  DateTime? completedAt,
}) => Task(
  id: id,
  title: title,
  priority: TaskPriority.medium,
  status: status,
  dueDate: due,
  completedAt: completedAt,
  createdAt: DateTime.utc(2026, 3, 1),
  updatedAt: DateTime.utc(2026, 3, 1),
);

void main() {
  late FakeTaskRepository tasks;
  late FakeDailyReviewRepository daily;
  // Tuesday 10 March 2026, 22:00.
  final evening = DateTime(2026, 3, 10, 22);

  setUp(() {
    tasks = FakeTaskRepository()
      ..seed(_task('open', 'Send invoice', due: DateTime(2026, 3, 10)))
      ..seed(_task('late', 'Fix bike', due: DateTime(2026, 3, 8)))
      ..seed(_task('later', 'Plan trip', due: DateTime(2026, 3, 20)))
      ..seed(
        _task(
          'done',
          'Gym',
          status: TaskStatus.done,
          due: DateTime(2026, 3, 10),
          completedAt: DateTime(2026, 3, 10, 19).toUtc(),
        ),
      );
    daily = FakeDailyReviewRepository();
  });

  Future<void> pump(WidgetTester tester, {String location = AppRoutes.wrapUp}) {
    _useTallScreen(tester);
    return pumpLifeOsApp(
      tester,
      tasks: tasks,
      daily: daily,
      now: evening,
      location: location,
    );
  }

  testWidgets('shows done, still open and an empty inbox calmly', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Done today'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Gym'), findsOneWidget);
    expect(find.byKey(const ValueKey('open-open')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-late')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-later')), findsNothing);
    expect(find.text('Nothing waiting in the Inbox.'), findsOneWidget);
  });

  testWidgets('moves an open task to tomorrow in one tap', (tester) async {
    await pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('open-open')),
        matching: find.text('Tomorrow'),
      ),
    );
    await tester.pumpAndSettle();
    expect(tasks.tasks['open']!.dueDate, DateTime(2026, 3, 11));
    expect(find.byKey(const ValueKey('open-open')), findsNothing);
  });

  testWidgets('picks up to three priorities for tomorrow', (tester) async {
    tasks
      ..seed(_task('a', 'Task A'))
      ..seed(_task('b', 'Task B'));
    await pump(tester);

    for (final id in ['open', 'late', 'a']) {
      await tester.tap(find.byKey(ValueKey('priority-$id')));
      await tester.pumpAndSettle();
    }
    expect(daily.priorities['2026-03-11'], ['open', 'late', 'a']);

    await tester.tap(find.byKey(const ValueKey('priority-b')));
    await tester.pumpAndSettle();
    expect(find.text('Pick up to 3 priorities.'), findsOneWidget);
    expect(daily.priorities['2026-03-11'], hasLength(3));

    await tester.tap(find.byKey(const ValueKey('priority-late')));
    await tester.pumpAndSettle();
    expect(daily.priorities['2026-03-11'], ['open', 'a']);
  });

  testWidgets('the note is saved when leaving with Done', (tester) async {
    await pump(tester, location: AppRoutes.review);
    await tester.tap(find.text('Daily wrap-up'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  A calm day.  ');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(daily.notes['2026-03-10']!.note, 'A calm day.');
    expect(find.text('Review'), findsWidgets);
  });

  testWidgets("today's priorities show first on Today", (tester) async {
    daily.priorities['2026-03-10'] = ['later'];
    _useTallScreen(tester);
    await pumpLifeOsApp(
      tester,
      tasks: tasks,
      daily: daily,
      now: DateTime(2026, 3, 10, 9),
    );
    expect(find.text("Today's priorities"), findsOneWidget);
    expect(find.byKey(const ValueKey('today-priority-later')), findsOneWidget);
  });
}
