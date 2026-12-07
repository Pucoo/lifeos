import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/failure_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../providers/reminder_providers.dart';

/// Reminder settings (`/settings/reminders`, requirements 8.3 to 8.7):
/// notification permission, review reminders, quiet hours and hiding event
/// names. Event reminders are set on each event.
class ReminderSettingsScreen extends ConsumerWidget {
  const ReminderSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.remindersTitle)),
      body: settings.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(settingsProvider),
        ),
        data: (settings) => _ReminderList(settings: settings),
      ),
    );
  }
}

String _time(BuildContext context, int minute) => MaterialLocalizations.of(
  context,
).formatTimeOfDay(TimeOfDay(hour: minute ~/ 60, minute: minute % 60));

class _ReminderList extends ConsumerWidget {
  const _ReminderList({required this.settings});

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

  Future<int?> _pickTime(BuildContext context, int minute) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  Widget _reviewReminder(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required int? minute,
    required int defaultMinute,
    required AppSettings Function(AppSettings, int?) apply,
  }) {
    final current = minute;
    return ListTile(
      title: Text(title),
      subtitle: Text(
        current == null ? context.l10n.remindersOff : _time(context, current),
      ),
      onTap: current == null
          ? null
          : () async {
              final picked = await _pickTime(context, current);
              if (picked != null && context.mounted) {
                await _change(context, ref, (s) => apply(s, picked));
              }
            },
      trailing: Switch(
        value: current != null,
        onChanged: (on) =>
            _change(context, ref, (s) => apply(s, on ? defaultMinute : null)),
      ),
    );
  }

  Future<void> _pickQuiet(
    BuildContext context,
    WidgetRef ref, {
    required bool start,
  }) async {
    final picked = await _pickTime(
      context,
      start ? settings.quietHoursStartMinute : settings.quietHoursEndMinute,
    );
    if (picked == null || !context.mounted) return;
    await _change(
      context,
      ref,
      (s) => start
          ? s.copyWith(quietHoursStartMinute: picked)
          : s.copyWith(quietHoursEndMinute: picked),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    Widget header(String text) => Padding(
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

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      children: [
        const _NotificationStatus(),
        header(context.l10n.remindersSectionReviews),
        _reviewReminder(
          context,
          ref,
          title: context.l10n.remindersWrapUpTitle,
          minute: settings.wrapUpReminderMinute,
          defaultMinute: AppSettings.defaultWrapUpMinute,
          apply: (s, m) => s.copyWith(wrapUpReminderMinute: m),
        ),
        _reviewReminder(
          context,
          ref,
          title: context.l10n.remindersRollingReviewTitle(
            settings.rollingReviewDays,
          ),
          minute: settings.rollingReviewReminderMinute,
          defaultMinute: AppSettings.defaultRollingReviewMinute,
          apply: (s, m) => s.copyWith(rollingReviewReminderMinute: m),
        ),
        _reviewReminder(
          context,
          ref,
          title: context.l10n.remindersWeeklyReviewTitle,
          minute: settings.weeklyReviewReminderMinute,
          defaultMinute: AppSettings.defaultWeeklyReviewMinute,
          apply: (s, m) => s.copyWith(weeklyReviewReminderMinute: m),
        ),
        header(context.l10n.remindersSectionQuietHours),
        ListTile(
          title: Text(context.l10n.remindersQuietStarts),
          trailing: Text(_time(context, settings.quietHoursStartMinute)),
          onTap: () => _pickQuiet(context, ref, start: true),
        ),
        ListTile(
          title: Text(context.l10n.remindersQuietEnds),
          trailing: Text(_time(context, settings.quietHoursEndMinute)),
          onTap: () => _pickQuiet(context, ref, start: false),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          child: Text(context.l10n.remindersQuietNote),
        ),
        header(context.l10n.remindersSectionPrivacy),
        SwitchListTile(
          title: Text(context.l10n.remindersHideNamesTitle),
          subtitle: Text(context.l10n.remindersHideNamesSubtitle),
          value: settings.hideNotificationText,
          onChanged: (hide) => _change(
            context,
            ref,
            (s) => s.copyWith(hideNotificationText: hide),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Text(context.l10n.remindersEventNote),
        ),
      ],
    );
  }
}

/// Notification permission status, with a way to ask again (requirement
/// 8.6). The app works the same without the permission.
class _NotificationStatus extends ConsumerWidget {
  const _NotificationStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref.watch(notificationsAllowedProvider);
    return allowed.when(
      loading: () => ListTile(title: Text(context.l10n.remindersChecking)),
      error: (_, _) => ListTile(
        leading: const Icon(Icons.notifications_off_outlined),
        title: Text(context.l10n.remindersStatusUnknown),
      ),
      data: (allowed) => allowed
          ? ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: Text(context.l10n.remindersAllowed),
            )
          : ListTile(
              leading: const Icon(Icons.notifications_off_outlined),
              title: Text(context.l10n.remindersNotificationsOff),
              subtitle: Text(context.l10n.remindersNotificationsOffHelp),
              trailing: TextButton(
                onPressed: () async {
                  await ref.read(reminderSchedulerProvider).requestPermission();
                  ref.invalidate(notificationsAllowedProvider);
                },
                child: Text(context.l10n.remindersAllow),
              ),
            ),
    );
  }
}
