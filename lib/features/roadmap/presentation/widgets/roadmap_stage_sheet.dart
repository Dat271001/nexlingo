import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';

import '../roadmap_module_destination.dart';
import '../roadmap_stage_title.dart';
import 'roadmap_details_sheet.dart';
import 'roadmap_module_card.dart' show roadmapDisplayPercent;
import 'roadmap_path_nodes.dart';

Future<String?> showRoadmapStageSheet(
  BuildContext context,
  OnboardingMilestone stage,
) => showModalBottomSheet<String>(
  context: context,
  useRootNavigator: true,
  sheetAnimationStyle: AppMotion.sheetStyle(context),
  isScrollControlled: true,
  useSafeArea: true,
  enableDrag: false,
  showDragHandle: false,
  builder: (context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final modules = stage.modules
        .where((m) => !isFinalAssessmentModule(m.type))
        .toList(growable: false);
    final groups = _groupModules(stage, modules);
    final items = <Object>[
      for (final group in groups) ...[
        group,
        for (final module in group.modules)
          _RoadmapDayModule(group.day, module),
      ],
    ];
    final unlocked = roadmapStageAllows(stage);
    final percent = unlocked
        ? roadmapDisplayPercent(stage.progressPercent)
        : null;
    final description = stage.description?.trim();
    final topic = roadmapStageTopic(stage.title);
    return RoadmapDetailsSheet(
      key: const Key('roadmapStageSheet'),
      eyebrow: stage.weekNumber == null
          ? null
          : l.roadmapWeek(stage.weekNumber!),
      title: topic.isEmpty ? l.roadmapMilestone : topic,
      subtitle: !unlocked
          ? Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  l.roadmapLocked,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            )
          : percent == null
          ? null
          : Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: percent / 100,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${NumberFormat('0.#', l.localeName).format(percent)}%',
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
      body: Theme(
        data: theme.copyWith(
          splashColor: colors.primary.withValues(alpha: .08),
          highlightColor: colors.primary.withValues(alpha: .05),
          hoverColor: colors.primary.withValues(alpha: .04),
        ),
        child: CustomScrollView(
          key: const Key('roadmapStageSheetBody'),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (description?.isNotEmpty == true) ...[
                      Text(
                        description!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    Text(
                      l.roadmapStageModulesTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                if (item case final _RoadmapDayGroup group) {
                  return _RoadmapDayHeader(group: group, unlocked: unlocked);
                }
                final moduleItem = item as _RoadmapDayModule;
                return _RoadmapSheetModuleRow(
                  stage: stage,
                  module: moduleItem.module,
                  day: moduleItem.day,
                  unlocked: unlocked,
                  first: index == 0,
                  last: index == items.length - 1,
                  onOpen: (destination) => Navigator.pop(context, destination),
                );
              },
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.paddingOf(context).bottom + 24,
              ),
            ),
          ],
        ),
      ),
    );
  },
);

final class _RoadmapDayGroup {
  const _RoadmapDayGroup(
    this.dayNumber,
    this.day,
    this.modules, {
    this.current = false,
  });
  final int? dayNumber;
  final RoadmapLearningDay? day;
  final List<OnboardingRoadmapModule> modules;
  final bool current;
}

final class _RoadmapDayModule {
  const _RoadmapDayModule(this.day, this.module);
  final RoadmapLearningDay? day;
  final OnboardingRoadmapModule module;
}

List<_RoadmapDayGroup> _groupModules(
  OnboardingMilestone stage,
  List<OnboardingRoadmapModule> modules,
) {
  final grouped = <int?, List<OnboardingRoadmapModule>>{};
  final dayMetadata = <int?, RoadmapLearningDay>{
    for (final day in stage.days)
      if (day.dayNumber != null && day.hasContent) day.dayNumber!: day,
  };
  for (final module in modules) {
    if (module.days.isEmpty) {
      grouped.putIfAbsent(null, () => []).add(module);
      continue;
    }
    for (final day in module.days) {
      if (day.dayNumber == null || !day.hasContent) continue;
      grouped.putIfAbsent(day.dayNumber, () => []).add(module);
      dayMetadata.putIfAbsent(day.dayNumber!, () => day);
    }
  }
  final order = <int?>[
    for (final day in stage.days)
      if (day.dayNumber != null && day.hasContent) day.dayNumber,
    for (final dayNumber in grouped.keys)
      if (dayNumber != null &&
          !stage.days.any((day) => day.dayNumber == dayNumber))
        dayNumber,
    if (grouped.containsKey(null)) null,
  ];
  return [
    for (final dayNumber in order)
      _RoadmapDayGroup(
        dayNumber,
        dayNumber == null ? null : dayMetadata[dayNumber],
        List.unmodifiable(grouped[dayNumber] ?? const []),
        current: dayNumber != null && dayNumber == stage.currentDay,
      ),
  ];
}

final class _RoadmapDayHeader extends StatelessWidget {
  const _RoadmapDayHeader({required this.group, required this.unlocked});
  final _RoadmapDayGroup group;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final day = group.day;
    final completed = day?.isCompleted == true;
    final locked = !unlocked;
    final current = group.current && !completed && !locked;
    final label = group.dayNumber == null
        ? context.l10n.roadmapStageModulesTitle
        : context.l10n.roadmapDay(group.dayNumber!);
    final state = locked
        ? context.l10n.roadmapLocked
        : completed
        ? context.l10n.roadmapCompleted
        : current
        ? context.l10n.roadmapInProgressBadge
        : context.l10n.roadmapAvailable;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          Icon(
            completed
                ? Icons.check_circle_rounded
                : locked
                ? Icons.lock_outline_rounded
                : current
                ? Icons.play_circle_outline_rounded
                : Icons.today_outlined,
            size: 18,
            color: completed || current
                ? colors.primary
                : colors.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: locked ? colors.onSurfaceVariant : colors.onSurface,
              ),
            ),
          ),
          if (!locked)
            Text(
              state,
              style: theme.textTheme.labelSmall?.copyWith(
                color: completed || current
                    ? colors.primary
                    : colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

final class _RoadmapSheetModuleRow extends StatelessWidget {
  const _RoadmapSheetModuleRow({
    required this.stage,
    required this.module,
    required this.day,
    required this.unlocked,
    required this.first,
    required this.last,
    required this.onOpen,
    super.key,
  });
  final OnboardingMilestone stage;
  final OnboardingRoadmapModule module;
  final RoadmapLearningDay? day;
  final bool unlocked, first, last;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locked = !unlocked || !module.canAccess;
    final destination = unlocked ? roadmapModuleDestination(module) : null;
    final completed = day?.isCompleted ?? roadmapModuleCompleted(module);
    final active =
        !locked &&
        !completed &&
        module.status == RoadmapModuleStatus.inProgress;
    final accent = destination == null
        ? colors.onSurfaceVariant
        : colors.primary;
    final doneCount = day?.doneCount ?? module.doneCount;
    final totalCount = day?.totalCount ?? module.totalCount;
    final progress = day == null && !locked
        ? roadmapDisplayPercent(module.progressPercent)
        : null;
    return CustomPaint(
      painter: _LessonConnection(
        first: first,
        last: last,
        color: colors.outlineVariant,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surface,
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Icon(
                  locked
                      ? Icons.lock_rounded
                      : destination == null
                      ? Icons.help_outline_rounded
                      : completed
                      ? Icons.check_rounded
                      : active
                      ? Icons.play_arrow_rounded
                      : Icons.arrow_forward_rounded,
                  color: accent,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Material(
                key: ValueKey(
                  'roadmapLessonPanel-${module.moduleKey ?? module.title}',
                ),
                color: active
                    ? Color.alphaBlend(
                        colors.primary.withValues(alpha: .04),
                        colors.surface,
                      )
                    : colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.small),
                  side: BorderSide(
                    color: active
                        ? colors.primary.withValues(alpha: .24)
                        : colors.outlineVariant.withValues(alpha: .65),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  key: ValueKey(
                    'roadmapSheetModule-${module.moduleKey ?? module.title}',
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  title: Text(
                    module.title?.trim().isNotEmpty == true
                        ? module.title!
                        : l.roadmapModule,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: locked
                          ? colors.onSurfaceVariant
                          : colors.onSurface,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          [
                            day == null
                                ? roadmapModuleState(context, stage, module)
                                : completed
                                ? l.roadmapCompleted
                                : locked
                                ? l.roadmapLocked
                                : l.roadmapAvailable,
                            if (!locked &&
                                doneCount != null &&
                                totalCount != null)
                              '$doneCount/$totalCount',
                          ].join(' · '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: active
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                        ),
                        if (active && progress != null) ...[
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: progress / 100,
                            minHeight: 3,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ],
                    ),
                  ),
                  trailing: destination == null
                      ? null
                      : Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: colors.primary,
                        ),
                  onTap: destination == null ? null : () => onOpen(destination),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _LessonConnection extends CustomPainter {
  const _LessonConnection({
    required this.first,
    required this.last,
    required this.color,
  });
  final bool first, last;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(32, first ? size.height / 2 : 0),
      Offset(32, last ? size.height / 2 : size.height),
      Paint()
        ..color = color
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _LessonConnection old) =>
      first != old.first || last != old.last || color != old.color;
}
