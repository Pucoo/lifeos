import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart' as db;
import 'package:lifeos/core/time/local_day.dart';
import 'package:lifeos/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:lifeos/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';
import 'package:lifeos/features/tasks/domain/repositories/task_repository.dart';

Task _task(
  String id, {
  TaskStatus status = TaskStatus.done,
  DateTime? completedAt,
}) => Task(
  id: id,
  title: 'Task $id',
  priority: TaskPriority.medium,
  status: status,
  completedAt: completedAt,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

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

  Future<List<String>> completedIds(DateTime weekStart) async {
    final tasks = await repository
        .watchTasksCompletedIn(LocalDayRange.week(weekStart))
        .first;
    return tasks.map((t) => t.id).toList();
  }

  test('includes done tasks completed inside the week', () async {
    await repository.createTask(
      _task('a', completedAt: DateTime(2026, 3, 11, 10).toUtc()),
    );
    expect(await completedIds(DateTime(2026, 3, 9)), ['a']);
  });

  test('week boundaries: start included, end excluded', () async {
    await repository.createTask(
      _task('mon-start', completedAt: DateTime(2026, 3, 9).toUtc()),
    );
    await repository.createTask(
      _task(
        'sun-end',
        completedAt: DateTime(2026, 3, 15, 23, 59, 59, 999).toUtc(),
      ),
    );
    await repository.createTask(
      _task(
        'before',
        completedAt: DateTime(2026, 3, 8, 23, 59, 59, 999).toUtc(),
      ),
    );
    await repository.createTask(
      _task('next-week', completedAt: DateTime(2026, 3, 16).toUtc()),
    );

    expect(await completedIds(DateTime(2026, 3, 9)), ['mon-start', 'sun-end']);
  });

  test('boundaries hold in a week with a clock change', () async {
    // Week of 23 to 29 March 2026 contains the EU clock change.
    await repository.createTask(
      _task('start', completedAt: DateTime(2026, 3, 23).toUtc()),
    );
    await repository.createTask(
      _task('end', completedAt: DateTime(2026, 3, 29, 23, 59, 59, 999).toUtc()),
    );
    await repository.createTask(
      _task('next', completedAt: DateTime(2026, 3, 30).toUtc()),
    );
    await repository.createTask(
      _task(
        'before',
        completedAt: DateTime(2026, 3, 22, 23, 59, 59, 999).toUtc(),
      ),
    );

    expect(await completedIds(DateTime(2026, 3, 23)), ['start', 'end']);
  });

  test('includes archived tasks that kept a completion time', () async {
    await repository.createTask(
      _task(
        'a',
        status: TaskStatus.archived,
        completedAt: DateTime(2026, 3, 10).toUtc(),
      ),
    );
    expect(await completedIds(DateTime(2026, 3, 9)), ['a']);
  });

  test('excludes open tasks, even with a leftover completion time', () async {
    await repository.createTask(
      _task(
        'todo',
        status: TaskStatus.todo,
        completedAt: DateTime(2026, 3, 10).toUtc(),
      ),
    );
    await repository.createTask(
      _task(
        'doing',
        status: TaskStatus.inProgress,
        completedAt: DateTime(2026, 3, 10).toUtc(),
      ),
    );
    expect(await completedIds(DateTime(2026, 3, 9)), isEmpty);
  });

  test('tasks migrated without a completion time are never counted', () async {
    await repository.createTask(_task('old'));
    await repository.createTask(
      _task('old-archived', status: TaskStatus.archived),
    );
    expect(await completedIds(DateTime(2026, 3, 9)), isEmpty);
    expect(await completedIds(DateTime(2020, 1, 6)), isEmpty);
  });

  test('orders by completion time, then id', () async {
    await repository.createTask(
      _task('late', completedAt: DateTime(2026, 3, 13, 18).toUtc()),
    );
    await repository.createTask(
      _task('b', completedAt: DateTime(2026, 3, 10, 9).toUtc()),
    );
    await repository.createTask(
      _task('a', completedAt: DateTime(2026, 3, 10, 9).toUtc()),
    );
    expect(await completedIds(DateTime(2026, 3, 9)), ['a', 'b', 'late']);
  });

  test('reopening a task removes it from the week', () async {
    await repository.createTask(
      _task('a', completedAt: DateTime(2026, 3, 10).toUtc()),
    );
    await repository.updateStatus(
      TaskStatusUpdate(
        id: 'a',
        expectedStatus: TaskStatus.done,
        status: TaskStatus.todo,
        completedAt: null,
        updatedAt: DateTime.utc(2026, 3, 11),
      ),
    );
    expect(await completedIds(DateTime(2026, 3, 9)), isEmpty);
  });
}
