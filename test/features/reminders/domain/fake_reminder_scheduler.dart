import 'package:lifeos/features/reminders/domain/entities/planned_reminder.dart';
import 'package:lifeos/features/reminders/domain/entities/reminder_texts.dart';
import 'package:lifeos/features/reminders/domain/repositories/reminder_scheduler.dart';

/// [ReminderScheduler] that records plans instead of scheduling.
class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.allowed = false, this.grantOnRequest = false});

  bool allowed;
  bool grantOnRequest;
  int permissionRequests = 0;
  final List<List<PlannedReminder>> plans = [];
  final List<ReminderLabels> labelsUsed = [];

  @override
  Future<bool> areNotificationsAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    if (grantOnRequest) allowed = true;
    return allowed;
  }

  @override
  Future<void> replaceAll(
    List<PlannedReminder> reminders, {
    ReminderLabels labels = ReminderLabels.english,
  }) async {
    plans.add(reminders);
    labelsUsed.add(labels);
  }
}
