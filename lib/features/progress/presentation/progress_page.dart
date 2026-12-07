import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/motion/motion_widgets.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_presentation.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/system_ui/status_bar_region.dart';
import 'package:nexlingo/shared/widgets/app_section_header.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../domain/learning_progress.dart';
import 'learning_progress_cubit.dart';
import 'widgets/progress_changes_focus.dart';
import 'widgets/progress_history_chart.dart';
import 'widgets/progress_milestones.dart';
import 'widgets/progress_overview_cards.dart';
import 'widgets/progress_segmented_control.dart';
import 'widgets/progress_skeleton.dart';
import 'widgets/progress_skill_link.dart';
import 'widgets/progress_skills.dart';

enum ProgressView { overview, activity, skills, milestones }

final class ProgressSummarySeed {
  const ProgressSummarySeed(
    this.accountId,
    this.summary, {
    this.profile,
    this.history,
  });
  final String? accountId;
  final LearningProgressSummary? summary;
  final LearnerProfile? profile;
  final LearningProgressHistory? history;
}

final class ProgressPage extends StatefulWidget {
  const ProgressPage({
    required this.repository,
    this.onPlacementRequired,
    this.view = ProgressView.overview,
    this.initialSummary,
    this.initialProfile,
    this.initialHistory,
    this.accountId,
    super.key,
  });
  final LearningProgressRepository repository;
  final VoidCallback? onPlacementRequired;
  final ProgressView view;
  final LearningProgressSummary? initialSummary;
  final LearnerProfile? initialProfile;
  final LearningProgressHistory? initialHistory;
  final String? accountId;
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

final class _ProgressPageState extends State<ProgressPage> {
  late final LearningProgressCubit _cubit;
  bool _showMinutes = true;
  @override
  void initState() {
    super.initState();
    _cubit = LearningProgressCubit(
      widget.repository,
      summary: widget.initialSummary,
      profile: widget.initialProfile,
      history: widget.initialHistory,
    );
    unawaited(_load(initial: true));
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  Future<void> _load({bool initial = false}) => Future.wait<void>([
    if (widget.view != ProgressView.activity &&
        (!initial || _cubit.state.summary.data == null))
      _cubit.loadSummary(),
    if ((widget.view == ProgressView.activity ||
            widget.view == ProgressView.overview) &&
        (!initial || _cubit.state.history.data == null))
      _cubit.loadHistory(_cubit.state.range),
    if ((widget.view == ProgressView.skills ||
            widget.view == ProgressView.overview) &&
        (!initial || _cubit.state.profile.data == null))
      _cubit.loadProfile(),
    if (widget.view == ProgressView.milestones) _cubit.loadMilestones(),
  ]).then((_) {});

  void _refresh() => unawaited(_load());

  void _open(String route) => context.push(
    route,
    extra: ProgressSummarySeed(
      widget.accountId,
      _cubit.state.summary.data,
      profile: _cubit.state.profile.data,
      history: _cubit.state.history.data,
    ),
  );

  bool _sectionShowsSkeleton<T>(ProgressSection<T> section) =>
      section.data == null && (section.loading || section.failure == null);

  bool _hasActiveSkeleton(LearningProgressState state) => switch (widget.view) {
    ProgressView.overview =>
      _sectionShowsSkeleton(state.summary) ||
          _sectionShowsSkeleton(state.history) ||
          _sectionShowsSkeleton(state.profile),
    ProgressView.activity => _sectionShowsSkeleton(state.history),
    ProgressView.skills =>
      _sectionShowsSkeleton(state.summary) ||
          _sectionShowsSkeleton(state.profile),
    ProgressView.milestones => _sectionShowsSkeleton(state.milestones),
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final overview = widget.view == ProgressView.overview;
    final title = switch (widget.view) {
      ProgressView.overview => l.progressTab,
      ProgressView.activity => l.progressActivity,
      ProgressView.skills => l.setupSkillOverview,
      ProgressView.milestones => l.progressMilestones,
    };
    return VocabularyRouteScope(
      onReturn: _refresh,
      onResume: _refresh,
      child: StatusBarRegion(
        backgroundColor: theme.colorScheme.surface,
        child: Scaffold(
          appBar: overview
              ? null
              : nexLingoAppBar(
                  context,
                  title: FittedBox(fit: BoxFit.scaleDown, child: Text(title)),
                  leading: BackButton(
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(AppRoutes.progress),
                  ),
                ),
          backgroundColor:
              widget.view == ProgressView.milestones ||
                  widget.view == ProgressView.activity
              ? theme.colorScheme.surfaceContainerLowest
              : theme.colorScheme.surface,
          bottomNavigationBar: widget.view == ProgressView.milestones
              ? SafeArea(
                  top: false,
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: ContentConstraints.readableMaxWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space4),
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            key: const Key('progressMilestonesContinue'),
                            onPressed: () => context.push(AppRoutes.todayPlan),
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: Text(l.vocabContinueLearning),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : null,
          body: SafeArea(
            bottom: !overview,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ContentConstraints.readableMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (overview)
                      BlocSelector<
                        LearningProgressCubit,
                        LearningProgressState,
                        LearningProgressSummary?
                      >(
                        bloc: _cubit,
                        selector: (state) => state.summary.data,
                        builder: (context, summary) => MotionReveal(
                          key: const ValueKey('progressHeaderReveal'),
                          child: ProgressEditorialHeader(
                            key: const Key('progressPinnedHeader'),
                            summary: summary,
                            onLeague: () => context.push(AppRoutes.league),
                          ),
                        ),
                      ),
                    Expanded(
                      child:
                          BlocBuilder<
                            LearningProgressCubit,
                            LearningProgressState
                          >(
                            bloc: _cubit,
                            builder: (context, state) {
                              if (state.needsPlacement) {
                                return Center(
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.space5,
                                    ),
                                    child: NexLingoCard(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.xLarge,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(
                                          AppSpacing.space5,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            ExcludeSemantics(
                                              child: DecoratedBox(
                                                decoration: BoxDecoration(
                                                  color: theme
                                                      .colorScheme
                                                      .primary
                                                      .withValues(alpha: .08),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                    AppSpacing.space3,
                                                  ),
                                                  child: Icon(
                                                    CupertinoIcons.compass,
                                                    size: 28,
                                                    color: theme
                                                        .colorScheme
                                                        .primary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.space4,
                                            ),
                                            Text(
                                              l.progressPlacementRequired,
                                              textAlign: TextAlign.center,
                                              style: theme.textTheme.bodyLarge
                                                  ?.copyWith(
                                                    color:
                                                        context.appColors.title,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.space4,
                                            ),
                                            FilledButton(
                                              onPressed:
                                                  widget.onPlacementRequired,
                                              child: Text(l.placementStartTest),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.space1,
                                            ),
                                            TextButton(
                                              onPressed: _refresh,
                                              child: Text(l.tryAgain),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }
                              return ProgressShimmerScope(
                                enabled: _hasActiveSkeleton(state),
                                child: NexLingoRefreshIndicator(
                                  onRefresh: _load,
                                  child: ListView(
                                    key: PageStorageKey(
                                      'progress-${widget.view.name}',
                                    ),
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: EdgeInsets.fromLTRB(
                                      AppSpacing.space4,
                                      0,
                                      AppSpacing.space4,
                                      AppSpacing.space6 +
                                          (overview
                                              ? MediaQuery.paddingOf(
                                                  context,
                                                ).bottom
                                              : 0),
                                    ),
                                    children: [
                                      if (overview)
                                        const SizedBox(
                                          height: AppSpacing.space3,
                                        ),
                                      if (widget.view == ProgressView.skills ||
                                          (overview &&
                                              state.summary.failure != null))
                                        _Section(
                                          state: state.summary,
                                          skeleton: ProgressSkeletonKind
                                              .abilityDetail,
                                          retry: _cubit.loadSummary,
                                          builder: (summary) => overview
                                              ? const SizedBox.shrink()
                                              : _Overview(summary: summary),
                                        ),
                                      if (overview) ...[
                                        _Section(
                                          state: state.history,
                                          skeleton:
                                              ProgressSkeletonKind.activity,
                                          retry: () => _cubit.loadHistory(
                                            ProgressRange.week,
                                          ),
                                          builder: (history) =>
                                              ProgressActivityPreview(
                                                history: history,
                                                summary: state.summary.data,
                                                onTap: () => _open(
                                                  AppRoutes.progressActivity,
                                                ),
                                              ),
                                        ),
                                        _Section(
                                          state: state.profile,
                                          skeleton: ProgressSkeletonKind.skills,
                                          retry: _cubit.loadProfile,
                                          builder: (profile) =>
                                              ProgressSkillsPreview(
                                                profile: profile,
                                                summary: state.summary.data,
                                                onTap: () => _open(
                                                  AppRoutes.progressSkills,
                                                ),
                                              ),
                                        ),
                                        if (state.summary.data == null &&
                                            state.summary.failure == null)
                                          const ProgressSkeleton(
                                            kind:
                                                ProgressSkeletonKind.milestones,
                                          )
                                        else
                                          ProgressMilestonePreview(
                                            next: state
                                                .summary
                                                .data
                                                ?.nextMilestone,
                                            onTap: () => _open(
                                              AppRoutes.progressMilestones,
                                            ),
                                          ),
                                      ],
                                      if (widget.view ==
                                          ProgressView.activity) ...[
                                        const SizedBox(
                                          height: AppSpacing.space4,
                                        ),
                                        ProgressSegmentedControl<ProgressRange>(
                                          options: {
                                            for (final range
                                                in ProgressRange.values)
                                              range: l.progressRange(
                                                range.days,
                                              ),
                                          },
                                          selected: state.range,
                                          onSelected: _cubit.selectRange,
                                          optionKey: (range) => Key(
                                            'progressRange-${range.apiValue}',
                                          ),
                                        ),
                                        const SizedBox(
                                          height: AppSpacing.space3,
                                        ),
                                        _Section(
                                          state: state.history,
                                          skeleton: ProgressSkeletonKind.chart,
                                          retry: () =>
                                              _cubit.loadHistory(state.range),
                                          builder: (history) =>
                                              ProgressHistoryChart(
                                                history: history,
                                                showMinutes: _showMinutes,
                                                onMetricChanged: (value) =>
                                                    setState(
                                                      () =>
                                                          _showMinutes = value,
                                                    ),
                                              ),
                                        ),
                                      ],
                                      if (widget.view ==
                                          ProgressView.skills) ...[
                                        _heading(l.setupSkillOverview),
                                        _Section(
                                          state: state.profile,
                                          skeleton:
                                              ProgressSkeletonKind.skillGrid,
                                          retry: _cubit.loadProfile,
                                          builder: (profile) =>
                                              ProgressSkills(profile: profile),
                                        ),
                                        if (state.summary.data
                                            case final summary?)
                                          ProgressChangesFocus(
                                            summary: summary,
                                          ),
                                      ],
                                      if (widget.view ==
                                          ProgressView.milestones) ...[
                                        const SizedBox(
                                          height: AppSpacing.space4,
                                        ),
                                        _Section(
                                          state: state.milestones,
                                          skeleton: ProgressSkeletonKind
                                              .milestoneDetail,
                                          retry: _cubit.loadMilestones,
                                          builder: (milestones) =>
                                              ProgressMilestones(
                                                data: milestones,
                                                next: state
                                                    .summary
                                                    .data
                                                    ?.nextMilestone,
                                              ),
                                        ),
                                      ],
                                      if (widget.view ==
                                          ProgressView.skills) ...[
                                        _heading(l.progressDetailsSection),
                                        _link(
                                          context,
                                          'progressVocabulary',
                                          l.vocabTitle,
                                          LearnerSkillType.vocabulary,
                                          AppRoutes.progressVocabulary,
                                        ),
                                        const Divider(height: 1),
                                        _link(
                                          context,
                                          'progressPronunciation',
                                          l.goalSurveyFocusSkillPronunciation,
                                          LearnerSkillType.pronunciation,
                                          AppRoutes.progressPronunciation,
                                        ),
                                        const Divider(height: 1),
                                        _link(
                                          context,
                                          'progressSpeaking',
                                          l.speakingTitle,
                                          LearnerSkillType.speaking,
                                          AppRoutes.speakingHistory,
                                        ),
                                        for (final skill
                                            in ExerciseSkill.values) ...[
                                          const Divider(height: 1),
                                          _link(
                                            context,
                                            'progress-${skill.name}',
                                            exerciseSkillLabel(context, skill),
                                            switch (skill) {
                                              ExerciseSkill.reading =>
                                                LearnerSkillType.reading,
                                              ExerciseSkill.listening =>
                                                LearnerSkillType.listening,
                                              ExerciseSkill.grammar =>
                                                LearnerSkillType.grammar,
                                            },
                                            ExerciseLocations.history(skill),
                                          ),
                                        ],
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.only(
      top: AppSpacing.space6,
      bottom: AppSpacing.space3,
    ),
    child: AppSectionHeader(title: title),
  );
  Widget _link(
    BuildContext context,
    String key,
    String title,
    LearnerSkillType skill,
    String route,
  ) => ProgressSkillLink(
    key: Key(key),
    title: title,
    skill: skill,
    onTap: () => context.push(route),
  );
}

final class _Section<T> extends StatelessWidget {
  const _Section({
    required this.state,
    required this.retry,
    required this.builder,
    this.skeleton = ProgressSkeletonKind.ability,
  });
  final ProgressSkeletonKind skeleton;
  final ProgressSection<T> state;
  final Future<void> Function() retry;
  final Widget Function(T) builder;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppErrorFeedback(
        message: state.failure == null
            ? null
            : context.l10n.progressLoadFailure,
        errorIdentity: state.failure,
      ),
      if (state.data case final data?)
        builder(data)
      else if (state.loading || state.failure == null)
        ProgressSkeleton(kind: skeleton),
      if (state.failure != null)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: state.loading ? null : retry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.tryAgain),
          ),
        ),
    ],
  );
}

final class _Overview extends StatelessWidget {
  const _Overview({required this.summary});
  final LearningProgressSummary summary;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.space4),
    child: ProgressAbilityPreview(summary: summary, showProgress: false),
  );
}
