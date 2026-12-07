import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/motion/motion_widgets.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';

import 'roadmap_module_card.dart' show roadmapDisplayPercent;

final class RoadmapSummary extends StatelessWidget {
  const RoadmapSummary({
    required this.progress,
    this.compact = false,
    super.key,
  });
  final RoadmapProgress progress;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final level =
        progress.currentCefrLevel?.trim() ?? progress.cefrLevel?.trim();
    final target = progress.targetCefrLevel?.trim();
    final percent = roadmapDisplayPercent(progress.percentCompleted);
    final levels = [
      if (level?.isNotEmpty == true) (level!, false),
      if (target?.isNotEmpty == true) (target!, true),
    ];
    final completed = progress.completedModules, total = progress.totalModules;
    final hasCounts = completed != null && total != null;
    if (levels.isEmpty && percent == null && !hasCounts) {
      return const SizedBox.shrink();
    }
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
    final title = Text(
      context.l10n.roadmapYourGoal,
      style: (compact ? theme.textTheme.bodySmall : theme.textTheme.bodyMedium)
          ?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.onSurfaceVariant,
          ),
    );
    final badges = Wrap(
      spacing: AppSpacing.space2,
      runSpacing: AppSpacing.space2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < levels.length; i++) ...[
          if (i > 0)
            ExcludeSemantics(
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
            ),
          DecoratedBox(
            key: ValueKey(
              levels[i].$2 ? 'roadmapTargetLevel' : 'roadmapCurrentLevel',
            ),
            decoration: BoxDecoration(
              color: levels[i].$2
                  ? Color.alphaBlend(
                      colors.primary.withValues(alpha: .22),
                      colors.surface,
                    )
                  : colors.surface,
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                levels[i].$1,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: compact ? 20 : 22,
                  fontWeight: FontWeight.w700,
                  color: levels[i].$2 ? colors.primary : colors.onSurface,
                ),
              ),
            ),
          ),
        ],
      ],
    );
    final footerStyle = theme.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: colors.onSurfaceVariant,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final inlineHeading = compact && constraints.maxWidth >= 480;
        final separateHeading = largeText && !inlineHeading;
        return Material(
          key: const Key('roadmapSummaryCard'),
          color: Color.alphaBlend(
            colors.primary.withValues(alpha: .06),
            colors.surface,
          ),
          elevation: 1,
          shadowColor: colors.primary.withValues(alpha: .12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.large),
            side: BorderSide(color: colors.primary.withValues(alpha: .08)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? AppSpacing.space2 : AppSpacing.space4,
              vertical: compact ? AppSpacing.space2 : AppSpacing.space3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (separateHeading) ...[
                  title,
                  const SizedBox(height: AppSpacing.space2),
                ],
                Row(
                  children: [
                    Expanded(
                      child: inlineHeading
                          ? Wrap(
                              key: const Key('roadmapSummaryValues'),
                              spacing: AppSpacing.space4,
                              runSpacing: AppSpacing.space2,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [title, if (levels.isNotEmpty) badges],
                            )
                          : Column(
                              key: const Key('roadmapSummaryValues'),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!separateHeading) ...[
                                  title,
                                  const SizedBox(height: AppSpacing.space2),
                                ],
                                if (levels.isNotEmpty) badges,
                              ],
                            ),
                    ),
                    if (!(compact && largeText)) ...[
                      const SizedBox(width: AppSpacing.space2),
                      ExcludeSemantics(
                        child: ShaderMask(
                          blendMode: BlendMode.dstIn,
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black,
                              Colors.black,
                              Colors.transparent,
                            ],
                            stops: [0, .2, .85, 1],
                          ).createShader(bounds),
                          child: ShaderMask(
                            blendMode: BlendMode.dstIn,
                            shaderCallback: (bounds) => const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black,
                                Colors.black,
                                Colors.transparent,
                              ],
                              stops: [0, .1, .7, 1],
                            ).createShader(bounds),
                            child: Image.asset(
                              'assets/images/roadmap_mountains.png',
                              key: const Key('roadmapSummaryArtwork'),
                              width: largeText ? 56 : 128,
                              height: largeText ? 56 : 76,
                              fit: BoxFit.cover,
                              alignment: Alignment.centerRight,
                              cacheWidth:
                                  (336 * MediaQuery.devicePixelRatioOf(context))
                                      .ceil(),
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (percent != null) ...[
                  const SizedBox(height: AppSpacing.space2),
                  Semantics(
                    label: context.l10n.roadmapOverallProgress,
                    child: MotionProgress(
                      value: percent / 100,
                      builder: (context, value) => LinearProgressIndicator(
                        value: value,
                        semanticsValue: NumberFormat.percentPattern(
                          context.l10n.localeName,
                        ).format(percent / 100),
                        minHeight: 8,
                        backgroundColor: colors.onSurface.withValues(
                          alpha: .12,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.small),
                      ),
                    ),
                  ),
                ],
                if (percent != null ||
                    hasCounts ||
                    progress.currentDay != null) ...[
                  const SizedBox(height: AppSpacing.space2),
                  Wrap(
                    key: const Key('roadmapSummaryFooter'),
                    alignment: WrapAlignment.spaceBetween,
                    spacing: AppSpacing.space3,
                    runSpacing: AppSpacing.space1,
                    children: [
                      if (percent != null)
                        Text(
                          context.l10n.roadmapSummaryCompletion(
                            NumberFormat(
                              '0.#',
                              context.l10n.localeName,
                            ).format(percent),
                          ),
                          key: const Key('roadmapSummaryProgress'),
                          style: footerStyle,
                        ),
                      if (hasCounts)
                        Text(
                          context.l10n.roadmapSummaryModules(completed, total),
                          style: footerStyle,
                        ),
                      if (progress.currentDay case final day?)
                        Text(context.l10n.roadmapDay(day), style: footerStyle),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
