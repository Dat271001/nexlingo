import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

double? roadmapDisplayPercent(double? value) =>
    value != null && value.isFinite ? value.clamp(0, 100).toDouble() : null;

final class RoadmapModuleCard extends StatelessWidget {
  const RoadmapModuleCard({
    required this.module,
    this.lessonNumber = 1,
    this.onTap,
    this.muted = false,
    this.previewOnly = false,
    super.key,
  });
  final OnboardingRoadmapModule module;
  final int lessonNumber;
  final VoidCallback? onTap;
  final bool muted;
  final bool previewOnly;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final action = previewOnly ? null : onTap;
    final available = action != null;
    final completed =
        !previewOnly && module.status == RoadmapModuleStatus.completed;
    final accent = completed ? context.appColors.success : colors.primary;
    final count = module.itemCount;
    final countText = count == null || count < 0
        ? null
        : switch (module.learningType) {
            RoadmapModuleKind.vocabulary => l.roadmapVocabularyCount(count),
            RoadmapModuleKind.pronunciation => l.roadmapPronunciationCount(
              count,
            ),
            RoadmapModuleKind.speaking => l.roadmapSpeakingCount(count),
            _ => null,
          };
    final level = module.cefrLevel?.trim();
    final details = [
      ?countText,
      if (level != null && level.isNotEmpty) l.roadmapLevel(level),
    ].join(' · ');
    final title = module.title?.trim();
    final radius = BorderRadius.circular(AppRadius.x2Large);
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.roadmapLesson(lessonNumber),
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(
          title == null || title.isEmpty ? l.roadmapModule : title,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            color: available || completed
                ? colors.onSurface
                : colors.onSurfaceVariant,
          ),
        ),
        if (details.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space1),
          Text(
            details,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
    final trailing = available
        ? FilledButton(
            key: Key(
              completed ? 'roadmapModuleCompleted' : 'roadmapModuleContinue',
            ),
            onPressed: action,
            style: FilledButton.styleFrom(
              backgroundColor: completed
                  ? accent.withValues(alpha: .12)
                  : colors.primary,
              foregroundColor: completed ? accent : colors.onPrimary,
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.padded,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space3,
                vertical: AppSpacing.space1,
              ),
              shape: const StadiumBorder(),
              textStyle: theme.textTheme.labelMedium,
            ),
            child: Text(completed ? l.roadmapCompleted : l.roadmapContinue),
          )
        : Tooltip(
            message: previewOnly || !module.canAccess
                ? l.roadmapLocked
                : l.roadmapUnavailable,
            child: SizedBox.square(
              dimension: AppMetrics.touchTarget,
              child: Icon(
                previewOnly || !module.canAccess
                    ? Icons.lock_outline_rounded
                    : Icons.info_outline_rounded,
                color: colors.onSurfaceVariant,
              ),
            ),
          );
    return Semantics(
      button: true,
      enabled: available,
      child: NexLingoCard(
        borderRadius: radius,
        color: completed
            ? context.appColors.successSurface
            : available
            ? colors.primaryContainer
            : colors.surfaceContainerLow,
        border: BorderSide(
          color: completed
              ? accent.withValues(alpha: .12)
              : available
              ? colors.primary.withValues(alpha: .08)
              : colors.outlineVariant,
        ),
        child: InkWell(
          onTap: action,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stack =
                    available &&
                    (constraints.maxWidth < 300 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18);
                if (stack) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      copy,
                      const SizedBox(height: AppSpacing.space2),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: trailing,
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: copy),
                    const SizedBox(width: AppSpacing.space2),
                    trailing,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
