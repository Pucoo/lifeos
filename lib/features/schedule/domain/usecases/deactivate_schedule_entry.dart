import '../../../../core/time/clock.dart';
import '../repositories/schedule_repository.dart';

/// Removes an event from the schedule without deleting its data
/// (requirement 3.3).
class DeactivateScheduleEntry {
  const DeactivateScheduleEntry(this._repository, this._clock);

  final ScheduleRepository _repository;
  final Clock _clock;

  /// Throws `NotFoundFailure` if the entry does not exist.
  Future<void> call(String id) =>
      _repository.deactivateEntry(id, _clock().toUtc());
}
