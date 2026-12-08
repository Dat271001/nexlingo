import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/motion/motion_widgets.dart';
import 'package:nexlingo/features/learning/domain/learning_module_type.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/navigation/assignment_navigation.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/system_ui/status_bar_region.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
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
    this.assignmentRepository,
    super.key,
  });
  final TodayPlanCubit cubit;
  final AppLogger logger;
  final MinigameRepository? assignmentRepository;
  @override
  State<TodayPlanPage> createState() => _TodayPlanPageState();
}

final class _TodayPlanPageState extends State<TodayPlanPage> {
  bool _opening = false;
  String? _openingId;
  @override
  void initState() {
    super.initState();
    unawaited(widget.cubit.ensureLoaded());
  }

  Future<void> _open(TodayPlanActivity activity) async {
    if (_opening) return;
    var location = todayPlanLocation(activity.navigation);
    if (location == null) {
      widget.logger.warning(
        'Today Plan destination unavailable; no navigation performed.',
      );
      AppNotification.showError(message: context.l10n.todayPlanUnavailable);
      return;
    }
    setState(() {
      _opening = true;
      _openingId = activity.recommendationId;
    });
    try {
      WordAssignment? assignment;
      if (activity.navigation
          case AssignmentDestination(
            :final courseId,
            :final assignmentId,
          )) {
        final repository = widget.assignmentRepository;
        if (repository != null) {
          var page = 0;
          while (mounted) {
            final result = await repository.courseAssignments(
              courseId,
              page: page,
            );
            if (!mounted) return;
            if (result.isFailure) {
              AppNotification.showError(
                message: context.l10n.todayPlanUnavailable,
              );
              return;
            }
            final data = result.dataOrNull!;
            assignment = data.items
                .where(
                  (item) =>
                      item.courseId == courseId && item.id == assignmentId,
                )
                .firstOrNull;
            if (assignment != null || !data.hasMore || data.page != page) break;
            page++;
          }
          if (!mounted) return;
          if (assignment == null) {
            AppNotification.showError(
              message: context.l10n.todayPlanUnavailable,
            );
            return;
          }
          final skillExercise =
              assignment.learningType.engine == LearningEngine.exercise;
          if (!skillExercise || assignment.submissionStatus == null) {
            location = assignmentPracticeLocation(assignment) ?? location;
          }
        }
      }
      if (!mounted) return;
      await context.push<void>(location, extra: assignment);
      if (mounted) {
        setState(() {
          _opening = false;
          _openingId = null;
        });
        unawaited(widget.cubit.refresh());
      }
    } finally {
      if (mounted && _opening) {
        setState(() {
          _opening = false;
          _openingId = null;
        });
      }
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
              return Column(
                children: [
                  _PlanHeader(plan: plan),
                  Expanded(
                    child: NexLingoRefreshIndicator(
                      onRefresh: widget.cubit.refresh,
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.space5,
                              AppSpacing.space5,
                              AppSpacing.space5,
                              0,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth:
                                        ContentConstraints.readableMaxWidth,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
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
                                        MotionReveal(
                                          child: TodayPlanSummaryCard(
                                            plan: plan,
                                          ),
                                        ),
                                        const SizedBox(
                                          height: AppSpacing.space6,
                                        ),
                                        if (plan.activities.isNotEmpty) ...[
                                          Semantics(
                                            header: true,
                                            child: Text(
                                              l.todayPlanActivities,
                                              style: theme.textTheme.titleSmall,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: AppSpacing.space4,
                                          ),
                                        ],
                                        if (plan.activities.isEmpty) ...[
                                          AppEmptyState(
                                            title: l.todayPlanEmpty,
                                            message: l.todayPlanEmptyBody,
                                            icon:
                                                Icons.event_available_outlined,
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
                          if (plan != null && plan.activities.isNotEmpty)
                            SliverList.builder(
                              itemCount: plan.activities.length,
                              itemBuilder: (context, index) {
                                final activity = plan.activities[index];
                                return Padding(
                                  key: ValueKey(activity.recommendationId),
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.space5,
                                    0,
                                    AppSpacing.space5,
                                    AppSpacing.space3,
                                  ),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth:
                                            ContentConstraints.readableMaxWidth,
                                      ),
                                      child: TodayPlanActivityCard(
                                        activity: activity,
                                        busy: _opening,
                                        opening: _openingId ==
                                            activity.recommendationId,
                                        next: activity.recommendationId ==
                                            plan.nextRecommendationId,
                                        onOpen: () => _open(activity),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          if (plan != null &&
                              plan.isCompleted &&
                              plan.activities.isNotEmpty)
                            SliverToBoxAdapter(
                              child: AppEmptyState(
                                title: l.todayPlanCompleted,
                                message: l.todayPlanCompletedBody,
                                icon: Icons.check_circle_outline,
                              ),
                            ),
                          const SliverToBoxAdapter(
                            child: SizedBox(height: AppSpacing.space5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

final class _PlanHeader extends StatelessWidget {
  const _PlanHeader({this.plan});
  final TodayPlan? plan;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ContentConstraints.readableMaxWidth,
          ),
          child: Padding(
            key: const Key('todayPlanPinnedHeader'),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space4,
              vertical: AppSpacing.space3,
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go(AppRoutes.home),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back),
                ),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.todayPlanTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (plan != null) ...[
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          planDate(context, plan!.date),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
