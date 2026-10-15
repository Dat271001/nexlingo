import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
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
    return NexLingoCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.todayPlanProgress,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (percent != null) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(
                l.todayPlanPercent(percent.round()),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.space4),
              PlanProgress(value: percent),
            ],
            const SizedBox(height: AppSpacing.space3),
            Wrap(
              spacing: AppSpacing.space4,
              runSpacing: AppSpacing.space2,
              children: [
                if (plan.completedMinutes case final minutes?)
                  Text(
                    l.todayPlanMinutesDone(minutes),
                    style: theme.textTheme.bodyMedium,
                  ),
                if (plan.estimatedMinutes case final minutes?)
                  Text(
                    l.todayPlanEstimate(minutes),
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class PlanProgress extends StatelessWidget {
  const PlanProgress({required this.value, super.key});
  final double value;
  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: value / 100,
    minHeight: AppSpacing.space2,
    borderRadius: BorderRadius.circular(AppRadius.pill),
    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
    semanticsLabel: context.l10n.todayPlanPercent(value.round()),
  );
}

final class TodayPlanActivityCard extends StatelessWidget {
  const TodayPlanActivityCard({
    required this.activity,
    required this.onOpen,
    this.next = false,
    this.busy = false,
    super.key,
  });
  final TodayPlanActivity activity;
  final VoidCallback onOpen;
  final bool next, busy;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final accent = planAccent(context, activity.type);
    final percent = planPercent(activity.progressPercent);
    final actionable =
        activity.status == PlanActivityStatus.todo ||
        activity.status == PlanActivityStatus.inProgress;
    final unavailable = todayPlanLocation(activity.navigation) == null;
    final label = unavailable && actionable
        ? l.todayPlanUnavailableLabel
        : switch (activity.status) {
            PlanActivityStatus.todo => l.homeBegin,
            PlanActivityStatus.inProgress => l.continueToNext,
            PlanActivityStatus.completed => l.todayPlanDone,
            PlanActivityStatus.removed => l.todayPlanRemoved,
            PlanActivityStatus.unknown => l.todayPlanUnavailableLabel,
          };
    final radius = BorderRadius.circular(AppRadius.large);
    return NexLingoCard(
      borderRadius: radius,
      border: next
          ? BorderSide(color: theme.colorScheme.primary.withValues(alpha: .45))
          : null,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                    child: Icon(planIcon(activity.type), color: accent),
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.space2,
                        runSpacing: AppSpacing.space2,
                        children: [
                          _Tag(
                            label: planCategory(context, activity.type),
                            accent: accent,
                          ),
                          if (activity.estimatedMinutes case final minutes?)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.space1,
                              ),
                              child: Text(
                                l.todayPlanMinutes(minutes),
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          if (activity.priority == PlanPriority.p0 &&
                              activity.reasonCode ==
                                  PlanReason.assignmentOverdue)
                            _Tag(
                              label: l.todayPlanOverdue,
                              accent: theme.colorScheme.error,
                            ),
                          if (activity.priority == PlanPriority.p1 &&
                              activity.reasonCode == PlanReason.assignmentDue)
                            _Tag(label: l.todayPlanDue, accent: accent),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        planTitle(context, activity),
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (activity.status == PlanActivityStatus.inProgress &&
                percent != null) ...[
              const SizedBox(height: AppSpacing.space3),
              PlanProgress(value: percent),
              const SizedBox(height: AppSpacing.space2),
              Wrap(
                spacing: AppSpacing.space3,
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
              ),
            ],
            const SizedBox(height: AppSpacing.space2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    planReason(context, activity.reasonCode),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space2),
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonal(
                      onPressed: actionable && !busy ? onOpen : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        foregroundColor: theme.colorScheme.primary,
                        textStyle: theme.textTheme.labelMedium,
                        minimumSize: const Size(48, 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space3,
                          vertical: AppSpacing.space1,
                        ),
                        tapTargetSize: MaterialTapTargetSize.padded,
                        visualDensity: VisualDensity.standard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                      child: Text(label, textAlign: TextAlign.center),
                    ),
                  ),
                ),
                if (activity.status == PlanActivityStatus.completed) ...[
                  const SizedBox(width: AppSpacing.space2),
                  Icon(Icons.check_circle_outline, color: accent, size: 20),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.accent});
  final String label;
  final Color accent;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: accent.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(AppRadius.small),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space2,
        vertical: AppSpacing.space1,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: accent),
      ),
    ),
  );
}
