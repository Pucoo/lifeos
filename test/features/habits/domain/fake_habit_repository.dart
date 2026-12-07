import 'dart:async';

import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/core/time/local_date_range.dart';
import 'package:lifeos/core/time/local_day.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/habits/domain/entities/habit_log.dart';
import 'package:lifeos/features/habits/domain/entities/habit_rules.dart';
import 'package:lifeos/features/habits/domain/repositories/habit_repository.dart';

/// In-memory [HabitRepository] for use case and widget tests. Follows the
/// contract: one log per habit and date, content updates never touch
/// `isActive`.
class FakeHabitRepository implements HabitRepository {
  final Map<String, Habit> habits = {};

  /// Logs by id.
  final Map<String, HabitLog> logs = {};
  final _changes = StreamController<void>.broadcast();

  void seed(Habit habit) => habits[habit.id] = habit;

  void seedLog(HabitLog log) => logs[log.id] = log;

  Stream<T> _watch<T>(T Function() query) async* {
    yield query();
    await for (final _ in _changes.stream) {
      yield query();
    }
  }

  @override
  Stream<List<Habit>> watchHabits() => _watch(
    () => habits.values.where((h) => h.isActive).toList()..sort(compareHabits),
  );

  @override
  Future<Habit> getHabit(String id) async {
    final habit = habits[id];
    if (habit == null) throw const NotFoundFailure('Habit not found.');
    return habit;
  }

  @override
  Future<void> createHabit(Habit habit) async {
    habits[habit.id] = habit;
    _changes.add(null);
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    final existing = await getHabit(habit.id);
    habits[habit.id] = Habit(
      id: existing.id,
      name: habit.name,
      description: habit.description,
      weekdays: habit.weekdays,
      isActive: existing.isActive,
      createdAt: existing.createdAt,
      updatedAt: habit.updatedAt,
    );
    _changes.add(null);
  }

  @override
  Future<void> deactivateHabit(String id, DateTime updatedAt) async {
    final existing = await getHabit(id);
    habits[id] = Habit(
      id: existing.id,
      name: existing.name,
      description: existing.description,
      weekdays: existing.weekdays,
      isActive: false,
      createdAt: existing.createdAt,
      updatedAt: updatedAt,
    );
    _changes.add(null);
  }

  @override
  Stream<List<HabitLog>> watchLogs(LocalDateRange range) =>
      _watch(() => logs.values.where((l) => range.contains(l.date)).toList());

  @override
  Future<void> saveLog(HabitLog log) async {
    final existing = logs.values
        .where(
          (l) =>
              l.habitId == log.habitId &&
              localDateOnly(l.date) == localDateOnly(log.date),
        )
        .firstOrNull;
    if (existing == null) {
      logs[log.id] = log;
    } else {
      logs[existing.id] = HabitLog(
        id: existing.id,
        habitId: existing.habitId,
        date: existing.date,
        status: log.status,
        loggedAt: log.loggedAt,
      );
    }
    _changes.add(null);
  }

  @override
  Future<void> deleteLog(String habitId, DateTime date) async {
    logs.removeWhere(
      (_, l) =>
          l.habitId == habitId && localDateOnly(l.date) == localDateOnly(date),
    );
    _changes.add(null);
  }
}
