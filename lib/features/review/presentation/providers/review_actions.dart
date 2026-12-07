import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures/failure.dart';
import '../../../../shared/providers/action_notifier.dart';
import 'review_providers.dart';

/// User actions on weekly reviews (design.md section 2). See
/// [ActionNotifier] for how failures are reported.
final reviewActionsProvider = AsyncNotifierProvider<ReviewActions, void>(
  ReviewActions.new,
);

class ReviewActions extends ActionNotifier {
  Future<Failure?> saveNotes(DateTime weekStart, String? notes) =>
      run(() => ref.read(saveWeeklyNotesProvider)(weekStart, notes));
}
