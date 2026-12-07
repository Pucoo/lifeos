import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart' as db;
import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_day.dart';
import '../../domain/entities/schedule_entry.dart';

/// Converts between Drift schedule rows and domain [ScheduleEntry]s.
///
/// A row that breaks the recurring/one-time rules (for example a recurring
/// row without a weekday) is reported as a [DatabaseFailure] instead of
/// being guessed.
abstract final class ScheduleMapper {
  static int instantToStorage(DateTime instant) =>
      instant.toUtc().millisecondsSinceEpoch;

  static DateTime instantFromStorage(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static ScheduleEntry fromRow(db.ScheduleEntry row) {
    const broken = DatabaseFailure(
      'A saved event is not valid.',
      code: 'schedule.storedEntryInvalid',
    );
    final kind = row.isRecurring
        ? ScheduleKind.recurring
        : ScheduleKind.oneTime;
    final weekday = row.dayOfWeek;
    final dateText = row.specificDateLocal;
    DateTime? date;
    if (row.isRecurring) {
      if (weekday == null || weekday < 1 || weekday > 7) throw broken;
    } else {
      date = dateText == null ? null : parseLocalDate(dateText);
      if (date == null) throw broken;
    }
    return ScheduleEntry(
      id: row.id,
      title: row.title,
      description: row.description,
      kind: kind,
      weekday: row.isRecurring ? weekday : null,
      date: date,
      startMinuteOfDay: row.startMinuteOfDay,
      endMinuteOfDay: row.endMinuteOfDay,
      reminderOffsetMinutes: row.reminderOffsetMinutes,
      isActive: row.isActive,
      createdAt: instantFromStorage(row.createdAtUtcMs),
      updatedAt: instantFromStorage(row.updatedAtUtcMs),
    );
  }

  static String? _dateToStorage(DateTime? date) =>
      date == null ? null : formatLocalDate(date);

  /// A full row for inserting [entry].
  static db.ScheduleEntriesCompanion toInsert(ScheduleEntry entry) =>
      db.ScheduleEntriesCompanion.insert(
        id: entry.id,
        title: entry.title,
        description: Value(entry.description),
        dayOfWeek: Value(entry.isRecurring ? entry.weekday : null),
        specificDateLocal: Value(
          entry.isRecurring ? null : _dateToStorage(entry.date),
        ),
        startMinuteOfDay: entry.startMinuteOfDay,
        endMinuteOfDay: entry.endMinuteOfDay,
        isRecurring: entry.isRecurring,
        reminderOffsetMinutes: Value(entry.reminderOffsetMinutes),
        isActive: Value(entry.isActive),
        createdAtUtcMs: instantToStorage(entry.createdAt),
        updatedAtUtcMs: instantToStorage(entry.updatedAt),
      );

  /// Content fields and updatedAt only. `isActive` is absent, so a content
  /// update never changes it.
  static db.ScheduleEntriesCompanion toContentUpdate(ScheduleEntry entry) =>
      db.ScheduleEntriesCompanion(
        title: Value(entry.title),
        description: Value(entry.description),
        dayOfWeek: Value(entry.isRecurring ? entry.weekday : null),
        specificDateLocal: Value(
          entry.isRecurring ? null : _dateToStorage(entry.date),
        ),
        startMinuteOfDay: Value(entry.startMinuteOfDay),
        endMinuteOfDay: Value(entry.endMinuteOfDay),
        isRecurring: Value(entry.isRecurring),
        reminderOffsetMinutes: Value(entry.reminderOffsetMinutes),
        updatedAtUtcMs: Value(instantToStorage(entry.updatedAt)),
      );

  /// `isActive = false` and updatedAt only.
  static db.ScheduleEntriesCompanion toDeactivate(DateTime updatedAt) =>
      db.ScheduleEntriesCompanion(
        isActive: const Value(false),
        updatedAtUtcMs: Value(instantToStorage(updatedAt)),
      );
}
