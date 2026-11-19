import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../domain/roadmap_history.dart';
import '../bloc/roadmap_history_cubit.dart';
import '../roadmap_stage_title.dart';
import 'roadmap_module_card.dart' show roadmapDisplayPercent;

final class RoadmapHistoryContent extends StatefulWidget {
  const RoadmapHistoryContent({
    required this.state,
    required this.onRetry,
    required this.onOpen,
    this.selectedVersion,
    super.key,
  });
  final RoadmapHistoryState state;
  final int? selectedVersion;
  final Future<void> Function() onRetry;
  final ValueChanged<int> onOpen;
  @override
  State<RoadmapHistoryContent> createState() => _RoadmapHistoryContentState();
}

final class _RoadmapHistoryContentState extends State<RoadmapHistoryContent> {
  final _expanded = <int>{};
  @override
  void didUpdateWidget(covariant RoadmapHistoryContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedVersion != widget.selectedVersion) _expanded.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = widget.state;
    final detail = state.detail;
    // Flatten only expanded stages so historical lessons stay lazy too.
    final rows = <(OnboardingMilestone, int, OnboardingRoadmapModule?, int)>[
      if (detail != null)
        for (final (i, stage) in detail.roadmap.milestones.indexed) ...[
          (stage, i, null, -1),
          if (_expanded.contains(i))
            for (final (j, module) in stage.modules.indexed)
              (stage, i, module, j),
        ],
    ];
    final retry = TextButton.icon(
      key: const Key('roadmapHistoryRetry'),
      onPressed: state.loading ? null : widget.onRetry,
      icon: const Icon(Icons.refresh_rounded),
      label: Text(l.vocabRetry),
    );
    final hasContent = detail != null || state.versions.isNotEmpty;
    return CustomScrollView(
      key: PageStorageKey('roadmapHistory-${widget.selectedVersion ?? 'list'}'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (!state.loaded && state.loading)
          const SliverPadding(
            padding: EdgeInsets.all(AppSpacing.space5),
            sliver: SliverToBoxAdapter(child: NexLingoSkeleton(rows: 4)),
          )
        else if (detail != null) ...[
          SliverToBoxAdapter(child: _HistorySummary(version: detail.summary)),
          const SliverToBoxAdapter(child: Divider(height: 1)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 4),
              child: Text(
                l.roadmapHistoryContents,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          if (rows.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: AppEmptyState(
                title: l.roadmapHistoryEmpty,
                icon: Icons.route_outlined,
              ),
            )
          else
            SliverList.builder(
              itemCount: rows.length,
              itemBuilder: (context, index) {
                final (stage, stageIndex, module, moduleIndex) = rows[index];
                if (module != null) {
                  return _HistoryLesson(
                    key: ValueKey(
                      'roadmapHistoryModule-${module.moduleKey ?? '$stageIndex-$moduleIndex'}',
                    ),
                    module: module,
                    index: moduleIndex,
                  );
                }
                return _HistoryStage(
                  key: ValueKey(
                    'roadmapHistoryStage-${stage.weekNumber ?? stageIndex}',
                  ),
                  stage: stage,
                  expanded: _expanded.contains(stageIndex),
                  onTap: () => setState(() {
                    if (!_expanded.add(stageIndex)) {
                      _expanded.remove(stageIndex);
                    }
                  }),
                );
              },
            ),
        ] else if (state.versions.isNotEmpty)
          SliverList.separated(
            itemCount: state.versions.length,
            separatorBuilder: (_, _) => const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(height: 1),
            ),
            itemBuilder: (context, i) => _HistoryVersionRow(
              version: state.versions[i],
              onTap: () => widget.onOpen(state.versions[i].version),
            ),
          )
        else if (state.failure != null)
          SliverFillRemaining(hasScrollBody: false, child: Center(child: retry))
        else
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppEmptyState(
              title: l.roadmapHistoryEmpty,
              icon: Icons.history_rounded,
            ),
          ),
        if (hasContent && state.failure != null)
          SliverToBoxAdapter(child: Center(child: retry)),
        SliverToBoxAdapter(
          child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
        ),
      ],
    );
  }
}

final class _HistoryVersionRow extends StatelessWidget {
  const _HistoryVersionRow({required this.version, required this.onTap});
  final RoadmapVersion version;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return InkWell(
      key: ValueKey('roadmapHistoryVersion-${version.version}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.roadmapVersionLabel(version.version),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                if (version.cefrLevel?.trim().isNotEmpty == true)
                  Text(version.cefrLevel!, style: theme.textTheme.labelLarge),
                if (version.generatedAt case final date?)
                  Text(
                    DateFormat('dd/MM/yyyy').format(date.toLocal()),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (version.current)
                  Text(
                    l.roadmapHistoryCurrent,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
              ],
            ),
            _HistoryProgress(version: version),
          ],
        ),
      ),
    );
  }
}

final class _HistorySummary extends StatelessWidget {
  const _HistorySummary({required this.version});
  final RoadmapVersion version;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Padding(
      key: const Key('roadmapHistorySummary'),
      padding: const EdgeInsets.all(AppSpacing.space5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.roadmapVersionLabel(version.version),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (version.current)
                Text(
                  l.roadmapHistoryCurrent,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
            ],
          ),
          if (version.cefrLevel?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(
              l.roadmapHistoryLevel(version.cefrLevel!),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (version.generatedAt case final date?) ...[
            const SizedBox(height: 8),
            Text(
              l.roadmapHistoryCreatedAt(
                DateFormat('dd/MM/yyyy').format(date.toLocal()),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          _HistoryProgress(version: version, showLabel: true),
        ],
      ),
    );
  }
}

final class _HistoryProgress extends StatelessWidget {
  const _HistoryProgress({required this.version, this.showLabel = false});
  final RoadmapVersion version;
  final bool showLabel;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final percent = roadmapDisplayPercent(version.progressPercent);
    final completed = version.completedModules, total = version.totalModules;
    if (percent == null && (completed == null || total == null)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (percent != null) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 4,
              children: [
                if (showLabel)
                  Text(
                    l.roadmapOverallProgress,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (!showLabel && completed != null && total != null)
                  Text(
                    l.roadmapModulesCompleted(completed, total),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                Text(
                  '${NumberFormat('0.#', l.localeName).format(percent)}%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: percent / 100,
              minHeight: 4,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
          if (completed != null &&
              total != null &&
              (showLabel || percent == null)) ...[
            const SizedBox(height: 8),
            Text(
              l.roadmapModulesCompleted(completed, total),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final class _HistoryStage extends StatelessWidget {
  const _HistoryStage({
    required this.stage,
    required this.expanded,
    required this.onTap,
    super.key,
  });
  final OnboardingMilestone stage;
  final bool expanded;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final topic = roadmapStageTopic(stage.title);
    final description = stage.description?.trim();
    return Semantics(
      button: true,
      toggled: expanded,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (stage.weekNumber case final number?) ...[
                          Text(
                            l.roadmapWeek(number),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        Text(
                          topic.isEmpty ? l.roadmapMilestone : topic,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              if (expanded && description?.isNotEmpty == true) ...[
                const SizedBox(height: 10),
                Text(
                  description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final class _HistoryLesson extends StatelessWidget {
  const _HistoryLesson({required this.module, required this.index, super.key});
  final OnboardingRoadmapModule module;
  final int index;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 12, 20, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: MediaQuery.textScalerOf(context).scale(28),
            child: Text(
              (index + 1).toString().padLeft(2, '0'),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  module.title?.trim().isNotEmpty == true
                      ? module.title!
                      : context.l10n.roadmapModule,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (module.doneCount != null && module.totalCount != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${module.doneCount}/${module.totalCount}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
