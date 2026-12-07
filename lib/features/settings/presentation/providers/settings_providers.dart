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
