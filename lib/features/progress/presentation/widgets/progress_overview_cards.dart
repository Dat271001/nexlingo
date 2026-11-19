import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/learning_progress.dart';
import '../progress_presentation.dart';
import 'progress_comparison_date.dart';
import 'progress_mastery_dial.dart';
import 'progress_skills.dart';

/// Pinned editorial header for the root Progress overview tab.
final class ProgressEditorialHeader extends StatelessWidget {
  const ProgressEditorialHeader({this.summary, this.onLeague, super.key});

  final LearningProgressSummary? summary;
  final VoidCallback? onLeague;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final colors = theme.colorScheme;
    final l = context.l10n;
    final studiedToday = summary?.studiedToday == true;

    final badge = studiedToday
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: appColors.successSurface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(
                color: appColors.success.withValues(alpha: .22),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space3,
                vertical: 6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: appColors.success,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(dimension: 7),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l.progressStudied,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: appColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        : null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.outlineVariant.withValues(alpha: .65),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space3,
          AppSpacing.space4,
          AppSpacing.space3,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stacked =
                constraints.maxWidth < 320 ||
                MediaQuery.textScalerOf(context).scale(14) > 19;
            final titleBlock = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: const SizedBox(width: 3.5, height: 20),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Expanded(
                      child: Text(
                        l.progressTab,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: appColors.title,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    if (onLeague != null)
                      IconButton(
                        key: const Key('progressLeague'),
                        tooltip: l.leagueTitle,
                        onPressed: onLeague,
                        icon: const Icon(Icons.emoji_events_outlined),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space1),
                Text(
                  l.progressSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: appColors.muted,
                  ),
                ),
              ],
            );

            if (badge == null) return titleBlock;
            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleBlock,
                  const SizedBox(height: AppSpacing.space2),
                  badge,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: titleBlock),
                const SizedBox(width: AppSpacing.space3),
                badge,
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Hero focal point presenting CEFR level, overall mastery radial arc,
/// assessment provenance, and upcoming milestone direction.
final class ProgressAbilityPreview extends StatelessWidget {
  const ProgressAbilityPreview({
    required this.summary,
    this.profile,
    this.showProgress = true,
    super.key,
  });

  final LearningProgressSummary summary;
  final LearnerProfile? profile;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = context.appColors;
    final l = context.l10n;
    final dark = theme.brightness == Brightness.dark;
    final score = progressScore(summary.overallMastery);
    final cefr = summary.cefr ?? profile?.cefr;
    final provenance = switch (profile?.cefrSource) {
      LearnerEvidenceSource.placement => l.progressPlacementSource,
      LearnerEvidenceSource.practice => l.progressPracticeSource,
      _ => null,
    };

    return Padding(
      key: const Key('progressOverviewCard'),
      padding: EdgeInsets.only(
        top: showProgress ? AppSpacing.space3 : 0,
        bottom: AppSpacing.space3,
      ),
      child: NexLingoCard(
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        border: BorderSide(
          color: appColors.selectedBorder.withValues(alpha: dark ? .35 : .45),
        ),
        color: colors.surface,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: dark
                    ? [
                        Color.alphaBlend(
                          colors.primary.withValues(alpha: .10),
                          colors.surface,
                        ),
                        colors.surface,
                        Color.alphaBlend(
                          colors.primary.withValues(alpha: .05),
                          colors.surface,
                        ),
                      ]
                    : [
                        appColors.primarySubtle,
                        colors.surface,
                        Color.alphaBlend(
                          colors.primary.withValues(alpha: .035),
                          colors.surface,
                        ),
                      ],
                stops: const [0.0, 0.58, 1.0],
              ),
            ),
            child: Stack(
              children: [
                const Positioned.fill(child: ProgressHeroBackdrop()),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final stacked =
                              constraints.maxWidth < 310 ||
                              MediaQuery.textScalerOf(context).scale(14) > 19;
                          final dial = ProgressMasteryDial(
                            key: const Key('progressMasteryDial'),
                            cefr: cefr,
                            mastery: score,
                            diameter: showProgress ? 108 : 100,
                            compact: !showProgress,
                          );
                          final content = Column(
                            key: const Key('progressAbilityContent'),
                            crossAxisAlignment: stacked
                                ? CrossAxisAlignment.center
                                : CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.progressAbility,
                                textAlign: stacked
                                    ? TextAlign.center
                                    : TextAlign.start,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.space2),
                              Text(
                                score == null
                                    ? l.progressNoData
                                    : '${progressNumber(context, score)} / 100',
                                textAlign: stacked
                                    ? TextAlign.center
                                    : TextAlign.start,
                                style:
                                    (score == null
                                            ? theme.textTheme.titleMedium
                                            : theme.textTheme.headlineSmall)
                                        ?.copyWith(
                                          color: appColors.title,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.3,
                                        ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l.progressMastery,
                                textAlign: stacked
                                    ? TextAlign.center
                                    : TextAlign.start,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: appColors.muted,
                                ),
                              ),
                              if (showProgress && provenance != null) ...[
                                const SizedBox(height: AppSpacing.space3),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: colors.primary.withValues(
                                      alpha: dark ? .14 : .07,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ExcludeSemantics(
                                          child: Icon(
                                            Icons.verified_outlined,
                                            size: 14,
                                            color: colors.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            provenance,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color: colors.primary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );

                          if (stacked) {
                            return Column(
                              children: [
                                dial,
                                const SizedBox(height: AppSpacing.space3),
                                content,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              dial,
                              const SizedBox(width: AppSpacing.space4),
                              Expanded(child: content),
                            ],
                          );
                        },
                      ),
                      if (showProgress && summary.nextMilestone != null) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.space3,
                          ),
                          child: Divider(
                            height: 1,
                            color: colors.outlineVariant.withValues(alpha: .65),
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: ExcludeSemantics(
                                child: Icon(
                                  CupertinoIcons.scope,
                                  size: 16,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space2),
                            Expanded(
                              child: Text(
                                '${l.progressNextMilestone}: ${progressMilestoneName(context, summary.nextMilestone!)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: appColors.body,
                                  fontWeight: FontWeight.w500,
                                ),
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
        ),
      ),
    );
  }
}

/// Compact statistics strip + 7-day server-dated proportional rhythm preview.
final class ProgressActivityPreview extends StatelessWidget {
  const ProgressActivityPreview({
    required this.history,
    required this.onTap,
    this.summary,
    super.key,
  });

  final LearningProgressHistory history;
  final LearningProgressSummary? summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = context.appColors;
    final l = context.l10n;
    final days = history.days;
    final streak = summary?.streak;
    final todayMinutes = summary?.todayMinutes;
    final maxMinutes = math.max(
      15,
      days.map((d) => d.minutes ?? 0).fold<int>(0, math.max),
    );

    final hasMetrics = streak != null || todayMinutes != null;
    final metricsStrip = !hasMetrics
        ? null
        : LayoutBuilder(
            builder: (context, constraints) {
              final stacked =
                  constraints.maxWidth < 290 ||
                  MediaQuery.textScalerOf(context).scale(14) > 18;
              final streakBlock = streak == null
                  ? null
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ExcludeSemantics(
                              child: Icon(
                                CupertinoIcons.flame_fill,
                                size: 18,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                l.vocabStreakDays(streak),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: appColors.title,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (summary?.studiedToday == false) ...[
                          const SizedBox(height: 2),
                          Text(
                            l.progressKeepStreak,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: appColors.muted,
                            ),
                          ),
                        ],
                      ],
                    );

              final minutesBlock = todayMinutes == null
                  ? null
                  : Column(
                      crossAxisAlignment: stacked
                          ? CrossAxisAlignment.start
                          : (streakBlock == null
                                ? CrossAxisAlignment.start
                                : CrossAxisAlignment.end),
                      children: [
                        Text(
                          l.progressDayMinutes(todayMinutes),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l.homeTodayMinutes,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: appColors.muted,
                          ),
                        ),
                      ],
                    );

              if (streakBlock != null && minutesBlock != null) {
                if (stacked) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      streakBlock,
                      const SizedBox(height: AppSpacing.space3),
                      minutesBlock,
                    ],
                  );
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 3, child: streakBlock),
                      VerticalDivider(
                        width: AppSpacing.space5,
                        thickness: 1,
                        color: colors.outlineVariant.withValues(alpha: .7),
                      ),
                      Flexible(flex: 2, child: minutesBlock),
                    ],
                  ),
                );
              }
              return streakBlock ?? minutesBlock!;
            },
          );

    final bars = days.isEmpty
        ? Text(
            l.progressNoHistory,
            style: theme.textTheme.bodySmall?.copyWith(color: appColors.muted),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              color: appColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.medium),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: .55),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space3,
                vertical: AppSpacing.space3,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < days.length; i++)
                    Expanded(
                      child: _RhythmDayColumn(
                        day: days[i],
                        maxMinutes: maxMinutes,
                        isLatest: i == days.length - 1,
                      ),
                    ),
                ],
              ),
            ),
          );

    return _EditorialSectionCard(
      id: 'progressActivityEntry',
      icon: CupertinoIcons.chart_bar_alt_fill,
      title: l.progressActivity,
      subtitle: l.progressActivityHint,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (metricsStrip != null) ...[
            metricsStrip,
            const SizedBox(height: AppSpacing.space4),
          ],
          bars,
        ],
      ),
    );
  }
}

final class _RhythmDayColumn extends StatelessWidget {
  const _RhythmDayColumn({
    required this.day,
    required this.maxMinutes,
    required this.isLatest,
  });

  final LearningProgressDay day;
  final int maxMinutes;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = context.appColors;
    final l = context.l10n;
    final studied = day.studied == true;
    final barHeight = switch (day.studied) {
      true =>
        18.0 + 28.0 * ((day.minutes ?? 0).clamp(0, maxMinutes) / maxMinutes),
      false => 10.0,
      null => 6.0,
    };

    return Semantics(
      label:
          '${progressDate(context, day.date)}: ${day.studied == null
              ? l.progressNoData
              : studied
              ? l.progressStudied
              : l.progressNotStudied}',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 46,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: .06),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: const SizedBox(width: 14, height: 46),
                  ),
                  Container(
                    key: Key(
                      'progressDay-${DateFormat('yyyy-MM-dd').format(day.date)}',
                    ),
                    width: 14,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: studied
                          ? colors.primary
                          : day.studied == false
                          ? colors.primary.withValues(alpha: .16)
                          : colors.outlineVariant.withValues(alpha: .55),
                      gradient: studied
                          ? LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [colors.primary, appColors.link],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              Localizations.localeOf(context).languageCode == 'vi'
                  ? day.date.weekday == 7
                        ? 'CN'
                        : 'T${day.date.weekday + 1}'
                  : DateFormat(
                      MediaQuery.textScalerOf(context).scale(14) > 18
                          ? 'EEEEE'
                          : 'E',
                      Localizations.localeOf(context).languageCode,
                    ).format(day.date),
              style: theme.textTheme.labelSmall?.copyWith(
                color: isLatest ? colors.primary : appColors.muted,
                fontWeight: isLatest ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Comprehensive 6-skill analytics overview preserving real scores, CEFR tags,
/// recent deltas, and explicit non-zero unassessed handling.
final class ProgressSkillsPreview extends StatelessWidget {
  const ProgressSkillsPreview({
    required this.profile,
    required this.onTap,
    this.summary,
    super.key,
  });

  final LearnerProfile profile;
  final LearningProgressSummary? summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return _EditorialSectionCard(
      id: 'progressSkillsEntry',
      icon: CupertinoIcons.layers_alt_fill,
      title: l.setupSkillOverview,
      subtitle: l.progressSkillsHint,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < progressSkills.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.space2,
                ),
                child: Divider(
                  height: 1,
                  color: colors.outlineVariant.withValues(alpha: .6),
                ),
              ),
            _SkillPreviewRow(
              type: progressSkills[i],
              skill: profile.skills
                  .where((s) => s.skill == progressSkills[i])
                  .firstOrNull,
              change: summary?.changes
                  .where((s) => s.skill == progressSkills[i])
                  .firstOrNull,
            ),
          ],
          if (summary?.comparedWith case final date?) ...[
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.space4,
                bottom: AppSpacing.space2,
              ),
              child: Divider(
                height: 1,
                color: colors.outlineVariant.withValues(alpha: .6),
              ),
            ),
            ProgressComparisonDate(date: date),
          ],
        ],
      ),
    );
  }
}

final class _SkillPreviewRow extends StatelessWidget {
  const _SkillPreviewRow({required this.type, this.skill, this.change});

  final LearnerSkillType type;
  final LearnerSkill? skill;
  final SkillChange? change;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = context.appColors;
    final l = context.l10n;
    final score = progressScore(skill?.mastery);
    final delta = score == null ? null : change?.delta;
    final cefrLevel = skill?.cefrLevel;

    final scoreLabel = score == null
        ? l.progressNoData
        : '${progressNumber(context, score)} / 100';
    final valueText = Text(
      scoreLabel,
      style: score == null
          ? theme.textTheme.bodySmall?.copyWith(color: appColors.muted)
          : theme.textTheme.labelLarge?.copyWith(
              color: appColors.title,
              fontWeight: FontWeight.w700,
            ),
    );

    final deltaColor = delta == null
        ? colors.onSurfaceVariant
        : delta > 0
        ? appColors.success
        : delta < 0
        ? colors.error
        : colors.onSurfaceVariant;
    final deltaSurface = delta == null
        ? Colors.transparent
        : delta > 0
        ? appColors.successSurface
        : delta < 0
        ? colors.error.withValues(alpha: .10)
        : colors.surfaceContainerHighest;

    final deltaBadge = delta == null
        ? null
        : DecoratedBox(
            decoration: BoxDecoration(
              color: deltaSurface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              child: Text(
                '${delta > 0 ? '+' : ''}${progressNumber(context, delta)}',
                semanticsLabel: l.progressDelta(progressNumber(context, delta)),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: deltaColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );

    final cefrBadge = cefrLevel == null || cefrLevel.trim().isEmpty
        ? null
        : DecoratedBox(
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                cefrLevel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );

    final bar = score == null
        ? null
        : LinearProgressIndicator(
            value: score / 100,
            minHeight: 5,
            color: colors.primary,
            backgroundColor: appColors.progressSoft.withValues(alpha: .45),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            semanticsLabel: progressSkillName(context, type),
          );

    return LayoutBuilder(
      builder: (context, box) {
        double measure(String text, TextStyle? style) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width;
        }

        final name = progressSkillName(context, type);
        final requiredTopWidth =
            24 +
            measure(name, theme.textTheme.titleSmall) +
            (cefrLevel == null ? 0 : 38) +
            measure(scoreLabel, theme.textTheme.labelLarge) +
            (delta == null
                ? 0
                : measure(
                        '${delta > 0 ? '+' : ''}${progressNumber(context, delta)}',
                        theme.textTheme.labelSmall,
                      ) +
                      24) +
            AppSpacing.space4;

        final stacked =
            box.maxWidth < 310 ||
            requiredTopWidth > box.maxWidth ||
            MediaQuery.textScalerOf(context).scale(14) > 18;

        final titleGroup = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(
                progressSkillIcon(type),
                size: 16,
                color: colors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.space2),
            Flexible(
              child: Text(
                name,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: appColors.title,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (cefrBadge != null) ...[const SizedBox(width: 6), cefrBadge],
          ],
        );

        if (stacked) {
          return Column(
            key: Key('progressPreviewSkill-${type.name}'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              titleGroup,
              const SizedBox(height: 6),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space1,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (score != null &&
                      measure(scoreLabel, theme.textTheme.labelLarge) >
                          box.maxWidth) ...[
                    Text(
                      progressNumber(context, score),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: appColors.title,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text('/ 100', style: theme.textTheme.labelLarge),
                  ] else
                    valueText,
                  ?deltaBadge,
                ],
              ),
              if (bar != null) ...[
                const SizedBox(height: AppSpacing.space2),
                bar,
              ],
            ],
          );
        }

        return Column(
          key: Key('progressPreviewSkill-${type.name}'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: titleGroup),
                const SizedBox(width: AppSpacing.space2),
                valueText,
                if (deltaBadge != null) ...[
                  const SizedBox(width: AppSpacing.space2),
                  deltaBadge,
                ],
              ],
            ),
            if (bar != null) ...[const SizedBox(height: 7), bar],
          ],
        );
      },
    );
  }
}

/// Compact editorial milestone preview highlighting Current, Target, and Completion.
final class ProgressMilestonePreview extends StatelessWidget {
  const ProgressMilestonePreview({required this.onTap, this.next, super.key});

  final LearningMilestone? next;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = context.appColors;
    final l = context.l10n;
    final item = next;

    return _EditorialSectionCard(
      id: 'progressMilestonesEntry',
      icon: CupertinoIcons.flag_fill,
      title: l.progressMilestones,
      subtitle: item == null
          ? l.progressMilestonesHint
          : progressMilestoneName(context, item),
      onTap: onTap,
      child: item == null
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: appColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        CupertinoIcons.flag,
                        size: 18,
                        color: appColors.muted,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(
                      child: Text(
                        l.progressNoMilestones,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: appColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: appColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: .55),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space3,
                      vertical: 10,
                    ),
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final metrics = [
                          (
                            l.progressCurrentValue,
                            item.current == null
                                ? '-'
                                : progressNumber(context, item.current!),
                            appColors.title,
                          ),
                          (
                            l.progressTargetValue,
                            item.target == null
                                ? '-'
                                : progressNumber(context, item.target!),
                            appColors.title,
                          ),
                          (
                            l.progressCompletion,
                            item.percent == null
                                ? '-'
                                : '${progressNumber(context, item.percent!)}%',
                            colors.primary,
                          ),
                        ];
                        final stacked =
                            box.maxWidth < 250 ||
                            MediaQuery.textScalerOf(context).scale(14) > 19;
                        if (stacked) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < metrics.length; i++) ...[
                                if (i > 0)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppSpacing.space2,
                                    ),
                                    child: Divider(
                                      height: 1,
                                      color: colors.outlineVariant.withValues(
                                        alpha: .6,
                                      ),
                                    ),
                                  ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      metrics[i].$2,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: metrics[i].$3,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      metrics[i].$1,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(color: appColors.muted),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          );
                        }
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < metrics.length; i++) ...[
                                if (i > 0)
                                  VerticalDivider(
                                    width: AppSpacing.space3,
                                    thickness: 1,
                                    color: colors.outlineVariant.withValues(
                                      alpha: .65,
                                    ),
                                  ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        metrics[i].$2,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              color: metrics[i].$3,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        metrics[i].$1,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(color: appColors.muted),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                if (item.percent != null) ...[
                  const SizedBox(height: AppSpacing.space2),
                  LinearProgressIndicator(
                    value: (item.percent! / 100).clamp(0.0, 1.0),
                    minHeight: 5,
                    color: colors.primary,
                    backgroundColor: appColors.progressSoft.withValues(
                      alpha: .45,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    semanticsLabel: l.progressNextMilestone,
                  ),
                ],
              ],
            ),
    );
  }
}

final class _EditorialSectionCard extends StatelessWidget {
  const _EditorialSectionCard({
    required this.id,
    required this.icon,
    required this.title,
    required this.onTap,
    required this.child,
    this.subtitle,
  });

  final String id;
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = context.appColors;
    final radius = BorderRadius.circular(AppRadius.xLarge);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space3),
      child: NexLingoCard(
        borderRadius: radius,
        border: BorderSide(color: colors.outlineVariant.withValues(alpha: .8)),
        child: InkWell(
          key: Key(id),
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: .08),
                          borderRadius: BorderRadius.circular(AppRadius.small),
                        ),
                        child: SizedBox.square(
                          dimension: 32,
                          child: Icon(icon, size: 17, color: colors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: appColors.title,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: ExcludeSemantics(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: appColors.surfaceMuted,
                            shape: BoxShape.circle,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: appColors.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: appColors.muted,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.space3),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
