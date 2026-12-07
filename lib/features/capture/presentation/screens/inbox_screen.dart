import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/failures/failure.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/capture.dart';
import '../providers/capture_providers.dart';

/// The Inbox (`/inbox`): unprocessed captures, plus the kept notes
/// (requirements 5.2, 5.3 and 5.5).
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  CaptureStatus _status = CaptureStatus.inbox;

  @override
  Widget build(BuildContext context) {
    final provider = capturesProvider(_status);
    final captures = ref.watch(provider);

    return Scaffold(
      appBar: AppBar(title: const Text('Inbox')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.capture),
        icon: const Icon(Icons.bolt_outlined),
        label: const Text('Capture'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s),
            child: SegmentedButton<CaptureStatus>(
              segments: const [
                ButtonSegment(
                  value: CaptureStatus.inbox,
                  icon: Icon(Icons.inbox_outlined),
                  label: Text('Inbox'),
                ),
                ButtonSegment(
                  value: CaptureStatus.note,
                  icon: Icon(Icons.sticky_note_2_outlined),
                  label: Text('Notes'),
                ),
              ],
              selected: {_status},
              onSelectionChanged: (selected) =>
                  setState(() => _status = selected.single),
            ),
          ),
          Expanded(
            child: captures.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                error: error,
                onRetry: () => ref.invalidate(provider),
              ),
              data: (captures) => captures.isEmpty
                  ? EmptyView(
                      icon: _status == CaptureStatus.inbox
                          ? Icons.inbox_outlined
                          : Icons.sticky_note_2_outlined,
                      title: _status == CaptureStatus.inbox
                          ? 'Inbox is empty'
                          : 'No notes',
                      message: _status == CaptureStatus.inbox
                          ? 'Captured items wait here until you process them.'
                          : 'Captures you keep as notes appear here.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.fabClearance,
                      ),
                      itemCount: captures.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) => CaptureTile(
                        key: ValueKey(captures[index].id),
                        capture: captures[index],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _CaptureAction { toTask, toNote, toInbox, delete }

/// One capture with its processing actions.
class CaptureTile extends ConsumerWidget {
  const CaptureTile({super.key, required this.capture});

  final Capture capture;

  Future<void> _handle(
    BuildContext context,
    WidgetRef ref,
    _CaptureAction action,
  ) async {
    final actions = ref.read(captureActionsProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    Failure? failure;
    switch (action) {
      case _CaptureAction.toTask:
        failure = await actions.convertToTask(
          capture.id,
          onCreated: (task) => messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: const Text('Task created'),
                action: SnackBarAction(
                  label: 'Edit',
                  onPressed: () => router.push(AppRoutes.editTask(task.id)),
                ),
              ),
            ),
        );
      case _CaptureAction.toNote:
        failure = await actions.setStatus(capture.id, CaptureStatus.note);
      case _CaptureAction.toInbox:
        failure = await actions.setStatus(capture.id, CaptureStatus.inbox);
      case _CaptureAction.delete:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete capture?'),
            content: const Text('This cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (confirmed != true) return;
        failure = await actions.delete(capture.id);
    }
    if (failure != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isInbox = capture.status == CaptureStatus.inbox;
    final date = MaterialLocalizations.of(
      context,
    ).formatMediumDate(capture.createdAt.toLocal());
    return ListTile(
      title: Text(capture.content),
      subtitle: Text(date),
      trailing: PopupMenuButton<_CaptureAction>(
        tooltip: 'Capture actions',
        onSelected: (action) => _handle(context, ref, action),
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: _CaptureAction.toTask,
            child: Text('Convert to task'),
          ),
          if (isInbox)
            const PopupMenuItem(
              value: _CaptureAction.toNote,
              child: Text('Keep as note'),
            )
          else
            const PopupMenuItem(
              value: _CaptureAction.toInbox,
              child: Text('Move to Inbox'),
            ),
          const PopupMenuItem(
            value: _CaptureAction.delete,
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }
}
