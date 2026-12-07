import 'package:flutter/material.dart';

/// Asks the user to confirm removing a habit. Returns true to remove.
/// Removing keeps the habit's history.
Future<bool> confirmRemoveHabit(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Remove habit?'),
      content: const Text(
        'It will no longer appear in your habits. Its history is kept.',
      ),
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
  return confirmed == true;
}
