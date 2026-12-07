import '../../../../core/time/local_day.dart';
import '../entities/schedule_entry.dart';
import '../repositories/schedule_repository.dart';

/// Active events on one local day, ordered by start time (requirement 1.2).
class WatchScheduleForDate {
  const WatchScheduleForDate(this._repository);

  final ScheduleRepository _repository;

  Stream<List<ScheduleEntry>> call(DateTime date) =>
      _repository.watchScheduleForDate(localDateOnly(date));
}

/// Active events for the local week that contains [anyDayOfWeek]
/// (Monday to Sunday).
class WatchWeeklySchedule {
  const WatchWeeklySchedule(this._repository);

  final ScheduleRepository _repository;

  Stream<List<ScheduleEntry>> call(DateTime anyDayOfWeek) =>
      _repository.watchWeeklySchedule(localWeekStart(anyDayOfWeek));
}

/// Loads one entry, for the edit screen.
class GetScheduleEntry {
  const GetScheduleEntry(this._repository);

  final ScheduleRepository _repository;

  /// Throws `NotFoundFailure` if the entry does not exist.
  Future<ScheduleEntry> call(String id) => _repository.getEntry(id);
}
