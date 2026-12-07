import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_list_view/flutter_list_view.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'roadmap_final_summit.dart';
import 'roadmap_path_nodes.dart';
import 'roadmap_stage_sheet.dart';

/// A row's identity is independent of its displayed position or progress.
final class RoadmapPathEntry {
  const RoadmapPathEntry(this.id, this.stage);
  final String id;
  final OnboardingMilestone stage;
}

List<RoadmapPathEntry> roadmapPathEntries(RoadmapProgress progress) {
  final stages = progress.milestones.indexed.toList()
    ..sort((a, b) {
      final an = a.$2.weekNumber, bn = b.$2.weekNumber;
      final order = an == null
          ? (bn == null ? 0 : 1)
          : bn == null
          ? -1
          : an.compareTo(bn);
      return order == 0 ? a.$1.compareTo(b.$1) : order;
    });
  return [
    for (final (source, stage) in stages)
      RoadmapPathEntry('stage-${stage.weekNumber ?? 'unknown-$source'}', stage),
  ];
}

RoadmapPathGeometry roadmapPathGeometry(
  List<RoadmapPathEntry> entries,
  int index, {
  bool compact = false,
}) {
  double center(int i) => i.isEven ? .18 : .82;
  final x = center(index);
  return RoadmapPathGeometry(
    start: x,
    center: x,
    end: index == entries.length - 1 ? .5 : center(index + 1),
  );
}

final class RoadmapJourney extends StatefulWidget {
  const RoadmapJourney({
    required this.progress,
    required this.onOpen,
    required this.onRefresh,
    this.onFinalReturn,
    this.initialFocusAllowed = true,
    super.key,
  });
  final RoadmapProgress progress;
  final Future<void> Function(String) onOpen;
  final Future<void> Function() onRefresh;
  final VoidCallback? onFinalReturn;
  final bool initialFocusAllowed;
  @override
  State<RoadmapJourney> createState() => _RoadmapJourneyState();
}

final class _RoadmapJourneyState extends State<RoadmapJourney> {
  final _scroll = ScrollController();
  final _indexed = FlutterSliverListController();
  final _showReturn = ValueNotifier(false);
  late List<RoadmapPathEntry> _entries;
  late final int _initialIndex;
  double? _initialOffset;
  bool _opening = false;
  bool _returning = false;
  bool _visibilityScheduled = false;
  List<FlutterListViewItemPosition> _visible = const [];

  int get _currentIndex => widget.progress.currentWeek == null
      ? -1
      : _entries.indexWhere(
          (entry) => entry.stage.weekNumber == widget.progress.currentWeek,
        );

  @override
  void initState() {
    super.initState();
    _entries = roadmapPathEntries(widget.progress);
    _initialIndex = widget.initialFocusAllowed && _currentIndex >= 0
        ? _currentIndex
        : 0;
    _indexed.onPaintItemPositionsCallback = (height, positions) {
      _visible = positions
          .where((p) => p.offset < height && p.offset + p.height > 0)
          .toList();
      _scheduleVisibility();
    };
  }

  @override
  void didUpdateWidget(covariant RoadmapJourney oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.progress, widget.progress)) {
      _entries = roadmapPathEntries(widget.progress);
      _scheduleVisibility();
    }
  }

  void _scheduleVisibility() {
    if (_visibilityScheduled) return;
    _visibilityScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _visibilityScheduled = false;
      if (!mounted) return;
      final current = _currentIndex;
      final stageVisible = _visible.any(
        (p) =>
            p.index >= 0 &&
            p.index < _entries.length &&
            _entries[p.index].stage.weekNumber == widget.progress.currentWeek,
      );
      _showReturn.value = current >= 0 && _visible.isNotEmpty && !stageVisible;
    });
  }

  Future<void> _returnToCurrent() async {
    final current = _currentIndex;
    if (current < 0 || _returning) return;
    _returning = true;
    try {
      final offset = _scroll.position.viewportDimension * .12;
      if (MediaQuery.disableAnimationsOf(context)) {
        _indexed.jumpToIndex(current, offset: offset);
      } else {
        await _indexed.animateToIndex(
          current,
          offset: offset,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        );
      }
    } finally {
      _returning = false;
    }
  }

  Future<void> _open(RoadmapPathEntry entry) async {
    if (_opening) return;
    _opening = true;
    try {
      final chosen = await showRoadmapStageSheet(context, entry.stage);
      if (mounted && chosen != null) await widget.onOpen(chosen);
    } finally {
      _opening = false;
    }
  }

  @override
  void dispose() {
    _indexed.onPaintItemPositionsCallback = null;
    _indexed.dispose();
    _scroll.dispose();
    _showReturn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _initialOffset ??= _initialIndex == 0 ? 0 : constraints.maxHeight * .12;
      final bottom = MediaQuery.paddingOf(context).bottom;
      return Stack(
        children: [
          NexLingoRefreshIndicator(
            onRefresh: widget.onRefresh,
            child: CustomScrollView(
              key: const PageStorageKey('roadmapScroll'),
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: FlutterSliverList(
                    controller: _indexed,
                    delegate: FlutterListViewDelegate(
                      (context, index) {
                        if (index == _entries.length) {
                          return RoadmapFinalSummit(
                            currentRoadmapVersion:
                                widget.progress.roadmapVersion,
                            hasRoadmapWeeks: _entries.isNotEmpty,
                            onReturn: widget.onFinalReturn,
                          );
                        }
                        final entry = _entries[index];
                        final geometry = roadmapPathGeometry(
                          _entries,
                          index,
                          compact:
                              MediaQuery.textScalerOf(context).scale(14) > 20,
                        );
                        return RoadmapPathStage(
                          stage: entry.stage,
                          current:
                              entry.stage.weekNumber ==
                              widget.progress.currentWeek,
                          first: index == 0,
                          geometry: geometry,
                          onTap: () => unawaited(_open(entry)),
                        );
                      },
                      childCount: _entries.length + 1,
                      onItemKey: (index) => index == _entries.length
                          ? 'final-assessment'
                          : _entries[index].id,
                      initIndex: _initialIndex,
                      initOffset: _initialOffset!,
                      keepPosition: true,
                      disableCacheItems: true,
                      addAutomaticKeepAlives: false,
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: bottom + 32)),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: bottom + 8,
            child: ValueListenableBuilder<bool>(
              valueListenable: _showReturn,
              builder: (context, visible, _) => visible
                  ? Material(
                      elevation: 2,
                      shadowColor: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: .12),
                      color: Theme.of(context).colorScheme.surface,
                      shape: CircleBorder(
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: IconButton(
                        key: const Key('roadmapReturnCurrent'),
                        style: ButtonStyle(
                          overlayColor: WidgetStatePropertyAll(
                            Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: .06),
                          ),
                        ),
                        onPressed: _returnToCurrent,
                        tooltip: context.l10n.roadmapReturnCurrent,
                        constraints: const BoxConstraints.tightFor(
                          width: 48,
                          height: 48,
                        ),
                        color: Theme.of(context).colorScheme.primary,
                        icon: Icon(
                          _visible.isEmpty ||
                                  _currentIndex < _visible.first.index
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 22,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      );
    },
  );
}
