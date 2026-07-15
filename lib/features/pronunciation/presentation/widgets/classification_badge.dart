import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

/// Displays a classification badge with color-coded visual indicator
/// for pronunciation assessment results.
final class ClassificationBadge extends StatelessWidget {
  const ClassificationBadge({
    required this.classification,
    super.key,
  });

  final PronunciationClassification classification;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final badgeData = _getBadgeData(classification, l10n, colorScheme);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: badgeData.backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badgeData.icon,
            size: 16,
            color: badgeData.iconColor,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            badgeData.label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: badgeData.textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeData _getBadgeData(
    PronunciationClassification classification,
    AppLocalizations l10n,
    ColorScheme colorScheme,
  ) {
    switch (classification) {
      case PronunciationClassification.wrong:
        return _BadgeData(
          label: l10n.classificationWrong,
          icon: Icons.error_outline,
          backgroundColor: colorScheme.errorContainer,
          iconColor: colorScheme.error,
          textColor: colorScheme.onErrorContainer,
        );
      case PronunciationClassification.nearlyCorrect:
        return _BadgeData(
          label: l10n.classificationNearlyCorrect,
          icon: Icons.warning_amber_rounded,
          backgroundColor: const Color(0xFFFFF4E5), // Orange/yellow container
          iconColor: const Color(0xFFED6C02), // Orange icon
          textColor: const Color(0xFF663C00), // Dark orange text
        );
      case PronunciationClassification.correct:
        return _BadgeData(
          label: l10n.classificationCorrect,
          icon: Icons.check_circle_outline,
          backgroundColor: colorScheme.primaryContainer,
          iconColor: colorScheme.primary,
          textColor: colorScheme.onPrimaryContainer,
        );
    }
  }
}

class _BadgeData {
  const _BadgeData({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.textColor,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final Color textColor;
}
