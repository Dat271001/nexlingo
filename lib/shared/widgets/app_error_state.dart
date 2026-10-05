import 'package:flutter/material.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';

final class AppErrorState extends StatelessWidget {
  const AppErrorState({
    required this.title,
    required this.message,
    this.details,
    this.onRetry,
    this.retryLabel = 'Retry',
    this.retryButtonKey,
    super.key,
  });

  final String title;
  final String message;
  final String? details;
  final VoidCallback? onRetry;
  final String retryLabel;
  final Key? retryButtonKey;

  @override
  Widget build(BuildContext context) {
    final onRetry = this.onRetry;
    return AppErrorFeedback(
      title: title,
      message: message,
      retryLabel: retryLabel,
      onRetry: onRetry,
      child: onRetry == null
          ? const SizedBox.shrink()
          : Center(
              child: TextButton.icon(
                key: retryButtonKey,
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(retryLabel),
              ),
            ),
    );
  }
}
