import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures/failure.dart';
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

class HabitActions extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> create(HabitInput input) =>
      _run(() => ref.read(createHabitProvider)(input));

  Future<Failure?> edit(String id, HabitInput input) =>
      _run(() => ref.read(updateHabitProvider)(id, input));

  Future<Failure?> deactivate(String id) =>
      _run(() => ref.read(deactivateHabitProvider)(id));

  Future<Failure?> setLog(
    String habitId,
    DateTime date,
    HabitLogStatus status,
  ) => _run(() => ref.read(setHabitLogProvider)(habitId, date, status));

  Future<Failure?> clearLog(String habitId, DateTime date) =>
      _run(() => ref.read(clearHabitLogProvider)(habitId, date));

  Future<Failure?> _run(Future<Object?> Function() action) async {
    state = const AsyncLoading();
    try {
      await action();
      state = const AsyncData(null);
      return null;
    } on Failure catch (failure, stackTrace) {
      state = AsyncError(failure, stackTrace);
      return failure;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }
}
