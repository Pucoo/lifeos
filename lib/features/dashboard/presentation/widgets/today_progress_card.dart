import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/state_views.dart';
import '../providers/dashboard_providers.dart';
import '../../../../shared/theme/app_spacing.dart';

/// "2 of 5 done today" with a progress bar (requirement 1.5). Shows a calm
/// message when nothing is planned (requirement 1.6).
class TodayProgressCard extends ConsumerWidget {
  const TodayProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final progress = ref.watch(todayProgressProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: progress.when(
          loading: () => const LoadingView(),
          // The sections below show the error with a retry action.
          error: (error, _) => Text(
            l10n.todayProgressUnavailable(userMessageFor(context, error)),
            style: theme.textTheme.bodyMedium,
          ),
          data: (progress) {
            final ratio = progress.ratio;
            if (ratio == null) {
              return Text(
                l10n.todayNothingPlanned,
                style: theme.textTheme.titleMedium,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.todayProgressCount(progress.completed, progress.total),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.s),
                LinearProgressIndicator(
                  value: ratio,
                  semanticsLabel: l10n.todayProgressSemantics,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
