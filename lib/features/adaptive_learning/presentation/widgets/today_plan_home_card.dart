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
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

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
  Widget build(BuildContext context) {
    Widget summary(TodayPlanState state) => TodayPlanSummary(
      state: state,
      onOpen: () => context.push(AppRoutes.todayPlan),
      onRetry: _cubit?.refresh,
    );
    return _cubit == null
        ? summary(const TodayPlanState(status: TodayPlanStatus.empty))
        : BlocBuilder<TodayPlanCubit, TodayPlanState>(
            bloc: _cubit,
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppErrorFeedback(
                  message: state.failure == null
                      ? null
                      : state.plan == null
                      ? context.l10n.todayPlanError
                      : context.l10n.todayPlanRefreshError,
                  errorIdentity: state.failure,
                ),
                summary(state),
              ],
            ),
          );
  }
}

/// Learning data stays independent of the decorative seasonal header.
final class TodayPlanSummary extends StatelessWidget {
  const TodayPlanSummary({
    required this.state,
    this.onOpen,
    this.onRetry,
    super.key,
  });
  final TodayPlanState state;
  final VoidCallback? onOpen, onRetry;

  @override
  Widget build(BuildContext context) {
    final plan = state.plan;
    final l = context.l10n;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final loading =
        plan == null &&
        (state.status == TodayPlanStatus.initial ||
            state.status == TodayPlanStatus.loading);
    final percent = planPercent(plan?.progressPercent);
    final headline = plan == null
        ? (state.status == TodayPlanStatus.empty
              ? l.todayPlanEmpty
              : l.homeReadyToBegin)
        : plan.isCompleted
        ? l.todayPlanCompleted
        : plan.activities.isEmpty
        ? l.todayPlanEmpty
        : (percent ?? 0) > 0
        ? l.vocabContinueLearning
        : l.homeReadyToBegin;
    final minutes = switch ((plan?.completedMinutes, plan?.budgetMinutes)) {
      (final done?, final budget?) when budget > 0 =>
        l.todayPlanMinutesProgress(done, budget),
      (final done?, _) => l.todayPlanMinutesDone(done),
      (_, final budget?) => l.todayPlanBudget(budget),
      _ =>
        plan?.estimatedMinutes == null
            ? null
            : l.todayPlanEstimate(plan!.estimatedMinutes!),
    };
    final actionLabel = plan == null
        ? (loading ? l.homeBegin : l.tryAgain)
        : plan.isCompleted
        ? l.todayPlanReview
        : plan.activities.isEmpty
        ? l.todayPlanView
        : (percent ?? 0) > 0
        ? l.continueToNext
        : l.homeBegin;
    final description = plan?.isCompleted == true
        ? l.todayPlanCompletedBody
        : state.status == TodayPlanStatus.empty ||
              plan?.activities.isEmpty == true
        ? l.todayPlanEmptyBody
        : l.homeBuildHabit;
    final progress = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading)
          NexLingoSkeleton(
            label: l.todayPlanTitle,
            child: const SkeletonBox(width: 112, height: 16),
          )
        else if (minutes != null)
          Text(
            minutes,
            key: const Key('homePlanMinutes'),
            style: text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
        if (loading || percent != null) ...[
          if (loading || minutes != null)
            const SizedBox(height: AppSpacing.space2),
          if (loading)
            NexLingoSkeleton(
              label: l.todayPlanProgress,
              child: const SkeletonBox(
                key: Key('homePlanProgressLoading'),
                height: 6,
                width: double.infinity,
              ),
            )
          else
            TweenAnimationBuilder<double>(
              tween: Tween(begin: percent! / 100, end: percent / 100),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              builder: (context, value, _) => LinearProgressIndicator(
                key: const Key('homePlanProgress'),
                value: value,
                minHeight: 6,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                semanticsLabel: l.todayPlanProgress,
                semanticsValue: NumberFormat.percentPattern(
                  Localizations.localeOf(context).toLanguageTag(),
                ).format(percent / 100),
              ),
            ),
        ],
      ],
    );
    final action = FilledButton.tonalIcon(
      key: const Key('homePlanAction'),
      onPressed: loading
          ? null
          : plan == null
          ? onRetry
          : onOpen,
      style: FilledButton.styleFrom(
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.primary,
        minimumSize: const Size(0, AppMetrics.touchTarget),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space2,
        ),
        textStyle: text.labelMedium?.copyWith(fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
      icon: const Icon(Icons.arrow_forward_rounded, size: AppMetrics.iconSmall),
      iconAlignment: IconAlignment.end,
      label: Text(actionLabel, textAlign: TextAlign.center),
    );
    return GestureDetector(
      onTap: plan == null ? null : onOpen,
      excludeFromSemantics: true,
      child: NexLingoCard(
        key: const Key('homeHeroSurface'),
        level: NexLingoCardLevel.interactive,
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.x2Large),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.todayPlanTitle,
                style: text.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.space1),
              Text(
                headline,
                key: const Key('homeHeroTitle'),
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.space1),
              Text(
                description,
                key: const Key('homePlanDescription'),
                style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.space3),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stacked =
                      constraints.maxWidth < 270 ||
                      MediaQuery.textScalerOf(context).scale(14) > 18;
                  return stacked
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            progress,
                            const SizedBox(height: AppSpacing.space2),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: action,
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(child: progress),
                            const SizedBox(width: AppSpacing.space4),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: constraints.maxWidth * .52,
                              ),
                              child: action,
                            ),
                          ],
                        );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
