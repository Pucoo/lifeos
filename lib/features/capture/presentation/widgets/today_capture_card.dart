import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../domain/entities/capture.dart';
import '../providers/capture_providers.dart';

/// The Quick Capture action on Today, with a link to the Inbox when it has
/// unprocessed items (requirement 4.4).
class TodayCaptureCard extends ConsumerWidget {
  const TodayCaptureCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inbox = ref.watch(capturesProvider(CaptureStatus.inbox));
    final count = inbox.valueOrNull?.length ?? 0;

    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.tonalIcon(
          onPressed: () => context.push(AppRoutes.capture),
          icon: const Icon(Icons.bolt_outlined),
          label: const Text('Quick capture'),
        ),
        if (count > 0)
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.inbox),
            icon: const Icon(Icons.inbox_outlined),
            label: Text(count == 1 ? '1 in Inbox' : '$count in Inbox'),
          ),
      ],
    );
  }
}
