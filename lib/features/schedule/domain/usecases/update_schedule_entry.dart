import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock.dart';
import '../entities/schedule_entry.dart';
import '../entities/schedule_input.dart';
import '../repositories/schedule_repository.dart';

/// Edits an event's content (requirement 3.3). Inactive entries are
/// read-only.
class UpdateScheduleEntry {
  const UpdateScheduleEntry(this._repository, this._clock);

  final ScheduleRepository _repository;
  final Clock _clock;

  /// Throws `NotFoundFailure` if the entry does not exist and
  /// `ValidationFailure` for invalid input or an inactive entry.
  Future<ScheduleEntry> call(String id, ScheduleInput input) async {
    final existing = await _repository.getEntry(id);
    if (!existing.isActive) {
      throw const ValidationFailure(
        'This event was removed and cannot be edited.',
        code: 'schedule.removedNotEditable',
      );
    }
    final content = input.normalized();
    final entry = ScheduleEntry(
      id: existing.id,
      title: content.title,
      description: content.description,
      kind: content.kind,
      weekday: content.weekday,
      date: content.date,
      startMinuteOfDay: content.startMinuteOfDay,
      endMinuteOfDay: content.endMinuteOfDay,
      reminderOffsetMinutes: content.reminderOffsetMinutes,
      createdAt: existing.createdAt,
      updatedAt: _clock().toUtc(),
    );
    await _repository.updateEntry(entry);
    return entry;
  }
}
