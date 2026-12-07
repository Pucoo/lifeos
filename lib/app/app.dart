import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../features/reminders/presentation/providers/reminder_providers.dart';
import '../features/settings/presentation/providers/settings_providers.dart';
import 'router.dart';
import 'theme.dart';

/// Root widget for LifeOS. Light and dark themes follow the theme mode in
/// Settings (system by default). Keeps reminders in sync while it runs.
class LifeOsApp extends ConsumerWidget {
  const LifeOsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(reminderSyncProvider, (_, _) {});
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
