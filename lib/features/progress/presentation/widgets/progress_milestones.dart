import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import '../../domain/learning_progress.dart';
import '../progress_presentation.dart';

String _id(LearningMilestone item) => '${item.type}|${item.key}';

String? _practiceRoute(LearningMilestone item) {
  if (item.type != 'SKILL_MASTERY') return null;
  return switch (item.key.split(':').first) {
    'VOCABULARY' => AppRoutes.vocabulary,
    'PRONUNCIATION' => AppRoutes.pronunciationList,
    'SPEAKING' => AppRoutes.speaking,
    _ => null,
  };
}

String _description(BuildContext context, LearningMilestone item) {
  final l = context.l10n;
  return switch (item.type) {
    'STREAK' => l.progressMilestoneStreakHint,
    'ACTIVITY_COUNT' => l.progressMilestoneActivityHint,
    'ROADMAP_WEEK' ||
    'ROADMAP_MODULE' ||
    'ROADMAP' => l.progressMilestoneRoadmapHint,
    'SKILL_MASTERY' => l.progressMilestoneSkillHint,
    _ => l.progressMilestonesHint,
  };
}

String _amount(BuildContext context, LearningMilestone item, double value) {
  final l = context.l10n;
  final number = progressNumber(context, value);
  return switch (item.type) {
    'SKILL_MASTERY' => l.progressMilestonePoints(number),
    'STREAK' => l.progressMilestoneDays(number),
    'ACTIVITY_COUNT' => l.progressMilestoneActivities(number),
    'ROADMAP_WEEK' => l.progressMilestoneWeeks(number),
    _ => number,
  };
}

final class ProgressMilestones extends StatelessWidget {
  const ProgressMilestones({required this.data, this.next, super.key});
  final LearningMilestones data;
  final LearningMilestone? next;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Detail snapshots take precedence over the independently refreshed summary.
    final achieved = {for (final item in data.achieved) _id(item): item};
    final upcoming = {
      if (next != null && !achieved.containsKey(_id(next!))) _id(next!): next!,
      for (final item in data.upcoming)
        if (!achieved.containsKey(_id(item))) _id(item): item,
    };
    final total = achieved.length + upcoming.length;
    if (total == 0) return Text(l.progressNoMilestones);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MilestoneSummary(
          achieved: achieved.length,
          total: total,
          next: upcoming.values.firstOrNull,
        ),
        if (upcoming.isNotEmpty) ...[
          _GroupHeading(title: l.progressUpcomingGoals, count: upcoming.length),
          for (final item in upcoming.values)
            _MilestoneTile(
              item: item,
              highlighted: _id(item) == _id(upcoming.values.first),
            ),
        ],
        if (achieved.isNotEmpty) ...[
          _GroupHeading(title: l.progressAchieved, count: achieved.length),
          NexLingoCard(
            key: const Key('progressAchievedGroup'),
            borderRadius: BorderRadius.circular(AppRadius.xLarge),
            child: Column(
              children: [
                for (var i = 0; i < achieved.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.space4,
                      ),
                      child: Divider(height: 1),
                    ),
                  _AchievedRow(item: achieved.values.elementAt(i)),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

final class _MilestoneSummary extends StatelessWidget {
  const _MilestoneSummary({
    required this.achieved,
    required this.total,
    this.next,
  });
  final int achieved, total;
  final LearningMilestone? next;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final percent = (achieved / total * 100).round();
    final item = next;
    final remaining = item?.current != null && item?.target != null
        ? item!.target! - item.current!
        : null;
    return NexLingoCard(
      key: const Key('progressMilestonesSummary'),
      borderRadius: BorderRadius.circular(AppRadius.xLarge),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.progressMilestoneJourney,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.space3,
              runSpacing: AppSpacing.space2,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$achieved',
                        style: theme.textTheme.headlineSmall,
                      ),
                      TextSpan(text: ' / ${l.progressMilestoneCount(total)}'),
                    ],
                  ),
                  style: theme.textTheme.bodyMedium,
                ),
                _StatusPill(label: l.todayPlanPercent(percent)),
              ],
            ),
            const SizedBox(height: AppSpacing.space4),
            _ProgressBar(value: achieved / total),
            if (item != null && remaining != null && remaining > 0) ...[
              const SizedBox(height: AppSpacing.space4),
              Text(
                l.progressMilestoneRemaining(
                  _amount(context, item, remaining),
                  progressMilestoneName(context, item),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({required this.item, required this.highlighted});
  final LearningMilestone item;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final percent = progressScore(item.percent);
    final route = _practiceRoute(item);
    final title = progressMilestoneName(context, item);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space3),
      child: NexLingoCard(
        key: ValueKey('progressMilestone-${_id(item)}'),
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        level: NexLingoCardLevel.interactive,
        border: BorderSide(
          color: highlighted
              ? theme.colorScheme.primary.withValues(alpha: .25)
              : theme.colorScheme.outlineVariant.withValues(alpha: .4),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final stacked =
                      constraints.maxWidth < 280 ||
                      MediaQuery.textScalerOf(context).scale(14) > 20;
                  final action = highlighted && route != null
                      ? TextButton.icon(
                          onPressed: () => context.push(route),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                          ),
                          label: Text(l.progressLearnNow),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(0, 32),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            tapTargetSize: MaterialTapTargetSize.padded,
                            backgroundColor: theme.colorScheme.primary
                                .withValues(alpha: .06),
                          ),
                        )
                      : percent != null
                      ? _StatusPill(label: '${percent.round()}%')
                      : null;
                  final heading = Text(
                    title,
                    style: theme.textTheme.titleSmall,
                  );
                  return Flex(
                    direction: stacked ? Axis.vertical : Axis.horizontal,
                    crossAxisAlignment: stacked
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (stacked) heading else Expanded(child: heading),
                      if (action != null) ...[
                        const SizedBox(
                          width: AppSpacing.space2,
                          height: AppSpacing.space2,
                        ),
                        action,
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.space1),
              Text(
                _description(context, item),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.space4),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                children: [
                  if (item.current != null && item.target != null)
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: progressNumber(context, item.current!),
                            style: theme.textTheme.titleSmall,
                          ),
                          TextSpan(
                            text: ' / ${_amount(context, item, item.target!)}',
                          ),
                        ],
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  if (highlighted && percent != null)
                    Text(
                      '${percent.round()}%',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                ],
              ),
              if (percent != null) ...[
                const SizedBox(height: AppSpacing.space2),
                _ProgressBar(
                  value: percent / 100,
                  color: highlighted
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                  label: title,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final class _AchievedRow extends StatelessWidget {
  const _AchievedRow({required this.item});
  final LearningMilestone item;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), success = context.appColors.success;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: success.withValues(alpha: .08),
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space1),
              child: Icon(Icons.check_rounded, color: success, size: 18),
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  progressMilestoneName(context, item),
                  style: theme.textTheme.titleSmall,
                ),
                if (item.achievedAt != null)
                  Text(
                    progressDate(context, item.achievedAt!),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _GroupHeading extends StatelessWidget {
  const _GroupHeading({required this.title, required this.count});
  final String title;
  final int count;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: AppSpacing.space6,
      bottom: AppSpacing.space3,
    ),
    child: Row(
      children: [
        Flexible(
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        const SizedBox(width: AppSpacing.space2),
        _StatusPill(label: '$count'),
      ],
    ),
  );
}

final class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: .04),
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    ),
  );
}

final class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, this.color, this.label});
  final double value;
  final Color? color;
  final String? label;
  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: value,
    minHeight: 6,
    color: color,
    backgroundColor: Theme.of(
      context,
    ).colorScheme.primary.withValues(alpha: .06),
    borderRadius: BorderRadius.circular(AppRadius.pill),
    semanticsLabel: label,
  );
}
