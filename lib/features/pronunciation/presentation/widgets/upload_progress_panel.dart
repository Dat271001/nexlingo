import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class UploadProgressPanel extends StatelessWidget {
  const UploadProgressPanel({
    required this.progress,
    required this.canCancel,
    required this.onCancel,
    super.key,
  });

  final double progress;
  final bool canCancel;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = progress.clamp(0.0, 1.0).toDouble();
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.uploading,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            LinearProgressIndicator(value: value),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${(value * 100).toStringAsFixed(0)}%',
              textAlign: TextAlign.end,
            ),
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: canCancel ? onCancel : null,
                icon: const Icon(Icons.close),
                label: Text(l10n.cancelUpload),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
