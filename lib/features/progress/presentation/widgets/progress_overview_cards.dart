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

final class ProgressAbilityPreview extends StatelessWidget {
  const ProgressAbilityPreview({
    required this.summary,
    this.showProgress = true,
    super.key,
  });
  final LearningProgressSummary summary;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), l = context.l10n;
    final dark = theme.brightness == Brightness.dark;
    final score = summary.overallMastery;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
    return Padding(
      key: const Key('progressOverviewCard'),
      padding: const EdgeInsets.only(bottom: AppSpacing.space3),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: NexLingoCard(
          color: theme.colorScheme.surfaceContainerLow,
          child: Stack(
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: dark ? .12 : 1,
                    child: Image.asset(
                      'assets/images/roadmap_mountains.png',
                      fit: BoxFit.fill,
                      cacheWidth: 900,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    key: const Key('progressAbilityContent'),
                    widthFactor: largeText ? .72 : .62,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.progressAbility,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        Wrap(
                          spacing: AppSpacing.space3,
                          runSpacing: AppSpacing.space2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              summary.cefr ?? l.progressNoData,
                              style: theme.textTheme.headlineLarge?.copyWith(
                                fontSize: summary.cefr == null ? 20 : 40,
                                height: 1,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  score == null
                                      ? l.progressNoData
                                      : '${progressNumber(context, score)} / 100',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  l.progressMastery,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (showProgress && score != null) ...[
                          const SizedBox(height: AppSpacing.space3),
                          LinearProgressIndicator(
                            value: score / 100,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            semanticsLabel: l.progressMastery,
                          ),
                        ],
                        if (showProgress && summary.nextMilestone != null) ...[
                          const SizedBox(height: AppSpacing.space2),
                          Text(
                            '${l.progressNextMilestone}: ${progressMilestoneName(context, summary.nextMilestone!)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
    final theme = Theme.of(context), l = context.l10n;
    final days = history.days;
    final description = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (summary?.streak case final streak?)
          Text(
            l.vocabStreakDays(streak),
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
      ],
    );
    final bars = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final day in days)
          Expanded(
            child: Semantics(
              label:
                  '${progressDate(context, day.date)}: ${day.studied == null
                      ? l.progressNoData
                      : day.studied!
                      ? l.progressStudied
                      : l.progressNotStudied}',
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 52,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          key: Key(
                            'progressDay-${DateFormat('yyyy-MM-dd').format(day.date)}',
                          ),
                          width: 12,
                          height: day.studied == true ? 48 : 22,
                          decoration: BoxDecoration(
                            color: day.studied == true
                                ? theme.colorScheme.primary
                                : theme.colorScheme.primary.withValues(
                                    alpha: .12,
                                  ),
                            borderRadius: BorderRadius.circular(
                              AppRadius.small,
                            ),
                          ),
                        ),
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
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
    return _PreviewCard(
      id: 'progressActivityEntry',
      title: l.progressActivity,
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth < 300 ||
              MediaQuery.textScalerOf(context).scale(14) > 18) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                description,
                const SizedBox(height: AppSpacing.space3),
                bars,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: description),
              const SizedBox(width: AppSpacing.space4),
              Expanded(child: bars),
            ],
          );
        },
      ),
    );
  }
}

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
    return _PreviewCard(
      id: 'progressSkillsEntry',
      title: l.setupSkillOverview,
      subtitle: l.progressSkillsHint,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final type in [
            LearnerSkillType.vocabulary,
            LearnerSkillType.pronunciation,
            LearnerSkillType.speaking,
          ]) ...[
            if (type != LearnerSkillType.vocabulary) const Divider(height: 24),
            _SkillPreviewRow(
              type: type,
              skill: profile.skills.where((s) => s.skill == type).firstOrNull,
              change: summary?.changes
                  .where((s) => s.skill == type)
                  .firstOrNull,
            ),
          ],
          if (summary?.comparedWith case final date?) ...[
            const SizedBox(height: AppSpacing.space3),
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
    final theme = Theme.of(context), l = context.l10n;
    final score = progressScore(skill?.mastery);
    final delta = score == null ? null : change?.delta;
    final value = Text(
      score == null
          ? l.progressNoData
          : '${progressNumber(context, score)} / 100',
      style: theme.textTheme.labelLarge,
      maxLines: score == null ? null : 1,
    );
    final deltaText = delta == null
        ? null
        : Text(
            '${delta > 0 ? '+' : ''}${progressNumber(context, delta)}',
            maxLines: 1,
            semanticsLabel: l.progressDelta(progressNumber(context, delta)),
            style: theme.textTheme.labelLarge?.copyWith(
              color: delta > 0
                  ? context.appColors.success
                  : delta < 0
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurfaceVariant,
            ),
          );
    final bar = score == null
        ? const SizedBox.shrink()
        : LinearProgressIndicator(
            value: score / 100,
            minHeight: 6,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            semanticsLabel: progressSkillName(context, type),
          );
    return LayoutBuilder(
      builder: (context, box) {
        double textWidth(String text, TextStyle? style) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width;
        }

        final requiredWidth =
            textWidth(
              progressSkillName(context, type),
              theme.textTheme.titleSmall,
            ) +
            textWidth(value.data!, theme.textTheme.labelLarge) +
            (deltaText == null
                ? 0
                : textWidth(deltaText.data!, theme.textTheme.labelLarge)) +
            (score == null ? 16 : 96);
        final stacked =
            box.maxWidth < 300 ||
            requiredWidth > box.maxWidth ||
            MediaQuery.textScalerOf(context).scale(14) > 18;
        if (stacked) {
          return Column(
            key: Key('progressPreviewSkill-${type.name}'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                progressSkillName(context, type),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.space2),
              Wrap(
                spacing: AppSpacing.space3,
                runSpacing: AppSpacing.space1,
                children: [
                  if (score != null &&
                      textWidth(value.data!, theme.textTheme.labelLarge) >
                          box.maxWidth) ...[
                    Text(
                      progressNumber(context, score),
                      style: theme.textTheme.labelLarge,
                    ),
                    Text('/ 100', style: theme.textTheme.labelLarge),
                  ] else
                    value,
                  ?deltaText,
                ],
              ),
              if (score != null) ...[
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
                Expanded(
                  flex: 3,
                  child: Text(
                    progressSkillName(context, type),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: AppSpacing.space2),
                if (score != null) ...[
                  Expanded(flex: 2, child: bar),
                  const SizedBox(width: AppSpacing.space3),
                ],
                Flexible(flex: 3, child: value),
                if (deltaText != null) ...[
                  const SizedBox(width: AppSpacing.space2),
                  Flexible(flex: 2, child: deltaText),
                ],
              ],
            ),
          ],
        );
      },
    );
  }
}

final class ProgressMilestonePreview extends StatelessWidget {
  const ProgressMilestonePreview({required this.onTap, this.next, super.key});
  final LearningMilestone? next;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), l = context.l10n;
    final item = next;
    return _PreviewCard(
      id: 'progressMilestonesEntry',
      title: l.progressMilestones,
      subtitle: item == null
          ? l.progressMilestonesHint
          : progressMilestoneName(context, item),
      onTap: onTap,
      child: item == null
          ? Text(l.progressNoMilestones)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, box) {
                    final metrics = [
                      (
                        l.progressCurrentValue,
                        item.current == null
                            ? '-'
                            : progressNumber(context, item.current!),
                        theme.colorScheme.primary,
                      ),
                      (
                        l.progressTargetValue,
                        item.target == null
                            ? '-'
                            : progressNumber(context, item.target!),
                        context.appColors.success,
                      ),
                      (
                        l.progressCompletion,
                        item.percent == null
                            ? '-'
                            : '${progressNumber(context, item.percent!)}%',
                        context.appColors.warning,
                      ),
                    ];
                    final stacked =
                        box.maxWidth < 300 ||
                        MediaQuery.textScalerOf(context).scale(14) > 20;
                    final children = [
                      for (final metric in metrics)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.space2,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                metric.$2,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: metric.$3,
                                ),
                              ),
                              Text(metric.$1, style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                    ];
                    return stacked
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: children,
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final child in children)
                                Expanded(child: child),
                            ],
                          );
                  },
                ),
                if (item.percent != null) ...[
                  const SizedBox(height: AppSpacing.space2),
                  LinearProgressIndicator(
                    value: item.percent! / 100,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    semanticsLabel: l.progressNextMilestone,
                  ),
                ],
              ],
            ),
    );
  }
}

final class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.id,
    required this.title,
    required this.onTap,
    required this.child,
    this.subtitle,
  });
  final String id, title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.space3),
    child: NexLingoCard(
      child: InkWell(
        key: Key(id),
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.space1),
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
              const SizedBox(height: AppSpacing.space4),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}
