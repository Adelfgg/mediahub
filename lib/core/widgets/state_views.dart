import 'package:flutter/material.dart';

import '../errors/app_exception.dart';
import '../utils/context_ext.dart';
import 'empty_state.dart';

/// Error view with a retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.error_outline_rounded,
      title: context.l10n.errorTitle,
      message: AppException.from(error).message,
      actionLabel: onRetry == null ? null : context.l10n.retry,
      onAction: onRetry,
    );
  }
}

/// Centered progress indicator with an optional label.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator.adaptive(),
          if (label != null) ...[
            const SizedBox(height: 16),
            Text(label!, style: context.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
