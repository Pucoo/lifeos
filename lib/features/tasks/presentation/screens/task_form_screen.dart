import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_day.dart';
import '../../../../l10n/failure_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_input.dart';
import '../providers/task_actions.dart';
import '../providers/task_providers.dart';
import '../widgets/task_formatting.dart';
import '../../../../shared/theme/app_spacing.dart';

/// Create (`/tasks/new`) or edit (`/tasks/:id/edit`) a task.
///
/// Archived tasks are read-only: the edit route shows a restore action
/// instead of the form.
class TaskFormScreen extends ConsumerWidget {
  const TaskFormScreen({super.key, this.taskId});

  final String? taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = taskId;
    if (id == null) return const _TaskForm(task: null);

    final task = ref.watch(taskProvider(id));
    return task.when(
      loading: () => const _Placeholder(child: LoadingView()),
      error: (error, _) => _Placeholder(
        child: error is NotFoundFailure
            ? EmptyView(
                icon: Icons.search_off,
                title: context.l10n.tasksNotFoundTitle,
                message: context.failureMessage(error),
              )
            : ErrorView(
                error: error,
                onRetry: () => ref.invalidate(taskProvider(id)),
              ),
      ),
      data: (task) =>
          task.isArchived ? _ArchivedTask(task: task) : _TaskForm(task: task),
    );
  }
}

void _close(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.tasks);
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.tasksEditTask)),
      body: child,
    );
  }
}

class _ArchivedTask extends ConsumerWidget {
  const _ArchivedTask({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.tasksArchivedTask)),
      body: EmptyView(
        icon: Icons.archive_outlined,
        title: task.title,
        message: context.l10n.tasksArchivedMessage,
        action: FilledButton.icon(
          onPressed: () async {
            final failure = await ref
                .read(taskActionsProvider.notifier)
                .restore(task.id);
            if (!context.mounted) return;
            if (failure == null) {
              ref.invalidate(taskProvider(task.id));
            } else {
              showFailureSnackBar(context, failure);
            }
          },
          icon: const Icon(Icons.unarchive_outlined),
          label: Text(context.l10n.tasksActionRestore),
        ),
      ),
    );
  }
}

class _TaskForm extends ConsumerStatefulWidget {
  const _TaskForm({required this.task});

  /// The task being edited, or null when creating.
  final Task? task;

  @override
  ConsumerState<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends ConsumerState<_TaskForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _area;
  late TaskPriority _priority;
  DateTime? _dueDate;
  bool _saving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    final area = task?.area;
    _title = TextEditingController(text: task?.title);
    _description = TextEditingController(text: task?.description);
    _area = TextEditingController(
      text: area == null ? '' : formatTaskArea(area),
    )..addListener(() => setState(() {}));
    _priority = task?.priority ?? TaskPriority.medium;
    _dueDate = task?.dueDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _area.dispose();
    super.dispose();
  }

  /// Runs a domain normalizer as a form validator.
  String? _validate(void Function() normalize) {
    try {
      normalize();
      return null;
    } on ValidationFailure catch (failure) {
      return context.failureMessage(failure);
    }
  }

  Future<void> _pickDueDate() async {
    final today = localDateOnly(ref.read(clockProvider)());
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _runAndClose(Future<Failure?> Function() action) async {
    setState(() => _saving = true);
    try {
      final failure = await action();
      if (!mounted) return;
      if (failure == null) {
        _close(context);
      } else {
        showFailureSnackBar(context, failure);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final input = TaskInput(
      title: _title.text,
      description: _description.text,
      priority: _priority,
      area: _area.text,
      dueDate: _dueDate,
    );
    final actions = ref.read(taskActionsProvider.notifier);
    final task = widget.task;
    await _runAndClose(
      () => task == null ? actions.create(input) : actions.edit(task.id, input),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final suggestions =
        ref.watch(areaSuggestionsProvider).valueOrNull ?? suggestedTaskAreas;
    final currentArea = _area.text.trim().toLowerCase();
    final dueDate = _dueDate;
    final task = widget.task;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? context.l10n.tasksEditTask : context.l10n.tasksNewTask,
        ),
        actions: [
          if (task != null)
            IconButton(
              tooltip: context.l10n.tasksActionArchive,
              icon: const Icon(Icons.archive_outlined),
              onPressed: _saving
                  ? null
                  : () => _runAndClose(
                      () => ref
                          .read(taskActionsProvider.notifier)
                          .archive(task.id),
                    ),
            ),
        ],
      ),
      body: SafeArea(
        // A non-lazy scroll view: every field stays built, so
        // Form.validate() checks all of them even when scrolled away.
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _title,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: taskTitleMaxLength,
                  decoration: InputDecoration(
                    labelText: context.l10n.tasksFieldTitle,
                  ),
                  validator: (value) =>
                      _validate(() => normalizeTaskTitle(value ?? '')),
                ),
                const SizedBox(height: AppSpacing.s),
                TextFormField(
                  controller: _description,
                  minLines: 2,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: context.l10n.tasksFieldDescription,
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  context.l10n.tasksFieldPriority,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.s),
                SegmentedButton<TaskPriority>(
                  segments: [
                    for (final priority in TaskPriority.values)
                      ButtonSegment(
                        value: priority,
                        label: Text(priority.text(context.l10n)),
                      ),
                  ],
                  selected: {_priority},
                  onSelectionChanged: (selected) =>
                      setState(() => _priority = selected.single),
                ),
                const SizedBox(height: AppSpacing.m),
                TextFormField(
                  controller: _area,
                  maxLength: taskAreaMaxLength,
                  decoration: InputDecoration(
                    labelText: context.l10n.tasksFieldArea,
                    helperText: context.l10n.tasksFieldAreaHelper,
                  ),
                  validator: (value) =>
                      _validate(() => normalizeTaskArea(value)),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final area in suggestions)
                      ChoiceChip(
                        label: Text(formatTaskArea(area)),
                        selected: currentArea == area,
                        onSelected: (selected) =>
                            _area.text = selected ? formatTaskArea(area) : '',
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  context.l10n.tasksFieldDueDate,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.s),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDueDate,
                        icon: const Icon(Icons.event),
                        label: Text(
                          dueDate == null
                              ? context.l10n.tasksNoDueDate
                              : formatTaskDate(
                                  context,
                                  dueDate,
                                  ref.watch(clockProvider)(),
                                ),
                        ),
                      ),
                    ),
                    if (dueDate != null)
                      IconButton(
                        tooltip: context.l10n.tasksClearDueDate,
                        onPressed: () => setState(() => _dueDate = null),
                        icon: const Icon(Icons.clear),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.l),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(context.l10n.commonSave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
