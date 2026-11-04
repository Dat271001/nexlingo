import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_assessment_presentation.dart';

final class IpaScoreColorChip extends StatelessWidget {
  const IpaScoreColorChip({required this.color, super.key});

  final String? color;

  @override
  Widget build(BuildContext context) {
    final normalized = color?.trim();
    if (normalized == null || normalized.isEmpty) {
      return const SizedBox.shrink();
    }
    final swatch = ipaAssessmentColor(context, color: normalized);
    return Tooltip(
      message: normalized,
      child: DecoratedBox(
        key: Key('ipaScoreColorChip-$normalized'),
        decoration: BoxDecoration(
          color: swatch.withValues(alpha: 0.12),
          border: Border.all(color: swatch.withValues(alpha: 0.70)),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space2,
            vertical: AppSpacing.space1,
          ),
          child: Icon(Icons.circle, color: swatch, size: 12),
        ),
      ),
    );
  }
}
