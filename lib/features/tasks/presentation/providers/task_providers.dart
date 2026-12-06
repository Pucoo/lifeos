import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/time/clock_provider.dart';
import '../../data/datasources/task_local_datasource.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/change_task_status.dart';
import '../../domain/usecases/create_task.dart';
import '../../domain/usecases/read_tasks.dart';
import '../../domain/usecases/update_task.dart';

/// The task repository. Widget tests override this provider.
final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) =>
      TaskRepositoryImpl(TaskLocalDataSource(ref.watch(appDatabaseProvider))),
);

const _uuid = Uuid();

final taskIdGeneratorProvider = Provider<TaskIdGenerator>((ref) => _uuid.v4);

final createTaskProvider = Provider(
  (ref) => CreateTask(
    ref.watch(taskRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(taskIdGeneratorProvider),
  ),
);

final updateTaskProvider = Provider(
  (ref) =>
      UpdateTask(ref.watch(taskRepositoryProvider), ref.watch(clockProvider)),
);

final changeTaskStatusProvider = Provider(
  (ref) => ChangeTaskStatus(
    ref.watch(taskRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

final archiveTaskProvider = Provider(
  (ref) => ArchiveTask(ref.watch(changeTaskStatusProvider)),
);

final restoreTaskProvider = Provider(
  (ref) => RestoreTask(
    ref.watch(taskRepositoryProvider),
    ref.watch(changeTaskStatusProvider),
  ),
);

/// Tasks with [status], or all non-archived tasks for null.
final tasksProvider = StreamProvider.autoDispose
    .family<List<Task>, TaskStatus?>(
      (ref, status) =>
          WatchTasks(ref.watch(taskRepositoryProvider))(status: status),
    );

/// Non-archived tasks due on today's local date.
final tasksDueTodayProvider = StreamProvider.autoDispose<List<Task>>(
  (ref) => WatchTasksForDate(ref.watch(taskRepositoryProvider))(
    ref.watch(clockProvider)(),
  ),
);

/// One task, for the edit screen.
final taskProvider = FutureProvider.autoDispose.family<Task, String>(
  (ref, id) => GetTask(ref.watch(taskRepositoryProvider))(id),
);

/// Area suggestions for the task form.
final areaSuggestionsProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => GetAreaSuggestions(ref.watch(taskRepositoryProvider))(),
);
