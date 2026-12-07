import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/motion/motion_widgets.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/widgets/today_plan_home_card.dart';
import 'package:nexlingo/features/ai_tutor/presentation/navigation/tutor_presentation.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/home_classrooms.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_entry.dart';
import 'package:nexlingo/features/home/domain/home_season.dart';
import 'package:nexlingo/features/notifications/presentation/notification_cubit.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';

import 'home_overview_cubit.dart';
import 'seasonal/home_season_cubit.dart';
import 'seasonal/home_season_presentation.dart';
import 'seasonal/seasonal_home_header.dart';
import 'widgets/home_learning_focus.dart';
import 'widgets/home_quick_actions.dart';

final class HomePage extends StatefulWidget {
  const HomePage({
    required this.repository,
    required this.progressRepository,
    this.showCoursesPromo = false,
    this.showContinueLearning = false,
    super.key,
  });
  final VocabularyRepository repository;
  final LearningProgressRepository progressRepository;
  final bool showCoursesPromo;

  /// Temporarily hidden on Home; retained for a future presentation opt-in.
  final bool showContinueLearning;

  @override
  State<HomePage> createState() => _HomePageState();
}

final class _HomePageState extends State<HomePage> {
  late final HomeOverviewCubit _overview;
  bool _personalizing = false;
  bool _skipPersonalizationReturn = false;
  TodayPlanState? _planOnLeave;
  @override
  void initState() {
    super.initState();
    _overview = HomeOverviewCubit(
      vocabulary: widget.repository,
      progress: widget.progressRepository,
      plan: context.read<TodayPlanCubit?>(),
    );
    unawaited(
      _overview.refresh(initial: true).whenComplete(() {
        if (mounted) {
          unawaited(context.read<NotificationCubit?>()?.loadDeferredCount());
        }
      }),
    );
  }

  Future<void> _refresh({bool force = false, TodayPlanState? planOnLeave}) {
    final overview = _overview.refresh(force: force, planOnLeave: planOnLeave);
    unawaited(context.read<FinalAssessmentCubit?>()?.refresh(force: force));
    return overview;
  }

  Future<void> _personalize() async {
    if (_personalizing) return;
    _personalizing = true;
    _skipPersonalizationReturn = true;
    try {
      await context.push<void>(AppRoutes.homePersonalization);
    } catch (_) {
      _skipPersonalizationReturn = false;
      rethrow;
    } finally {
      _personalizing = false;
    }
  }

  void _onReturn() {
    final planOnLeave = _planOnLeave;
    _planOnLeave = null;
    // Shell visibility can be restored after the pushed route future completes.
    if (_skipPersonalizationReturn) {
      _skipPersonalizationReturn = false;
      return;
    }
    if (!_personalizing) {
      unawaited(_refresh(planOnLeave: planOnLeave));
    }
  }

  @override
  void dispose() {
    unawaited(_overview.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return VocabularyRouteScope(
      onReturn: _onReturn,
      onLeave: () => _planOnLeave = context.read<TodayPlanCubit?>()?.state,
      onResume: () {
        if (!_personalizing) unawaited(_refresh());
      },
      child: StatusBarRegion(
        backgroundColor: theme.scaffoldBackgroundColor,
        navigationBarIconBrightness: theme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        child: Scaffold(
          body: NexLingoRefreshIndicator(
            edgeOffset: MediaQuery.paddingOf(context).top,
            onRefresh: () => _refresh(force: true),
            child: SizedBox.expand(
              child: SingleChildScrollView(
                key: const Key('homeScroll'),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SeasonalHeader(
                      onPersonalize: _personalize,
                      onLeaderboard: () => context.push(AppRoutes.league),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SafeArea(
                          top: false,
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: AppMetrics.homeContentMaxWidth,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    BlocBuilder<
                                      HomeOverviewCubit,
                                      HomeOverviewState
                                    >(
                                      bloc: _overview,
                                      buildWhen: (a, b) => a.plan != b.plan,
                                      builder: (_, s) => MotionReveal(
                                        key: const ValueKey(
                                          'homeTodayPlanReveal',
                                        ),
                                        child: TodayPlanHomeCard(
                                          snapshot: s.plan,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.space4),
                                    BlocBuilder<
                                      HomeOverviewCubit,
                                      HomeOverviewState
                                    >(
                                      bloc: _overview,
                                      buildWhen: (a, b) => a.rhythm != b.rhythm,
                                      builder: (_, s) => MotionReveal(
                                        key: const ValueKey('homeRhythmReveal'),
                                        offset: const Duration(
                                          milliseconds: 32,
                                        ),
                                        child: HomeLearningRhythm(
                                          section: s.rhythm,
                                        ),
                                      ),
                                    ),
                                    FinalAssessmentEntry(
                                      home: true,
                                      onReturn: () =>
                                          unawaited(_refresh(force: true)),
                                    ),
                                    BlocBuilder<
                                      HomeOverviewCubit,
                                      HomeOverviewState
                                    >(
                                      bloc: _overview,
                                      buildWhen: (a, b) =>
                                          a.review != b.review ||
                                          (widget.showContinueLearning &&
                                              a.plan != b.plan),
                                      builder: (_, snapshot) => MotionReveal(
                                        key: const ValueKey(
                                          'homeLearningFocusReveal',
                                        ),
                                        offset: const Duration(
                                          milliseconds: 64,
                                        ),
                                        child: HomeLearningFocus(
                                          showSuggestions: false,
                                          showContinueLearning:
                                              widget.showContinueLearning,
                                          section: snapshot.review,
                                          planSnapshot: snapshot.plan,
                                        ),
                                      ),
                                    ),
                                    if (widget.showCoursesPromo)
                                      const HomeClassrooms(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        BlocSelector<
                          HomeOverviewCubit,
                          HomeOverviewState,
                          int?
                        >(
                          bloc: _overview,
                          selector: (s) => s.review.data?.dueTodayCount,
                          builder: (_, due) => HomeQuickActions(due: due),
                        ),
                        SizedBox(
                          height: 8 + MediaQuery.paddingOf(context).bottom,
                        ),
                      ],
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
}

final class _SeasonalHeader extends StatelessWidget {
  const _SeasonalHeader({
    required this.onPersonalize,
    required this.onLeaderboard,
  });
  final VoidCallback onPersonalize, onLeaderboard;

  @override
  Widget build(BuildContext context) {
    Widget header(String? artwork) => LayoutBuilder(
      builder: (context, constraints) => SeasonalHomeHeader(
        artwork: artwork,
        bottomOverlap: (constraints.maxWidth * .22).clamp(64, 96),
        onPersonalize: onPersonalize,
        onUpgrade: () => context.push(AppRoutes.premium),
        onNotifications: () => context.push(AppRoutes.notifications),
        onChat: () => context.push(TutorLocations.root),
        onLeaderboard: onLeaderboard,
      ),
    );
    final cubit = context.read<HomeSeasonCubit?>();
    if (cubit == null) return header(HomeSeason.summer.artwork);
    return BlocBuilder<HomeSeasonCubit, HomeSeasonState>(
      bloc: cubit,
      buildWhen: (before, after) =>
          before.season != after.season || before.ready != after.ready,
      builder: (context, state) =>
          header(state.ready ? state.season.artwork : null),
    );
  }
}
