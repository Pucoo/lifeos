import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_date_range.dart';
import '../../data/datasources/habit_local_datasource.dart';
import '../../data/repositories/habit_repository_impl.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_log.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/usecases/create_habit.dart';
import '../../domain/usecases/deactivate_habit.dart';
import '../../domain/usecases/log_habit.dart';
import '../../domain/usecases/read_habits.dart';
import '../../domain/usecases/update_habit.dart';

/// The habit repository. Widget tests override this provider.
final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) =>
      HabitRepositoryImpl(HabitLocalDataSource(ref.watch(appDatabaseProvider))),
);

const _uuid = Uuid();

final habitIdGeneratorProvider = Provider<HabitIdGenerator>((ref) => _uuid.v4);

final createHabitProvider = Provider(
  (ref) => CreateHabit(
    ref.watch(habitRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(habitIdGeneratorProvider),
  ),
);

final updateHabitProvider = Provider(
  (ref) =>
      UpdateHabit(ref.watch(habitRepositoryProvider), ref.watch(clockProvider)),
);

final deactivateHabitProvider = Provider(
  (ref) => DeactivateHabit(
    ref.watch(habitRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

final setHabitLogProvider = Provider(
  (ref) => SetHabitLog(
    ref.watch(habitRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(habitIdGeneratorProvider),
  ),
);

final clearHabitLogProvider = Provider(
  (ref) => ClearHabitLog(ref.watch(habitRepositoryProvider)),
);

/// Active habits, ordered by name.
final habitsProvider = StreamProvider.autoDispose<List<Habit>>(
  (ref) => WatchHabits(ref.watch(habitRepositoryProvider))(),
);

/// Logs of every habit in a range of local dates.
final habitLogsProvider = StreamProvider.autoDispose
    .family<List<HabitLog>, LocalDateRange>(
      (ref, range) => WatchHabitLogs(ref.watch(habitRepositoryProvider))(range),
    );

/// One habit, for the edit screen.
final habitProvider = FutureProvider.autoDispose.family<Habit, String>(
  (ref, id) => GetHabit(ref.watch(habitRepositoryProvider))(id),
);
