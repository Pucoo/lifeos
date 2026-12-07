import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';

import '../../../support/app_harness.dart';
import '../../schedule/domain/fake_schedule_repository.dart';
import '../../tasks/domain/fake_task_repository.dart';

void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

ScheduleEntry _entry(String id, String title, int start, int end) =>
    ScheduleEntry(
      id: id,
      title: title,
      kind: ScheduleKind.recurring,
      weekday: DateTime.tuesday,
      startMinuteOfDay: start,
      endMinuteOfDay: end,
      createdAt: DateTime.utc(2026, 3, 1),
      updatedAt: DateTime.utc(2026, 3, 1),
    );

Task _task(String id, DateTime due, {TaskStatus status = TaskStatus.todo}) =>
    Task(
      id: id,
      title: id,
      priority: TaskPriority.medium,
      status: status,
      dueDate: due,
      createdAt: DateTime.utc(2026, 3, 1),
      updatedAt: DateTime.utc(2026, 3, 1),
    );

void main() {
  testWidgets('shows what is on now and what comes next', (tester) async {
    _useTallScreen(tester);
    final schedule = FakeScheduleRepository()
      ..seed(_entry('work', 'Work', 8 * 60, 12 * 60))
      ..seed(_entry('coding', 'Coding / LifeOS', 19 * 60 + 30, 20 * 60 + 45));

    await pumpLifeOsApp(tester, schedule: schedule);
    expect(find.text('Now: Work'), findsOneWidget);

    await pumpLifeOsApp(
      tester,
      schedule: schedule,
      now: DateTime(2026, 3, 10, 15),
    );
    expect(find.text('Next: Coding / LifeOS'), findsOneWidget);

    await pumpLifeOsApp(
      tester,
      schedule: schedule,
      now: DateTime(2026, 3, 10, 22),
    );
    expect(find.text('Nothing else on the schedule today'), findsOneWidget);
  });

  testWidgets('mentions open tasks from earlier days without listing them', (
    tester,
  ) async {
    _useTallScreen(tester);
    final tasks = FakeTaskRepository()
      ..seed(_task('old-1', DateTime(2026, 3, 2)))
      ..seed(_task('old-2', DateTime(2026, 3, 9)))
      ..seed(_task('old-done', DateTime(2026, 3, 9), status: TaskStatus.done))
      ..seed(_task('today', DateTime(2026, 3, 10)));

    await pumpLifeOsApp(tester, tasks: tasks);
    expect(
      find.text('2 tasks from earlier days are still open'),
      findsOneWidget,
    );
    expect(find.text('old-1'), findsNothing);

    await tester.tap(find.text('2 tasks from earlier days are still open'));
    await tester.pumpAndSettle();
    expect(find.text('Tasks'), findsOneWidget);
  });

  testWidgets('no overdue notice when nothing is overdue', (tester) async {
    _useTallScreen(tester);
    await pumpLifeOsApp(tester);
    expect(find.textContaining('from earlier days'), findsNothing);
  });

  testWidgets('the Inbox opens from the Today app bar', (tester) async {
    _useTallScreen(tester);
    await pumpLifeOsApp(tester, location: AppRoutes.today);
    await tester.tap(find.byTooltip('Inbox'));
    await tester.pumpAndSettle();
    expect(find.text('Inbox is empty'), findsOneWidget);
  });
}
