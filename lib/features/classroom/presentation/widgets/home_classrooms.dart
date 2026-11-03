import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/classroom.dart';
import '../pages/classroom_pages.dart';
import 'classroom_widgets.dart';

final class HomeClassrooms extends StatelessWidget {
  const HomeClassrooms({required this.result, super.key});
  final Result<ClassroomPage<StudentCourse>>? result;
  @override
  Widget build(BuildContext context) {
    final data = result?.dataOrNull;
    if (result == null || (data != null && data.items.isEmpty)) {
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
              if (data != null && data.items.isNotEmpty)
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

  final StudentCourse course;
  final VoidCallback onTap;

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
                      constraints: const BoxConstraints(minHeight: 176),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space4),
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
                                    child: Text(
                                      course.name,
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
                            if (course.teacherName?.isNotEmpty == true) ...[
                              const SizedBox(height: AppSpacing.space3),
                              Padding(
                                padding: EdgeInsets.only(
                                  right: largeText ? 0 : 48,
                                ),
                                child: ClassroomMetadata(
                                  icon: Icons.person_outline_rounded,
                                  text:
                                      '${context.l10n.classroomTeacher}: ${course.teacherName}',
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.space3),
                            Row(
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: AppSpacing.space3,
                                    runSpacing: AppSpacing.space2,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (course.cefr?.isNotEmpty == true)
                                        CourseLevel(course.cefr!),
                                      if (course.startDate case final date?)
                                        ClassroomMetadata(
                                          icon: Icons.calendar_today_outlined,
                                          text: classroomDate(context, date),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.space2),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: colors.surface.withValues(
                                      alpha: .94,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Icon(
                                      Icons.arrow_forward_rounded,
                                      color: colors.primary,
                                      size: 22,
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
              ],
            );
          },
        ),
      ),
    );
  }
}
