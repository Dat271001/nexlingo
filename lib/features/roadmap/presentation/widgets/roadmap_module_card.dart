import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/learning/domain/learning_module_type.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

double? roadmapDisplayPercent(double? value) =>
    value != null && value.isFinite ? value.clamp(0, 100).toDouble() : null;

IconData roadmapModuleIcon(LearningModuleType type) => switch (type) {
  LearningModuleType.vocabulary => Icons.translate_rounded,
  LearningModuleType.listening => Icons.headphones_rounded,
  LearningModuleType.reading => Icons.article_outlined,
  LearningModuleType.grammar => Icons.spellcheck_rounded,
  LearningModuleType.speaking => Icons.record_voice_over_rounded,
  LearningModuleType.pronunciation => Icons.graphic_eq_rounded,
  _ => Icons.explore_outlined,
};

String? _skillLabel(AppLocalizations l, LearningModuleType type) =>
    switch (type) {
      LearningModuleType.vocabulary => l.roadmapSkillVocabulary,
      LearningModuleType.listening => l.roadmapSkillListening,
      LearningModuleType.reading => l.roadmapSkillReading,
      LearningModuleType.grammar => l.roadmapSkillGrammar,
      LearningModuleType.speaking => l.roadmapSkillSpeaking,
      LearningModuleType.pronunciation => l.roadmapSkillPronunciation,
      _ => null,
    };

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
    final isCurrent =
        !previewOnly &&
        available &&
        module.status == RoadmapModuleStatus.inProgress;
    final accent = completed ? context.appColors.success : colors.primary;
    final learningType = module.learningType;
    final count = module.itemCount;
    final countText = count == null || count < 0
        ? null
        : switch (learningType) {
            RoadmapModuleKind.vocabulary => l.roadmapVocabularyCount(count),
            RoadmapModuleKind.pronunciation => l.roadmapPronunciationCount(
              count,
            ),
            RoadmapModuleKind.speaking => l.roadmapSpeakingCount(count),
            _ => null,
          };
    final skillText = _skillLabel(l, learningType);
    final level = module.cefrLevel?.trim();
    final details = [
      ?(countText ?? skillText),
      if (level != null && level.isNotEmpty) l.roadmapLevel(level),
    ].join(' · ');
    final title = module.title?.trim();
    final modulePercent = isCurrent
        ? roadmapDisplayPercent(module.progressPercent)
        : null;
    final radius = BorderRadius.circular(AppRadius.x2Large);

    final medallion = _CheckpointMedallion(
      icon: roadmapModuleIcon(learningType),
      completed: completed,
      isCurrent: isCurrent,
      available: available,
      muted: muted,
    );

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.space2,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l.roadmapLesson(lessonNumber),
              style: theme.textTheme.bodySmall?.copyWith(
                color: isCurrent ? colors.primary : colors.onSurfaceVariant,
                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (isCurrent)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space2,
                  vertical: 1,
                ),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  l.roadmapInProgressBadge,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                ),
              ),
          ],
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
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
        if (details.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space1),
          Text(
            details,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
        if (modulePercent != null && modulePercent > 0) ...[
          const SizedBox(height: AppSpacing.space1 + 2),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: SizedBox(
                height: 4,
                width: double.infinity,
                child: ColoredBox(
                  color: colors.primary.withValues(alpha: .16),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: (modulePercent / 100).clamp(0.0, 1.0),
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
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
          color: isCurrent
              ? colors.primary.withValues(alpha: .42)
              : completed
              ? accent.withValues(alpha: .18)
              : available
              ? colors.primary.withValues(alpha: .12)
              : colors.outlineVariant,
          width: isCurrent ? 1.5 : 1,
        ),
        child: InkWell(
          onTap: action,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space4,
              vertical: AppSpacing.space3 + 2,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stack =
                    available &&
                    (constraints.maxWidth < 310 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18);
                if (stack) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          medallion,
                          const SizedBox(width: AppSpacing.space3),
                          Expanded(child: copy),
                        ],
                      ),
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
                    medallion,
                    const SizedBox(width: AppSpacing.space3),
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

final class _CheckpointMedallion extends StatelessWidget {
  const _CheckpointMedallion({
    required this.icon,
    required this.completed,
    required this.isCurrent,
    required this.available,
    required this.muted,
  });

  final IconData icon;
  final bool completed;
  final bool isCurrent;
  final bool available;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final success = appColors.success;

    final Color bg;
    final Color fg;
    final Color ring;

    if (completed) {
      bg = success.withValues(alpha: muted ? .12 : .16);
      fg = success;
      ring = success.withValues(alpha: .28);
    } else if (isCurrent) {
      bg = colors.primary;
      fg = colors.onPrimary;
      ring = colors.primary.withValues(alpha: .24);
    } else if (available) {
      bg = colors.surface.withValues(alpha: .88);
      fg = colors.primary;
      ring = colors.primary.withValues(alpha: .18);
    } else {
      bg = colors.surfaceContainerHighest.withValues(alpha: .55);
      fg = colors.onSurfaceVariant;
      ring = colors.outlineVariant;
    }

    final badge = SizedBox.square(
      dimension: 42,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: Border.all(color: ring, width: isCurrent ? 2.5 : 1),
              ),
              child: Icon(icon, size: 20, color: fg),
            ),
          ),
          if (completed)
            Positioned(
              right: -2,
              bottom: -2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: appColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: success,
                ),
              ),
            ),
        ],
      ),
    );

    return ExcludeSemantics(
      child: isCurrent && !MediaQuery.disableAnimationsOf(context)
          ? _ActiveCheckpointPulse(color: colors.primary, child: badge)
          : badge,
    );
  }
}

/// Finite 2-beat gentle entrance pulse for the active checkpoint.
/// Avoids infinite tickers, uses zero idle CPU, and settles cleanly in tests.
final class _ActiveCheckpointPulse extends StatefulWidget {
  const _ActiveCheckpointPulse({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  State<_ActiveCheckpointPulse> createState() => _ActiveCheckpointPulseState();
}

final class _ActiveCheckpointPulseState extends State<_ActiveCheckpointPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final Animation<double> _pulse = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 28,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: .25,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 22,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: .25,
        end: .85,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 26,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: .85,
        end: .35,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 24,
    ),
  ]).animate(_controller);

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _pulse,
      child: widget.child,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: .26 * _pulse.value),
              blurRadius: 10 * _pulse.value,
              spreadRadius: 3 * _pulse.value,
            ),
          ],
        ),
        child: child,
      ),
    ),
  );
}
