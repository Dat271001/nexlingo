import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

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
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Icon(
              Icons.cloud_off_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.recoverableAssessmentError,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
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
          ],
        ),
      ),
    );
  }
}
