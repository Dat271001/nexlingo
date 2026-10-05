import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/foundations/app_typography.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_module_card.dart';

final class RoadmapSummary extends StatelessWidget {
  const RoadmapSummary({required this.progress, super.key});
  final RoadmapProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l = context.l10n;
    final level = progress.cefrLevel?.trim();
    final percent = roadmapDisplayPercent(progress.percentCompleted);
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Column(
            key: const Key('roadmapSummaryIdentity'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (level != null && level.isNotEmpty) ...[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space3,
                      vertical: AppSpacing.space1,
                    ),
                    child: Text(
                      l.roadmapLevel(level),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space2),
              ],
              _SummaryText(
                text: l.roadmapTitle,
                style: AppTypography.sectionTitle(context),
              ),
            ],
          ),
        ),
        if (percent != null) ...[
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              key: const Key('roadmapSummaryProgress'),
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _SummaryText(
                  text: l.roadmapOverallProgress,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${percent.toStringAsFixed(percent == percent.roundToDouble() ? 0 : 1)}%',
                  key: const Key('roadmapOverallPercent'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Wrap first; fit only when an unbreakable word exceeds its summary column.
final class _SummaryText extends StatelessWidget {
  const _SummaryText({
    required this.text,
    required this.style,
    this.textAlign = TextAlign.start,
  });

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);
      final painter = TextPainter(
        text: TextSpan(text: text, style: effectiveStyle),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
      )..layout();
      final wordWidth = painter.minIntrinsicWidth;
      painter.dispose();
      final label = Text(text, style: style, textAlign: textAlign);
      if (wordWidth <= constraints.maxWidth) return label;
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: textAlign == TextAlign.end
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: SizedBox(width: wordWidth, child: label),
      );
    },
  );
}
