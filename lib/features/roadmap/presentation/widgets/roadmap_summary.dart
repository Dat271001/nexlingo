import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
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
    final dark = theme.brightness == Brightness.dark;
    final base = colors.primaryContainer;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xLarge),
      child: ColoredBox(
        color: base,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AspectRatio(
                aspectRatio: 3,
                child: Image.asset(
                  'assets/images/roadmap_mountains.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                  cacheWidth: 1400,
                  excludeFromSemantics: true,
                  color: dark ? base.withValues(alpha: .65) : null,
                  colorBlendMode: dark ? BlendMode.srcATop : null,
                  errorBuilder: (_, _, _) => const SizedBox.expand(),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      base,
                      base.withValues(alpha: largeText ? .9 : 0),
                    ],
                    stops: const [.35, .8],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [base.withValues(alpha: 0), base],
                    stops: const [.6, .85],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: MediaQuery.textScalerOf(context).scale(14) > 18
                        ? 1
                        : .64,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (level != null && level.isNotEmpty)
                          Text(
                            l.roadmapLevel(level),
                            style: theme.textTheme.titleLarge,
                          ),
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          l.roadmapLevelDescription,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (percent != null) ...[
                    const SizedBox(height: AppSpacing.space5),
                    Row(
                      key: const Key('roadmapSummaryProgress'),
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: percent / 100,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            semanticsLabel: l.roadmapOverallProgress,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space3),
                        Text(
                          '${percent.toStringAsFixed(percent == percent.roundToDouble() ? 0 : 1)}%',
                          key: const Key('roadmapOverallPercent'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
