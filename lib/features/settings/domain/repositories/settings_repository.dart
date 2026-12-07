import '../entities/app_settings.dart';

/// Stores the app settings (1.0 spec, requirement 9.2). Implementations
/// fill missing or unreadable values with [AppSettings.defaults], so
/// loading never fails because of one bad value, and throw
/// `DatabaseFailure` when the database fails.
abstract interface class SettingsRepository {
  /// The current settings, updated after every save.
  Stream<AppSettings> watchSettings();

  Future<void> saveSettings(AppSettings settings, DateTime updatedAt);
}
