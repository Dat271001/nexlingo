import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/classroom.dart';
import '../pages/classroom_pages.dart';
import 'classroom_widgets.dart';

final class HomeClassrooms extends StatelessWidget {
  const HomeClassrooms({required this.result, this.loading = false, super.key});
  final Result<ClassroomPage<StudentCourse>>? result;
  final bool loading;
  @override
  Widget build(BuildContext context) {
    final data = result?.dataOrNull;
    if ((!loading && result == null) || (data != null && data.items.isEmpty)) {
      return const SizedBox.shrink();
    }
    return AppErrorFeedback(
      message: result?.failureOrNull == null
          ? null
          : classroomError(context, result!.failureOrNull!),
      errorIdentity: result?.failureOrNull,
      child: ClassroomInteractionTheme(
        child: Padding(
          key: const Key('homeClassroomsSection'),
          padding: const EdgeInsets.only(top: AppSpacing.space5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final heading = Row(
                    children: [
                      Icon(
                        Icons.layers_outlined,
                        size: 22,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Expanded(
                        child: Text(
                          context.l10n.classroomTitle,
                          key: const Key('homeClassroomsTitle'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  );
                  final action = TextButton.icon(
                    key: const Key('homeClassroomsSeeAll'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.only(left: AppSpacing.space3),
                    ),
                    onPressed: () => context.push(ClassroomLocations.classes),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                    label: Text(context.l10n.classroomSeeAll),
                  );
                  if (constraints.maxWidth < 360 &&
                      MediaQuery.textScalerOf(context).scale(14) > 19) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        heading,
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: action,
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: heading),
                      action,
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.space1),
              if (loading && data == null)
                const _HomeCourseCard(course: null, onTap: null)
              else if (data != null && data.items.isNotEmpty)
                _HomeCourseCard(
                  course: data.items.first,
                  onTap: () => context.push(
                    ClassroomLocations.course(data.items.first.id),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _HomeCourseCard extends StatelessWidget {
  const _HomeCourseCard({required this.course, required this.onTap});

  final StudentCourse? course;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.xLarge);
    return NexLingoCard(
      key: const Key('homeClassroomCard'),
      level: NexLingoCardLevel.featured,
      shadowColor: colors.primary.withValues(alpha: .22),
      borderRadius: radius,
      border: BorderSide(color: colors.primary.withValues(alpha: .12)),
      child: ClipRRect(
        borderRadius: radius,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final largeText = MediaQuery.textScalerOf(context).scale(14) > 19;
            return Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/home_classroom_london.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) =>
                        ColoredBox(color: colors.surface),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colors.surface.withValues(
                            alpha: dark ? .96 : (largeText ? .94 : .55),
                          ),
                          colors.surface.withValues(
                            alpha: dark ? .92 : (largeText ? .92 : .35),
                          ),
                          colors.surface.withValues(
                            alpha: dark ? .70 : (largeText ? .82 : .03),
                          ),
                        ],
                        stops: const [0, .6, 1],
                      ),
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTap,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 136),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space4,
                          vertical: AppSpacing.space3,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(
                                right: largeText
                                    ? 0
                                    : constraints.maxWidth * .19,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.school_outlined,
                                    size: 25,
                                    color: colors.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.space2),
                                  Expanded(
                                    child: course == null
                                        ? const NexLingoSkeleton(
                                            key: Key(
                                              'homeClassroomFieldsLoading',
                                            ),
                                            child: Padding(
                                              padding: EdgeInsets.only(top: 6),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  SkeletonLine(fraction: .85),
                                                  SizedBox(height: 10),
                                                  SkeletonLine(fraction: .55),
                                                ],
                                              ),
                                            ),
                                          )
                                        : Text(
                                            course!.name,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                            if (course == null) ...[
                              const SizedBox(height: AppSpacing.space2),
                              const NexLingoSkeleton(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SkeletonBox(width: 140, height: 12),
                                    SizedBox(height: 8),
                                    SkeletonBox(width: 80, height: 12),
                                  ],
                                ),
                              ),
                            ],
                            if (course?.teacherName?.isNotEmpty == true) ...[
                              const SizedBox(height: AppSpacing.space2),
                              Padding(
                                padding: EdgeInsets.only(
                                  right: largeText ? 0 : 48,
                                ),
                                child: ClassroomMetadata(
                                  icon: Icons.person_outline_rounded,
                                  text:
                                      '${context.l10n.classroomTeacher}: ${course!.teacherName}',
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.space2),
                            Row(
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: AppSpacing.space3,
                                    runSpacing: AppSpacing.space2,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (course?.cefr?.isNotEmpty == true)
                                        CourseLevel(course!.cefr!),
                                      if (course?.startDate case final date?)
                                        ClassroomMetadata(
                                          icon: Icons.calendar_today_outlined,
                                          text: classroomDate(context, date),
                                        ),
                                    ],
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
              ],
            );
          },
        ),
      ),
    );
  }
}
