import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures/failure.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../domain/repositories/backup_repository.dart';
import '../providers/backup_providers.dart';

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Export and restore, shown in Settings (requirements 1.2 and 1.3).
class BackupSection extends ConsumerWidget {
  const BackupSection({super.key});

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    var saved = false;
    final failure = await ref
        .read(backupActionsProvider.notifier)
        .export(onDone: (value) => saved = value);
    if (!context.mounted) return;
    if (failure != null) {
      _showMessage(context, failure.message);
    } else if (saved) {
      _showMessage(context, 'Backup saved.');
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final actions = ref.read(backupActionsProvider.notifier);
    RestoreCandidate? candidate;
    Failure? failure = await actions.pick(onPicked: (c) => candidate = c);
    if (!context.mounted) return;
    if (failure != null) {
      _showMessage(context, failure.message);
      return;
    }
    final picked = candidate;
    if (picked == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore this backup?'),
        content: const Text(
          'Your current data will be replaced by the backup. A copy of the '
          'current data is kept on the device first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    failure = await actions.restore(picked);
    if (!context.mounted) return;
    _showMessage(context, failure?.message ?? 'Backup restored.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(backupActionsProvider).isLoading;
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.save_alt),
          title: const Text('Export backup'),
          subtitle: const Text('Save a copy of all your data to a file.'),
          enabled: !busy,
          onTap: () => _export(context, ref),
        ),
        ListTile(
          leading: const Icon(Icons.restore),
          title: const Text('Restore backup'),
          subtitle: const Text('Replace your data with a backup file.'),
          enabled: !busy,
          onTap: () => _restore(context, ref),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.m),
          child: Text(
            'Backups stay where you save them. LifeOS does not upload them '
            'anywhere. Keep a recent copy outside the phone.',
          ),
        ),
      ],
    );
  }
}
