import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/app_settings.dart';

/// Converts between the key/value rows and [AppSettings].
///
/// A missing, unknown or unreadable value falls back to the default, so
/// one bad row never blocks the app. Reminder times are stored as a minute
/// of day or `off`.
abstract final class SettingsMapper {
  static const themeMode = 'themeMode';
  static const language = 'language';
  static const quietHoursStart = 'quietHoursStart';
  static const quietHoursEnd = 'quietHoursEnd';
  static const wrapUpReminder = 'wrapUpReminder';
  static const rollingReviewDays = 'rollingReviewDays';
  static const rollingReviewReminder = 'rollingReviewReminder';
  static const weeklyReviewReminder = 'weeklyReviewReminder';
  static const hideNotificationText = 'hideNotificationText';

  static const _off = 'off';

  static int? _minute(String? text) {
    final value = text == null ? null : int.tryParse(text);
    return value != null && value >= 0 && value < minutesInDay ? value : null;
  }

  /// A reminder time: the stored minute, null for `off`, [fallback] for a
  /// missing or unreadable value.
  static int? _reminder(String? text, int? fallback) {
    if (text == _off) return null;
    return _minute(text) ?? fallback;
  }

  static AppSettings fromRows(List<db.AppSetting> rows) {
    final values = {for (final row in rows) row.name: row.value};
    const d = AppSettings.defaults;
    final days = int.tryParse(values[rollingReviewDays] ?? '');
    return AppSettings(
      themeMode:
          AppThemeMode.values.asNameMap()[values[themeMode]] ?? d.themeMode,
      language: AppLanguage.values.asNameMap()[values[language]] ?? d.language,
      quietHoursStartMinute:
          _minute(values[quietHoursStart]) ?? d.quietHoursStartMinute,
      quietHoursEndMinute:
          _minute(values[quietHoursEnd]) ?? d.quietHoursEndMinute,
      wrapUpReminderMinute: _reminder(
        values[wrapUpReminder],
        d.wrapUpReminderMinute,
      ),
      rollingReviewDays:
          days != null &&
              days >= rollingReviewMinDays &&
              days <= rollingReviewMaxDays
          ? days
          : d.rollingReviewDays,
      rollingReviewReminderMinute: _reminder(
        values[rollingReviewReminder],
        d.rollingReviewReminderMinute,
      ),
      weeklyReviewReminderMinute: _reminder(
        values[weeklyReviewReminder],
        d.weeklyReviewReminderMinute,
      ),
      hideNotificationText: values[hideNotificationText] == 'true',
    );
  }

  static List<db.AppSettingsCompanion> toRows(
    AppSettings settings,
    DateTime updatedAt,
  ) {
    final ms = updatedAt.toUtc().millisecondsSinceEpoch;
    String reminder(int? minute) => minute?.toString() ?? _off;
    final values = {
      themeMode: settings.themeMode.name,
      language: settings.language.name,
      quietHoursStart: '${settings.quietHoursStartMinute}',
      quietHoursEnd: '${settings.quietHoursEndMinute}',
      wrapUpReminder: reminder(settings.wrapUpReminderMinute),
      rollingReviewDays: '${settings.rollingReviewDays}',
      rollingReviewReminder: reminder(settings.rollingReviewReminderMinute),
      weeklyReviewReminder: reminder(settings.weeklyReviewReminderMinute),
      hideNotificationText: '${settings.hideNotificationText}',
    };
    return [
      for (final entry in values.entries)
        db.AppSettingsCompanion.insert(
          name: entry.key,
          value: entry.value,
          updatedAtUtcMs: ms,
        ),
    ];
  }
}
