import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../providers/task_providers.dart';

/// A calm one-line note on Today about open tasks from earlier days, with
/// a link to the Tasks screen (requirement 4.3). Hidden when there are none
/// or while loading; load errors are shown by the task sections.
class TodayOverdueNotice extends ConsumerWidget {
  const TodayOverdueNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(overdueTasksProvider).valueOrNull?.length ?? 0;
    if (count == 0) return const SizedBox.shrink();
    final card = Card(
      child: ListTile(
        leading: const Icon(Icons.history),
        title: Text(context.l10n.tasksOverdueNoticeTitle(count)),
        subtitle: Text(context.l10n.tasksOverdueNoticeSubtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.tasks),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: card,
    );
  }
}
