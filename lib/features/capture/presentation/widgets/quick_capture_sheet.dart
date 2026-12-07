import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures/failure.dart';
import '../../../../l10n/failure_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../domain/entities/capture_rules.dart';
import '../providers/capture_providers.dart';

/// Quick Capture (`/capture`, shown as a bottom sheet): one text field and
/// Save (requirement 5.1). After saving it closes and says "Saved to
/// Inbox".
class QuickCaptureSheet extends ConsumerStatefulWidget {
  const QuickCaptureSheet({super.key});

  @override
  ConsumerState<QuickCaptureSheet> createState() => _QuickCaptureSheetState();
}

class _QuickCaptureSheetState extends ConsumerState<QuickCaptureSheet> {
  final _controller = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      normalizeCaptureContent(_controller.text);
    } on ValidationFailure catch (failure) {
      setState(() => _error = context.failureMessage(failure));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final failure = await ref
        .read(captureActionsProvider.notifier)
        .create(_controller.text);
    if (!mounted) return;
    if (failure == null) {
      navigator.pop(true);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.captureSavedToInbox)));
    } else {
      setState(() {
        _saving = false;
        _error = context.failureMessage(failure);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.m,
        0,
        AppSpacing.m,
        AppSpacing.m + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.captureQuickTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.s),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 1,
            maxLines: 6,
            maxLength: captureMaxLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: context.l10n.captureHint,
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: AppSpacing.s),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(context.l10n.commonSave),
          ),
        ],
      ),
    );
  }
}
