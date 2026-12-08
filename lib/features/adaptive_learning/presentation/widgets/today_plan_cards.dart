import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/today_plan.dart';
import '../navigation/today_plan_navigation.dart';
import '../today_plan_presentation.dart';

final class TodayPlanSummaryCard extends StatelessWidget {
  const TodayPlanSummaryCard({required this.plan, super.key});
  final TodayPlan plan;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final percent = planPercent(plan.progressPercent);
    final minutes = planMinutesLabel(context, plan);
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l.todayPlanProgress,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (percent != null) ...[
          const SizedBox(height: AppSpacing.space2),
          Text(
            l.todayPlanPercent(percent.round()),
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
    final duration = minutes == null
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.track_changes_rounded,
                size: 22,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.space2),
              Flexible(
                child: Text(
                  minutes,
                  key: const Key('todayPlanTotalMinutes'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          );
    return NexLingoCard(
      borderRadius: BorderRadius.circular(AppRadius.xLarge),
      border: BorderSide(
        color: theme.colorScheme.primary.withValues(alpha: .12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                if (duration == null) return heading;
                if (constraints.maxWidth < 290 ||
                    MediaQuery.textScalerOf(context).scale(14) > 18) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading,
                      const SizedBox(height: AppSpacing.space2),
                      duration,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(flex: 3, child: heading),
                    const SizedBox(width: AppSpacing.space3),
                    Flexible(flex: 2, child: duration),
                  ],
                );
              },
            ),
            if (percent != null) ...[
              const SizedBox(height: AppSpacing.space4),
              PlanProgress(value: percent),
            ],
          ],
        ),
      ),
    );
  }
}

final class PlanProgress extends StatelessWidget {
  const PlanProgress({required this.value, this.color, super.key});
  final double value;
  final Color? color;
  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
        value: value / 100,
        color: color,
        minHeight: AppSpacing.space2,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        backgroundColor: Theme.of(
          context,
        ).colorScheme.primary.withValues(alpha: .10),
        semanticsLabel: context.l10n.todayPlanPercent(value.round()),
      );
}

final class TodayPlanActivityCard extends StatelessWidget {
  const TodayPlanActivityCard({
    required this.activity,
    required this.onOpen,
    this.next = false,
    this.busy = false,
    this.opening = false,
    super.key,
  });
  final TodayPlanActivity activity;
  final VoidCallback onOpen;
  final bool next, busy, opening;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final accent = planAccent(context, activity.skill);
    final percent = planPercent(activity.progressPercent);
    final completed =
        activity.isCompleted || activity.status == PlanActivityStatus.completed;
    final overdue = activity.reasonCode == PlanReason.assignmentOverdue;
    final actionable = !completed &&
        (activity.status == PlanActivityStatus.todo ||
            activity.status == PlanActivityStatus.inProgress);
    final multiUnit = activity.totalUnits == null || activity.totalUnits! > 1;
    final showProgress =
        multiUnit && percent != null && (actionable || completed);
    final unavailable = todayPlanLocation(activity.navigation) == null;
    final label = completed
        ? l.todayPlanDone
        : unavailable && actionable
            ? l.todayPlanUnavailableLabel
            : switch (activity.status) {
                PlanActivityStatus.todo => l.homeBegin,
                PlanActivityStatus.inProgress => l.continueToNext,
                PlanActivityStatus.completed => l.todayPlanDone,
                PlanActivityStatus.removed => l.todayPlanRemoved,
                PlanActivityStatus.unknown => l.todayPlanUnavailableLabel,
              };
    final radius = BorderRadius.circular(AppRadius.xLarge);
    final cardAccent =
        completed ? context.appColors.success : theme.colorScheme.primary;
    return NexLingoCard(
      borderRadius: radius,
      color: Color.alphaBlend(
        cardAccent.withValues(alpha: .045),
        theme.colorScheme.surface,
      ),
      border: completed
          ? BorderSide(color: context.appColors.success.withValues(alpha: .6))
          : next
              ? BorderSide(
                  color: theme.colorScheme.primary.withValues(alpha: .45))
              : BorderSide(color: cardAccent.withValues(alpha: .16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (overdue)
            Align(
              alignment: Alignment.topRight,
              child: Container(
                key: const Key('todayPlanOverdueBadge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space3,
                  vertical: AppSpacing.space1,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(AppRadius.xLarge),
                    bottomLeft: Radius.circular(AppRadius.medium),
                  ),
                ),
                child: Text(
                  l.todayPlanOverdue,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.space2,
                            runSpacing: AppSpacing.space2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _Tag(
                                label: planSkillLabel(context, activity.skill),
                                icon: planIcon(activity.skill),
                                accent: accent,
                              ),
                              if (activity.estimatedMinutes case final minutes?)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.schedule_rounded,
                                      size: 16,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: AppSpacing.space1),
                                    Flexible(
                                      child: Text(
                                        l.todayPlanMinutes(minutes),
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.space2),
                          Text(
                            planTitle(context, activity),
                            key: ValueKey(
                              'activityTitle-${activity.recommendationId}',
                            ),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            planExplanation(context, activity),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space3),
                    LearningArt(planArtwork(activity.skill), size: 56),
                  ],
                ),
                if (showProgress) ...[
                  const SizedBox(height: AppSpacing.space3),
                  PlanProgress(
                    value: percent,
                    color: completed ? context.appColors.success : null,
                  ),
                ],
                const SizedBox(height: AppSpacing.space1),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final progress = showProgress
                        ? Wrap(
                            spacing: AppSpacing.space3,
                            runSpacing: AppSpacing.space1,
                            children: [
                              Text(
                                l.todayPlanPercent(percent.round()),
                                style: theme.textTheme.labelSmall,
                              ),
                              if (activity.totalUnits != null &&
                                  activity.totalUnits! > 0 &&
                                  activity.completedUnits != null)
                                Text(
                                  l.todayPlanUnits(
                                    activity.completedUnits!,
                                    activity.totalUnits!,
                                  ),
                                  style: theme.textTheme.labelSmall,
                                ),
                            ],
                          )
                        : null;
                    final action = FilledButton(
                      key: ValueKey(
                        'activityAction-${activity.recommendationId}',
                      ),
                      onPressed: actionable && !busy ? onOpen : null,
                      style: FilledButton.styleFrom(
                        disabledBackgroundColor: opening
                            ? theme.colorScheme.primary
                            : completed
                                ? context.appColors.success
                                    .withValues(alpha: .1)
                                : null,
                        disabledForegroundColor:
                            completed ? context.appColors.success : null,
                        backgroundColor: unavailable
                            ? theme.colorScheme.primary.withValues(alpha: .08)
                            : theme.colorScheme.primary,
                        foregroundColor: unavailable
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onPrimary,
                        textStyle: theme.textTheme.labelMedium,
                        minimumSize: const Size(48, 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space3,
                          vertical: AppSpacing.space1,
                        ),
                        tapTargetSize: MaterialTapTargetSize.padded,
                        visualDensity: VisualDensity.standard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Visibility(
                            visible: !opening,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: Text(label, textAlign: TextAlign.center),
                          ),
                          if (opening)
                            SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                        ],
                      ),
                    );
                    if (progress == null) {
                      return Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: action,
                      );
                    }
                    if (constraints.maxWidth < 280 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          progress,
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: action,
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: progress),
                        const SizedBox(width: AppSpacing.space2),
                        Flexible(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: action,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.icon, required this.accent});
  final String label;
  final IconData icon;
  final Color accent;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: accent.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space2,
            vertical: AppSpacing.space1,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: accent),
              const SizedBox(width: AppSpacing.space1),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: accent),
              ),
            ],
          ),
        ),
      );
}
