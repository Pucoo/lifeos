// Release check: data written through the repositories survives closing the
// database and opening the same file again (an app restart).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart' as db;
import 'package:lifeos/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:lifeos/features/habits/data/repositories/habit_repository_impl.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/habits/domain/entities/habit_log.dart';
import 'package:lifeos/features/review/data/datasources/review_local_datasource.dart';
import 'package:lifeos/features/review/data/repositories/review_repository_impl.dart';
import 'package:lifeos/features/review/domain/entities/weekly_review.dart';
import 'package:lifeos/features/schedule/data/datasources/schedule_local_datasource.dart';
import 'package:lifeos/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:lifeos/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';
import 'package:lifeos/core/time/local_date_range.dart';

void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('lifeos_restart_');
    file = File('${dir.path}/lifeos.sqlite');
  });

  tearDown(() {
    dir.deleteSync(recursive: true);
  });

  test(
    'all MVP data is still there after reopening the database file',
    () async {
      final created = DateTime.utc(2026, 3, 1, 8);
      final weekStart = DateTime(2026, 3, 9);
      final task = Task(
        id: 'task-1',
        title: 'Write report',
        description: 'Quarterly',
        priority: TaskPriority.high,
        area: 'work',
        status: TaskStatus.inProgress,
        dueDate: DateTime(2026, 3, 12),
        createdAt: created,
        updatedAt: created,
      );
      final entry = ScheduleEntry(
        id: 'entry-1',
        title: 'Deep work',
        kind: ScheduleKind.recurring,
        weekday: 2,
        startMinuteOfDay: 540,
        endMinuteOfDay: 600,
        isActive: true,
        createdAt: created,
        updatedAt: created,
      );
      final habit = Habit(
        id: 'habit-1',
        name: 'Read',
        weekdays: const {1, 3, 5},
        isActive: true,
        createdAt: created,
        updatedAt: created,
      );
      final log = HabitLog(
        id: 'log-1',
        habitId: 'habit-1',
        date: DateTime(2026, 3, 9),
        status: HabitLogStatus.completed,
        loggedAt: DateTime.utc(2026, 3, 9, 7),
      );
      final review = WeeklyReview(
        id: 'review-1',
        weekStart: weekStart,
        notes: 'Good week',
        createdAt: created,
        updatedAt: created,
      );

      // First "app run": write everything, then close.
      final first = db.AppDatabase(NativeDatabase(file));
      await TaskRepositoryImpl(TaskLocalDataSource(first)).createTask(task);
      await ScheduleRepositoryImpl(
        ScheduleLocalDataSource(first),
      ).createEntry(entry);
      final habitsWrite = HabitRepositoryImpl(HabitLocalDataSource(first));
      await habitsWrite.createHabit(habit);
      await habitsWrite.saveLog(log);
      await ReviewRepositoryImpl(
        ReviewLocalDataSource(first),
      ).saveReview(review);
      await first.close();

      // Second "app run": same file, new database object.
      final second = db.AppDatabase(NativeDatabase(file));
      addTearDown(second.close);
      final loadedTask = await TaskRepositoryImpl(
        TaskLocalDataSource(second),
      ).getTask('task-1');
      expect(loadedTask, task);

      final loadedEntry = await ScheduleRepositoryImpl(
        ScheduleLocalDataSource(second),
      ).getEntry('entry-1');
      expect(loadedEntry.title, 'Deep work');
      expect(loadedEntry.weekday, 2);

      final habitsRead = HabitRepositoryImpl(HabitLocalDataSource(second));
      final loadedHabit = await habitsRead.getHabit('habit-1');
      expect(loadedHabit.name, 'Read');
      expect(loadedHabit.weekdays, {1, 3, 5});
      final logs = await habitsRead
          .watchLogs(LocalDateRange.week(DateTime(2026, 3, 9)))
          .first;
      expect(logs.map((l) => l.id), ['log-1']);

      final loadedReview = await ReviewRepositoryImpl(
        ReviewLocalDataSource(second),
      ).watchReview(weekStart).first;
      expect(loadedReview?.notes, 'Good week');
    },
  );
}
