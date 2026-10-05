import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';

final class RecoverableErrorPanel extends StatelessWidget {
  const RecoverableErrorPanel({
    required this.title,
    required this.message,
    required this.onRetrySameRecording,
    required this.onRetake,
    this.onStartNewAssessment,
    super.key,
  });

  final String title;
  final String message;
  final VoidCallback onRetrySameRecording;
  final VoidCallback onRetake;
  final VoidCallback? onStartNewAssessment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final startNew = onStartNewAssessment;
    return AppErrorFeedback(
      title: title,
      message: message,
      onRetry: startNew ?? onRetrySameRecording,
      retryLabel: startNew == null
          ? l10n.retrySameRecording
          : l10n.startNewAssessment,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: <Widget>[
          if (startNew == null)
            FilledButton.icon(
              onPressed: onRetrySameRecording,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retrySameRecording),
            )
          else
            FilledButton.icon(
              onPressed: startNew,
              icon: const Icon(Icons.restart_alt),
              label: Text(l10n.startNewAssessment),
            ),
          OutlinedButton.icon(
            onPressed: onRetake,
            icon: const Icon(Icons.mic),
            label: Text(l10n.reRecord),
          ),
        ],
      ),
    );
  }
}
