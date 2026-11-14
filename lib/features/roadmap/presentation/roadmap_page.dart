import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/roadmap/presentation/bloc/roadmap_cubit.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_module_destination.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_final_summit.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_module_card.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_mountain_path.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_skeleton.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_summary.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/system_ui/status_bar_region.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';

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
    final colors = Theme.of(context).colorScheme;
    final bottomClearance =
        MediaQuery.paddingOf(context).bottom + AppSpacing.space8;
    return StatusBarRegion(
      backgroundColor: colors.surface,
      child: Scaffold(
        backgroundColor: colors.surface,
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ContentConstraints.readableMaxWidth,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Row(
                            children: [
                              Expanded(
                                child: _RoadmapTitle(
                                  text: context.l10n.roadmapTitle,
                                  key: const Key('roadmapSummaryIdentity'),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineMedium,
                                ),
                              ),
                              IconButton(
                                key: const Key('roadmapHistory'),
                                tooltip: context.l10n.roadmapHistoryTitle,
                                onPressed: () =>
                                    context.push('/roadmap/history'),
                                icon: const Icon(Icons.history_rounded),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          context.l10n.roadmapSubtitle,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: BlocBuilder<RoadmapCubit, RoadmapState>(
                      bloc: _cubit,
                      builder: (context, state) => RefreshIndicator(
                        onRefresh: _refresh,
                        child: CustomScrollView(
                          key: const PageStorageKey('roadmapScroll'),
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverPadding(
                              padding:
                                  ContentConstraints.pagePadding(
                                    MediaQuery.sizeOf(context).width,
                                  ) +
                                  EdgeInsets.only(bottom: bottomClearance),
                              sliver: SliverMainAxisGroup(
                                slivers: _slivers(context, state),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _slivers(BuildContext context, RoadmapState state) {
    final l = context.l10n;
    final progress = state.progress;
    if (progress == null) {
      return [
        SliverToBoxAdapter(
          child: state.status == RoadmapLoadStatus.failure
              ? AppErrorState(
                  title: l.roadmapErrorTitle,
                  message: l.roadmapErrorBody,
                  retryLabel: l.vocabRetry,
                  onRetry: _cubit.load,
                  retryButtonKey: const Key('roadmapRetry'),
                )
              : const RoadmapSkeleton(),
        ),
      ];
    }

    // Sort only for display. Missing week numbers remain in backend order at the end.
    final weeks = progress.milestones.indexed.toList()
      ..sort((a, b) {
        final aw = a.$2.weekNumber;
        final bw = b.$2.weekNumber;
        final comparison = aw == null
            ? (bw == null ? 0 : 1)
            : bw == null
            ? -1
            : aw.compareTo(bw);
        return comparison == 0 ? a.$1.compareTo(b.$1) : comparison;
      });
    final lessonOffsets = <int, int>{};
    var lessonCount = 0;
    for (final (sourceIndex, week) in weeks) {
      lessonOffsets[sourceIndex] = lessonCount;
      lessonCount += week.modules.length;
    }
    return [
      SliverToBoxAdapter(child: RoadmapSummary(progress: progress)),
      if (state.failure != null)
        SliverToBoxAdapter(
          child: AppErrorFeedback(
            message: l.roadmapErrorBody,
            errorIdentity: state.failure,
          ),
        ),
      if (weeks.isEmpty)
        SliverToBoxAdapter(
          child: AppEmptyState(
            title: l.roadmapEmptyTitle,
            message: l.roadmapEmptyBody,
            icon: Icons.route_outlined,
          ),
        ),
      for (var displayIndex = 0; displayIndex < weeks.length; displayIndex++)
        _RoadmapWeekSection(
          key: ValueKey((
            progress.roadmapVersion,
            weeks[displayIndex].$2.weekNumber ??
                'milestone-${weeks[displayIndex].$1}',
          )),
          week: weeks[displayIndex].$2,
          stageOrder: weeks[displayIndex].$2.weekNumber ?? (displayIndex + 1),
          lessonOffset: lessonOffsets[weeks[displayIndex].$1]!,
          position: RoadmapStagePosition.fromNumbers(
            weeks[displayIndex].$2.weekNumber,
            progress.currentWeek,
          ),
          onOpen: _open,
        ),
      SliverToBoxAdapter(
        child: RoadmapFinalSummit(
          currentRoadmapVersion: progress.roadmapVersion,
          hasRoadmapWeeks: weeks.isNotEmpty,
          onReturn: () => unawaited(_cubit.load()),
        ),
      ),
    ];
  }
}

final class _RoadmapTitle extends StatelessWidget {
  const _RoadmapTitle({required this.text, required this.style, super.key});
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
      )..layout();
      final wordWidth = painter.minIntrinsicWidth + .5;
      painter.dispose();
      final label = Text(text, style: style);
      if (wordWidth <= constraints.maxWidth) return label;
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: SizedBox(width: wordWidth, child: label),
      );
    },
  );
}

final class _RoadmapWeekSection extends StatefulWidget {
  const _RoadmapWeekSection({
    required this.week,
    required this.stageOrder,
    required this.lessonOffset,
    required this.position,
    required this.onOpen,
    super.key,
  });

  final OnboardingMilestone week;
  final int stageOrder;
  final int lessonOffset;
  final RoadmapStagePosition position;
  final Future<void> Function(String) onOpen;

  @override
  State<_RoadmapWeekSection> createState() => _RoadmapWeekSectionState();
}

final class _RoadmapWeekSectionState extends State<_RoadmapWeekSection> {
  late bool _expanded = _initiallyExpanded;

  bool get _initiallyExpanded =>
      widget.position == RoadmapStagePosition.current ||
      widget.position == RoadmapStagePosition.unknown ||
      (widget.position == RoadmapStagePosition.upcoming && !_previewOnly);

  bool get _previewOnly =>
      widget.position == RoadmapStagePosition.upcoming &&
      !widget.week.modules.any((m) => m.isAccessible == true && m.canAccess);

  @override
  void didUpdateWidget(covariant _RoadmapWeekSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.position != widget.position ||
        oldWidget.week.modules.any(
              (m) => m.isAccessible == true && m.canAccess,
            ) !=
            widget.week.modules.any(
              (m) => m.isAccessible == true && m.canAccess,
            )) {
      _expanded = _initiallyExpanded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasFinalCubit = context.read<FinalAssessmentCubit?>() != null;
    final indexedModules = [
      for (var i = 0; i < widget.week.modules.length; i++)
        if (!(hasFinalCubit &&
            isFinalAssessmentModule(widget.week.modules[i].type)))
          (i, widget.week.modules[i]),
    ];
    final visibleCount = _expanded && !_previewOnly
        ? indexedModules.length
        : indexedModules.isEmpty
        ? 0
        : 1;
    final stageCompleted =
        indexedModules.isNotEmpty &&
        indexedModules.every(
          (entry) => entry.$2.status == RoadmapModuleStatus.completed,
        );

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: RoadmapExpeditionStageHeader(
            week: widget.week,
            stageOrder: widget.stageOrder,
            position: widget.position,
            expanded: _expanded,
            onToggle: _previewOnly
                ? null
                : () => setState(() => _expanded = !_expanded),
          ),
        ),
        SliverList.builder(
          itemCount: visibleCount,
          itemBuilder: (context, index) {
            final (sourceModuleIndex, module) = indexedModules[index];
            final destination = roadmapModuleDestination(module);
            final previewOnly =
                widget.position == RoadmapStagePosition.upcoming &&
                module.isAccessible != true;
            return RoadmapTrailCheckpointItem(
              trailIndex: widget.lessonOffset + sourceModuleIndex,
              showTopConnector: index > 0,
              status: module.status,
              previewOnly: previewOnly,
              child: RoadmapModuleCard(
                key: ValueKey(module.moduleKey ?? 'module-$sourceModuleIndex'),
                module: module,
                lessonNumber: widget.lessonOffset + sourceModuleIndex + 1,
                muted: widget.position == RoadmapStagePosition.past,
                previewOnly: previewOnly,
                onTap: destination == null
                    ? null
                    : () => widget.onOpen(destination),
              ),
            );
          },
        ),
        if (visibleCount > 1)
          SliverToBoxAdapter(
            child: RoadmapStageRestStop(
              stageOrder: widget.stageOrder,
              completed: stageCompleted,
            ),
          ),
      ],
    );
  }
}
