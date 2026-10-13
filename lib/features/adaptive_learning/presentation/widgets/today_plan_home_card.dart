import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../bloc/today_plan_cubit.dart';
import '../today_plan_presentation.dart';

final class TodayPlanHomeCard extends StatefulWidget {
  const TodayPlanHomeCard({super.key});
  @override
  State<TodayPlanHomeCard> createState() => _TodayPlanHomeCardState();
}

final class _TodayPlanHomeCardState extends State<TodayPlanHomeCard> {
  TodayPlanCubit? _cubit;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit = context.read<TodayPlanCubit?>();
    unawaited(_cubit?.ensureLoaded());
  }

  @override
  Widget build(BuildContext context) => _cubit == null
      ? const SizedBox.shrink()
      : BlocBuilder<TodayPlanCubit, TodayPlanState>(
          bloc: _cubit,
          builder: (context, state) {
            final plan = state.plan;
            final l = context.l10n;
            final colors = Theme.of(context).colorScheme;
            final theme = Theme.of(context).textTheme;
            final loading = plan == null && state.failure == null;
            void open() => context.push(AppRoutes.todayPlan);
            final percent = planPercent(plan?.progressPercent);
            final headline = plan == null
                ? l.homeReadyToBegin
                : plan.isCompleted
                ? l.todayPlanCompleted
                : plan.activities.isEmpty
                ? l.todayPlanEmpty
                : (percent ?? 0) > 0
                ? l.vocabContinueLearning
                : l.homeReadyToBegin;
            final minutes = switch ((
              plan?.completedMinutes,
              plan?.budgetMinutes,
            )) {
              (final done?, final budget?) when budget > 0 =>
                l.todayPlanMinutesProgress(done, budget),
              (final done?, _) => l.todayPlanMinutesDone(done),
              (_, final budget?) => l.todayPlanBudget(budget),
              _ =>
                plan?.estimatedMinutes == null
                    ? null
                    : l.todayPlanEstimate(plan!.estimatedMinutes!),
            };
            final summary = Row(
              children: [
                if (percent != null || loading) ...[
                  if (loading)
                    SizedBox.square(
                      key: const Key('homePlanRingLoading'),
                      dimension: MediaQuery.textScalerOf(context).scale(12) > 18
                          ? AppSpacing.space20
                          : AppSpacing.space16,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Positioned.fill(
                            child: ClipOval(
                              child: SkeletonBox(height: AppSpacing.space16),
                            ),
                          ),
                          Positioned.fill(
                            left: 6,
                            top: 6,
                            right: 6,
                            bottom: 6,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          const SkeletonBox(
                            width: AppSpacing.space6,
                            height: AppSpacing.space3,
                          ),
                        ],
                      ),
                    )
                  else
                    _PlanProgressRing(percent: percent!),
                  const SizedBox(width: AppSpacing.space3),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (loading) ...[
                        const SkeletonLine(fraction: .7),
                        const SizedBox(height: AppSpacing.space1),
                      ] else if (minutes != null) ...[
                        Text(
                          minutes,
                          key: const Key('homePlanMinutes'),
                          style: theme.labelLarge?.copyWith(
                            color: colors.onPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space1),
                      ],
                      Text(
                        plan?.isCompleted == true
                            ? l.todayPlanDone
                            : l.homeBuildHabit,
                        style: theme.bodySmall?.copyWith(
                          color: colors.onPrimary.withValues(alpha: .85),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
            final action = FilledButton.icon(
              key: const Key('homePlanAction'),
              onPressed: loading
                  ? null
                  : plan == null
                  ? _cubit!.refresh
                  : open,
              style: FilledButton.styleFrom(
                backgroundColor: colors.onPrimary,
                foregroundColor: colors.primary,
                disabledBackgroundColor: colors.onPrimary,
                disabledForegroundColor: colors.primary.withValues(alpha: .6),
                minimumSize: const Size(0, AppMetrics.homeCompactButtonHeight),
                tapTargetSize: MaterialTapTargetSize.padded,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space3,
                  vertical: AppSpacing.space2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                textStyle: theme.labelMedium,
              ),
              icon: const Icon(
                Icons.arrow_forward_rounded,
                size: AppMetrics.iconSmall,
              ),
              iconAlignment: IconAlignment.end,
              label: Text(
                plan == null
                    ? (loading ? l.homeBegin : l.tryAgain)
                    : plan.isCompleted
                    ? l.todayPlanReview
                    : plan.activities.isEmpty
                    ? l.todayPlanView
                    : (percent ?? 0) > 0
                    ? l.continueToNext
                    : l.homeBegin,
                textAlign: TextAlign.center,
              ),
            );
            final radius = BorderRadius.circular(AppRadius.x3Large);
            final card = Material(
              key: const Key('homeHeroSurface'),
              color: colors.primary,
              elevation: 2,
              shadowColor: colors.shadow.withValues(
                alpha: AppMetrics.raisedCardShadowOpacity,
              ),
              surfaceTintColor: Colors.transparent,
              borderRadius: radius,
              child: InkWell(
                onTap: plan == null ? null : open,
                borderRadius: radius,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: DefaultTextStyle(
                    style: theme.bodyMedium!.copyWith(color: colors.onPrimary),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.todayPlanTitle,
                                    style: theme.labelLarge?.copyWith(
                                      color: colors.onPrimary.withValues(
                                        alpha: .85,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.space1),
                                  Text(
                                    headline,
                                    key: const Key('homeHeroTitle'),
                                    style: theme.titleLarge?.copyWith(
                                      color: colors.onPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space3),
                            ExcludeSemantics(
                              child: Container(
                                width: AppMetrics.homePlanIconSize,
                                height: AppMetrics.homePlanIconSize,
                                decoration: BoxDecoration(
                                  color: colors.onPrimary.withValues(
                                    alpha: .16,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.medium,
                                  ),
                                ),
                                child: Icon(
                                  Icons.my_location_outlined,
                                  color: colors.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space4),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final stacked =
                                constraints.maxWidth <
                                    AppMetrics.homeInlineActionsMinWidth ||
                                MediaQuery.textScalerOf(context).scale(14) > 18;
                            return stacked
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      summary,
                                      const SizedBox(height: AppSpacing.space2),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: action,
                                      ),
                                    ],
                                  )
                                : Row(
                                    children: [
                                      Expanded(child: summary),
                                      const SizedBox(width: AppSpacing.space3),
                                      action,
                                    ],
                                  );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppErrorFeedback(
                  message: state.failure == null
                      ? null
                      : plan == null
                      ? l.todayPlanError
                      : l.todayPlanRefreshError,
                  errorIdentity: state.failure,
                ),
                if (loading)
                  NexLingoSkeleton(label: l.todayPlanTitle, child: card)
                else
                  card,
              ],
            );
          },
        );
}

final class _PlanProgressRing extends StatelessWidget {
  const _PlanProgressRing({required this.percent});
  final double percent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final largeText = MediaQuery.textScalerOf(context).scale(12) > 18;
    final label = NumberFormat.percentPattern(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(percent / 100);
    return Semantics(
      label: context.l10n.todayPlanProgress,
      value: label,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: largeText ? AppSpacing.space20 : AppSpacing.space16,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  key: const Key('homePlanProgressRing'),
                  value: percent / 100,
                  strokeWidth: 6,
                  strokeCap: StrokeCap.round,
                  color: colors.onPrimary,
                  backgroundColor: colors.onPrimary.withValues(alpha: .25),
                ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
