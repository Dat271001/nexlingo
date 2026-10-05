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
    this.onTap,
    this.muted = false,
    this.previewOnly = false,
    super.key,
  });
  final OnboardingRoadmapModule module;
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
    final active =
        !muted && available && module.status == RoadmapModuleStatus.inProgress;
    final completed = module.status == RoadmapModuleStatus.completed;
    final textColor = previewOnly
        ? context.appColors.textMuted
        : muted || !available
        ? colors.onSurfaceVariant
        : colors.onSurface;
    final accent = previewOnly || muted
        ? textColor
        : completed
        ? context.appColors.success
        : available
        ? colors.primary
        : colors.onSurfaceVariant;
    final label = previewOnly
        ? l.roadmapUpcoming
        : module.kind == RoadmapModuleKind.unknown
        ? l.roadmapUnavailable
        : switch (module.status) {
            RoadmapModuleStatus.completed => l.roadmapCompleted,
            RoadmapModuleStatus.inProgress => l.roadmapContinue,
            RoadmapModuleStatus.available => l.roadmapAvailable,
            RoadmapModuleStatus.locked => l.roadmapLocked,
            RoadmapModuleStatus.unknown => l.roadmapUnavailable,
          };
    final icon = !previewOnly && module.status == RoadmapModuleStatus.locked
        ? Icons.lock_outline_rounded
        : !previewOnly && completed
        ? Icons.check_circle_rounded
        : switch (module.kind) {
            RoadmapModuleKind.vocabulary => Icons.menu_book_rounded,
            RoadmapModuleKind.pronunciation => Icons.volume_up_outlined,
            RoadmapModuleKind.speaking => Icons.chat_bubble_outline_rounded,
            RoadmapModuleKind.unknown => Icons.help_outline_rounded,
          };
    final count = module.itemCount;
    final countText = count == null || count < 0
        ? null
        : switch (module.kind) {
            RoadmapModuleKind.vocabulary => l.roadmapVocabularyCount(count),
            RoadmapModuleKind.pronunciation => l.roadmapPronunciationCount(
              count,
            ),
            RoadmapModuleKind.speaking => l.roadmapSpeakingCount(count),
            RoadmapModuleKind.unknown => null,
          };
    final percent = roadmapDisplayPercent(module.progressPercent);
    final done = module.doneCount;
    final total = module.totalCount;
    final radius = BorderRadius.circular(AppRadius.x2Large);
    final title = module.title?.trim();
    final level = module.cefrLevel?.trim();
    return Semantics(
      button: true,
      enabled: available,
      child: NexLingoCard(
        borderRadius: radius,
        border: active
            ? BorderSide(color: colors.primary)
            : previewOnly
            ? BorderSide(color: colors.outlineVariant.withValues(alpha: .55))
            : null,
        child: InkWell(
          onTap: active ? null : action,
          borderRadius: radius,
          splashFactory: NoSplash.splashFactory,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: AppMetrics.touchTarget,
                        height: AppMetrics.touchTarget,
                        decoration: BoxDecoration(
                          color: previewOnly || muted
                              ? colors.surfaceContainerLow
                              : completed
                              ? context.appColors.successSurface
                              : available
                              ? colors.primaryContainer
                              : colors.surfaceContainer,
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        child: Icon(icon, size: AppMetrics.icon, color: accent),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title == null || title.isEmpty
                                ? l.roadmapModule
                                : title,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: textColor,
                            ),
                          ),
                          if (countText != null) ...[
                            const SizedBox(height: AppSpacing.space1),
                            Text(
                              countText,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: previewOnly
                                    ? textColor
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                          if (level != null && level.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.space1),
                            Text(
                              l.roadmapLevel(level),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: textColor,
                              ),
                            ),
                          ],
                          if (!active) ...[
                            const SizedBox(height: AppSpacing.space2),
                            Text(
                              label,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: accent,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (previewOnly || (available && !active))
                      ExcludeSemantics(
                        child: Icon(
                          previewOnly
                              ? Icons.lock_outline_rounded
                              : Icons.chevron_right_rounded,
                          size: AppMetrics.iconSmall,
                          color: accent,
                        ),
                      ),
                  ],
                ),
                if (active) ...[
                  const SizedBox(height: AppSpacing.space4),
                  if (percent != null) ...[
                    LinearProgressIndicator(
                      value: percent / 100,
                      semanticsLabel: title,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child:
                            done != null &&
                                total != null &&
                                done >= 0 &&
                                total >= 0
                            ? Text(
                                l.roadmapDoneCount(done, total),
                                style: theme.textTheme.bodySmall,
                              )
                            : percent != null
                            ? Text(
                                '${percent.toStringAsFixed(percent == percent.roundToDouble() ? 0 : 1)}%',
                                style: theme.textTheme.labelMedium,
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Flexible(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: FilledButton.tonal(
                            key: const Key('roadmapModuleContinue'),
                            onPressed: action,
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.primaryContainer,
                              foregroundColor: colors.primary,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.padded,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.space2,
                                vertical: AppSpacing.space1,
                              ),
                              textStyle: theme.textTheme.labelLarge,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.small,
                                ),
                              ),
                            ),
                            child: Text(label, textAlign: TextAlign.center),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
