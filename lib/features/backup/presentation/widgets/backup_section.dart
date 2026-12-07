import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures/failure.dart';
import '../../../../l10n/failure_text.dart';
import '../../../../l10n/l10n.dart';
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
      _showMessage(context, context.failureMessage(failure));
    } else if (saved) {
      _showMessage(context, context.l10n.backupSaved);
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final actions = ref.read(backupActionsProvider.notifier);
    RestoreCandidate? candidate;
    Failure? failure = await actions.pick(onPicked: (c) => candidate = c);
    if (!context.mounted) return;
    if (failure != null) {
      _showMessage(context, context.failureMessage(failure));
      return;
    }
    final picked = candidate;
    if (picked == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.backupRestoreDialogTitle),
        content: Text(context.l10n.backupRestoreDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.backupRestoreConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    failure = await actions.restore(picked);
    if (!context.mounted) return;
    _showMessage(
      context,
      failure == null
          ? context.l10n.backupRestored
          : context.failureMessage(failure),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(backupActionsProvider).isLoading;
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.save_alt),
          title: Text(context.l10n.backupExportTitle),
          subtitle: Text(context.l10n.backupExportSubtitle),
          enabled: !busy,
          onTap: () => _export(context, ref),
        ),
        ListTile(
          leading: const Icon(Icons.restore),
          title: Text(context.l10n.backupRestoreTitle),
          subtitle: Text(context.l10n.backupRestoreSubtitle),
          enabled: !busy,
          onTap: () => _restore(context, ref),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          child: Text(context.l10n.backupPrivacyNote),
        ),
      ],
    );
  }
}
