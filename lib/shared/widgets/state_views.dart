import 'package:flutter/material.dart';

import '../../core/failures/failure.dart';
import '../../l10n/failure_text.dart';
import '../../l10n/l10n.dart';
import '../../shared/theme/app_spacing.dart';

/// The text shown to the user for [error]. A [Failure] carries its own
/// user-facing message. Anything else is unexpected and gets a generic
/// message; raw exception text is never shown (design.md section 9).
String userMessageFor(BuildContext context, Object error) => error is Failure
    ? context.failureMessage(error)
    : context.l10n.sharedUnexpectedError;

/// Shows [failure] in a snack bar.
void showFailureSnackBar(BuildContext context, Failure failure) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(context.failureMessage(failure))));
}

/// Centered progress indicator for loading states.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.l),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

/// Empty state with an icon, a title, an optional message and action.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = this.message;
    final action = this.action;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.outline),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.m),
              action,
            ],
          ],
        ),
      ),
    );
  }
}

/// Error state with the user message for [error] and a retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyView(
      icon: Icons.error_outline,
      title: userMessageFor(context, error),
      action: OutlinedButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: Text(context.l10n.commonRetry),
      ),
    );
  }
}
