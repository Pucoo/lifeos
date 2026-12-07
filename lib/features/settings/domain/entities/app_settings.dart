/// Light, dark or follow the system setting.
enum AppThemeMode { system, light, dark }

/// The app language. [system] follows the device language and falls back to
/// English when the device language is not supported.
enum AppLanguage { system, en, vi }

/// Minutes in a day. Valid minutes of day are `0 .. minutesInDay - 1`.
const minutesInDay = 24 * 60;

/// Allowed Rolling Review lengths in days (1.0 spec, requirement 7.1).
const rollingReviewMinDays = 2;
const rollingReviewMaxDays = 7;

const _unset = Object();

/// The user's settings (1.0 spec, section 9). Immutable. A null reminder
/// time means that reminder is off. Times are local minutes of day.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.language = AppLanguage.system,
    this.quietHoursStartMinute = 23 * 60,
    this.quietHoursEndMinute = 6 * 60,
    this.wrapUpReminderMinute,
    this.rollingReviewDays = 3,
    this.rollingReviewReminderMinute,
    this.weeklyReviewReminderMinute,
    this.hideNotificationText = false,
  });

  /// Settings used before the user changes anything.
  static const defaults = AppSettings();

  /// Times offered when the user turns a review reminder on.
  static const defaultWrapUpMinute = 22 * 60;
  static const defaultRollingReviewMinute = 20 * 60;
  static const defaultWeeklyReviewMinute = 19 * 60 + 15;

  final AppThemeMode themeMode;

  final AppLanguage language;

  /// Reminders are not shown from [quietHoursStartMinute] (inclusive) to
  /// [quietHoursEndMinute] (exclusive). The range can cross midnight. Equal
  /// values mean no quiet hours.
  final int quietHoursStartMinute;
  final int quietHoursEndMinute;

  /// Daily Wrap-up reminder, every day.
  final int? wrapUpReminderMinute;

  /// Length of the Rolling Review period, and its reminder cadence.
  final int rollingReviewDays;
  final int? rollingReviewReminderMinute;

  /// Weekly Review reminder, on Sundays.
  final int? weeklyReviewReminderMinute;

  /// Show "LifeOS reminder" instead of the event title.
  final bool hideNotificationText;

  /// Whether [minuteOfDay] falls in the quiet hours.
  bool isQuietAt(int minuteOfDay) {
    final start = quietHoursStartMinute;
    final end = quietHoursEndMinute;
    if (start == end) return false;
    if (start < end) return minuteOfDay >= start && minuteOfDay < end;
    return minuteOfDay >= start || minuteOfDay < end;
  }

  AppSettings copyWith({
    AppThemeMode? themeMode,
    AppLanguage? language,
    int? quietHoursStartMinute,
    int? quietHoursEndMinute,
    Object? wrapUpReminderMinute = _unset,
    int? rollingReviewDays,
    Object? rollingReviewReminderMinute = _unset,
    Object? weeklyReviewReminderMinute = _unset,
    bool? hideNotificationText,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    language: language ?? this.language,
    quietHoursStartMinute: quietHoursStartMinute ?? this.quietHoursStartMinute,
    quietHoursEndMinute: quietHoursEndMinute ?? this.quietHoursEndMinute,
    wrapUpReminderMinute: identical(wrapUpReminderMinute, _unset)
        ? this.wrapUpReminderMinute
        : wrapUpReminderMinute as int?,
    rollingReviewDays: rollingReviewDays ?? this.rollingReviewDays,
    rollingReviewReminderMinute: identical(rollingReviewReminderMinute, _unset)
        ? this.rollingReviewReminderMinute
        : rollingReviewReminderMinute as int?,
    weeklyReviewReminderMinute: identical(weeklyReviewReminderMinute, _unset)
        ? this.weeklyReviewReminderMinute
        : weeklyReviewReminderMinute as int?,
    hideNotificationText: hideNotificationText ?? this.hideNotificationText,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.language == language &&
      other.quietHoursStartMinute == quietHoursStartMinute &&
      other.quietHoursEndMinute == quietHoursEndMinute &&
      other.wrapUpReminderMinute == wrapUpReminderMinute &&
      other.rollingReviewDays == rollingReviewDays &&
      other.rollingReviewReminderMinute == rollingReviewReminderMinute &&
      other.weeklyReviewReminderMinute == weeklyReviewReminderMinute &&
      other.hideNotificationText == hideNotificationText;

  @override
  int get hashCode => Object.hash(
    themeMode,
    language,
    quietHoursStartMinute,
    quietHoursEndMinute,
    wrapUpReminderMinute,
    rollingReviewDays,
    rollingReviewReminderMinute,
    weeklyReviewReminderMinute,
    hideNotificationText,
  );
}
