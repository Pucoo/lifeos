import '../entities/planned_reminder.dart';
import '../entities/reminder_texts.dart';

/// Schedules local notifications on the device. Implementations never need
/// network access. When notifications are not allowed, scheduling still
/// succeeds but nothing is shown, so the app works the same without the
/// permission (requirement 8.6).
abstract interface class ReminderScheduler {
  /// Whether the system currently allows LifeOS to show notifications.
  Future<bool> areNotificationsAllowed();

  /// Asks the user for permission where the system requires it. Returns
  /// whether notifications are allowed afterwards.
  Future<bool> requestPermission();

  /// Cancels every LifeOS notification and schedules [reminders]. [labels]
  /// are the texts of the notification channel and its Snooze and Skip
  /// actions.
  Future<void> replaceAll(
    List<PlannedReminder> reminders, {
    ReminderLabels labels = ReminderLabels.english,
  });
}
