import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

/// Validates and saves settings.
class UpdateSettings {
  const UpdateSettings(this._repository, this._clock);

  final SettingsRepository _repository;
  final Clock _clock;

  /// Throws `ValidationFailure` for values out of range.
  Future<AppSettings> call(AppSettings settings) async {
    validateSettings(settings);
    await _repository.saveSettings(settings, _clock().toUtc());
    return settings;
  }
}

/// Watches the current settings.
class WatchSettings {
  const WatchSettings(this._repository);

  final SettingsRepository _repository;

  Stream<AppSettings> call() => _repository.watchSettings();
}

bool _isMinuteOfDay(int? minute) =>
    minute == null || (minute >= 0 && minute < minutesInDay);

/// Throws [ValidationFailure] when a value is out of range.
void validateSettings(AppSettings settings) {
  if (settings.rollingReviewDays < rollingReviewMinDays ||
      settings.rollingReviewDays > rollingReviewMaxDays) {
    throw const ValidationFailure(
      'The rolling review covers $rollingReviewMinDays to '
      '$rollingReviewMaxDays days.',
      code: 'settings.rollingReviewDaysOutOfRange',
      args: {'min': rollingReviewMinDays, 'max': rollingReviewMaxDays},
    );
  }
  final minutes = [
    settings.quietHoursStartMinute,
    settings.quietHoursEndMinute,
    settings.wrapUpReminderMinute,
    settings.rollingReviewReminderMinute,
    settings.weeklyReviewReminderMinute,
  ];
  if (!minutes.every(_isMinuteOfDay)) {
    throw const ValidationFailure(
      'Times must be a time of day.',
      code: 'settings.timeInvalid',
    );
  }
}
