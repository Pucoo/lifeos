import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart' as db;
import '../../../../core/database/database_errors.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_day.dart';
import '../../domain/entities/daily_note.dart';
import '../../domain/repositories/daily_review_repository.dart';
import '../datasources/daily_review_local_datasource.dart';

const _uuid = Uuid();

/// Drift-backed [DailyReviewRepository].
class DailyReviewRepositoryImpl implements DailyReviewRepository {
  DailyReviewRepositoryImpl(this._dataSource);

  final DailyReviewLocalDataSource _dataSource;

  static DateTime _instant(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static int _ms(DateTime instant) => instant.toUtc().millisecondsSinceEpoch;

  static DailyNote _fromRow(db.DailyNote row) {
    final date = parseLocalDate(row.localDate);
    if (date == null) {
      throw const DatabaseFailure(
        'A saved daily note has an invalid date.',
        code: 'review.storedNoteDateInvalid',
      );
    }
    return DailyNote(
      id: row.id,
      date: date,
      note: row.note,
      createdAt: _instant(row.createdAtUtcMs),
      updatedAt: _instant(row.updatedAtUtcMs),
    );
  }

  @override
  Stream<DailyNote?> watchNote(DateTime date) => guardDatabaseStream(
    _dataSource
        .watchNote(formatLocalDate(date))
        .map((row) => row == null ? null : _fromRow(row)),
    message: 'Could not load the note.',
    code: 'review.noteLoadFailed',
  );

  @override
  Future<void> saveNote(DailyNote note) => guardDatabase(
    () => _dataSource.saveNote(
      db.DailyNotesCompanion.insert(
        id: note.id,
        localDate: formatLocalDate(note.date),
        note: Value(note.note),
        createdAtUtcMs: _ms(note.createdAt),
        updatedAtUtcMs: _ms(note.updatedAt),
      ),
    ),
    message: 'Could not save the note.',
    code: 'review.noteSaveFailed',
  );

  @override
  Stream<List<String>> watchPriorityTaskIds(DateTime date) =>
      guardDatabaseStream(
        _dataSource
            .watchPriorities(formatLocalDate(date))
            .map((rows) => [for (final row in rows) row.taskId]),
        message: 'Could not load the priorities.',
        code: 'review.prioritiesLoadFailed',
      );

  /// A task id that does not exist breaks the foreign key and is reported
  /// as a `DatabaseFailure`; nothing is changed then (one transaction).
  @override
  Future<void> setPriorities(DateTime date, List<String> taskIds) {
    final localDate = formatLocalDate(date);
    return guardDatabase(
      () => _dataSource.replacePriorities(localDate, [
        for (var i = 0; i < taskIds.length; i++)
          db.DailyPrioritiesCompanion.insert(
            id: _uuid.v4(),
            localDate: localDate,
            taskId: taskIds[i],
            position: i + 1,
          ),
      ]),
      message: 'Could not save the priorities.',
      code: 'review.prioritiesSaveFailed',
    );
  }
}
