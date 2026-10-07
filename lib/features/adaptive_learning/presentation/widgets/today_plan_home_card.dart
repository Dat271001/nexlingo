import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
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
            if (plan == null) {
              return Column(
                children: [
                  if (state.failure == null)
                    NexLingoSkeleton(label: l.todayPlanTitle, rows: 2)
                  else ...[
                    AppErrorFeedback(
                      message: l.todayPlanError,
                      errorIdentity: state.failure,
                    ),
                    TextButton.icon(
                      onPressed: _cubit!.refresh,
                      icon: const Icon(Icons.refresh),
                      label: Text(l.tryAgain),
                    ),
                  ],
                ],
              );
            }
            void open() => context.push(AppRoutes.todayPlan);
            final percent = planPercent(plan.progressPercent);
            final headline = plan.isCompleted
                ? l.todayPlanCompleted
                : plan.activities.isEmpty
                ? l.todayPlanEmpty
                : (percent ?? 0) > 0
                ? l.todayPlanContinue
                : l.homeReadyToBegin;
            final radius = BorderRadius.circular(AppRadius.xLarge);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppErrorFeedback(
                  message: state.failure == null
                      ? null
                      : l.todayPlanRefreshError,
                  errorIdentity: state.failure,
                ),
                Material(
                  key: const Key('homeHeroSurface'),
                  color: colors.primary,
                  elevation: 2,
                  borderRadius: radius,
                  child: InkWell(
                    onTap: open,
                    borderRadius: radius,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space5),
                      child: DefaultTextStyle(
                        style: theme.bodyMedium!.copyWith(
                          color: colors.onPrimary,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.todayPlanTitle,
                              style: theme.labelLarge?.copyWith(
                                color: colors.onPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space2),
                            Text(
                              headline,
                              key: const Key('homeHeroTitle'),
                              style: theme.titleLarge?.copyWith(
                                color: colors.onPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space4),
                            if (percent != null) ...[
                              Text(
                                l.todayPlanPercent(percent.round()),
                                style: theme.titleMedium?.copyWith(
                                  color: colors.onPrimary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.space2),
                              LinearProgressIndicator(
                                value: percent / 100,
                                color: colors.onPrimary,
                                backgroundColor: colors.onPrimary.withValues(
                                  alpha: .2,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                minHeight: 6,
                              ),
                              const SizedBox(height: AppSpacing.space3),
                            ],
                            Wrap(
                              spacing: AppSpacing.space3,
                              runSpacing: AppSpacing.space2,
                              children: [
                                if (plan.completedMinutes case final minutes?)
                                  Text(l.todayPlanMinutesDone(minutes)),
                                if (plan.estimatedMinutes case final minutes?)
                                  Text(l.todayPlanEstimate(minutes)),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.space2),
                            Row(
                              children: [
                                Expanded(
                                  child: plan.budgetMinutes == null
                                      ? const SizedBox.shrink()
                                      : Text(
                                          l.todayPlanBudget(
                                            plan.budgetMinutes!,
                                          ),
                                        ),
                                ),
                                const SizedBox(width: AppSpacing.space2),
                                Flexible(
                                  child: FilledButton(
                                    key: const Key('homePlanAction'),
                                    onPressed: open,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: colors.onPrimary,
                                      foregroundColor: colors.primary,
                                    ),
                                    child: Text(
                                      plan.isCompleted
                                          ? l.todayPlanReview
                                          : l.todayPlanView,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
}
