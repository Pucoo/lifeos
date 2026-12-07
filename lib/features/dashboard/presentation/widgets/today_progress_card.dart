import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    final progress = ref.watch(todayProgressProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: progress.when(
          loading: () => const LoadingView(),
          // The sections below show the error with a retry action.
          error: (error, _) => Text(
            'Progress is unavailable. ${userMessageFor(error)}',
            style: theme.textTheme.bodyMedium,
          ),
          data: (progress) {
            final ratio = progress.ratio;
            if (ratio == null) {
              return Text(
                'Nothing planned for today.',
                style: theme.textTheme.titleMedium,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${progress.completed} of ${progress.total} done today',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.s),
                LinearProgressIndicator(
                  value: ratio,
                  semanticsLabel: 'Progress today',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
