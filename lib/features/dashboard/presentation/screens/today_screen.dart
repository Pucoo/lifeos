import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../capture/presentation/widgets/today_capture_card.dart';
import '../../../habits/presentation/widgets/today_habits_section.dart';
import '../../../review/presentation/widgets/today_priorities_section.dart';
import '../../../schedule/presentation/widgets/today_schedule_section.dart';
import '../../../tasks/presentation/widgets/today_overdue_notice.dart';
import '../../../tasks/presentation/widgets/today_tasks_section.dart';
import '../widgets/now_next_card.dart';
import '../widgets/today_progress_card.dart';

/// The Today dashboard (requirements 1.1 to 1.7, 1.0 spec section 4): an
/// overview (date, progress) followed by the next actions (now / next,
/// quick capture, priorities, schedule, tasks and habits).
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.todayTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.todayInboxTooltip,
            icon: const Icon(Icons.inbox_outlined),
            onPressed: () => context.push(AppRoutes.inbox),
          ),
          IconButton(
            tooltip: context.l10n.todaySettingsTooltip,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          Text(
            MaterialLocalizations.of(context).formatFullDate(now),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.m),
          const TodayProgressCard(),
          const SizedBox(height: AppSpacing.m),
          const NowNextCard(),
          const SizedBox(height: AppSpacing.s),
          const TodayCaptureCard(),
          const SizedBox(height: AppSpacing.m),
          const TodayOverdueNotice(),
          const TodayPrioritiesSection(),
          const TodayScheduleSection(),
          const SizedBox(height: AppSpacing.m),
          const TodayTasksSection(),
          const SizedBox(height: AppSpacing.m),
          const TodayHabitsSection(),
        ],
      ),
    );
  }
}
