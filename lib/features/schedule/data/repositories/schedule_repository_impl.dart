import '../../../../core/database/app_database.dart' as db;
import '../../../../core/database/database_errors.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_day.dart';
import '../../domain/entities/schedule_entry.dart';
import '../../domain/entities/schedule_rules.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../datasources/schedule_local_datasource.dart';
import '../models/schedule_mapper.dart';

const _notFound = NotFoundFailure(
  'This event no longer exists.',
  code: 'schedule.notFound',
);

const _loadScheduleMessage = 'Could not load the schedule.';
const _loadScheduleCode = 'schedule.loadFailed';
const _saveEventMessage = 'Could not save the event.';
const _saveEventCode = 'schedule.saveFailed';

/// Drift-backed [ScheduleRepository]. Converts known database errors to
/// `Failure`s and lets unknown errors through unchanged (design.md 9).
class ScheduleRepositoryImpl implements ScheduleRepository {
  ScheduleRepositoryImpl(this._dataSource);

  final ScheduleLocalDataSource _dataSource;

  List<ScheduleEntry> _toSortedEntries(List<db.ScheduleEntry> rows) =>
      rows.map(ScheduleMapper.fromRow).toList()..sort(compareScheduleEntries);

  @override
  Stream<List<ScheduleEntry>> watchScheduleForDate(DateTime date) {
    final day = localDateOnly(date);
    return guardDatabaseStream(
      _dataSource
          .watchForDate(day.weekday, formatLocalDate(day))
          .map(_toSortedEntries),
      message: _loadScheduleMessage,
      code: _loadScheduleCode,
    );
  }

  @override
  Stream<List<ScheduleEntry>> watchWeeklySchedule(DateTime weekStart) {
    final first = localDateOnly(weekStart);
    final last = addLocalDays(first, 6);
    return guardDatabaseStream(
      _dataSource
          .watchBetween(formatLocalDate(first), formatLocalDate(last))
          .map(_toSortedEntries),
      message: _loadScheduleMessage,
      code: _loadScheduleCode,
    );
  }

  @override
  Stream<List<ScheduleEntry>> watchActiveEntries() => guardDatabaseStream(
    _dataSource.watchActive().map(_toSortedEntries),
    message: _loadScheduleMessage,
    code: _loadScheduleCode,
  );

  @override
  Future<ScheduleEntry> getEntry(String id) => guardDatabase(
    () async {
      final row = await _dataSource.find(id);
      if (row == null) throw _notFound;
      return ScheduleMapper.fromRow(row);
    },
    message: 'Could not load the event.',
    code: 'schedule.loadOneFailed',
  );

  @override
  Future<void> createEntry(ScheduleEntry entry) => guardDatabase(
    () => _dataSource.insert(ScheduleMapper.toInsert(entry)),
    message: _saveEventMessage,
    code: _saveEventCode,
    duplicateMessage: 'An event with this id already exists.',
    duplicateCode: 'schedule.duplicateId',
  );

  @override
  Future<void> updateEntry(ScheduleEntry entry) => guardDatabase(
    () async {
      final updated = await _dataSource.update(
        entry.id,
        ScheduleMapper.toContentUpdate(entry),
      );
      if (updated == 0) throw _notFound;
    },
    message: _saveEventMessage,
    code: _saveEventCode,
  );

  @override
  Future<void> deactivateEntry(String id, DateTime updatedAt) => guardDatabase(
    () async {
      final updated = await _dataSource.update(
        id,
        ScheduleMapper.toDeactivate(updatedAt),
      );
      if (updated == 0) throw _notFound;
    },
    message: 'Could not remove the event.',
    code: 'schedule.removeFailed',
  );
}
