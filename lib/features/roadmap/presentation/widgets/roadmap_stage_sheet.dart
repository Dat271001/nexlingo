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
        .toList();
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
              itemCount: modules.length,
              itemBuilder: (context, index) {
                final module = modules[index];
                final locked = !unlocked || !module.canAccess;
                final destination = unlocked
                    ? roadmapModuleDestination(module)
                    : null;
                final completed = roadmapModuleCompleted(module);
                final active =
                    !locked && module.status == RoadmapModuleStatus.inProgress;
                final accent = destination == null
                    ? colors.onSurfaceVariant
                    : colors.primary;
                final progress = !locked
                    ? roadmapDisplayPercent(module.progressPercent)
                    : null;
                return CustomPaint(
                  painter: _LessonConnection(
                    first: index == 0,
                    last: index == modules.length - 1,
                    color: colors.outlineVariant,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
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
                              'roadmapLessonPanel-${module.moduleKey ?? index}',
                            ),
                            color: active
                                ? Color.alphaBlend(
                                    colors.primary.withValues(alpha: .04),
                                    colors.surface,
                                  )
                                : colors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.small,
                              ),
                              side: BorderSide(
                                color: active
                                    ? colors.primary.withValues(alpha: .24)
                                    : colors.outlineVariant.withValues(
                                        alpha: .65,
                                      ),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              key: ValueKey(
                                'roadmapSheetModule-${module.moduleKey ?? index}',
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.small,
                                ),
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
                                        roadmapModuleState(
                                          context,
                                          stage,
                                          module,
                                        ),
                                        if (!locked &&
                                            module.doneCount != null &&
                                            module.totalCount != null)
                                          '${module.doneCount}/${module.totalCount}',
                                      ].join(' · '),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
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
                              onTap: destination == null
                                  ? null
                                  : () => Navigator.pop(context, destination),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
