import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/failures/failure.dart';
import '../../../../l10n/failure_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/formatting/weekday_names.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_input.dart';
import '../providers/habit_actions.dart';
import '../providers/habit_providers.dart';
import '../widgets/habit_dialogs.dart';
import '../widgets/habit_formatting.dart';
import '../../../../shared/theme/app_spacing.dart';

const _allWeekdays = {1, 2, 3, 4, 5, 6, 7};

/// Create (`/habits/new`) or edit (`/habits/:id/edit`) a habit.
///
/// A removed (inactive) habit is read-only: the edit route shows a message
/// instead of the form.
class HabitFormScreen extends ConsumerWidget {
  const HabitFormScreen({super.key, this.habitId});

  final String? habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = habitId;
    if (id == null) return const _HabitForm(habit: null);

    final habit = ref.watch(habitProvider(id));
    return habit.when(
      loading: () => const _Placeholder(child: LoadingView()),
      error: (error, _) => _Placeholder(
        child: error is NotFoundFailure
            ? EmptyView(
                icon: Icons.search_off,
                title: context.l10n.habitsNotFoundTitle,
                message: context.failureMessage(error),
              )
            : ErrorView(
                error: error,
                onRetry: () => ref.invalidate(habitProvider(id)),
              ),
      ),
      data: (habit) => habit.isActive
          ? _HabitForm(habit: habit)
          : _Placeholder(
              child: EmptyView(
                icon: Icons.self_improvement,
                title: habit.name,
                message: context.l10n.habitsRemovedMessage,
              ),
            ),
    );
  }
}

void _close(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.habits);
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.habitsEditHabit)),
      body: child,
    );
  }
}

class _HabitForm extends ConsumerStatefulWidget {
  const _HabitForm({required this.habit});

  /// The habit being edited, or null when creating.
  final Habit? habit;

  @override
  ConsumerState<_HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends ConsumerState<_HabitForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late Set<int> _weekdays;
  bool _saving = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _name = TextEditingController(text: habit?.name);
    _description = TextEditingController(text: habit?.description);
    _weekdays = {...?habit?.weekdays};
    if (habit == null) _weekdays = {..._allWeekdays};
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  /// The inline error for the weekdays, or null when they are valid.
  String? get _weekdaysError {
    try {
      normalizeHabitWeekdays(_weekdays);
      return null;
    } on ValidationFailure catch (failure) {
      return context.failureMessage(failure);
    }
  }

  /// Runs [action]. On success, goes back, or to [destination] when given.
  Future<void> _runAndClose(
    Future<Failure?> Function() action, {
    String? destination,
  }) async {
    setState(() => _saving = true);
    try {
      final failure = await action();
      if (!mounted) return;
      if (failure == null) {
        destination == null ? _close(context) : context.go(destination);
      } else {
        showFailureSnackBar(context, failure);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _weekdaysError != null) {
      setState(() {});
      return;
    }
    final input = HabitInput(
      name: _name.text,
      description: _description.text,
      weekdays: _weekdays,
    );
    final actions = ref.read(habitActionsProvider.notifier);
    final habit = widget.habit;
    await _runAndClose(
      () =>
          habit == null ? actions.create(input) : actions.edit(habit.id, input),
    );
  }

  Future<void> _remove(Habit habit) async {
    if (!await confirmRemoveHabit(context) || !mounted) return;
    // The habit is gone, so go to the list instead of back to its detail.
    await _runAndClose(
      () => ref.read(habitActionsProvider.notifier).deactivate(habit.id),
      destination: AppRoutes.habits,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habit = widget.habit;
    final weekdaysError = _weekdaysError;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? context.l10n.habitsEditHabit
              : context.l10n.habitsNewHabit,
        ),
        actions: [
          if (habit != null)
            IconButton(
              tooltip: context.l10n.habitsRemove,
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : () => _remove(habit),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _name,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: habitNameMaxLength,
                  decoration: InputDecoration(
                    labelText: context.l10n.habitsFieldName,
                  ),
                  validator: (value) {
                    try {
                      normalizeHabitName(value ?? '');
                      return null;
                    } on ValidationFailure catch (failure) {
                      return context.failureMessage(failure);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.s),
                TextFormField(
                  controller: _description,
                  minLines: 2,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: context.l10n.habitsFieldDescription,
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  context.l10n.habitsRepeatsOn,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.s),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (var day = 1; day <= 7; day++)
                      FilterChip(
                        label: Text(weekdayName(day, context.localeName)),
                        selected: _weekdays.contains(day),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _weekdays = {..._weekdays, day};
                          } else {
                            _weekdays = {..._weekdays}..remove(day);
                          }
                        }),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s),
                  child: weekdaysError == null
                      ? Text(
                          formatHabitWeekdays(context, _weekdays),
                          style: theme.textTheme.bodySmall,
                        )
                      : Text(
                          weekdaysError,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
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
