import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../l10n/failure_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../backup/presentation/widgets/backup_section.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/settings_providers.dart';

/// Settings (`/settings`, 1.0 spec section 9): theme, review cadence, a
/// link to the reminder settings, and local backup.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsTitle)),
      body: settings.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(settingsProvider),
        ),
        data: (settings) => _SettingsList(settings: settings),
      ),
    );
  }
}

/// A section title in a settings list.
class SettingsHeader extends StatelessWidget {
  const SettingsHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.l,
        AppSpacing.m,
        AppSpacing.s,
      ),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _SettingsList extends ConsumerWidget {
  const _SettingsList({required this.settings});

  final AppSettings settings;

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    AppSettings Function(AppSettings) change,
  ) async {
    final failure = await ref
        .read(settingsActionsProvider.notifier)
        .change(change);
    if (failure != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.failureMessage(failure))),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      children: [
        SettingsHeader(l10n.languageTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          child: SegmentedButton<AppLanguage>(
            segments: [
              ButtonSegment(
                value: AppLanguage.system,
                label: Text(l10n.languageSystem),
              ),
              ButtonSegment(
                value: AppLanguage.en,
                label: Text(l10n.languageEnglish),
              ),
              ButtonSegment(
                value: AppLanguage.vi,
                label: Text(l10n.languageVietnamese),
              ),
            ],
            selected: {settings.language},
            onSelectionChanged: (selected) => _change(
              context,
              ref,
              (s) => s.copyWith(language: selected.single),
            ),
          ),
        ),
        SettingsHeader(l10n.settingsAppearance),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          child: SegmentedButton<AppThemeMode>(
            segments: [
              ButtonSegment(
                value: AppThemeMode.system,
                label: Text(l10n.settingsThemeSystem),
              ),
              ButtonSegment(
                value: AppThemeMode.light,
                label: Text(l10n.settingsThemeLight),
              ),
              ButtonSegment(
                value: AppThemeMode.dark,
                label: Text(l10n.settingsThemeDark),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (selected) => _change(
              context,
              ref,
              (s) => s.copyWith(themeMode: selected.single),
            ),
          ),
        ),
        SettingsHeader(l10n.settingsReviews),
        ListTile(
          title: Text(l10n.settingsRollingReviewCovers),
          trailing: DropdownButton<int>(
            value: settings.rollingReviewDays,
            items: [
              for (
                var days = rollingReviewMinDays;
                days <= rollingReviewMaxDays;
                days++
              )
                DropdownMenuItem(
                  value: days,
                  child: Text(l10n.settingsDaysCount(days)),
                ),
            ],
            onChanged: (days) {
              if (days != null) {
                _change(
                  context,
                  ref,
                  (s) => s.copyWith(rollingReviewDays: days),
                );
              }
            },
          ),
        ),
        SettingsHeader(l10n.settingsReminders),
        ListTile(
          leading: const Icon(Icons.notifications_outlined),
          title: Text(l10n.settingsRemindersTileTitle),
          subtitle: Text(l10n.settingsRemindersTileSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.reminderSettings),
        ),
        SettingsHeader(l10n.settingsData),
        const BackupSection(),
      ],
    );
  }
}
