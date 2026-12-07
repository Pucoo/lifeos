import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures/failure.dart';
import '../../domain/entities/schedule_input.dart';
import 'schedule_providers.dart';

/// User actions on schedule events (design.md section 2).
///
/// Each action returns null on success or the [Failure] to show. Errors
/// that are not a [Failure] are stored and rethrown so they reach Flutter's
/// error handling instead of being swallowed.
final scheduleActionsProvider = AsyncNotifierProvider<ScheduleActions, void>(
  ScheduleActions.new,
);

class ScheduleActions extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> create(ScheduleInput input) =>
      _run(() => ref.read(createScheduleEntryProvider)(input));

  Future<Failure?> edit(String id, ScheduleInput input) =>
      _run(() => ref.read(updateScheduleEntryProvider)(id, input));

  Future<Failure?> deactivate(String id) =>
      _run(() => ref.read(deactivateScheduleEntryProvider)(id));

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
