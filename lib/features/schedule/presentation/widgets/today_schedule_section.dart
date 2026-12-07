import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_day.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/state_views.dart';
import '../providers/schedule_providers.dart';
import 'schedule_entry_tile.dart';
import '../../../../shared/theme/app_spacing.dart';

/// Today's events in start time order plus a link to the Schedule tab,
/// shown on the Today screen (requirements 1.2 and 1.6).
class TodayScheduleSection extends ConsumerWidget {
  const TodayScheduleSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = localDateOnly(ref.watch(clockProvider)());
    final provider = scheduleForDateProvider(today);
    final entries = ref.watch(provider);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.m,
              AppSpacing.s,
              AppSpacing.s,
              0,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  context.l10n.scheduleTodaySectionTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.schedule),
                  child: Text(context.l10n.scheduleViewSchedule),
                ),
              ],
            ),
          ),
          entries.when(
            loading: () => const LoadingView(),
            error: (error, _) => ErrorView(
              error: error,
              onRetry: () => ref.invalidate(provider),
            ),
            data: (entries) => entries.isEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.m,
                      AppSpacing.s,
                      AppSpacing.m,
                      AppSpacing.m,
                    ),
                    child: Text(context.l10n.scheduleNoEventsToday),
                  )
                : Column(
                    children: [
                      for (final entry in entries)
                        ScheduleEntryTile(
                          key: ValueKey(entry.id),
                          entry: entry,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
