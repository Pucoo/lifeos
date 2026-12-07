import '../../../../core/time/local_day.dart';
import '../entities/task.dart';
import '../entities/task_input.dart';
import '../repositories/task_repository.dart';

/// Watches the task list. With no status, archived tasks are hidden.
class WatchTasks {
  const WatchTasks(this._repository);

  final TaskRepository _repository;

  Stream<List<Task>> call({TaskStatus? status}) =>
      _repository.watchTasks(status: status);
}

/// Watches non-archived tasks due on the local calendar day of [date]
/// (requirement 1.3, design.md section 5.1).
class WatchTasksForDate {
  const WatchTasksForDate(this._repository);

  final TaskRepository _repository;

  Stream<List<Task>> call(DateTime date) =>
      _repository.watchTasksForDate(LocalDayRange.of(date));
}

/// Watches tasks completed during the local week that starts on
/// [weekStart] (requirement 5.1). Tasks completed before completion times
/// were recorded are not counted in any week.
class WatchCompletedTasks {
  const WatchCompletedTasks(this._repository);

  final TaskRepository _repository;

  Stream<List<Task>> call(DateTime weekStart) =>
      _repository.watchTasksCompletedIn(LocalDayRange.week(weekStart));
}

/// Loads one task. Throws `NotFoundFailure` if it does not exist.
class GetTask {
  const GetTask(this._repository);

  final TaskRepository _repository;

  Future<Task> call(String id) => _repository.getTask(id);
}

/// Area suggestions for the form: the defaults followed by other areas
/// already used, without duplicates (design.md section 6.2).
class GetAreaSuggestions {
  const GetAreaSuggestions(this._repository);

  final TaskRepository _repository;

  Future<List<String>> call() async {
    final used = await _repository.getUsedAreas();
    return {...suggestedTaskAreas, ...used}.toList();
  }
}
