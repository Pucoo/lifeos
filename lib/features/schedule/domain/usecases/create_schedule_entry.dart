import '../../../../core/time/clock.dart';
import '../entities/schedule_entry.dart';
import '../entities/schedule_input.dart';
import '../repositories/schedule_repository.dart';

/// Generates a new unique entry id (UUID v4 in the app).
typedef ScheduleIdGenerator = String Function();

/// Creates an active weekly or one-time event (requirements 3.1, 3.2).
class CreateScheduleEntry {
  const CreateScheduleEntry(this._repository, this._clock, this._newId);

  final ScheduleRepository _repository;
  final Clock _clock;
  final ScheduleIdGenerator _newId;

  /// Throws `ValidationFailure` for invalid input.
  Future<ScheduleEntry> call(ScheduleInput input) async {
    final content = input.normalized();
    final now = _clock().toUtc();
    final entry = ScheduleEntry(
      id: _newId(),
      title: content.title,
      description: content.description,
      kind: content.kind,
      weekday: content.weekday,
      date: content.date,
      startMinuteOfDay: content.startMinuteOfDay,
      endMinuteOfDay: content.endMinuteOfDay,
      reminderOffsetMinutes: content.reminderOffsetMinutes,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.createEntry(entry);
    return entry;
  }
}
