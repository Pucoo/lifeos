import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/state_views.dart';
import '../providers/review_actions.dart';
import '../../../../shared/theme/app_spacing.dart';

/// The notes of one week, with an explicit Save button (requirement 5.3).
///
/// [initialNotes] only fills the field once. Create the card with a key per
/// week, so changing the week shows that week's notes.
class WeeklyNotesCard extends ConsumerStatefulWidget {
  const WeeklyNotesCard({
    super.key,
    required this.weekStart,
    required this.initialNotes,
  });

  final DateTime weekStart;
  final String? initialNotes;

  @override
  ConsumerState<WeeklyNotesCard> createState() => _WeeklyNotesCardState();
}

class _WeeklyNotesCardState extends ConsumerState<WeeklyNotesCard> {
  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNotes);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final failure = await ref
          .read(reviewActionsProvider.notifier)
          .saveNotes(widget.weekStart, _controller.text);
      if (!mounted) return;
      if (failure == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Notes saved.')));
      } else {
        showFailureSnackBar(context, failure);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Notes', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.s),
            TextField(
              controller: _controller,
              minLines: 4,
              maxLines: 10,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'How did the week go?',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('Save notes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
