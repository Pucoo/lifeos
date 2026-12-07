import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_day.dart';
import '../../../../l10n/l10n.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';
import '../../../schedule/presentation/widgets/schedule_formatting.dart';
import '../../domain/entities/now_next.dart';

/// "Now" or "Next" from today's schedule (requirement 4.2). Rebuilds every
/// minute so the block follows the clock. Loading and errors are shown by
/// the schedule section below, so this block stays quiet then.
class NowNextCard extends ConsumerStatefulWidget {
  const NowNextCard({super.key});

  @override
  ConsumerState<NowNextCard> createState() => _NowNextCardState();
}

class _NowNextCardState extends ConsumerState<NowNextCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    final entries = ref.watch(scheduleForDateProvider(localDateOnly(now)));
    final value = entries.valueOrNull;
    if (value == null) return const SizedBox.shrink();

    final nowNext = findNowOrNext(value, now);
    final theme = Theme.of(context);
    if (nowNext == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.nightlight_outlined),
          title: Text(context.l10n.todayNothingElse),
          subtitle: value.isEmpty ? null : Text(context.l10n.todayRestOfDay),
        ),
      );
    }
    final entry = nowNext.entry;
    final isNow = nowNext.kind == NowNextKind.now;
    final time =
        '${formatMinuteOfDay(context, entry.startMinuteOfDay)} - '
        '${formatMinuteOfDay(context, entry.endMinuteOfDay)}';
    return Card(
      child: ListTile(
        leading: Icon(
          isNow ? Icons.play_circle_outline : Icons.schedule,
          color: theme.colorScheme.primary,
        ),
        title: Text(
          isNow
              ? context.l10n.todayNowTitle(entry.title)
              : context.l10n.todayNextTitle(entry.title),
        ),
        subtitle: Text(time),
      ),
    );
  }
}
