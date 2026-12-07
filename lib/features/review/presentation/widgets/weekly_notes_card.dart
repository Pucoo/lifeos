import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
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
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.reviewNotesSaved)),
          );
      } else {
        showFailureSnackBar(context, failure);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.reviewNotesTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.s),
            TextField(
              controller: _controller,
              minLines: 4,
              maxLines: 10,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.reviewNotesLabel,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(l10n.reviewNotesSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
