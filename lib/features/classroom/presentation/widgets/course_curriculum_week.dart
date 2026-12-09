import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/classroom.dart';
import 'classroom_widgets.dart';

final class CourseCurriculumWeek extends StatelessWidget {
  const CourseCurriculumWeek({
    required this.week,
    required this.onAssignment,
    required this.onMaterial,
    required this.onTopic,
    super.key,
  });

  final CourseWeekDetail week;
  final ValueChanged<int> onAssignment;
  final ValueChanged<int> onMaterial;
  final ValueChanged<int> onTopic;

  static final _weekTitle = RegExp(
    r'^(?:tu\u1ea7n|week)(?=\s|\d|$)',
    caseSensitive: false,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = week.title.trim();
    final weekLabel = '${l.classroomWeek} ${week.weekNumber}';
    final showWeekLabel = title.isNotEmpty && !_weekTitle.hasMatch(title);
    final activities = week.activities
        .where((activity) => !activity.isLiveSession)
        .toList(growable: false);
    final dates = [
      if (week.startDate != null) DateFormat('dd/MM').format(week.startDate!),
      if (week.endDate != null) DateFormat('dd/MM').format(week.endDate!),
    ].join(' - ');

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space6),
      child: ExpansionTile(
        key: PageStorageKey('curriculum-${week.courseId}-${week.id}'),
        initiallyExpanded: true,
        tilePadding: EdgeInsets.zero,
        shape: const Border(),
        collapsedShape: const Border(),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        expansionAnimationStyle: AnimationStyle(
          duration: AppMotion.duration(context, AppMotion.component),
          curve: AppMotion.curve,
        ),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
                child: Text(
                  week.weekNumber.toString().padLeft(2, '0'),
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showWeekLabel) ...[
                    Text(
                      weekLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space1),
                  ],
                  Semantics(
                    header: true,
                    child: Text(
                      title.isEmpty ? weekLabel : title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space1),
                  Wrap(
                    spacing: AppSpacing.space3,
                    runSpacing: AppSpacing.space1,
                    children: [
                      ClassroomMetadata(
                        icon: Icons.format_list_bulleted_rounded,
                        text: l.classroomActivityCount(activities.length),
                      ),
                      if (dates.isNotEmpty)
                        ClassroomMetadata(
                          icon: Icons.date_range_outlined,
                          text: dates,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        children: [
          if (week.goal?.trim().isNotEmpty == true) ...[
            const SizedBox(height: AppSpacing.space3),
            Text(
              week.goal!.trim(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.space4),
          for (final activity in activities)
            Padding(
              key: ValueKey(activity.id),
              padding: const EdgeInsets.only(bottom: AppSpacing.space3),
              child: _CurriculumActivity(
                activity: activity,
                onAssignment: onAssignment,
                onMaterial: onMaterial,
                onTopic: onTopic,
              ),
            ),
        ],
      ),
    );
  }
}

final class _CurriculumActivity extends StatelessWidget {
  const _CurriculumActivity({
    required this.activity,
    required this.onAssignment,
    required this.onMaterial,
    required this.onTopic,
  });

  final CourseWeekActivity activity;
  final ValueChanged<int> onAssignment;
  final ValueChanged<int> onMaterial;
  final ValueChanged<int> onTopic;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final vocabulary = activity.activityType == 'VOCABULARY';
    final (label, icon, accent) = activity.hasAssignment
        ? (l.roundAssignments, Icons.assignment_outlined, colors.primary)
        : vocabulary
        ? (l.vocabTitle, Icons.style_outlined, colors.tertiary)
        : activity.activityType == 'MATERIAL'
        ? (
            l.classroomMaterials,
            Icons.description_outlined,
            colors.onSurfaceVariant,
          )
        : (
            l.classroomLearningContent,
            Icons.menu_book_outlined,
            colors.primary,
          );
    final canOpenAssignment =
        activity.hasAssignment && activity.assignmentId != null;
    final canOpenTopic =
        !activity.hasAssignment && vocabulary && activity.refId != null;
    final comingSoon = activity.hasAssignment && activity.assignmentId == null;
    final hasFooter =
        canOpenAssignment ||
        canOpenTopic ||
        comingSoon ||
        activity.materialIds.isNotEmpty;

    return NexLingoCard(
      key: ValueKey('curriculumActivity-${activity.id}'),
      level: NexLingoCardLevel.standard,
      borderRadius: BorderRadius.circular(AppRadius.small),
      border: BorderSide(color: colors.outlineVariant.withValues(alpha: .65)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(AppRadius.small),
                    ),
                    child: Icon(icon, size: 22, color: accent),
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (activity.title.trim() != label) ...[
                        Text(
                          label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: accent,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space1),
                      ],
                      Text(
                        activity.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (activity.note?.trim().isNotEmpty == true) ...[
              const SizedBox(height: AppSpacing.space3),
              Text(
                activity.note!.trim(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (activity.effectiveDeadlineAt != null) ...[
              const SizedBox(height: AppSpacing.space3),
              ClassroomMetadata(
                icon: Icons.schedule_outlined,
                text:
                    '${l.roundDeadline}: ${DateFormat('dd/MM/yyyy HH:mm').format(activity.effectiveDeadlineAt!.toUtc().add(const Duration(hours: 7)))}',
              ),
            ],
            if (hasFooter) ...[
              const SizedBox(height: AppSpacing.space3),
              Divider(
                height: 1,
                color: colors.outlineVariant.withValues(alpha: .5),
              ),
              const SizedBox(height: AppSpacing.space1),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space1,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (canOpenAssignment)
                    TextButton.icon(
                      key: ValueKey('openCurriculumAssignment-${activity.id}'),
                      onPressed: () => onAssignment(activity.assignmentId!),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: Text(l.classroomOpenActivity),
                    )
                  else if (canOpenTopic)
                    TextButton.icon(
                      onPressed: () => onTopic(activity.refId!),
                      icon: const Icon(Icons.style_outlined, size: 18),
                      label: Text(l.classroomRelatedTopics),
                    )
                  else if (comingSoon)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.space3,
                      ),
                      child: ClassroomMetadata(
                        icon: Icons.hourglass_empty_rounded,
                        text: l.classroomAssignmentComingSoon,
                      ),
                    ),
                  for (final id in activity.materialIds)
                    IconButton(
                      key: ValueKey(
                        'openCurriculumMaterial-${activity.id}-$id',
                      ),
                      tooltip: l.classroomAttachment,
                      onPressed: () => onMaterial(id),
                      icon: const Icon(Icons.attach_file_rounded, size: 20),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
