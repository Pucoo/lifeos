import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures/failure.dart';
import '../../../../shared/providers/action_notifier.dart';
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

class ScheduleActions extends ActionNotifier {
  Future<Failure?> create(ScheduleInput input) =>
      run(() => ref.read(createScheduleEntryProvider)(input));

  Future<Failure?> edit(String id, ScheduleInput input) =>
      run(() => ref.read(updateScheduleEntryProvider)(id, input));

  Future<Failure?> deactivate(String id) =>
      run(() => ref.read(deactivateScheduleEntryProvider)(id));
}
