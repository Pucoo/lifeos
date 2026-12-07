import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';

/// Asks the user to confirm removing a habit. Returns true to remove.
/// Removing keeps the habit's history.
Future<bool> confirmRemoveHabit(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.habitsRemoveDialogTitle),
      content: Text(context.l10n.habitsRemoveDialogMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.l10n.habitsRemove),
        ),
      ],
    ),
  );
  return confirmed == true;
}
