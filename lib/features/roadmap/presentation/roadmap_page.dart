import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/motion/motion_widgets.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/roadmap/presentation/bloc/roadmap_cubit.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_journey.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_skeleton.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_summary.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/system_ui/status_bar_region.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

final class RoadmapPage extends StatefulWidget {
  const RoadmapPage({required this.repository, super.key});
  final OnboardingRepository repository;
  @override
  State<RoadmapPage> createState() => _RoadmapPageState();
}

final class _RoadmapPageState extends State<RoadmapPage>
    with WidgetsBindingObserver {
  late final RoadmapCubit _cubit;
  StreamSubscription<FinalAssessmentState>? _finalSubscription;
  StreamSubscription<RoadmapState>? _roadmapSubscription;
  bool _wasTickerEnabled = true;
  bool _userInteracted = false;
  int? _lastSyncedEligibilityVersion;
  int? _lastSyncedProgressVersion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cubit = RoadmapCubit(repository: widget.repository);
    final finalCubit = context.read<FinalAssessmentCubit?>();
    if (finalCubit != null) {
      _finalSubscription = finalCubit.stream.listen(
        _onFinalAssessmentStateChanged,
      );
      _roadmapSubscription = _cubit.stream.listen(
        (roadmapState) => _onRoadmapStateChanged(roadmapState, finalCubit),
      );
    }
    unawaited(_cubit.load());
    unawaited(finalCubit?.refresh());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    if (!_wasTickerEnabled && tickerEnabled) {
      final finalCubit = context.read<FinalAssessmentCubit?>();
      if (finalCubit != null) {
        unawaited(finalCubit.refresh());
        _onFinalAssessmentStateChanged(finalCubit.state);
      }
    }
    _wasTickerEnabled = tickerEnabled;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true)) {
      unawaited(context.read<FinalAssessmentCubit?>()?.refresh(force: true));
    }
  }

  void _onFinalAssessmentStateChanged(FinalAssessmentState finalState) {
    final eligibilityVersion = finalState.eligibility?.roadmapVersion;
    final progressVersion = _cubit.state.progress?.roadmapVersion;
    if (eligibilityVersion != null &&
        progressVersion != null &&
        eligibilityVersion > progressVersion &&
        _lastSyncedEligibilityVersion != eligibilityVersion) {
      _lastSyncedEligibilityVersion = eligibilityVersion;
      unawaited(_cubit.load());
    }
  }

  void _onRoadmapStateChanged(
    RoadmapState roadmapState,
    FinalAssessmentCubit finalCubit,
  ) {
    final progressVersion = roadmapState.progress?.roadmapVersion;
    final eligibilityVersion = finalCubit.state.eligibility?.roadmapVersion;
    if (progressVersion != null &&
        eligibilityVersion != null &&
        progressVersion > eligibilityVersion &&
        _lastSyncedProgressVersion != progressVersion) {
      _lastSyncedProgressVersion = progressVersion;
      unawaited(finalCubit.refresh(force: true));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_finalSubscription?.cancel());
    unawaited(_roadmapSubscription?.cancel());
    unawaited(_cubit.close());
    super.dispose();
  }

  Future<void> _open(String location) async {
    await context.push<void>(location);
    if (mounted) await _refresh();
  }

  Future<void> _refresh() async {
    unawaited(context.read<FinalAssessmentCubit?>()?.refresh(force: true));
    await _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final canvas = theme.brightness == Brightness.light
        ? const Color(0xFFF3F6FC)
        : colors.surface;
    final shortScreen = MediaQuery.sizeOf(context).height < 600;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
    return StatusBarRegion(
      backgroundColor: canvas,
      child: Scaffold(
        backgroundColor: canvas,
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ContentConstraints.readableMaxWidth,
              ),
              child: BlocBuilder<RoadmapCubit, RoadmapState>(
                bloc: _cubit,
                builder: (context, state) => Listener(
                  onPointerDown: (_) => _userInteracted = true,
                  onPointerSignal: (_) => _userInteracted = true,
                  child: NexLingoSkeleton(
                    enabled:
                        state.progress == null &&
                        state.status != RoadmapLoadStatus.failure,
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            shortScreen && largeText ? 8 : 16,
                            8,
                            shortScreen && largeText ? 8 : 16,
                            16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      context.l10n.roadmapPathTitle,
                                      key: const Key('roadmapSummaryIdentity'),
                                      style: shortScreen
                                          ? largeText
                                                ? theme.textTheme.titleMedium
                                                : theme.textTheme.titleLarge
                                          : theme.textTheme.headlineMedium,
                                    ),
                                  ),
                                  IconButton(
                                    key: const Key('roadmapHistory'),
                                    style: ButtonStyle(
                                      overlayColor: WidgetStatePropertyAll(
                                        colors.primary.withValues(alpha: .06),
                                      ),
                                    ),
                                    tooltip: context.l10n.roadmapHistoryTitle,
                                    onPressed: () =>
                                        context.push('/roadmap/history'),
                                    icon: const Icon(Icons.history_rounded),
                                  ),
                                ],
                              ),
                              if (state.progress != null) ...[
                                const SizedBox(height: 8),
                                MotionReveal(
                                  key: const ValueKey('roadmapSummaryReveal'),
                                  child: RoadmapSummary(
                                    progress: state.progress!,
                                    compact: shortScreen || largeText,
                                  ),
                                ),
                              ] else if (state.status !=
                                  RoadmapLoadStatus.failure) ...[
                                const SizedBox(height: 8),
                                SkeletonBox(
                                  key: const Key('roadmapSummarySkeleton'),
                                  height: shortScreen || largeText ? 110 : 140,
                                ),
                              ],
                            ],
                          ),
                        ),
                        AppErrorFeedback(
                          message: state.failure == null
                              ? null
                              : context.l10n.roadmapErrorBody,
                          errorIdentity: state.failure,
                        ),
                        Expanded(
                          child: state.progress == null
                              ? NexLingoRefreshIndicator(
                                  onRefresh: _refresh,
                                  child: CustomScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    slivers: [
                                      SliverPadding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        sliver: SliverToBoxAdapter(
                                          child:
                                              state.status ==
                                                  RoadmapLoadStatus.failure
                                              ? AppErrorState(
                                                  title: context
                                                      .l10n
                                                      .roadmapErrorTitle,
                                                  message: context
                                                      .l10n
                                                      .roadmapErrorBody,
                                                  retryLabel:
                                                      context.l10n.vocabRetry,
                                                  onRetry: _cubit.load,
                                                  retryButtonKey: const Key(
                                                    'roadmapRetry',
                                                  ),
                                                )
                                              : const RoadmapSkeleton(),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : state.progress!.milestones.isEmpty
                              ? NexLingoRefreshIndicator(
                                  onRefresh: _refresh,
                                  child: CustomScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    slivers: [
                                      SliverFillRemaining(
                                        hasScrollBody: false,
                                        child: AppEmptyState(
                                          title: context.l10n.roadmapEmptyTitle,
                                          message:
                                              context.l10n.roadmapEmptyBody,
                                          icon: Icons.route_outlined,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : RoadmapJourney(
                                  progress: state.progress!,
                                  onOpen: _open,
                                  onRefresh: _refresh,
                                  initialFocusAllowed: !_userInteracted,
                                  onFinalReturn: () => unawaited(_cubit.load()),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
