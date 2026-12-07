import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failures/failure.dart';

/// Base for the user-action notifiers of each feature (design.md section 2).
///
/// [run] executes an action and returns null on success or the [Failure] to
/// show. The state is loading while it runs and holds the last error. Errors
/// that are not a [Failure] are stored and rethrown, so they reach Flutter's
/// error handling instead of being swallowed.
abstract class ActionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> run(Future<Object?> Function() action) async {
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
