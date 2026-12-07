/// The words of the notification content, supplied by the caller so the
/// domain stays free of any localization framework.
class ReminderTexts {
  const ReminderTexts({
    required this.hiddenTitle,
    required this.startsNow,
    required this.startsIn,
    required this.wrapUpTitle,
    required this.wrapUpBody,
    required this.weeklyTitle,
    required this.weeklyBody,
    required this.rollingTitle,
    required this.rollingBody,
  });

  /// Title shown instead of the event title when the user hides it.
  final String hiddenTitle;

  /// Body of an event reminder with no lead time. [time] is `HH:MM`.
  final String Function(String time) startsNow;

  /// Body of an event reminder [minutes] before the start at [time].
  final String Function(int minutes, String time) startsIn;

  final String wrapUpTitle;
  final String wrapUpBody;
  final String weeklyTitle;
  final String weeklyBody;
  final String rollingTitle;
  final String Function(int days) rollingBody;

  static const ReminderTexts english = ReminderTexts(
    hiddenTitle: 'LifeOS reminder',
    startsNow: _englishStartsNow,
    startsIn: _englishStartsIn,
    wrapUpTitle: 'Daily wrap-up',
    wrapUpBody: 'A few minutes to close the day, if you like.',
    weeklyTitle: 'Weekly review',
    weeklyBody: 'Look back at the week and plan the next one.',
    rollingTitle: 'Rolling review',
    rollingBody: _englishRollingBody,
  );
}

String _englishStartsNow(String time) => 'Starts now ($time)';
String _englishStartsIn(int minutes, String time) =>
    'Starts in $minutes minutes ($time)';
String _englishRollingBody(int days) => 'The last $days days at a glance.';

/// Labels of the notification channel and its actions.
class ReminderLabels {
  const ReminderLabels({
    required this.channelName,
    required this.channelDescription,
    required this.snooze,
    required this.skip,
  });

  final String channelName;
  final String channelDescription;

  /// Label of the Snooze action, for example "Snooze 10 min".
  final String snooze;
  final String skip;

  @override
  bool operator ==(Object other) =>
      other is ReminderLabels &&
      other.channelName == channelName &&
      other.channelDescription == channelDescription &&
      other.snooze == snooze &&
      other.skip == skip;

  @override
  int get hashCode =>
      Object.hash(channelName, channelDescription, snooze, skip);

  static const ReminderLabels english = ReminderLabels(
    channelName: 'Reminders',
    channelDescription: 'Schedule and review reminders you turned on.',
    snooze: 'Snooze 10 min',
    skip: 'Skip',
  );
}
