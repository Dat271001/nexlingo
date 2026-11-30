import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/navigation/today_plan_navigation.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/today_plan_presentation.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/progress/presentation/learning_progress_cubit.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import 'home_quick_actions.dart';

final class HomeLearningRhythm extends StatelessWidget {
  const HomeLearningRhythm({required this.section, super.key});
  final ProgressSection<LearningProgressSummary> section;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final cold = section.loading && section.data == null;
    final formatter = NumberFormat.compact(
      locale: Localizations.localeOf(context).toLanguageTag(),
    );
    final metrics = [
      (
        id: 'streak',
        label: l.homeStreak,
        value: section.data?.streak,
        artwork: LearningArtwork.streak,
        color: context.appColors.warning,
      ),
      (
        id: 'minutes',
        label: l.homeTodayMinutes,
        value: section.data?.todayMinutes,
        artwork: LearningArtwork.studyTime,
        color: theme.colorScheme.primary,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppErrorFeedback(
          message: section.failure == null ? null : l.homeStatsError,
          errorIdentity: section.failure,
        ),
        IntrinsicHeight(
          key: const Key('homeJourneyMetrics'),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < metrics.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: NexLingoCard(
                    level: NexLingoCardLevel.featured,
                    shadowColor: metrics[i].color.withValues(alpha: .22),
                    color: Color.alphaBlend(
                      metrics[i].color.withValues(alpha: .06),
                      theme.colorScheme.surface,
                    ),
                    border: BorderSide(
                      color: metrics[i].color.withValues(alpha: .12),
                    ),
                    child: Padding(
                      key: Key('homeMetric-${metrics[i].id}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space2,
                        vertical: AppSpacing.space1,
                      ),
                      child: _RhythmMetric(
                        id: metrics[i].id,
                        label: metrics[i].label,
                        artwork: metrics[i].artwork,
                        loading: cold,
                        value: metrics[i].value == null
                            ? '\u2014'
                            : formatter.format(metrics[i].value),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

final class _RhythmMetric extends StatelessWidget {
  const _RhythmMetric({
    required this.id,
    required this.label,
    required this.artwork,
    required this.loading,
    required this.value,
  });
  final String id, label, value;
  final LearningArtwork artwork;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inline =
        MediaQuery.sizeOf(context).width >= 360 &&
        MediaQuery.textScalerOf(context).scale(14) <= 18;
    final art = LearningArt(artwork, key: Key('homeMetricArt-$id'), size: 36);
    final number = loading
        ? NexLingoSkeleton(
            key: Key('homeMetricLoading-$id'),
            child: const SkeletonBox(width: 36, height: 20),
          )
        : Text(
            value,
            key: Key('homeMetricValue-$id'),
            textAlign: inline ? TextAlign.start : TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          );
    final caption = Text(
      label,
      key: Key('homeMetricLabel-$id'),
      textAlign: inline ? TextAlign.start : TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11, height: 1.3),
    );
    if (inline) {
      return Row(
        children: [
          art,
          const SizedBox(width: AppSpacing.space1),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [number, caption],
            ),
          ),
        ],
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            art,
            const SizedBox(width: AppSpacing.space2),
            Flexible(child: number),
          ],
        ),
        const SizedBox(height: AppSpacing.space1),
        caption,
      ],
    );
  }
}

final class HomeLearningFocus extends StatelessWidget {
  const HomeLearningFocus({
    required this.section,
    this.planSnapshot,
    this.showContinueLearning = true,
    this.showSuggestions = true,
    super.key,
  });
  final VocabularyHomeSection<VocabularySummary> section;
  final TodayPlanState? planSnapshot;
  final bool showContinueLearning;
  final bool showSuggestions;

  @override
  Widget build(BuildContext context) {
    if (planSnapshot case final snapshot?) return _content(context, snapshot);
    final plan = context.read<TodayPlanCubit?>();
    if (plan == null) {
      return _content(
        context,
        const TodayPlanState(status: TodayPlanStatus.empty),
      );
    }
    return BlocBuilder<TodayPlanCubit, TodayPlanState>(
      bloc: plan,
      builder: _content,
    );
  }

  Widget _content(BuildContext context, TodayPlanState state) {
    final l = context.l10n;
    final feedback = AppErrorFeedback(
      message: section.failure == null ? null : l.homeReviewError,
      errorIdentity: section.failure,
    );
    if (!showContinueLearning && !showSuggestions) return feedback;
    final remaining = state.plan?.isCompleted == true
        ? const <TodayPlanActivity>[]
        : state.plan?.activities
                  .where(
                    (item) =>
                        !item.isCompleted &&
                        (item.status == PlanActivityStatus.inProgress ||
                            item.status == PlanActivityStatus.todo),
                  )
                  .toList() ??
              const <TodayPlanActivity>[];
    final playable = remaining.where(
      (item) => todayPlanLocation(item.navigation) != null,
    );
    final activity =
        playable
            .where((item) => item.status == PlanActivityStatus.inProgress)
            .firstOrNull ??
        playable
            .where(
              (item) =>
                  item.recommendationId == state.plan?.nextRecommendationId,
            )
            .firstOrNull ??
        playable.firstOrNull;
    final due = section.data?.dueTodayCount;
    final pendingPlan =
        state.plan == null &&
        (state.status == TodayPlanStatus.initial ||
            state.status == TodayPlanStatus.loading);
    final pendingReview = section.data == null && section.loading;
    final waiting = activity == null && (pendingPlan || pendingReview);
    final showCard = activity != null || (due != null && due > 0);
    final completed = state.plan?.isCompleted == true && due == 0;
    final caughtUp = due == 0 && state.plan != null && remaining.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        feedback,
        if (showContinueLearning) ...[
          const SizedBox(height: AppSpacing.space5),
          Text(
            l.vocabContinueLearning,
            key: const Key('homeContinueSection'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.space3),
          if (waiting)
            const NexLingoSkeleton(
              child: NexLingoCard(
                key: Key('homeFocusLoading'),
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLine(fraction: .65),
                      SizedBox(height: 12),
                      SkeletonLine(fraction: .85),
                      SizedBox(height: 16),
                      SkeletonBox(width: 100, height: 40),
                    ],
                  ),
                ),
              ),
            )
          else if (showCard)
            _FocusCard(
              title: activity == null
                  ? l.homeReviewDueTitle(due!)
                  : planTitle(context, activity),
              subtitle: activity == null
                  ? l.homeReviewDueSubtitle
                  : planCategory(context, activity.type),
              artwork: switch (activity?.type) {
                PlanActivityType.assignment => LearningArtwork.assignment,
                PlanActivityType.speaking => LearningArtwork.conversation,
                PlanActivityType.pronunciation => LearningArtwork.pronunciation,
                PlanActivityType.vocabularyTopic => LearningArtwork.vocabulary,
                PlanActivityType.roadmapModule => LearningArtwork.roadmap,
                PlanActivityType.unknown => LearningArtwork.roadmap,
                PlanActivityType.skillExercise => LearningArtwork.assignment,
                PlanActivityType.vocabularyReview ||
                null => LearningArtwork.flashcards,
              },
              showArrow: activity?.status != PlanActivityStatus.inProgress,
              action: activity == null
                  ? l.homeReviewNow
                  : activity.status == PlanActivityStatus.todo
                  ? l.homeBegin
                  : l.continueToNext,
              route: activity == null
                  ? AppRoutes.vocabularyReview
                  : todayPlanLocation(activity.navigation)!,
            )
          else
            _FocusCard(
              title: completed
                  ? l.todayPlanCompleted
                  : caughtUp
                  ? l.homeNoDueWords
                  : l.homeTodayPlanQuestion,
              subtitle: completed
                  ? l.todayPlanCompletedBody
                  : caughtUp
                  ? l.homeNoDueWordsBody
                  : l.homeTodayPlanDiscover,
              artwork: completed
                  ? LearningArtwork.mastery
                  : LearningArtwork.flashcards,
              action: caughtUp ? l.homeDiscover : l.todayPlanView,
              showArrow: !caughtUp,
              route: caughtUp ? AppRoutes.vocabularyWords : AppRoutes.todayPlan,
            ),
        ],
        if (showSuggestions) HomeQuickActions(due: due),
      ],
    );
  }
}

final class _FocusCard extends StatefulWidget {
  const _FocusCard({
    required this.title,
    required this.subtitle,
    required this.action,
    required this.route,
    required this.artwork,
    this.showArrow = true,
  });
  final String title, subtitle, action, route;
  final LearningArtwork artwork;
  final bool showArrow;
  @override
  State<_FocusCard> createState() => _FocusCardState();
}

final class _FocusCardState extends State<_FocusCard> {
  bool _opening = false;
  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await context.push<void>(widget.route);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.title,
          key: const Key('homeContinueTitle'),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(
          widget.subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
    final action = FilledButton.tonalIcon(
      key: const Key('homeContinueAction'),
      onPressed: _opening ? null : _open,
      style: FilledButton.styleFrom(
        backgroundColor: Color.alphaBlend(
          theme.colorScheme.primary.withValues(alpha: .10),
          theme.colorScheme.surface,
        ),
        foregroundColor: theme.colorScheme.primary,
        minimumSize: const Size(0, 40),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space2,
        ),
        textStyle: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        shape: const StadiumBorder(),
      ),
      iconAlignment: IconAlignment.end,
      icon: widget.showArrow
          ? const Icon(Icons.arrow_forward_rounded, size: 18)
          : null,
      label: Text(widget.action, textAlign: TextAlign.center),
    );
    return NexLingoCard(
      key: const Key('homeContinueCard'),
      level: NexLingoCardLevel.featured,
      shadowColor: theme.colorScheme.primary.withValues(alpha: .22),
      borderRadius: BorderRadius.circular(AppRadius.xLarge),
      border: BorderSide(
        color: theme.colorScheme.primary.withValues(alpha: .12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space3),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final inline =
                constraints.maxWidth >= 280 &&
                MediaQuery.textScalerOf(context).scale(14) <= 18;
            return Row(
              children: [
                LearningArt(
                  widget.artwork,
                  key: const Key('homeContinueArtwork'),
                  size: constraints.maxWidth >= 320 ? 56 : 48,
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: inline
                      ? copy
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            copy,
                            const SizedBox(height: AppSpacing.space2),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: action,
                            ),
                          ],
                        ),
                ),
                if (inline) ...[
                  const SizedBox(width: AppSpacing.space3),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * .34,
                    ),
                    child: action,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
