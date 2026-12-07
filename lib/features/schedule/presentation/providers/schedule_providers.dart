import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/time/clock_provider.dart';
import '../../data/datasources/schedule_local_datasource.dart';
import '../../data/repositories/schedule_repository_impl.dart';
import '../../domain/entities/schedule_entry.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../../domain/usecases/create_schedule_entry.dart';
import '../../domain/usecases/deactivate_schedule_entry.dart';
import '../../domain/usecases/read_schedule.dart';
import '../../domain/usecases/update_schedule_entry.dart';

/// The schedule repository. Widget tests override this provider.
final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => ScheduleRepositoryImpl(
    ScheduleLocalDataSource(ref.watch(appDatabaseProvider)),
  ),
);

const _uuid = Uuid();

final scheduleIdGeneratorProvider = Provider<ScheduleIdGenerator>(
  (ref) => _uuid.v4,
);

final createScheduleEntryProvider = Provider(
  (ref) => CreateScheduleEntry(
    ref.watch(scheduleRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(scheduleIdGeneratorProvider),
  ),
);

final updateScheduleEntryProvider = Provider(
  (ref) => UpdateScheduleEntry(
    ref.watch(scheduleRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

final deactivateScheduleEntryProvider = Provider(
  (ref) => DeactivateScheduleEntry(
    ref.watch(scheduleRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

/// Active events for the week starting at the given Monday.
final weeklyScheduleProvider = StreamProvider.autoDispose
    .family<List<ScheduleEntry>, DateTime>(
      (ref, weekStart) =>
          WatchWeeklySchedule(ref.watch(scheduleRepositoryProvider))(weekStart),
    );

/// Active events on one local day.
final scheduleForDateProvider = StreamProvider.autoDispose
    .family<List<ScheduleEntry>, DateTime>(
      (ref, date) =>
          WatchScheduleForDate(ref.watch(scheduleRepositoryProvider))(date),
    );

/// Every active entry, for reminder planning.
final activeScheduleEntriesProvider =
    StreamProvider.autoDispose<List<ScheduleEntry>>(
      (ref) => ref.watch(scheduleRepositoryProvider).watchActiveEntries(),
    );

/// One entry, for the edit screen.
final scheduleEntryProvider = FutureProvider.autoDispose
    .family<ScheduleEntry, String>(
      (ref, id) => GetScheduleEntry(ref.watch(scheduleRepositoryProvider))(id),
    );
