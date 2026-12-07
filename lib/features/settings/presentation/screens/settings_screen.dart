import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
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
      appBar: AppBar(title: const Text('Settings')),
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
        ..showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      children: [
        const SettingsHeader('Appearance'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          child: SegmentedButton<AppThemeMode>(
            segments: const [
              ButtonSegment(value: AppThemeMode.system, label: Text('System')),
              ButtonSegment(value: AppThemeMode.light, label: Text('Light')),
              ButtonSegment(value: AppThemeMode.dark, label: Text('Dark')),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (selected) => _change(
              context,
              ref,
              (s) => s.copyWith(themeMode: selected.single),
            ),
          ),
        ),
        const SettingsHeader('Reviews'),
        ListTile(
          title: const Text('Rolling review covers'),
          trailing: DropdownButton<int>(
            value: settings.rollingReviewDays,
            items: [
              for (
                var days = rollingReviewMinDays;
                days <= rollingReviewMaxDays;
                days++
              )
                DropdownMenuItem(value: days, child: Text('$days days')),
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
        const SettingsHeader('Reminders'),
        ListTile(
          leading: const Icon(Icons.notifications_outlined),
          title: const Text('Reminders and quiet hours'),
          subtitle: const Text('Review reminders, quiet hours, privacy'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.reminderSettings),
        ),
        const SettingsHeader('Data'),
        const BackupSection(),
      ],
    );
  }
}
