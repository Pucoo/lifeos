import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_date_range.dart';
import '../../../../core/time/local_day.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../../shared/widgets/week_header.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../providers/review_providers.dart';
import '../widgets/weekly_notes_card.dart';
import '../widgets/weekly_statistics_cards.dart';
import '../../../../shared/theme/app_spacing.dart';

/// The weekly review: tasks completed, habit completion and notes for one
/// week at a time (requirements 5.1 to 5.4).
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  /// The shown week's Monday. Null means the current week.
  DateTime? _weekStart;

  void _shiftWeek(DateTime current, int weeks) =>
      setState(() => _weekStart = addLocalDays(current, 7 * weeks));

  @override
  Widget build(BuildContext context) {
    final today = localDateOnly(ref.watch(clockProvider)());
    final currentWeek = localWeekStart(today);
    final weekStart = _weekStart ?? currentWeek;
    final statistics = ref.watch(weeklyStatisticsProvider(weekStart));
    final review = ref.watch(weeklyReviewProvider(weekStart));

    void retryStatistics() {
      ref.invalidate(completedTasksProvider(weekStart));
      ref.invalidate(habitsProvider);
      ref.invalidate(habitLogsProvider(LocalDateRange.week(weekStart)));
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.reviewTitle)),
      body: Column(
        children: [
          WeekHeader(
            weekStart: weekStart,
            isCurrentWeek: weekStart == currentWeek,
            onPrevious: () => _shiftWeek(weekStart, -1),
            onNext: () => _shiftWeek(weekStart, 1),
            onThisWeek: () => setState(() => _weekStart = null),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.m,
                AppSpacing.s,
                AppSpacing.m,
                AppSpacing.l,
              ),
              children: [
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.nights_stay_outlined),
                        title: Text(context.l10n.reviewDailyWrapUpTitle),
                        subtitle: Text(context.l10n.reviewDailyWrapUpSubtitle),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.wrapUp),
                      ),
                      ListTile(
                        leading: const Icon(Icons.update),
                        title: Text(context.l10n.reviewRollingTitle),
                        subtitle: Text(context.l10n.reviewRollingSubtitle),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.rollingReview),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                statistics.when(
                  loading: () => const LoadingView(),
                  error: (error, _) =>
                      ErrorView(error: error, onRetry: retryStatistics),
                  data: (statistics) => Column(
                    children: [
                      CompletedTasksCard(statistics: statistics),
                      const SizedBox(height: AppSpacing.m),
                      HabitStatisticsCard(statistics: statistics),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                review.when(
                  loading: () => const LoadingView(),
                  error: (error, _) => ErrorView(
                    error: error,
                    onRetry: () =>
                        ref.invalidate(weeklyReviewProvider(weekStart)),
                  ),
                  data: (review) => WeeklyNotesCard(
                    key: ValueKey(weekStart),
                    weekStart: weekStart,
                    initialNotes: review?.notes,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
