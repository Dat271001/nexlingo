import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/classroom.dart';

String enrollmentStatusLabel(BuildContext context, String status) {
  final l = context.l10n;
  return switch (status) {
    'PENDING' => l.classroomRequestPending,
    'WAITLISTED' => l.classroomRequestWaitlisted,
    'APPROVED' => l.classroomRequestApproved,
    'REJECTED' => l.classroomRequestRejected,
    'CANCELLED' => l.classroomRequestCancelled,
    _ => l.classroomNotAvailable,
  };
}

final class CourseDashboardIntro extends StatelessWidget {
  const CourseDashboardIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.coursesIntro,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.coursesSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (constraints.maxWidth >=
                300 * MediaQuery.textScalerOf(context).scale(14) / 14) ...[
              const SizedBox(width: 12),
              ExcludeSemantics(
                child: Image.asset(
                  'assets/images/learning_books.png',
                  width: 80,
                  height: 88,
                  cacheWidth: 240,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class CourseDashboardStats extends StatelessWidget {
  const CourseDashboardStats({
    required this.learning,
    required this.pending,
    required this.discovery,
    required this.onLearning,
    required this.onPending,
    required this.onDiscovery,
    super.key,
  });
  final String? learning, pending, discovery;
  final VoidCallback onLearning, onPending, onDiscovery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), l = context.l10n;
    final entries = [
      (Icons.menu_book_rounded, learning, l.coursesLearning, onLearning),
      (Icons.schedule_rounded, pending, l.coursesPendingShort, onPending),
      (Icons.explore_outlined, discovery, l.coursesExploreShort, onDiscovery),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = MediaQuery.textScalerOf(context).scale(14) > 21;
          final width = stacked
              ? constraints.maxWidth
              : (constraints.maxWidth - 20) / 3;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < entries.length; i++)
                SizedBox(
                  width: width,
                  child: Material(
                    color: i == 0
                        ? theme.colorScheme.primary.withValues(alpha: .045)
                        : theme.colorScheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      side: BorderSide(
                        color: theme.colorScheme.primary.withValues(alpha: .12),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: entries[i].$4,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  entries[i].$1,
                                  size: 20,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    entries[i].$2 ?? '-',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              entries[i].$3,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Preview lists are intentionally bounded to two enrolled / three discovery items.
final class CoursePreviewStrip extends StatefulWidget {
  const CoursePreviewStrip({
    required this.children,
    this.compact = false,
    super.key,
  });
  final List<Widget> children;
  final bool compact;
  @override
  State<CoursePreviewStrip> createState() => _CoursePreviewStripState();
}

final class _CoursePreviewStripState extends State<CoursePreviewStrip> {
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (widget.children.isEmpty) return const SizedBox.shrink();
      if (widget.children.length == 1) return widget.children.single;
      final wide = constraints.maxWidth >= 600;
      final width = wide
          ? (constraints.maxWidth - 12) / 2
          : constraints.maxWidth * (widget.compact ? .88 : .92);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            controller: scroll,
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < widget.children.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  SizedBox(width: width, child: widget.children[i]),
                ],
              ],
            ),
          ),
        ],
      );
    },
  );
}

final class CourseDiscoveryEmpty extends StatelessWidget {
  const CourseDiscoveryEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: .07),
                borderRadius: BorderRadius.circular(AppRadius.large),
                border: Border.all(
                  color: colors.primary.withValues(alpha: .10),
                ),
              ),
              child: Icon(
                Icons.auto_stories_outlined,
                size: 28,
                color: colors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            context.l10n.classroomExploreEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              context.l10n.classroomExploreEmptyBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class CourseSectionHeading extends StatelessWidget {
  const CourseSectionHeading({
    required this.title,
    this.icon,
    this.accent,
    this.onSeeAll,
    super.key,
  });
  final String title;
  final IconData? icon;
  final Color? accent;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final heading = Semantics(
      header: true,
      child: Row(
        children: [
          if (icon != null) ...[
            ExcludeSemantics(
              child: Icon(
                icon,
                size: 22,
                color: accent ?? theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(title, style: style)),
        ],
      ),
    );
    final action = TextButton(
      onPressed: onSeeAll,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.classroomSeeAll),
          const SizedBox(width: 2),
          const Icon(Icons.chevron_right_rounded, size: 18),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (onSeeAll == null) return heading;
          double measure(String text, TextStyle? textStyle) {
            final painter = TextPainter(
              text: TextSpan(text: text, style: textStyle),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
            )..layout();
            final width = painter.width;
            painter.dispose();
            return width;
          }

          final fits =
              measure(title, style) +
                  measure(
                    context.l10n.classroomSeeAll,
                    theme.textTheme.labelLarge,
                  ) +
                  (icon == null ? 0 : 32) +
                  58 <=
              constraints.maxWidth;
          return fits
              ? Row(
                  children: [
                    Expanded(child: heading),
                    action,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    heading,
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: action,
                    ),
                  ],
                );
        },
      ),
    );
  }
}

final class EnrolledCourseItem extends StatelessWidget {
  const EnrolledCourseItem({
    required this.course,
    required this.onTap,
    super.key,
  });
  final StudentCourse course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final dates = [
      if (course.startDate != null)
        DateFormat('dd/MM/yyyy').format(course.startDate!),
      if (course.endDate != null)
        DateFormat('dd/MM/yyyy').format(course.endDate!),
    ].join(' - ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NexLingoCard(
        level: NexLingoCardLevel.standard,
        border: BorderSide(color: colors.primary.withValues(alpha: .16)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.large),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Builder(
              builder: (context) {
                final largeText =
                    MediaQuery.textScalerOf(context).scale(14) > 21;
                final level = course.cefr?.trim();
                final hasLevel = level?.isNotEmpty == true;
                final thumbnail = course.thumbnailUrl?.trim();
                final hasImage = thumbnail?.isNotEmpty == true;
                final teacher = course.teacherName?.trim();
                final secondary = theme.textTheme.bodySmall!.copyWith(
                  color: colors.onSurfaceVariant,
                );
                final statusStyle = theme.textTheme.labelMedium!.copyWith(
                  color: course.isEnded
                      ? colors.onSurfaceVariant
                      : colors.primary,
                );
                final status = course.isEnded
                    ? context.l10n.coursesEnded
                    : course.active && course.status == 'IN_PROGRESS'
                    ? context.l10n.coursesLearning
                    : '';
                final cover = SizedBox(
                  width: largeText ? 48 : 64,
                  height: largeText ? 56 : 76,
                  child: hasImage
                      ? AppNetworkImage(
                          url: thumbnail,
                          borderRadius: BorderRadius.circular(AppRadius.small),
                        )
                      : hasLevel
                      ? Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: .07),
                            borderRadius: BorderRadius.circular(
                              AppRadius.small,
                            ),
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                level!,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          ),
                        )
                      : null,
                );
                final information = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CourseTextSlot(
                      text: course.name,
                      lines: 2,
                      style: theme.textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _CourseTextSlot(
                      text: teacher?.isNotEmpty == true
                          ? '${context.l10n.classroomTeacher}: $teacher'
                          : '',
                      lines: 1,
                      style: secondary,
                    ),
                  ],
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        cover,
                        const SizedBox(width: 12),
                        Expanded(child: information),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 22,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: .45),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (hasLevel && hasImage) ...[
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _CourseBadge(label: level!),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          flex: 3,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: _CourseTextSlot(
                              text: status,
                              lines: 1,
                              style: statusStyle,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (dates.isNotEmpty) ...[
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: _CourseTextSlot(
                            text: dates,
                            lines: largeText ? 2 : 1,
                            style: secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

final class CatalogCourseItem extends StatelessWidget {
  const CatalogCourseItem({
    required this.item,
    required this.busy,
    this.onAction,
    this.actionPadding = EdgeInsets.zero,
    this.compact = false,
    super.key,
  });
  final CourseCatalogItem item;
  final bool busy;
  final bool compact;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry actionPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final l = context.l10n, course = item.course;
    final label =
        item.ctaLabel ??
        switch (item.ctaAction) {
          'REQUEST_ENROLLMENT' => l.classroomRequestEnroll,
          'VIEW_REQUEST' => l.classroomRequestsTab,
          'UPGRADE_PLAN' => l.classroomUpgradeCta,
          _ => l.classroomNotAvailable,
        };
    final action = busy ? null : onAction;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        enabled: action != null,
        hint: l.classroomDetailTitle,
        child: NexLingoCard(
          level: NexLingoCardLevel.standard,
          border: BorderSide(color: colors.primary.withValues(alpha: .16)),
          child: InkWell(
            key: ValueKey('catalogCta-${course.id}'),
            onTap: action,
            borderRadius: BorderRadius.circular(AppRadius.large),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: compact ? 88 : 104,
                    child: item.thumbnailUrl != null
                        ? AppNetworkImage(
                            url: item.thumbnailUrl,
                            width: double.infinity,
                            height: compact ? 88 : 104,
                            borderRadius: BorderRadius.circular(
                              AppRadius.medium,
                            ),
                          )
                        : DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(
                                AppRadius.medium,
                              ),
                            ),
                            child: Icon(
                              Icons.auto_stories_outlined,
                              color: colors.onPrimaryContainer,
                              size: 40,
                            ),
                          ),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                          (MediaQuery.textScalerOf(context).scale(
                                        theme.textTheme.labelMedium!.fontSize!,
                                      ) *
                                      (theme.textTheme.labelMedium!.height ??
                                          1.4) +
                                  8)
                              .clamp(28, double.infinity),
                    ),
                    child: Row(
                      children: [
                        if (course.cefrTarget?.isNotEmpty == true)
                          _CourseBadge(label: course.cefrTarget!)
                        else
                          Icon(
                            Icons.auto_stories_outlined,
                            size: 24,
                            color: colors.primary,
                          ),
                        const Spacer(),
                        ExcludeSemantics(
                          child: SizedBox.square(
                            dimension: 28,
                            child: busy
                                ? const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 22,
                                    color: action == null
                                        ? colors.onSurfaceVariant
                                        : colors.primary,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  _CourseSummary(
                    name: course.name,
                    teacher: course.teacherName,
                    metadata: [
                      if (course.requiredPlan != null &&
                          course.requiredPlan != 'BASIC')
                        Text(
                          course.requiredPlan == 'PRO_MAX'
                              ? 'Pro Max'
                              : course.requiredPlan!,
                        ),
                      if (course.seatsLeft != null)
                        Text(
                          course.full
                              ? l.classroomFull
                              : l.classroomSeatsLeft(course.seatsLeft!),
                        ),
                      if (item.ctaAction != 'REQUEST_ENROLLMENT')
                        Padding(
                          padding: actionPadding,
                          child: Text(
                            label,
                            style: theme.textTheme.labelMedium!.copyWith(
                              color: action == null
                                  ? colors.onSurfaceVariant
                                  : colors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class EnrollmentRequestRow extends StatelessWidget {
  const EnrollmentRequestRow({
    required this.request,
    required this.onTap,
    super.key,
  });
  final EnrollmentRequestItem request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final accent = request.canCancel ? colors.tertiary : colors.primary;
    final badge = _CourseBadge(
      label: enrollmentStatusLabel(context, request.status),
      accent: request.status == 'REJECTED' ? colors.error : accent,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NexLingoCard(
        color: Color.alphaBlend(accent.withValues(alpha: .035), colors.surface),
        border: BorderSide(color: accent.withValues(alpha: .12)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.large),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final inline =
                    constraints.maxWidth >= 320 &&
                    MediaQuery.textScalerOf(context).scale(14) <= 17;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 40,
                        height: 44,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: .08),
                          borderRadius: BorderRadius.circular(AppRadius.small),
                        ),
                        child: Icon(
                          Icons.description_outlined,
                          color: accent,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.courseName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (request.createdAt != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.coursesRequestedOn(
                                DateFormat(
                                  'dd/MM/yyyy',
                                ).format(request.createdAt!),
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                          if (!inline) ...[const SizedBox(height: 8), badge],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (inline)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 104),
                        child: badge,
                      )
                    else
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: colors.onSurfaceVariant,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

final class _CourseSummary extends StatelessWidget {
  const _CourseSummary({
    required this.name,
    required this.metadata,
    this.teacher,
  });
  final String name;
  final String? teacher;
  final List<Widget> metadata;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CourseTextSlot(
          text: name,
          lines: 1,
          style: theme.textTheme.titleMedium!.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        _CourseTextSlot(
          text: teacher?.isNotEmpty == true
              ? '${context.l10n.classroomTeacher}: $teacher'
              : '',
          lines: 1,
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height:
              MediaQuery.textScalerOf(
                    context,
                  ).scale(theme.textTheme.labelMedium!.fontSize!) *
                  (theme.textTheme.labelMedium!.height ?? 1.4) +
              2,
          child: DefaultTextStyle.merge(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            child: Row(
              children: [
                for (var i = 0; i < metadata.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Flexible(child: metadata[i]),
                ],
              ],
            ),
          ),
        ),
      ],
    );
    return summary;
  }
}

// Reserve the same text lines in each course card; the existing detail route
// provides full text. Height follows accessibility scaling rather than pixels.
final class _CourseTextSlot extends StatelessWidget {
  const _CourseTextSlot({
    required this.text,
    required this.lines,
    required this.style,
  });
  final String text;
  final int lines;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => SizedBox(
    height:
        MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
            (style.height ?? 1.4) *
            lines +
        2,
    child: text.isEmpty
        ? null
        : Text(
            text,
            maxLines: lines,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
  );
}

final class _CourseBadge extends StatelessWidget {
  const _CourseBadge({required this.label, this.accent});
  final String label;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final color = accent ?? Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
