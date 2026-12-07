import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock_provider.dart';
import '../../../habits/presentation/widgets/today_habits_section.dart';
import '../../../schedule/presentation/widgets/today_schedule_section.dart';
import '../../../tasks/presentation/widgets/today_tasks_section.dart';
import '../widgets/today_progress_card.dart';

/// The Today dashboard: date, progress, today's schedule, tasks due today
/// and habits scheduled today (requirements 1.1 to 1.7).
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            MaterialLocalizations.of(context).formatFullDate(now),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          const TodayProgressCard(),
          const SizedBox(height: 16),
          const TodayScheduleSection(),
          const SizedBox(height: 16),
          const TodayTasksSection(),
          const SizedBox(height: 16),
          const TodayHabitsSection(),
        ],
      ),
    );
  }
}
