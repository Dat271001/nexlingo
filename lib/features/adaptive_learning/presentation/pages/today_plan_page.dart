import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/system_ui/status_bar_region.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../domain/entities/today_plan.dart';
import '../bloc/today_plan_cubit.dart';
import '../navigation/today_plan_navigation.dart';
import '../today_plan_presentation.dart';
import '../widgets/today_plan_cards.dart';

final class TodayPlanPage extends StatefulWidget {
  const TodayPlanPage({
    required this.cubit,
    this.logger = const NoopAppLogger(),
    super.key,
  });
  final TodayPlanCubit cubit;
  final AppLogger logger;
  @override
  State<TodayPlanPage> createState() => _TodayPlanPageState();
}

final class _TodayPlanPageState extends State<TodayPlanPage> {
  bool _opening = false;
  @override
  void initState() {
    super.initState();
    unawaited(widget.cubit.ensureLoaded());
  }

  Future<void> _open(TodayPlanActivity activity) async {
    if (_opening) return;
    final location = todayPlanLocation(activity.navigation);
    if (location == null) {
      widget.logger.warning(
        'Today Plan destination unavailable; no navigation performed.',
      );
      AppNotification.showError(message: context.l10n.todayPlanUnavailable);
      return;
    }
    setState(() => _opening = true);
    try {
      await context.push<void>(location);
      if (mounted) await widget.cubit.refresh();
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return StatusBarRegion(
      backgroundColor: theme.colorScheme.surface,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: SafeArea(
          child: BlocBuilder<TodayPlanCubit, TodayPlanState>(
            bloc: widget.cubit,
            builder: (context, state) {
              final plan = state.plan;
              final inlineBudget =
                  MediaQuery.sizeOf(context).width >= 375 &&
                  MediaQuery.textScalerOf(context).scale(16) <= 20;
              final budget = plan?.budgetMinutes == null
                  ? null
                  : Chip(
                      label: Text(l.todayPlanMinutes(plan!.budgetMinutes!)),
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                      backgroundColor: theme.colorScheme.primaryContainer,
                      side: BorderSide.none,
                    );
              return RefreshIndicator(
                onRefresh: widget.cubit.refresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.all(AppSpacing.space5),
                      sliver: SliverToBoxAdapter(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: ContentConstraints.readableMaxWidth,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    IconButton.outlined(
                                      onPressed: () => context.canPop()
                                          ? context.pop()
                                          : context.go(AppRoutes.home),
                                      tooltip: MaterialLocalizations.of(
                                        context,
                                      ).backButtonTooltip,
                                      icon: const Icon(Icons.arrow_back),
                                    ),
                                    const SizedBox(width: AppSpacing.space3),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l.todayPlanTitle,
                                            style: theme.textTheme.titleLarge,
                                          ),
                                          if (plan != null) ...[
                                            const SizedBox(
                                              height: AppSpacing.space1,
                                            ),
                                            Text(
                                              planDate(context, plan.date),
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (inlineBudget && budget != null) ...[
                                      const SizedBox(width: AppSpacing.space2),
                                      budget,
                                    ],
                                  ],
                                ),
                                if (!inlineBudget && budget != null)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: budget,
                                  ),
                                const SizedBox(height: AppSpacing.space5),
                                AppErrorFeedback(
                                  message: state.failure == null
                                      ? null
                                      : plan == null
                                      ? l.todayPlanError
                                      : l.todayPlanRefreshError,
                                  errorIdentity: state.failure,
                                ),
                                if (plan == null && state.failure == null)
                                  NexLingoSkeleton(
                                    label: l.todayPlanTitle,
                                    rows: 4,
                                  ),
                                if (plan == null && state.failure != null)
                                  TextButton.icon(
                                    onPressed: widget.cubit.refresh,
                                    icon: const Icon(Icons.refresh),
                                    label: Text(l.tryAgain),
                                  ),
                                if (plan != null) ...[
                                  TodayPlanSummaryCard(plan: plan),
                                  const SizedBox(height: AppSpacing.space6),
                                  if (plan.activities.isNotEmpty) ...[
                                    Text(
                                      l.todayPlanActivities,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: AppSpacing.space4),
                                    for (final activity in plan.activities)
                                      Padding(
                                        key: ValueKey(
                                          activity.recommendationId,
                                        ),
                                        padding: const EdgeInsets.only(
                                          bottom: AppSpacing.space3,
                                        ),
                                        child: TodayPlanActivityCard(
                                          activity: activity,
                                          busy: _opening,
                                          next:
                                              activity.recommendationId ==
                                              plan.nextRecommendationId,
                                          onOpen: () => _open(activity),
                                        ),
                                      ),
                                  ],
                                  if (plan.isCompleted)
                                    AppEmptyState(
                                      title: l.todayPlanCompleted,
                                      message: l.todayPlanCompletedBody,
                                      icon: Icons.check_circle_outline,
                                    ),
                                  if (!plan.isCompleted &&
                                      plan.activities.isEmpty) ...[
                                    AppEmptyState(
                                      title: l.todayPlanEmpty,
                                      message: l.todayPlanEmptyBody,
                                      icon: Icons.event_available_outlined,
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        await context.push<void>(
                                          AppRoutes.roadmap,
                                        );
                                        if (mounted) {
                                          await widget.cubit.refresh();
                                        }
                                      },
                                      child: Text(l.roadmapTab),
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
