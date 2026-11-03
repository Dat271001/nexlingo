import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_entry.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/roadmap/presentation/bloc/roadmap_cubit.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_module_destination.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_module_card.dart';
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

final class _RoadmapPageState extends State<RoadmapPage> {
  late final RoadmapCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = RoadmapCubit(repository: widget.repository);
    unawaited(_cubit.load());
    unawaited(context.read<FinalAssessmentCubit?>()?.refresh());
  }

  @override
  void dispose() {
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
                          child: _RoadmapTitle(
                            text: context.l10n.roadmapTitle,
                            key: const Key('roadmapSummaryIdentity'),
                            style: Theme.of(context).textTheme.headlineMedium,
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
                                  EdgeInsets.only(
                                    bottom: MediaQuery.paddingOf(
                                      context,
                                    ).bottom,
                                  ),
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
      for (final (sourceIndex, week) in weeks)
        _RoadmapWeekSection(
          key: ValueKey((
            progress.roadmapVersion,
            week.weekNumber ?? 'milestone-$sourceIndex',
          )),
          week: week,
          lessonOffset: lessonOffsets[sourceIndex]!,
          position: _WeekPosition.fromNumbers(
            week.weekNumber,
            progress.currentWeek,
          ),
          onOpen: _open,
        ),
      SliverToBoxAdapter(
        child: FinalAssessmentEntry(onReturn: () => unawaited(_cubit.load())),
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

enum _WeekPosition {
  past,
  current,
  upcoming,
  unknown;

  static _WeekPosition fromNumbers(int? week, int? current) {
    if (week == null || current == null || week < 1 || current < 1) {
      return unknown;
    }
    if (week == current) return _WeekPosition.current;
    return week < current ? past : upcoming;
  }
}

final class _RoadmapWeekSection extends StatefulWidget {
  const _RoadmapWeekSection({
    required this.week,
    required this.lessonOffset,
    required this.position,
    required this.onOpen,
    super.key,
  });

  final OnboardingMilestone week;
  final int lessonOffset;
  final _WeekPosition position;
  final Future<void> Function(String) onOpen;

  @override
  State<_RoadmapWeekSection> createState() => _RoadmapWeekSectionState();
}

final class _RoadmapWeekSectionState extends State<_RoadmapWeekSection> {
  late bool _expanded = _initiallyExpanded;

  bool get _initiallyExpanded =>
      widget.position == _WeekPosition.current ||
      widget.position == _WeekPosition.unknown ||
      (widget.position == _WeekPosition.upcoming && !_previewOnly);

  bool get _previewOnly =>
      widget.position == _WeekPosition.upcoming &&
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
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverToBoxAdapter(
        child: _WeekHeader(
          week: widget.week,
          position: widget.position,
          expanded: _expanded,
          onToggle: _previewOnly
              ? null
              : () => setState(() => _expanded = !_expanded),
        ),
      ),
      SliverList.builder(
        itemCount: _expanded && !_previewOnly
            ? widget.week.modules.length
            : widget.week.modules.isEmpty
            ? 0
            : 1,
        itemBuilder: (context, index) {
          final module = widget.week.modules[index];
          // The account-owned final milestone below replaces explicit server
          // final-test rows; eligibility, never module percentage, controls it.
          if (isFinalAssessmentModule(module.type) &&
              context.read<FinalAssessmentCubit?>() != null) {
            return const SizedBox.shrink();
          }
          final destination = roadmapModuleDestination(module);
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space3),
            child: RoadmapModuleCard(
              key: ValueKey(module.moduleKey ?? 'module-$index'),
              module: module,
              lessonNumber: widget.lessonOffset + index + 1,
              muted: widget.position == _WeekPosition.past,
              previewOnly:
                  widget.position == _WeekPosition.upcoming &&
                  module.isAccessible != true,
              onTap: destination == null
                  ? null
                  : () => widget.onOpen(destination),
            ),
          );
        },
      ),
    ],
  );
}

final class _WeekHeader extends StatelessWidget {
  const _WeekHeader({
    required this.week,
    required this.position,
    required this.expanded,
    required this.onToggle,
  });
  final OnboardingMilestone week;
  final _WeekPosition position;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final number = week.weekNumber;
    final isCurrent = position == _WeekPosition.current;
    final isUpcoming = position == _WeekPosition.upcoming && onToggle == null;
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.space6,
        bottom: AppSpacing.space3,
      ),
      child: Semantics(
        button: true,
        enabled: onToggle != null,
        expanded: onToggle == null ? null : expanded,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: ValueKey('roadmapWeekToggle-${week.weekNumber}'),
            onTap: onToggle,
            splashFactory: NoSplash.splashFactory,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppMetrics.touchTarget,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            number == null
                                ? l.roadmapMilestone
                                : isCurrent
                                ? l.roadmapCurrentWeek(number)
                                : l.roadmapWeek(number),
                            key: ValueKey('roadmapWeek-${week.weekNumber}'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: isCurrent
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      ExcludeSemantics(
                        child: Icon(
                          isUpcoming
                              ? Icons.lock_outline_rounded
                              : expanded
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          size: AppMetrics.icon,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
