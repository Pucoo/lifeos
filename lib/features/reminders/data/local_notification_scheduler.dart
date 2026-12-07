import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../domain/entities/planned_reminder.dart';
import '../domain/entities/reminder_planner.dart';
import '../domain/entities/reminder_texts.dart';
import '../domain/repositories/reminder_scheduler.dart';

const _channelId = 'lifeos_reminders';
const _snoozeAction = 'snooze';
const _skipAction = 'skip';
const _snoozeMinutes = 10;

NotificationDetails _details(ReminderLabels labels) => NotificationDetails(
  android: AndroidNotificationDetails(
    _channelId,
    labels.channelName,
    channelDescription: labels.channelDescription,
    category: AndroidNotificationCategory.reminder,
    actions: [
      AndroidNotificationAction(_snoozeAction, labels.snooze),
      AndroidNotificationAction(_skipAction, labels.skip),
    ],
  ),
);

/// The notification payload. It carries the labels as well, because the
/// Snooze handler may run in a background isolate with no access to the
/// app language.
String _encodePayload(PlannedReminder reminder, ReminderLabels labels) =>
    jsonEncode({
      't': reminder.title,
      'b': reminder.body,
      'n': labels.channelName,
      'd': labels.channelDescription,
      's': labels.snooze,
      'k': labels.skip,
    });

({String title, String? body, ReminderLabels labels}) _decodePayload(
  String payload,
) {
  try {
    final json = jsonDecode(payload);
    if (json is Map<String, dynamic>) {
      final english = ReminderLabels.english;
      return (
        title: json['t'] as String? ?? '',
        body: json['b'] as String?,
        labels: ReminderLabels(
          channelName: json['n'] as String? ?? english.channelName,
          channelDescription:
              json['d'] as String? ?? english.channelDescription,
          snooze: json['s'] as String? ?? english.snooze,
          skip: json['k'] as String? ?? english.skip,
        ),
      );
    }
  } on FormatException {
    // Payload of an older version: "title\nbody".
  }
  final separator = payload.indexOf('\n');
  return (
    title: separator < 0 ? payload : payload.substring(0, separator),
    body: separator < 0 ? null : payload.substring(separator + 1),
    labels: ReminderLabels.english,
  );
}

/// Sets the local time zone of the `timezone` package from the device, so
/// wall-clock reminder times stay right across daylight-saving changes.
Future<void> _initTimeZone() async {
  tz_data.initializeTimeZones();
  final info = await FlutterTimezone.getLocalTimezone();
  try {
    tz.setLocalLocation(tz.getLocation(info.identifier));
  } on tz.LocationNotFoundException {
    // Unknown zone name: fall back to a fixed offset (Etc/GMT signs are
    // inverted). Reminders stay right until the next DST change.
    final hours = DateTime.now().timeZoneOffset.inHours;
    final name = hours == 0
        ? 'Etc/UTC'
        : 'Etc/GMT${hours > 0 ? '-' : '+'}${hours.abs()}';
    tz.setLocalLocation(tz.getLocation(name));
  }
}

/// Handles the Snooze action. Skip only dismisses (the action cancels the
/// notification). Runs in the app or, when the app is not running, in a
/// background isolate, so it initializes what it needs itself.
@pragma('vm:entry-point')
Future<void> onReminderAction(NotificationResponse response) async {
  final id = response.id;
  if (response.actionId != _snoozeAction || id == null) return;
  // Plugins need the binding; in a background isolate it does not exist yet.
  WidgetsFlutterBinding.ensureInitialized();
  await _initTimeZone();
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(settings: _initSettings);
  final payload = response.payload ?? '';
  final decoded = _decodePayload(payload);
  await plugin.zonedSchedule(
    id: snoozeIdFor(id),
    title: decoded.title,
    body: decoded.body,
    payload: payload,
    scheduledDate: tz.TZDateTime.now(
      tz.local,
    ).add(const Duration(minutes: _snoozeMinutes)),
    notificationDetails: _details(decoded.labels),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );
}

const _initSettings = InitializationSettings(
  // A white silhouette icon; the colored launcher icon would show as a
  // blank square in the status bar.
  android: AndroidInitializationSettings('@drawable/ic_stat_lifeos'),
);

/// [ReminderScheduler] on top of `flutter_local_notifications`. Uses
/// inexact alarms (they may come a few minutes late), so no exact-alarm
/// permission is needed.
class LocalNotificationScheduler implements ReminderScheduler {
  LocalNotificationScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _ready;

  Future<void> _ensureReady() => _ready ??= () async {
    await _initTimeZone();
    await _plugin.initialize(
      settings: _initSettings,
      onDidReceiveNotificationResponse: onReminderAction,
      onDidReceiveBackgroundNotificationResponse: onReminderAction,
    );
  }();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> areNotificationsAllowed() async {
    await _ensureReady();
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureReady();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> replaceAll(
    List<PlannedReminder> reminders, {
    ReminderLabels labels = ReminderLabels.english,
  }) async {
    await _ensureReady();
    await _plugin.cancelAll();
    final now = tz.TZDateTime.now(tz.local);
    for (final reminder in reminders) {
      await _plugin.zonedSchedule(
        id: reminder.id,
        title: reminder.title,
        body: reminder.body,
        payload: _encodePayload(reminder, labels),
        scheduledDate: _firstTime(reminder, now),
        notificationDetails: _details(labels),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: switch (reminder.repeat) {
          ReminderRepeat.once => null,
          ReminderRepeat.daily => DateTimeComponents.time,
          ReminderRepeat.weekly => DateTimeComponents.dayOfWeekAndTime,
        },
      );
    }
  }

  /// The first time [reminder] fires after [now], in local time.
  static tz.TZDateTime _firstTime(PlannedReminder reminder, tz.TZDateTime now) {
    final hour = reminder.minuteOfDay ~/ 60;
    final minute = reminder.minuteOfDay % 60;
    tz.TZDateTime at(int year, int month, int day) =>
        tz.TZDateTime(tz.local, year, month, day, hour, minute);

    switch (reminder.repeat) {
      case ReminderRepeat.once:
        final date = reminder.date!;
        return at(date.year, date.month, date.day);
      case ReminderRepeat.daily:
        var time = at(now.year, now.month, now.day);
        if (!time.isAfter(now)) time = at(now.year, now.month, now.day + 1);
        return time;
      case ReminderRepeat.weekly:
        var days = (reminder.weekday! - now.weekday) % 7;
        var time = at(now.year, now.month, now.day + days);
        if (!time.isAfter(now)) {
          days += 7;
          time = at(now.year, now.month, now.day + days);
        }
        return time;
    }
  }
}
