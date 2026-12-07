import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart' as db;
import '../../../../core/database/database_errors.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_date_range.dart';
import '../../../../core/time/local_day.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_log.dart';
import '../../domain/entities/habit_rules.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/usecases/create_habit.dart';
import '../datasources/habit_local_datasource.dart';
import '../models/habit_mapper.dart';

const _notFound = NotFoundFailure(
  'This habit no longer exists.',
  code: 'habit.notFound',
);

const _saveHabitMessage = 'Could not save the habit.';
const _saveHabitCode = 'habit.saveFailed';

/// Drift-backed [HabitRepository]. Converts known database errors to
/// `Failure`s and lets unknown errors through unchanged (design.md 9).
///
/// [newId] creates the ids of weekday rows.
class HabitRepositoryImpl implements HabitRepository {
  HabitRepositoryImpl(this._dataSource, {HabitIdGenerator? newId})
    : _newId = newId ?? const Uuid().v4;

  final HabitLocalDataSource _dataSource;
  final HabitIdGenerator _newId;

  List<db.HabitScheduleDaysCompanion> _weekdayRows(Habit habit) => [
    for (final weekday in habit.weekdays.toList()..sort())
      HabitMapper.weekdayToInsert(
        id: _newId(),
        habitId: habit.id,
        weekday: weekday,
      ),
  ];

  @override
  Stream<List<Habit>> watchHabits() => guardDatabaseStream(
    _dataSource.watchActiveHabits().map(
      (rows) =>
          [for (final row in rows) HabitMapper.fromRow(row.habit, row.weekdays)]
            ..sort(compareHabits),
    ),
    message: 'Could not load habits.',
    code: 'habit.loadFailed',
  );

  @override
  Future<Habit> getHabit(String id) => guardDatabase(
    () async {
      final row = await _dataSource.findHabit(id);
      if (row == null) throw _notFound;
      return HabitMapper.fromRow(row.habit, row.weekdays);
    },
    message: 'Could not load the habit.',
    code: 'habit.loadOneFailed',
  );

  @override
  Future<void> createHabit(Habit habit) => guardDatabase(
    () => _dataSource.insertHabit(
      HabitMapper.toInsert(habit),
      _weekdayRows(habit),
    ),
    message: _saveHabitMessage,
    code: _saveHabitCode,
    duplicateMessage: 'A habit with this id already exists.',
    duplicateCode: 'habit.duplicateId',
  );

  @override
  Future<void> updateHabit(Habit habit) => guardDatabase(
    () async {
      final updated = await _dataSource.updateHabit(
        habit.id,
        HabitMapper.toContentUpdate(habit),
        _weekdayRows(habit),
      );
      if (updated == 0) throw _notFound;
    },
    message: _saveHabitMessage,
    code: _saveHabitCode,
  );

  @override
  Future<void> deactivateHabit(String id, DateTime updatedAt) => guardDatabase(
    () async {
      final updated = await _dataSource.updateHabitRow(
        id,
        HabitMapper.toDeactivate(updatedAt),
      );
      if (updated == 0) throw _notFound;
    },
    message: 'Could not remove the habit.',
    code: 'habit.removeFailed',
  );

  @override
  Stream<List<HabitLog>> watchLogs(LocalDateRange range) => guardDatabaseStream(
    _dataSource
        .watchLogs(formatLocalDate(range.first), formatLocalDate(range.last))
        .map((rows) => rows.map(HabitMapper.logFromRow).toList()),
    message: 'Could not load habit logs.',
    code: 'habit.logsLoadFailed',
  );

  @override
  Future<void> saveLog(HabitLog log) => guardDatabase(
    () => _dataSource.saveLog(HabitMapper.logToInsert(log)),
    message: 'Could not save the habit log.',
    code: 'habit.logSaveFailed',
  );

  @override
  Future<void> deleteLog(String habitId, DateTime date) => guardDatabase(
    () => _dataSource.deleteLog(habitId, formatLocalDate(date)),
    message: 'Could not clear the habit log.',
    code: 'habit.logClearFailed',
  );
}
