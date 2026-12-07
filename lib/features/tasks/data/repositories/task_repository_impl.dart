import '../../../../core/database/app_database.dart' as db;
import '../../../../core/database/database_errors.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_day.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_rules.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_datasource.dart';
import '../models/task_mapper.dart';

const _notFound = NotFoundFailure('This task no longer exists.');

/// Drift-backed [TaskRepository]. Converts known database errors to
/// `Failure`s and lets unknown errors through unchanged (design.md 9).
class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._dataSource);

  final TaskLocalDataSource _dataSource;

  List<Task> _toSortedTasks(List<db.Task> rows) =>
      rows.map(TaskMapper.fromRow).toList()..sort(compareTasksByDefaultOrder);

  @override
  Stream<List<Task>> watchTasks({TaskStatus? status}) => guardDatabaseStream(
    _dataSource
        .watchTasks(
          status: status == null ? null : TaskMapper.statusToStorage(status),
        )
        .map(_toSortedTasks),
    message: 'Could not load tasks.',
  );

  @override
  Stream<List<Task>> watchTasksForDate(LocalDayRange day) =>
      guardDatabaseStream(
        _dataSource
            .watchTasksDueBetween(
              TaskMapper.instantToStorage(day.startUtc),
              TaskMapper.instantToStorage(day.endUtc),
            )
            .map(_toSortedTasks),
        message: 'Could not load tasks.',
      );

  @override
  Stream<List<Task>> watchTasksCompletedIn(LocalDayRange range) =>
      guardDatabaseStream(
        _dataSource
            .watchTasksCompletedBetween(
              TaskMapper.instantToStorage(range.startUtc),
              TaskMapper.instantToStorage(range.endUtc),
            )
            .map(
              (rows) =>
                  rows.map(TaskMapper.fromRow).toList()
                    ..sort(compareTasksByCompletion),
            ),
        message: 'Could not load tasks.',
      );

  @override
  Future<Task> getTask(String id) => guardDatabase(() async {
    final row = await _dataSource.findTask(id);
    if (row == null) throw _notFound;
    return TaskMapper.fromRow(row);
  }, message: 'Could not load the task.');

  @override
  Future<List<String>> getUsedAreas() =>
      guardDatabase(_dataSource.usedAreas, message: 'Could not load areas.');

  @override
  Future<void> createTask(Task task) => guardDatabase(
    () => _dataSource.insertTask(TaskMapper.toInsert(task)),
    message: 'Could not save the task.',
    duplicateMessage: 'A task with this id already exists.',
  );

  @override
  Future<void> updateTask(Task task) => guardDatabase(() async {
    final updated = await _dataSource.updateTask(
      task.id,
      TaskMapper.toContentUpdate(task),
    );
    if (updated == 0) throw _notFound;
  }, message: 'Could not save the task.');

  @override
  Future<void> updateStatus(TaskStatusUpdate update) => guardDatabase(
    () => _dataSource.transaction(() async {
      final updated = await _dataSource.updateTaskIfStatus(
        update.id,
        TaskMapper.statusToStorage(update.expectedStatus),
        TaskMapper.toStatusUpdate(
          status: update.status,
          completedAt: update.completedAt,
          updatedAt: update.updatedAt,
        ),
      );
      if (updated == 1) return;
      if (await _dataSource.findTask(update.id) == null) throw _notFound;
      throw const ValidationFailure(
        'This task was changed in the meantime. Please try again.',
      );
    }),
    message: 'Could not update the task status.',
  );
}
