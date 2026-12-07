import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_day.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../capture/domain/entities/capture.dart';
import '../../../capture/presentation/providers/capture_providers.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/providers/task_actions.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../domain/entities/daily_note.dart';
import '../providers/daily_providers.dart';
import '../widgets/review_section_card.dart';

/// The Daily Wrap-up (`/wrap-up`, 1.0 spec section 6): what got done, what
/// is still open, the Inbox, a short note and tomorrow's priorities.
/// Nothing is mandatory. The note is saved while typing and on leave.
class DailyWrapUpScreen extends ConsumerStatefulWidget {
  const DailyWrapUpScreen({super.key});

  @override
  ConsumerState<DailyWrapUpScreen> createState() => _DailyWrapUpScreenState();
}

class _DailyWrapUpScreenState extends ConsumerState<DailyWrapUpScreen> {
  final _note = TextEditingController();
  late final DateTime _today;
  late final DateTime _tomorrow;
  Timer? _debounce;
  bool _noteLoaded = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _today = localDateOnly(ref.read(clockProvider)());
    _tomorrow = addLocalDays(_today, 1);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _note.dispose();
    super.dispose();
  }

  void _onNoteChanged(String _) {
    _dirty = true;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 1), _saveNote);
  }

  /// Saves the note if it changed. Errors are shown in a snack bar.
  Future<void> _saveNote() async {
    _debounce?.cancel();
    if (!_dirty) return;
    _dirty = false;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failure = await ref
        .read(dailyReviewActionsProvider.notifier)
        .saveNote(_today, _note.text);
    if (failure != null) {
      _dirty = true;
      messenger?.showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  Future<void> _moveToTomorrow(Task task) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = await ref
        .read(taskActionsProvider.notifier)
        .reschedule(task.id, _tomorrow);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(failure?.message ?? 'Moved to tomorrow')),
      );
  }

  Future<void> _togglePriority(List<String> current, String taskId) async {
    final messenger = ScaffoldMessenger.of(context);
    final next = [...current];
    if (!next.remove(taskId)) {
      if (next.length >= maxDailyPriorities) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Pick up to $maxDailyPriorities priorities.'),
            ),
          );
        return;
      }
      next.add(taskId);
    }
    final failure = await ref
        .read(dailyReviewActionsProvider.notifier)
        .setPriorities(_tomorrow, next);
    if (failure != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final note = ref.watch(dailyNoteProvider(_today));
    if (!_noteLoaded && note.hasValue) {
      _noteLoaded = true;
      _note.text = note.requireValue?.note ?? '';
    }

    return PopScope(
      onPopInvokedWithResult: (_, _) => _saveNote(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Daily wrap-up')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.m,
            AppSpacing.s,
            AppSpacing.m,
            AppSpacing.l,
          ),
          children: [
            Text(
              'A few minutes to close the day. Skip anything you like.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.m),
            _DoneToday(today: _today),
            const SizedBox(height: AppSpacing.m),
            _StillOpen(today: _today, onMove: _moveToTomorrow),
            const SizedBox(height: AppSpacing.m),
            const _InboxSummary(),
            const SizedBox(height: AppSpacing.m),
            ReviewSectionCard(
              title: 'A note about today',
              child: note.hasError
                  ? ErrorView(
                      error: note.error!,
                      onRetry: () => ref.invalidate(dailyNoteProvider(_today)),
                    )
                  : TextField(
                      controller: _note,
                      enabled: _noteLoaded,
                      minLines: 2,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Optional',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: _onNoteChanged,
                    ),
            ),
            const SizedBox(height: AppSpacing.m),
            _TomorrowPriorities(tomorrow: _tomorrow, onToggle: _togglePriority),
            const SizedBox(height: AppSpacing.m),
            FilledButton(
              onPressed: () async {
                await _saveNote();
                if (context.mounted) context.pop();
              },
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoneToday extends ConsumerWidget {
  const _DoneToday({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = tasksCompletedOnProvider(today);
    final done = ref.watch(provider);
    return ReviewSectionCard(
      title: 'Done today',
      child: done.when(
        loading: () => const LoadingView(),
        error: (error, _) =>
            ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
        data: (tasks) => tasks.isEmpty
            ? const Text('Nothing marked done today. That is fine.')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final task in tasks)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(task.title),
                    ),
                ],
              ),
      ),
    );
  }
}

class _StillOpen extends ConsumerWidget {
  const _StillOpen({required this.today, required this.onMove});

  final DateTime today;
  final void Function(Task task) onMove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = tasksProvider(null);
    final tasks = ref.watch(provider);
    final localizations = MaterialLocalizations.of(context);
    return ReviewSectionCard(
      title: 'Still open',
      child: tasks.when(
        loading: () => const LoadingView(),
        error: (error, _) =>
            ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
        data: (tasks) {
          final open = tasks
              .where(
                (t) =>
                    (t.status == TaskStatus.todo ||
                        t.status == TaskStatus.inProgress) &&
                    t.dueDate != null &&
                    !t.dueDate!.isAfter(today),
              )
              .toList();
          if (open.isEmpty) {
            return const Text('Nothing due today is left open.');
          }
          return Column(
            children: [
              for (final task in open)
                ListTile(
                  key: ValueKey('open-${task.id}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(task.title),
                  subtitle: Text(
                    task.dueDate == today
                        ? 'Due today'
                        : 'Due ${localizations.formatMediumDate(task.dueDate!)}',
                  ),
                  trailing: TextButton(
                    onPressed: () => onMove(task),
                    child: const Text('Tomorrow'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _InboxSummary extends ConsumerWidget {
  const _InboxSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count =
        ref.watch(capturesProvider(CaptureStatus.inbox)).valueOrNull?.length ??
        0;
    return ReviewSectionCard(
      title: 'Inbox',
      child: Row(
        children: [
          Expanded(
            child: Text(
              count == 0
                  ? 'Nothing waiting in the Inbox.'
                  : count == 1
                  ? '1 capture is waiting.'
                  : '$count captures are waiting.',
            ),
          ),
          if (count > 0)
            TextButton(
              onPressed: () => context.push(AppRoutes.inbox),
              child: const Text('Open Inbox'),
            ),
        ],
      ),
    );
  }
}

class _TomorrowPriorities extends ConsumerWidget {
  const _TomorrowPriorities({required this.tomorrow, required this.onToggle});

  final DateTime tomorrow;
  final void Function(List<String> current, String taskId) onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(priorityTaskIdsProvider(tomorrow));
    final tasks = ref.watch(tasksProvider(null));
    return ReviewSectionCard(
      title: "Tomorrow's priorities",
      subtitle: 'Pick up to $maxDailyPriorities. They show first on Today.',
      child: _content(ref, ids, tasks),
    );
  }

  Widget _content(
    WidgetRef ref,
    AsyncValue<List<String>> ids,
    AsyncValue<List<Task>> tasks,
  ) {
    final error = ids.error ?? tasks.error;
    if (error != null) {
      return ErrorView(
        error: error,
        onRetry: () {
          ref.invalidate(priorityTaskIdsProvider(tomorrow));
          ref.invalidate(tasksProvider(null));
        },
      );
    }
    if (!ids.hasValue || !tasks.hasValue) return const LoadingView();
    final selected = ids.requireValue;
    final open = tasks.requireValue
        .where(
          (t) =>
              t.status == TaskStatus.todo || t.status == TaskStatus.inProgress,
        )
        .toList();
    if (open.isEmpty) return const Text('No open tasks to pick from.');
    return Column(
      children: [
        for (final task in open)
          CheckboxListTile(
            key: ValueKey('priority-${task.id}'),
            contentPadding: EdgeInsets.zero,
            value: selected.contains(task.id),
            title: Text(task.title),
            onChanged: (_) => onToggle(selected, task.id),
          ),
      ],
    );
  }
}
