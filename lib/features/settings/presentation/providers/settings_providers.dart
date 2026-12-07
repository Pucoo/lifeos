import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../shared/providers/action_notifier.dart';
import '../../../../core/failures/failure.dart';
import '../../data/datasources/settings_local_datasource.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/update_settings.dart';

/// The settings repository. Widget tests override this provider.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryImpl(
    SettingsLocalDataSource(ref.watch(appDatabaseProvider)),
  ),
);

final updateSettingsProvider = Provider(
  (ref) => UpdateSettings(
    ref.watch(settingsRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

/// The current settings.
final settingsProvider = StreamProvider<AppSettings>(
  (ref) => WatchSettings(ref.watch(settingsRepositoryProvider))(),
);

/// The Material theme mode. Follows the system until settings are loaded,
/// and when they cannot be loaded.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final mode =
      ref.watch(settingsProvider).valueOrNull?.themeMode ?? AppThemeMode.system;
  return switch (mode) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };
});

/// Languages the app has texts for.
const supportedLanguageCodes = ['en', 'vi'];

/// The locale chosen in Settings, or null to follow the device. Null also
/// while settings are loading, so the device language shows first.
final localeProvider = Provider<Locale?>((ref) {
  final language =
      ref.watch(settingsProvider).valueOrNull?.language ?? AppLanguage.system;
  return switch (language) {
    AppLanguage.system => null,
    AppLanguage.en => const Locale('en'),
    AppLanguage.vi => const Locale('vi'),
  };
});

/// The language code the app texts use right now: the chosen language, or
/// the device language when it is supported, otherwise English. For code
/// that has no `BuildContext`, such as notification texts.
final effectiveLanguageCodeProvider = Provider<String>((ref) {
  final chosen = ref.watch(localeProvider)?.languageCode;
  if (chosen != null) return chosen;
  final device = PlatformDispatcher.instance.locale.languageCode;
  return supportedLanguageCodes.contains(device) ? device : 'en';
});

final settingsActionsProvider = AsyncNotifierProvider<SettingsActions, void>(
  SettingsActions.new,
);

/// User actions on settings. Each returns null on success or the
/// [Failure] to show.
class SettingsActions extends ActionNotifier {
  /// Applies [change] to the current settings and saves the result.
  Future<Failure?> change(AppSettings Function(AppSettings) change) =>
      run(() async {
        final current = await ref.read(settingsProvider.future);
        await ref.read(updateSettingsProvider)(change(current));
      });
}
