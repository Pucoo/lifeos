import '../../../../core/database/app_database.dart' as db;
import '../../../../core/database/database_errors.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_day.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_rules.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_datasource.dart';
import '../models/task_mapper.dart';

const _notFound = NotFoundFailure(
  'This task no longer exists.',
  code: 'task.notFound',
);

const _loadTasksMessage = 'Could not load tasks.';
const _loadTasksCode = 'task.loadFailed';
const _saveTaskMessage = 'Could not save the task.';
const _saveTaskCode = 'task.saveFailed';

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
    message: _loadTasksMessage,
    code: _loadTasksCode,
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
        message: _loadTasksMessage,
        code: _loadTasksCode,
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
        message: _loadTasksMessage,
        code: _loadTasksCode,
      );

  @override
  Future<Task> getTask(String id) => guardDatabase(
    () async {
      final row = await _dataSource.findTask(id);
      if (row == null) throw _notFound;
      return TaskMapper.fromRow(row);
    },
    message: 'Could not load the task.',
    code: 'task.loadOneFailed',
  );

  @override
  Future<List<String>> getUsedAreas() => guardDatabase(
    _dataSource.usedAreas,
    message: 'Could not load areas.',
    code: 'task.areasLoadFailed',
  );

  @override
  Future<void> createTask(Task task) => guardDatabase(
    () => _dataSource.insertTask(TaskMapper.toInsert(task)),
    message: _saveTaskMessage,
    code: _saveTaskCode,
    duplicateMessage: 'A task with this id already exists.',
    duplicateCode: 'task.duplicateId',
  );

  @override
  Future<void> updateTask(Task task) => guardDatabase(
    () async {
      final updated = await _dataSource.updateTask(
        task.id,
        TaskMapper.toContentUpdate(task),
      );
      if (updated == 0) throw _notFound;
    },
    message: _saveTaskMessage,
    code: _saveTaskCode,
  );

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
        code: 'task.changedMeanwhile',
      );
    }),
    message: 'Could not update the task status.',
    code: 'task.statusUpdateFailed',
  );
}
