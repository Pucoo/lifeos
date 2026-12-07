import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock_provider.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/local_notification_scheduler.dart';
import '../../domain/entities/planned_reminder.dart';
import '../../domain/entities/reminder_planner.dart';
import '../../domain/repositories/reminder_scheduler.dart';

/// The notification scheduler. Widget tests override this provider.
final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => LocalNotificationScheduler(),
);

/// Whether the system allows LifeOS notifications.
final notificationsAllowedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(reminderSchedulerProvider).areNotificationsAllowed(),
);

/// Keeps the scheduled notifications in line with the schedule and the
/// settings (requirements 8.2 and 8.8). Listened to by the app root, so it
/// runs on every start (picking up time zone changes) and after every
/// change. A plan equal to the last one is not scheduled again.
final reminderSyncProvider = Provider<void>((ref) {
  final entries = ref.watch(activeScheduleEntriesProvider);
  final settings = ref.watch(settingsProvider);
  if (!entries.hasValue || !settings.hasValue) return;
  final plan = planReminders(
    entries: entries.requireValue,
    settings: settings.requireValue,
    now: ref.read(clockProvider)(),
  );
  ref
      .read(_reminderSyncStateProvider)
      .schedule(ref.read(reminderSchedulerProvider), plan);
});

final _reminderSyncStateProvider = Provider((ref) => _ReminderSyncState());

/// Runs one scheduling at a time and skips unchanged plans.
class _ReminderSyncState {
  List<PlannedReminder>? _last;
  bool _askedPermission = false;
  Future<void> _queue = Future.value();

  void schedule(ReminderScheduler scheduler, List<PlannedReminder> plan) {
    if (_last != null && listEquals(_last, plan)) return;
    _last = plan;
    // A failure is reported to Flutter's error handling (not hidden) and
    // the next change tries again.
    _queue = _queue
        .then((_) async {
          // The first time there is something to remind, ask for the
          // notification permission (no prompt if already decided).
          if (plan.isNotEmpty && !_askedPermission) {
            _askedPermission = true;
            await scheduler.requestPermission();
          }
          await scheduler.replaceAll(plan);
        })
        .catchError((Object error, StackTrace stack) {
          _last = null;
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'reminders',
              context: ErrorDescription('while scheduling reminders'),
            ),
          );
        });
    unawaited(_queue);
  }
}
