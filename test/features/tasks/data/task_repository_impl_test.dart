import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart' as db;
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/core/time/local_day.dart';
import 'package:lifeos/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:lifeos/features/tasks/data/models/task_mapper.dart';
import 'package:lifeos/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';
import 'package:lifeos/features/tasks/domain/repositories/task_repository.dart';

final _created = DateTime.utc(2026, 3, 1, 8);

Task _task(
  String id, {
  String? title,
  TaskStatus status = TaskStatus.todo,
  TaskPriority priority = TaskPriority.medium,
  DateTime? dueDate,
  DateTime? completedAt,
  String? area,
  String? description,
  DateTime? createdAt,
}) => Task(
  id: id,
  title: title ?? 'Task $id',
  description: description,
  priority: priority,
  area: area,
  status: status,
  dueDate: dueDate,
  completedAt: completedAt,
  createdAt: createdAt ?? _created,
  updatedAt: createdAt ?? _created,
);

/// A data source whose every call fails with [error].
class _FailingDataSource implements TaskLocalDataSource {
  _FailingDataSource(this.error);

  final Object error;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #watchTasks ||
        invocation.memberName == #watchTasksDueBetween ||
        invocation.memberName == #watchTasksCompletedBetween) {
      return Stream<List<db.Task>>.error(error);
    }
    return Future<Never>.error(error);
  }
}

void main() {
  late db.AppDatabase database;
  late TaskRepository repository;

  setUp(() {
    database = db.AppDatabase(NativeDatabase.memory());
    repository = TaskRepositoryImpl(TaskLocalDataSource(database));
  });

  tearDown(() async {
    await database.close();
  });

  group('create and read', () {
    test('round-trips every field', () async {
      final task = _task(
        'a',
        title: 'Write report',
        description: 'Quarterly',
        priority: TaskPriority.high,
        area: 'work',
        status: TaskStatus.done,
        dueDate: DateTime(2026, 3, 5),
        completedAt: DateTime.utc(2026, 3, 2, 9, 30),
      );

      await repository.createTask(task);

      expect(await repository.getTask('a'), task);
    });

    test('stores the storage strings and local-midnight due date', () async {
      await repository.createTask(
        _task(
          'a',
          status: TaskStatus.inProgress,
          priority: TaskPriority.low,
          dueDate: DateTime(2026, 3, 5),
        ),
      );

      final row = await database.select(database.tasks).getSingle();
      expect(row.status, 'inProgress');
      expect(row.priority, 'low');
      expect(row.dueDateUtcMs, DateTime(2026, 3, 5).millisecondsSinceEpoch);
      expect(row.completedAtUtcMs, isNull);
    });

    test('rejects a duplicate id with DuplicateFailure', () async {
      await repository.createTask(_task('a'));
      await expectLater(
        repository.createTask(_task('a')),
        throwsA(isA<DuplicateFailure>()),
      );
    });

    test('getTask reports a missing task', () async {
      await expectLater(
        repository.getTask('missing'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('an unknown stored status is reported, not guessed', () async {
      await repository.createTask(_task('a'));
      await database.customStatement(
        "UPDATE tasks SET status = 'blocked' WHERE id = 'a'",
      );

      await expectLater(
        repository.getTask('a'),
        throwsA(isA<DatabaseFailure>()),
      );
      await expectLater(
        repository.watchTasks().first,
        throwsA(isA<DatabaseFailure>()),
      );
    });
  });

  group('watchTasks', () {
    test('hides archived tasks and uses the default order', () async {
      await repository.createTask(_task('no-due'));
      await repository.createTask(
        _task('due-later', dueDate: DateTime(2026, 3, 9)),
      );
      await repository.createTask(
        _task(
          'due-soon-low',
          dueDate: DateTime(2026, 3, 3),
          priority: TaskPriority.low,
        ),
      );
      await repository.createTask(
        _task(
          'due-soon-high',
          dueDate: DateTime(2026, 3, 3),
          priority: TaskPriority.high,
        ),
      );
      await repository.createTask(
        _task('archived', status: TaskStatus.archived),
      );

      final tasks = await repository.watchTasks().first;

      expect(tasks.map((t) => t.id), [
        'due-soon-high',
        'due-soon-low',
        'due-later',
        'no-due',
      ]);
    });

    test('filters by status, including archived', () async {
      await repository.createTask(_task('a'));
      await repository.createTask(_task('b', status: TaskStatus.archived));

      final archived = await repository
          .watchTasks(status: TaskStatus.archived)
          .first;
      expect(archived.map((t) => t.id), ['b']);
    });

    test('emits again after a change', () async {
      final stream = repository.watchTasks();
      final expectation = expectLater(
        stream.map((tasks) => tasks.map((t) => t.id).toList()),
        emitsInOrder([
          <String>[],
          ['a'],
        ]),
      );
      await pumpEventQueue();
      await repository.createTask(_task('a'));
      await expectation;
    });
  });

  group('watchTasksForDate', () {
    test('returns non-archived tasks due within the local day only', () async {
      final day = LocalDayRange.of(DateTime(2026, 3, 5));
      await repository.createTask(
        _task('today', dueDate: DateTime(2026, 3, 5)),
      );
      await repository.createTask(
        _task('yesterday', dueDate: DateTime(2026, 3, 4)),
      );
      await repository.createTask(
        _task('tomorrow', dueDate: DateTime(2026, 3, 6)),
      );
      await repository.createTask(_task('no-due'));
      await repository.createTask(
        _task(
          'archived',
          status: TaskStatus.archived,
          dueDate: DateTime(2026, 3, 5),
        ),
      );
      await repository.createTask(
        _task('done', status: TaskStatus.done, dueDate: DateTime(2026, 3, 5)),
      );

      final tasks = await repository.watchTasksForDate(day).first;

      expect(tasks.map((t) => t.id).toSet(), {'today', 'done'});
    });

    test('matches a stored instant anywhere inside the day', () async {
      final day = LocalDayRange.of(DateTime(2026, 3, 5));
      await repository.createTask(_task('a'));
      await (database.update(
        database.tasks,
      )..where((t) => t.id.equals('a'))).write(
        db.TasksCompanion(
          dueDateUtcMs: Value(
            DateTime(2026, 3, 5, 23, 59).millisecondsSinceEpoch,
          ),
        ),
      );

      final tasks = await repository.watchTasksForDate(day).first;

      expect(tasks.single.id, 'a');
      expect(tasks.single.dueDate, DateTime(2026, 3, 5));
    });
  });

  group('updateTask', () {
    test('writes content fields only', () async {
      final completed = DateTime.utc(2026, 3, 2);
      await repository.createTask(
        _task('a', status: TaskStatus.done, completedAt: completed),
      );
      final updatedAt = DateTime.utc(2026, 3, 3);

      await repository.updateTask(
        Task(
          id: 'a',
          title: 'Renamed',
          description: 'New',
          priority: TaskPriority.high,
          area: 'health',
          // A content update must ignore these.
          status: TaskStatus.todo,
          completedAt: null,
          dueDate: DateTime(2026, 4, 1),
          createdAt: DateTime.utc(2000),
          updatedAt: updatedAt,
        ),
      );

      final task = await repository.getTask('a');
      expect(task.title, 'Renamed');
      expect(task.description, 'New');
      expect(task.priority, TaskPriority.high);
      expect(task.area, 'health');
      expect(task.dueDate, DateTime(2026, 4, 1));
      expect(task.updatedAt, updatedAt);
      expect(task.status, TaskStatus.done);
      expect(task.completedAt, completed);
      expect(task.createdAt, _created);
    });

    test('reports a missing task', () async {
      await expectLater(
        repository.updateTask(_task('missing')),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });

  group('updateStatus', () {
    test('writes status, completion time and updatedAt', () async {
      await repository.createTask(_task('a', title: 'Keep me'));
      final now = DateTime.utc(2026, 3, 4, 12);

      await repository.updateStatus(
        TaskStatusUpdate(
          id: 'a',
          expectedStatus: TaskStatus.todo,
          status: TaskStatus.done,
          completedAt: now,
          updatedAt: now,
        ),
      );

      final task = await repository.getTask('a');
      expect(task.status, TaskStatus.done);
      expect(task.completedAt, now);
      expect(task.updatedAt, now);
      expect(task.title, 'Keep me');
    });

    test('clears the completion time when given null', () async {
      await repository.createTask(
        _task(
          'a',
          status: TaskStatus.done,
          completedAt: DateTime.utc(2026, 3, 2),
        ),
      );

      await repository.updateStatus(
        TaskStatusUpdate(
          id: 'a',
          expectedStatus: TaskStatus.done,
          status: TaskStatus.todo,
          completedAt: null,
          updatedAt: DateTime.utc(2026, 3, 3),
        ),
      );

      final row = await database.select(database.tasks).getSingle();
      expect(row.completedAtUtcMs, isNull);
      expect(row.status, 'todo');
    });

    test('refuses to write when the stored status changed', () async {
      await repository.createTask(_task('a', status: TaskStatus.inProgress));

      await expectLater(
        repository.updateStatus(
          TaskStatusUpdate(
            id: 'a',
            expectedStatus: TaskStatus.todo,
            status: TaskStatus.done,
            completedAt: DateTime.utc(2026, 3, 4),
            updatedAt: DateTime.utc(2026, 3, 4),
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect((await repository.getTask('a')).status, TaskStatus.inProgress);
    });

    test('reports a missing task', () async {
      await expectLater(
        repository.updateStatus(
          TaskStatusUpdate(
            id: 'missing',
            expectedStatus: TaskStatus.todo,
            status: TaskStatus.done,
            completedAt: null,
            updatedAt: DateTime.utc(2026, 3, 4),
          ),
        ),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });

  test('getUsedAreas returns distinct areas, sorted', () async {
    await repository.createTask(_task('a', area: 'work'));
    await repository.createTask(_task('b', area: 'health'));
    await repository.createTask(_task('c', area: 'work'));
    await repository.createTask(_task('d'));

    expect(await repository.getUsedAreas(), ['health', 'work']);
  });

  group('error conversion', () {
    test('database errors become DatabaseFailure', () async {
      final failing = TaskRepositoryImpl(
        _FailingDataSource(
          SqliteException(extendedResultCode: 5, message: 'busy'),
        ),
      );
      await expectLater(failing.getTask('a'), throwsA(isA<DatabaseFailure>()));
      await expectLater(
        failing.updateTask(_task('a')),
        throwsA(isA<DatabaseFailure>()),
      );
      await expectLater(
        failing.watchTasks().first,
        throwsA(isA<DatabaseFailure>()),
      );
    });

    test('unknown errors are not swallowed or converted', () async {
      final bug = StateError('bug');
      final failing = TaskRepositoryImpl(_FailingDataSource(bug));
      await expectLater(failing.getTask('a'), throwsA(same(bug)));
      await expectLater(failing.watchTasks().first, throwsA(same(bug)));
    });
  });

  group('TaskMapper', () {
    test('every domain status and priority maps to its storage string', () {
      expect(TaskStatus.values.map(TaskMapper.statusToStorage), [
        'todo',
        'inProgress',
        'done',
        'archived',
      ]);
      expect(TaskPriority.values.map(TaskMapper.priorityToStorage), [
        'low',
        'medium',
        'high',
      ]);
      for (final status in TaskStatus.values) {
        expect(
          TaskMapper.statusFromStorage(TaskMapper.statusToStorage(status)),
          status,
        );
      }
      for (final priority in TaskPriority.values) {
        expect(
          TaskMapper.priorityFromStorage(
            TaskMapper.priorityToStorage(priority),
          ),
          priority,
        );
      }
    });

    test('unknown storage strings throw DatabaseFailure', () {
      expect(
        () => TaskMapper.statusFromStorage('blocked'),
        throwsA(isA<DatabaseFailure>()),
      );
      expect(
        () => TaskMapper.priorityFromStorage('urgent'),
        throwsA(isA<DatabaseFailure>()),
      );
    });
  });
}
