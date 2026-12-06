import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';
import 'package:lifeos/features/tasks/domain/entities/task_input.dart';
import 'package:lifeos/features/tasks/domain/usecases/change_task_status.dart';
import 'package:lifeos/features/tasks/domain/usecases/create_task.dart';
import 'package:lifeos/features/tasks/domain/usecases/read_tasks.dart';
import 'package:lifeos/features/tasks/domain/usecases/update_task.dart';

import 'fake_task_repository.dart';

final _created = DateTime.utc(2026, 1, 1, 8);
final _throwsValidation = throwsA(isA<ValidationFailure>());
final _throwsNotFound = throwsA(isA<NotFoundFailure>());

Task _task(
  String id, {
  TaskStatus status = TaskStatus.todo,
  DateTime? completedAt,
  DateTime? dueDate,
  String? area,
}) => Task(
  id: id,
  title: 'Task $id',
  priority: TaskPriority.medium,
  area: area,
  status: status,
  dueDate: dueDate,
  completedAt: completedAt,
  createdAt: _created,
  updatedAt: _created,
);

void main() {
  late FakeTaskRepository repository;
  late DateTime now;
  late ChangeTaskStatus changeStatus;

  DateTime clock() => now;

  setUp(() {
    repository = FakeTaskRepository();
    now = DateTime.utc(2026, 3, 1, 10);
    changeStatus = ChangeTaskStatus(repository, clock);
  });

  group('CreateTask', () {
    test('stores a normalized todo task with UTC timestamps', () async {
      final createTask = CreateTask(repository, clock, () => 'id-1');

      final task = await createTask(
        TaskInput(
          title: '  Write report ',
          area: ' Work ',
          priority: TaskPriority.high,
          dueDate: DateTime(2026, 3, 5, 17),
        ),
      );

      expect(task.id, 'id-1');
      expect(task.title, 'Write report');
      expect(task.area, 'work');
      expect(task.priority, TaskPriority.high);
      expect(task.status, TaskStatus.todo);
      expect(task.dueDate, DateTime(2026, 3, 5));
      expect(task.completedAt, isNull);
      expect(task.createdAt, now);
      expect(task.updatedAt, now);
      expect(repository.tasks['id-1'], task);
    });

    test('rejects invalid input and stores nothing', () async {
      final createTask = CreateTask(repository, clock, () => 'id-1');
      await expectLater(
        createTask(const TaskInput(title: '  ')),
        _throwsValidation,
      );
      expect(repository.tasks, isEmpty);
    });
  });

  group('UpdateTask', () {
    test('changes content only and keeps status and completion time', () async {
      final completed = DateTime.utc(2026, 2, 1);
      repository.seed(
        _task('t', status: TaskStatus.done, completedAt: completed),
      );
      now = DateTime.utc(2026, 3, 2);

      final task = await UpdateTask(repository, clock)(
        't',
        const TaskInput(title: ' New title ', description: 'Details'),
      );

      expect(task.title, 'New title');
      expect(task.description, 'Details');
      expect(task.status, TaskStatus.done);
      expect(task.completedAt, completed);
      expect(task.createdAt, _created);
      expect(task.updatedAt, now);
      expect(repository.tasks['t'], task);
    });

    test('rejects archived tasks', () async {
      repository.seed(_task('t', status: TaskStatus.archived));
      await expectLater(
        UpdateTask(repository, clock)('t', const TaskInput(title: 'x')),
        _throwsValidation,
      );
      expect(repository.tasks['t']!.title, 'Task t');
    });

    test('reports a missing task', () async {
      await expectLater(
        UpdateTask(repository, clock)('missing', const TaskInput(title: 'x')),
        _throwsNotFound,
      );
    });
  });

  group('ChangeTaskStatus', () {
    test('completing sets completedAt and updatedAt to now', () async {
      repository.seed(_task('t', status: TaskStatus.inProgress));

      final task = await changeStatus('t', TaskStatus.done);

      expect(task.status, TaskStatus.done);
      expect(task.completedAt, now);
      expect(task.updatedAt, now);
      expect(repository.tasks['t'], task);
      expect(
        repository.statusUpdates.single.expectedStatus,
        TaskStatus.inProgress,
      );
    });

    test('reopening a done task clears completedAt', () async {
      repository.seed(
        _task(
          't',
          status: TaskStatus.done,
          completedAt: DateTime.utc(2026, 2, 1),
        ),
      );

      final task = await changeStatus('t', TaskStatus.inProgress);

      expect(task.status, TaskStatus.inProgress);
      expect(task.completedAt, isNull);
    });

    test('a migrated done task without completedAt gets one when completed '
        'again', () async {
      repository.seed(_task('t', status: TaskStatus.done));

      await changeStatus('t', TaskStatus.todo);
      expect(repository.tasks['t']!.completedAt, isNull);

      final task = await changeStatus('t', TaskStatus.done);
      expect(task.completedAt, now);
    });

    test('rejects a same-status transition', () async {
      repository.seed(_task('t'));
      await expectLater(changeStatus('t', TaskStatus.todo), _throwsValidation);
      expect(repository.statusUpdates, isEmpty);
    });

    test('rejects a disallowed transition and changes nothing', () async {
      repository.seed(_task('t', status: TaskStatus.archived));
      await expectLater(changeStatus('t', TaskStatus.done), _throwsValidation);
      expect(repository.tasks['t']!.status, TaskStatus.archived);
      expect(repository.statusUpdates, isEmpty);
    });

    test('reports a missing task', () async {
      await expectLater(
        changeStatus('missing', TaskStatus.done),
        _throwsNotFound,
      );
    });
  });

  group('ArchiveTask', () {
    test('archives without deleting and keeps completedAt', () async {
      final completed = DateTime.utc(2026, 2, 1);
      repository.seed(
        _task('t', status: TaskStatus.done, completedAt: completed),
      );

      final task = await ArchiveTask(changeStatus)('t');

      expect(task.status, TaskStatus.archived);
      expect(task.completedAt, completed);
      expect(repository.tasks.containsKey('t'), isTrue);
    });

    test('rejects an already archived task', () async {
      repository.seed(_task('t', status: TaskStatus.archived));
      await expectLater(ArchiveTask(changeStatus)('t'), _throwsValidation);
    });
  });

  group('RestoreTask', () {
    test('restores to todo and clears completedAt', () async {
      repository.seed(
        _task(
          't',
          status: TaskStatus.archived,
          completedAt: DateTime.utc(2026, 2, 1),
        ),
      );

      final task = await RestoreTask(repository, changeStatus)('t');

      expect(task.status, TaskStatus.todo);
      expect(task.completedAt, isNull);
      expect(task.updatedAt, now);
    });

    test('rejects a task that is not archived', () async {
      for (final status in [TaskStatus.inProgress, TaskStatus.done]) {
        repository.seed(_task('t', status: status));
        await expectLater(
          RestoreTask(repository, changeStatus)('t'),
          _throwsValidation,
          reason: status.name,
        );
        expect(repository.tasks['t']!.status, status);
      }
    });
  });

  group('Reads', () {
    test(
      'WatchTasksForDate returns open tasks due on that local day',
      () async {
        repository
          ..seed(_task('today', dueDate: DateTime(2026, 3, 1)))
          ..seed(_task('tomorrow', dueDate: DateTime(2026, 3, 2)))
          ..seed(_task('none'))
          ..seed(
            _task(
              'archived',
              status: TaskStatus.archived,
              dueDate: DateTime(2026, 3, 1),
            ),
          );

        final tasks = await WatchTasksForDate(repository)(
          DateTime(2026, 3, 1, 15),
        ).first;

        expect(tasks.map((t) => t.id), ['today']);
      },
    );

    test(
      'GetAreaSuggestions lists defaults first, then other used areas',
      () async {
        repository
          ..seed(_task('a', area: 'work'))
          ..seed(_task('b', area: 'side project'));

        expect(await GetAreaSuggestions(repository)(), [
          ...suggestedTaskAreas,
          'side project',
        ]);
      },
    );
  });
}
