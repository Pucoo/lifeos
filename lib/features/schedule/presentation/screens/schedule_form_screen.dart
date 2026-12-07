import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_day.dart';
import '../../../../shared/formatting/weekday_names.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/schedule_entry.dart';
import '../../domain/entities/schedule_input.dart';
import '../providers/schedule_actions.dart';
import '../providers/schedule_providers.dart';
import '../widgets/schedule_formatting.dart';
import '../../../../shared/theme/app_spacing.dart';

/// Create (`/schedule/new`) or edit (`/schedule/:id/edit`) an event.
///
/// A removed (inactive) event is read-only: the edit route shows a message
/// instead of the form.
class ScheduleFormScreen extends ConsumerWidget {
  const ScheduleFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = entryId;
    if (id == null) return const _ScheduleForm(entry: null);

    final entry = ref.watch(scheduleEntryProvider(id));
    return entry.when(
      loading: () => const _Placeholder(child: LoadingView()),
      error: (error, _) => _Placeholder(
        child: error is NotFoundFailure
            ? EmptyView(
                icon: Icons.search_off,
                title: 'Event not found',
                message: error.message,
              )
            : ErrorView(
                error: error,
                onRetry: () => ref.invalidate(scheduleEntryProvider(id)),
              ),
      ),
      data: (entry) => entry.isActive
          ? _ScheduleForm(entry: entry)
          : _Placeholder(
              child: EmptyView(
                icon: Icons.event_busy_outlined,
                title: entry.title,
                message: 'This event was removed from your schedule.',
              ),
            ),
    );
  }
}

void _close(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.schedule);
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit event')),
      body: child,
    );
  }
}

class _ScheduleForm extends ConsumerStatefulWidget {
  const _ScheduleForm({required this.entry});

  /// The event being edited, or null when creating.
  final ScheduleEntry? entry;

  @override
  ConsumerState<_ScheduleForm> createState() => _ScheduleFormState();
}

class _ScheduleFormState extends ConsumerState<_ScheduleForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late ScheduleKind _kind;
  late int _weekday;
  late DateTime _date;
  late int _start;
  late int _end;
  int? _reminder;
  bool _saving = false;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    final today = localDateOnly(ref.read(clockProvider)());
    _title = TextEditingController(text: entry?.title);
    _description = TextEditingController(text: entry?.description);
    _kind = entry?.kind ?? ScheduleKind.recurring;
    _weekday = entry?.weekday ?? today.weekday;
    _date = entry?.date ?? today;
    _start = entry?.startMinuteOfDay ?? 9 * 60;
    _end = entry?.endMinuteOfDay ?? 10 * 60;
    _reminder = entry?.reminderOffsetMinutes;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  /// The inline error for the time range, or null when it is valid.
  String? get _timeError {
    try {
      validateScheduleTimes(_start, _end);
      return null;
    } on ValidationFailure catch (failure) {
      return failure.message;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: minuteToTimeOfDay(isStart ? _start : _end),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = timeOfDayToMinute(picked);
      } else {
        _end = timeOfDayToMinute(picked);
      }
    });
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
    if (!_formKey.currentState!.validate() || _timeError != null) {
      setState(() {});
      return;
    }
    final isRecurring = _kind == ScheduleKind.recurring;
    final input = ScheduleInput(
      title: _title.text,
      description: _description.text,
      kind: _kind,
      weekday: isRecurring ? _weekday : null,
      date: isRecurring ? null : _date,
      startMinuteOfDay: _start,
      endMinuteOfDay: _end,
      reminderOffsetMinutes: _reminder,
    );
    final actions = ref.read(scheduleActionsProvider.notifier);
    final entry = widget.entry;
    await _runAndClose(
      () =>
          entry == null ? actions.create(input) : actions.edit(entry.id, input),
    );
  }

  Future<void> _confirmRemove(ScheduleEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove event?'),
        content: const Text('It will no longer appear in your schedule.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runAndClose(
      () => ref.read(scheduleActionsProvider.notifier).deactivate(entry.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entry = widget.entry;
    final timeError = _timeError;
    final localizations = MaterialLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit event' : 'New event'),
        actions: [
          if (entry != null)
            IconButton(
              tooltip: 'Remove',
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : () => _confirmRemove(entry),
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
                  controller: _title,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: scheduleTitleMaxLength,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) {
                    try {
                      normalizeScheduleTitle(value ?? '');
                      return null;
                    } on ValidationFailure catch (failure) {
                      return failure.message;
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.s),
                TextFormField(
                  controller: _description,
                  minLines: 2,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: AppSpacing.m),
                SegmentedButton<ScheduleKind>(
                  segments: const [
                    ButtonSegment(
                      value: ScheduleKind.recurring,
                      icon: Icon(Icons.repeat),
                      label: Text('Weekly'),
                    ),
                    ButtonSegment(
                      value: ScheduleKind.oneTime,
                      icon: Icon(Icons.event),
                      label: Text('One-time'),
                    ),
                  ],
                  selected: {_kind},
                  onSelectionChanged: (selected) =>
                      setState(() => _kind = selected.single),
                ),
                const SizedBox(height: AppSpacing.m),
                if (_kind == ScheduleKind.recurring)
                  DropdownButtonFormField<int>(
                    initialValue: _weekday,
                    decoration: const InputDecoration(
                      labelText: 'Repeats every',
                    ),
                    items: [
                      for (var day = 1; day <= 7; day++)
                        DropdownMenuItem(
                          value: day,
                          child: Text(weekdayName(day)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _weekday = value);
                    },
                  )
                else
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event),
                    label: Text(localizations.formatFullDate(_date)),
                  ),
                const SizedBox(height: AppSpacing.m),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickTime(isStart: true),
                        icon: const Icon(Icons.schedule),
                        label: Text(
                          'Starts ${formatMinuteOfDay(context, _start)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickTime(isStart: false),
                        icon: const Icon(Icons.schedule),
                        label: Text('Ends ${formatMinuteOfDay(context, _end)}'),
                      ),
                    ),
                  ],
                ),
                if (timeError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s),
                    child: Text(
                      timeError,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.m),
                DropdownButtonFormField<int?>(
                  initialValue: _reminder,
                  decoration: const InputDecoration(labelText: 'Reminder'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Off')),
                    for (final offset in reminderOffsets)
                      DropdownMenuItem(
                        value: offset,
                        child: Text(
                          offset == 0
                              ? 'At the start'
                              : '$offset minutes before',
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _reminder = value),
                ),
                const SizedBox(height: AppSpacing.l),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
