import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';

import '../../../support/app_harness.dart';
import '../../settings/domain/fake_settings_repository.dart';
import '../domain/fake_task_repository.dart';
import 'task_test_app.dart';

Task _task(
  String id, {
  String? title,
  TaskStatus status = TaskStatus.todo,
  TaskPriority priority = TaskPriority.medium,
  DateTime? dueDate,
  String? area,
  DateTime? completedAt,
}) => Task(
  id: id,
  title: title ?? 'Task $id',
  priority: priority,
  area: area,
  status: status,
  dueDate: dueDate,
  completedAt: completedAt,
  createdAt: DateTime.utc(2026, 3, 1),
  updatedAt: DateTime.utc(2026, 3, 1),
);

/// A fake whose task list stream can be replaced, for loading and error
/// states.
class _ScriptedRepository extends FakeTaskRepository {
  Stream<List<Task>> Function()? watchOverride;

  @override
  Stream<List<Task>> watchTasks({TaskStatus? status}) =>
      watchOverride?.call() ?? super.watchTasks(status: status);
}

/// Scrolls [finder] into view and taps it. Settles first, because a
/// focused text field scrolls itself back into view after enterText.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  late _ScriptedRepository repository;

  setUp(() {
    repository = _ScriptedRepository();
  });

  group('Today screen', () {
    testWidgets('shows the date, tasks due today and View All Tasks', (
      tester,
    ) async {
      repository
        ..seed(
          _task('today', title: 'Pay rent', dueDate: DateTime(2026, 3, 10)),
        )
        ..seed(
          _task('later', title: 'Plan trip', dueDate: DateTime(2026, 3, 11)),
        );

      await pumpTaskApp(tester, repository);

      expect(find.text('Tuesday, March 10, 2026'), findsOneWidget);
      expect(find.text('Pay rent'), findsOneWidget);
      expect(find.text('Plan trip'), findsNothing);

      await tester.tap(find.text('View All Tasks'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Tasks'), findsOneWidget);
      expect(find.text('Plan trip'), findsOneWidget);
      // The task screen is outside the tab shell.
      expect(find.byType(NavigationBar), findsNothing);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('shows an empty state when nothing is due today', (
      tester,
    ) async {
      await pumpTaskApp(tester, repository);

      expect(find.text('No tasks due today.'), findsOneWidget);
    });

    testWidgets('completing a task due today updates the list', (tester) async {
      repository.seed(
        _task('t', title: 'Pay rent', dueDate: DateTime(2026, 3, 10)),
      );
      await pumpTaskApp(tester, repository);

      // Today has more blocks above the tasks since 1.0, so scroll first.
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(repository.tasks['t']!.status, TaskStatus.done);
      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, isTrue);
    });
  });

  group('Task list screen', () {
    testWidgets('shows a loading state', (tester) async {
      final pending = StreamController<List<Task>>();
      addTearDown(pending.close);
      repository.watchOverride = () => pending.stream;

      await pumpTaskApp(
        tester,
        repository,
        location: AppRoutes.tasks,
        settle: false,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows an error state with retry', (tester) async {
      repository
        ..seed(_task('a', title: 'Recovered'))
        ..watchOverride = () =>
            Stream.error(const DatabaseFailure('Could not load tasks.'));

      await pumpTaskApp(tester, repository, location: AppRoutes.tasks);

      expect(find.text('Could not load tasks.'), findsOneWidget);

      repository.watchOverride = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Recovered'), findsOneWidget);
    });

    testWidgets('unexpected errors show a generic message', (tester) async {
      repository.watchOverride = () => Stream.error(StateError('bug'));

      await pumpTaskApp(tester, repository, location: AppRoutes.tasks);

      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('bug'), findsNothing);
    });

    testWidgets('shows an empty state', (tester) async {
      await pumpTaskApp(tester, repository, location: AppRoutes.tasks);

      expect(find.text('No tasks yet'), findsOneWidget);
    });

    testWidgets('renders in Vietnamese', (tester) async {
      repository.seed(
        _task('a', title: 'Write report', priority: TaskPriority.high),
      );
      await pumpLifeOsApp(
        tester,
        tasks: repository,
        settings: FakeSettingsRepository(
          const AppSettings(language: AppLanguage.vi),
        ),
        location: AppRoutes.tasks,
      );

      expect(find.widgetWithText(AppBar, 'Việc cần làm'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Đang mở'), findsOneWidget);
      expect(find.text('Write report'), findsOneWidget);
      expect(find.text('Ưu tiên Cao'), findsOneWidget);
    });

    testWidgets('hides archived tasks until the Archived filter is chosen', (
      tester,
    ) async {
      repository
        ..seed(
          _task(
            'a',
            title: 'Write report',
            area: 'work',
            priority: TaskPriority.high,
            dueDate: DateTime(2026, 3, 9),
          ),
        )
        ..seed(_task('b', title: 'Old idea', status: TaskStatus.archived));

      await pumpTaskApp(tester, repository, location: AppRoutes.tasks);

      expect(find.text('Write report'), findsOneWidget);
      expect(find.text('Old idea'), findsNothing);
      expect(
        find.text('Work · Overdue Mon, Mar 9 · High priority'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'Archived'));
      await tester.pumpAndSettle();

      expect(find.text('Old idea'), findsOneWidget);
      expect(find.text('Write report'), findsNothing);
    });

    testWidgets('the menu offers only valid status changes and archives', (
      tester,
    ) async {
      repository.seed(_task('a', title: 'Write report'));
      await pumpTaskApp(tester, repository, location: AppRoutes.tasks);

      await tester.tap(find.byTooltip('Task actions'));
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Mark as In progress'), findsOneWidget);
      expect(find.text('Mark as Done'), findsOneWidget);
      expect(find.text('Archive'), findsOneWidget);
      expect(find.text('Mark as To do'), findsNothing);
      expect(find.text('Restore'), findsNothing);

      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();

      expect(repository.tasks['a']!.status, TaskStatus.archived);
      expect(find.text('Write report'), findsNothing);
    });

    testWidgets('an archived task can only be restored', (tester) async {
      repository.seed(
        _task(
          'a',
          title: 'Old idea',
          status: TaskStatus.archived,
          completedAt: DateTime.utc(2026, 3, 2),
        ),
      );
      await pumpTaskApp(tester, repository, location: AppRoutes.tasks);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Archived'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Task actions'));
      await tester.pumpAndSettle();

      expect(find.text('Restore'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Mark as Done'), findsNothing);

      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();

      expect(repository.tasks['a']!.status, TaskStatus.todo);
      expect(repository.tasks['a']!.completedAt, isNull);
    });
  });

  group('Task form', () {
    testWidgets('creates a task after validating the title', (tester) async {
      await pumpTaskApp(tester, repository, location: AppRoutes.tasks);

      await tester.tap(find.text('New task'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'New task'), findsOneWidget);

      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text('Title is required.'), findsOneWidget);
      expect(repository.tasks, isEmpty);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        '  Write report  ',
      );
      await _tapVisible(
        tester,
        find.descendant(
          of: find.byType(SegmentedButton<TaskPriority>),
          matching: find.text('High'),
        ),
      );
      await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Learning'));
      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));

      expect(find.widgetWithText(AppBar, 'Tasks'), findsOneWidget);
      expect(find.text('Write report'), findsOneWidget);
      final task = repository.tasks.values.single;
      expect(task.title, 'Write report');
      expect(task.priority, TaskPriority.high);
      expect(task.area, 'learning');
      expect(task.status, TaskStatus.todo);
    });

    testWidgets('stores a custom area in lowercase', (tester) async {
      await pumpTaskApp(tester, repository, location: AppRoutes.newTask);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Read',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Area'),
        '  Side Project ',
      );
      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));

      expect(repository.tasks.values.single.area, 'side project');
    });

    testWidgets('edits an existing task', (tester) async {
      repository.seed(_task('a', title: 'Draft', area: 'work'));
      await pumpTaskApp(tester, repository, location: AppRoutes.tasks);

      await tester.tap(find.text('Draft'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Edit task'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Draft'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Work'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Draft'),
        'Final',
      );
      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));

      expect(find.text('Final'), findsOneWidget);
      expect(repository.tasks['a']!.title, 'Final');
    });

    testWidgets('shows not found for a missing task', (tester) async {
      await pumpTaskApp(
        tester,
        repository,
        location: AppRoutes.editTask('missing'),
      );

      expect(find.text('Task not found'), findsOneWidget);
    });

    testWidgets('an archived task is read-only until restored', (tester) async {
      repository.seed(
        _task('a', title: 'Old idea', status: TaskStatus.archived),
      );
      await pumpTaskApp(tester, repository, location: AppRoutes.editTask('a'));

      expect(
        find.text('This task is archived. Restore it to edit.'),
        findsOneWidget,
      );
      expect(find.byType(TextFormField), findsNothing);

      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Edit task'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Old idea'), findsOneWidget);
    });
  });
}
