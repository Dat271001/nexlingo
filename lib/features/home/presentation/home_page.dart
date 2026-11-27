import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/widgets/today_plan_home_card.dart';
import 'package:nexlingo/features/ai_tutor/presentation/navigation/tutor_presentation.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/home_classrooms.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_entry.dart';
import 'package:nexlingo/features/home/domain/home_season.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';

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
    this.classrooms,
    this.showCoursesPromo = false,
    this.showContinueLearning = false,
    super.key,
  });
  final VocabularyRepository repository;
  final LearningProgressRepository progressRepository;
  final ClassroomUseCases? classrooms;
  final bool showCoursesPromo;

  /// Temporarily hidden on Home; retained for a future presentation opt-in.
  final bool showContinueLearning;

  @override
  State<HomePage> createState() => _HomePageState();
}

final class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  late final HomeOverviewCubit _overview;
  bool _personalizing = false;
  bool _skipPersonalizationReturn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _overview = HomeOverviewCubit(
      vocabulary: widget.repository,
      progress: widget.progressRepository,
      plan: context.read<TodayPlanCubit?>(),
      classrooms: widget.classrooms,
    );
    unawaited(_overview.refresh(initial: true));
  }

  Future<void> _refresh({bool force = false}) async {
    unawaited(context.read<FinalAssessmentCubit?>()?.refresh(force: force));
    await _overview.refresh(force: force);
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
    // Shell visibility can be restored after the pushed route future completes.
    if (_skipPersonalizationReturn) {
      _skipPersonalizationReturn = false;
      return;
    }
    if (!_personalizing) {
      unawaited(_refresh());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !_personalizing &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true)) {
      unawaited(_refresh());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_overview.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return VocabularyRouteScope(
      onReturn: _onReturn,
      child: StatusBarRegion(
        backgroundColor: theme.scaffoldBackgroundColor,
        navigationBarIconBrightness: theme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        child: Scaffold(
          body: RefreshIndicator(
            edgeOffset: MediaQuery.paddingOf(context).top,
            onRefresh: () => _refresh(force: true),
            child: SizedBox.expand(
              child: SingleChildScrollView(
                key: const Key('homeScroll'),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SeasonalHeader(onPersonalize: _personalize),
                    BlocBuilder<HomeOverviewCubit, HomeOverviewState>(
                      bloc: _overview,
                      builder: (context, snapshot) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SafeArea(
                            top: false,
                            bottom: false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: AppMetrics.homeContentMaxWidth,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      TodayPlanHomeCard(
                                        snapshot: snapshot.plan,
                                      ),
                                      const SizedBox(height: AppSpacing.space4),
                                      HomeLearningRhythm(
                                        section: snapshot.rhythm,
                                      ),
                                      FinalAssessmentEntry(
                                        home: true,
                                        onReturn: () =>
                                            unawaited(_refresh(force: true)),
                                      ),
                                      HomeLearningFocus(
                                        showSuggestions: false,
                                        showContinueLearning:
                                            widget.showContinueLearning,
                                        section: snapshot.review,
                                        planSnapshot: snapshot.plan,
                                        afterContinue: HomeClassrooms(
                                          result: snapshot.classrooms,
                                          loading:
                                              !snapshot.ready &&
                                              widget.classrooms != null,
                                          enabled:
                                              widget.showCoursesPromo ||
                                              widget.classrooms != null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          HomeQuickActions(
                            due: snapshot.review.data?.dueTodayCount,
                          ),
                          SizedBox(
                            height: 32 + MediaQuery.paddingOf(context).bottom,
                          ),
                        ],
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
}

final class _SeasonalHeader extends StatelessWidget {
  const _SeasonalHeader({required this.onPersonalize});
  final VoidCallback onPersonalize;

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
