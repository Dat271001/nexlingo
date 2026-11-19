import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/classroom.dart';

const _courseActionStyle = ButtonStyle(
  minimumSize: WidgetStatePropertyAll(Size(0, 40)),
  padding: WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  ),
  shape: WidgetStatePropertyAll(StadiumBorder()),
);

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
      padding: const EdgeInsets.only(top: 24, bottom: 4),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.coursesIntro,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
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
                  width: 104,
                  height: 112,
                  cacheWidth: 320,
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
      padding: const EdgeInsets.only(top: 20, bottom: 4),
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
                      borderRadius: BorderRadius.circular(AppRadius.large),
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
                          vertical: 14,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  entries[i].$1,
                                  size: 22,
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
  int current = 0;
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (MediaQuery.textScalerOf(context).scale(14) > 21) {
        return Column(children: widget.children);
      }
      final width = widget.compact
          ? constraints.maxWidth.clamp(0, 230).toDouble()
          : constraints.maxWidth;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (!widget.compact &&
                  notification.depth == 0 &&
                  widget.children.isNotEmpty) {
                final index = (notification.metrics.pixels / width)
                    .round()
                    .clamp(0, widget.children.length - 1);
                if (index != current) setState(() => current = index);
              }
              return false;
            },
            child: SingleChildScrollView(
              controller: scroll,
              scrollDirection: Axis.horizontal,
              physics: widget.compact ? null : const PageScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final child in widget.children)
                    SizedBox(
                      width: width,
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: widget.compact ? 12 : 3,
                          left: widget.compact ? 0 : 3,
                        ),
                        child: child,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (!widget.compact && widget.children.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < widget.children.length; i++)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.primary.withValues(
                          alpha: i == current ? 1 : .18,
                        ),
                      ),
                    ),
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
        level: NexLingoCardLevel.interactive,
        border: BorderSide(color: colors.primary.withValues(alpha: .10)),
        shadowColor: colors.primary.withValues(alpha: .12),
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
                final cover = course.thumbnailUrl != null
                    ? AppNetworkImage(
                        url: course.thumbnailUrl,
                        width: largeText ? 48 : 64,
                        height: largeText ? 56 : 76,
                        borderRadius: BorderRadius.circular(AppRadius.small),
                      )
                    : Container(
                        width: 48,
                        height: 56,
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: .07),
                          borderRadius: BorderRadius.circular(AppRadius.small),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                level ?? '',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                final teacher = course.teacherName?.trim();
                final information = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    if (teacher?.isNotEmpty == true) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${context.l10n.classroomTeacher}: $teacher',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (course.thumbnailUrl != null || hasLevel) ...[
                          cover,
                          const SizedBox(width: 12),
                        ],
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
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (hasLevel && course.thumbnailUrl != null)
                          _CourseBadge(label: level!),
                        if (course.isEnded ||
                            course.active && course.status == 'IN_PROGRESS')
                          Text(
                            course.isEnded
                                ? context.l10n.coursesEnded
                                : context.l10n.coursesLearning,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: course.isEnded
                                  ? colors.onSurfaceVariant
                                  : colors.primary,
                            ),
                          ),
                      ],
                    ),
                    if (dates.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              dates,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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
    final colors = Theme.of(context).colorScheme;
    final l = context.l10n, course = item.course;
    final label =
        item.ctaLabel ??
        switch (item.ctaAction) {
          'REQUEST_ENROLLMENT' => l.classroomRequestEnroll,
          'VIEW_REQUEST' => l.classroomRequestsTab,
          'UPGRADE_PLAN' => l.classroomUpgradeCta,
          _ => l.classroomNotAvailable,
        };
    final buttonChild = Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: busy ? 0 : 1,
          child: Text(label, textAlign: TextAlign.center),
        ),
        if (busy)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    );
    final key = ValueKey('catalogCta-${course.id}');
    final action = busy ? null : onAction;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NexLingoCard(
        level: NexLingoCardLevel.interactive,
        border: BorderSide(color: colors.primary.withValues(alpha: .10)),
        shadowColor: colors.primary.withValues(alpha: .10),
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (compact && item.thumbnailUrl != null) ...[
                AppNetworkImage(
                  url: item.thumbnailUrl,
                  width: double.infinity,
                  height: 110,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                const SizedBox(height: 10),
              ],
              _CourseSummary(
                name: course.name,
                teacher: compact ? null : course.teacherName,
                description: compact ? null : course.description,
                thumbnailUrl: compact ? null : item.thumbnailUrl,
                metadata: [
                  if (course.cefrTarget?.isNotEmpty == true)
                    _CourseBadge(label: course.cefrTarget!),
                  if (!compact &&
                      course.requiredPlan != null &&
                      course.requiredPlan != 'BASIC')
                    Text(
                      course.requiredPlan == 'PRO_MAX'
                          ? 'Pro Max'
                          : course.requiredPlan!,
                    ),
                  if (!compact && course.seatsLeft != null)
                    Text(
                      course.full
                          ? l.classroomFull
                          : l.classroomSeatsLeft(course.seatsLeft!),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: actionPadding,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: switch (item.ctaAction) {
                    'REQUEST_ENROLLMENT' => FilledButton(
                      key: key,
                      style: _courseActionStyle,
                      onPressed: action,
                      child: buttonChild,
                    ),
                    'VIEW_REQUEST' => FilledButton.tonal(
                      key: key,
                      style: _courseActionStyle.merge(
                        FilledButton.styleFrom(
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.onPrimaryContainer,
                        ),
                      ),
                      onPressed: action,
                      child: buttonChild,
                    ),
                    'UPGRADE_PLAN' => OutlinedButton(
                      key: key,
                      style: _courseActionStyle,
                      onPressed: action,
                      child: buttonChild,
                    ),
                    _ => TextButton(
                      key: key,
                      onPressed: null,
                      child: buttonChild,
                    ),
                  },
                ),
              ),
            ],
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
    this.description,
    this.thumbnailUrl,
  });
  final String name;
  final String? teacher, description, thumbnailUrl;
  final List<Widget> metadata;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (teacher?.isNotEmpty == true) ...[
          const SizedBox(height: 6),
          Text(
            '${context.l10n.classroomTeacher}: $teacher',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (description?.isNotEmpty == true) ...[
          const SizedBox(height: 8),
          Text(
            description!,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (metadata.isNotEmpty) ...[
          const SizedBox(height: 10),
          DefaultTextStyle.merge(
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: metadata,
            ),
          ),
        ],
      ],
    );
    if (thumbnailUrl == null) return summary;
    final image = AppNetworkImage(
      url: thumbnailUrl,
      width: 84,
      height: 104,
      borderRadius: BorderRadius.circular(AppRadius.medium),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <
            280 * MediaQuery.textScalerOf(context).scale(14) / 14) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [image, const SizedBox(height: 12), summary],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            image,
            const SizedBox(width: 14),
            Expanded(child: summary),
          ],
        );
      },
    );
  }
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
