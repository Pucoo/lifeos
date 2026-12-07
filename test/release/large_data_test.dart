// Release check (1.0 spec, requirement 10.2): the queries behind Today,
// the task list and the reviews stay quick with a larger data set
// (1000 tasks and a year of habit logs) in a real SQLite database.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart' as db;
import 'package:lifeos/core/time/local_date_range.dart';
import 'package:lifeos/core/time/local_day.dart';
import 'package:lifeos/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:lifeos/features/habits/data/repositories/habit_repository_impl.dart';
import 'package:lifeos/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:lifeos/features/tasks/data/repositories/task_repository_impl.dart';

void main() {
  test('1000 tasks and a year of habit logs load quickly', () async {
    final database = db.AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final start = DateTime(2025, 3, 11);

    await database.batch((batch) {
      for (var i = 0; i < 1000; i++) {
        final due = addLocalDays(start, i % 365);
        batch.insert(
          database.tasks,
          db.TasksCompanion.insert(
            id: 'task-$i',
            title: 'Task $i',
            createdAtUtcMs: i,
            updatedAtUtcMs: i,
            dueDateUtcMs: Value(due.toUtc().millisecondsSinceEpoch),
          ),
        );
      }
      batch.insert(
        database.habits,
        db.HabitsCompanion.insert(
          id: 'habit',
          name: 'English',
          createdAtUtcMs: 0,
          updatedAtUtcMs: 0,
        ),
      );
      for (var d = 0; d < 365; d++) {
        batch.insert(
          database.habitLogs,
          db.HabitLogsCompanion.insert(
            id: 'log-$d',
            habitId: 'habit',
            localDate: formatLocalDate(addLocalDays(start, d)),
            status: 'completed',
            loggedAtUtcMs: d,
          ),
        );
      }
    });

    final tasks = TaskRepositoryImpl(TaskLocalDataSource(database));
    final habits = HabitRepositoryImpl(HabitLocalDataSource(database));
    final watch = Stopwatch()..start();
    final all = await tasks.watchTasks().first;
    final today = await tasks.watchTasksForDate(LocalDayRange.of(start)).first;
    final logs = await habits
        .watchLogs(LocalDateRange(start, addLocalDays(start, 364)))
        .first;
    watch.stop();

    expect(all, hasLength(1000));
    expect(today, isNotEmpty);
    expect(logs, hasLength(365));
    // Generous bound so slow CI machines pass; a regression to unindexed or
    // per-row queries would be far slower.
    expect(watch.elapsed, lessThan(const Duration(seconds: 3)));
  });
}
