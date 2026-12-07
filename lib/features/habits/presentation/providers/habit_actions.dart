import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures/failure.dart';
import '../../../../shared/providers/action_notifier.dart';
import '../../domain/entities/habit_input.dart';
import '../../domain/entities/habit_log.dart';
import 'habit_providers.dart';

/// User actions on habits (design.md section 2).
///
/// Each action returns null on success or the [Failure] to show. Errors
/// that are not a [Failure] are stored and rethrown so they reach Flutter's
/// error handling instead of being swallowed.
final habitActionsProvider = AsyncNotifierProvider<HabitActions, void>(
  HabitActions.new,
);

class HabitActions extends ActionNotifier {
  Future<Failure?> create(HabitInput input) =>
      run(() => ref.read(createHabitProvider)(input));

  Future<Failure?> edit(String id, HabitInput input) =>
      run(() => ref.read(updateHabitProvider)(id, input));

  Future<Failure?> deactivate(String id) =>
      run(() => ref.read(deactivateHabitProvider)(id));

  Future<Failure?> setLog(
    String habitId,
    DateTime date,
    HabitLogStatus status,
  ) => run(() => ref.read(setHabitLogProvider)(habitId, date, status));

  Future<Failure?> clearLog(String habitId, DateTime date) =>
      run(() => ref.read(clearHabitLogProvider)(habitId, date));
}
