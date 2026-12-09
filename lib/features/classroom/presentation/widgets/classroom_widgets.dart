import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/classroom.dart';
import '../bloc/classroom_cubit.dart';
import 'course_cover.dart';

/// Quiet touch feedback only here; keyboard focus and hover remain visible.
final class ClassroomInteractionTheme extends StatelessWidget {
  const ClassroomInteractionTheme({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overlay = WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.focused)) {
        return theme.colorScheme.primary.withValues(alpha: .12);
      }
      if (states.contains(WidgetState.hovered)) {
        return theme.colorScheme.primary.withValues(alpha: .04);
      }
      return Colors.transparent;
    });
    return Theme(
      data: theme.copyWith(
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        textButtonTheme: TextButtonThemeData(
          style: (theme.textButtonTheme.style ?? const ButtonStyle()).copyWith(
            overlayColor: overlay,
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: (theme.iconButtonTheme.style ?? const ButtonStyle()).copyWith(
            overlayColor: overlay,
          ),
        ),
      ),
      child: child,
    );
  }
}

final class ClassroomMetadata extends StatelessWidget {
  const ClassroomMetadata({required this.icon, required this.text, super.key});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        icon,
        size: 15,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: AppSpacing.space1),
      Flexible(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
    ],
  );
}

final class CourseLevel extends StatelessWidget {
  const CourseLevel(this.level, {super.key});
  final String level;
  @override
  Widget build(BuildContext context) => Text(
    level,
    style: Theme.of(context).textTheme.labelLarge?.copyWith(
      color: Theme.of(context).colorScheme.primary,
      fontWeight: FontWeight.w700,
    ),
  );
}

String classroomError(BuildContext context, AppFailure failure) {
  final l = context.l10n;
  return switch (failure.cause) {
    ClassroomFailure(code: 9001) => l.classroomNotAvailable,
    ClassroomFailure(code: 9007) => l.classroomAccessLost,
    ClassroomFailure(code: 9008) => l.classroomInactive,
    ClassroomFailure(code: 9013) => l.classroomPlanRequired,
    ClassroomFailure(code: 9003) => l.classroomMaterialMissing,
    ClassroomFailure(code: 9012) => l.classroomMaterialUnavailable,
    ClassroomFailure(code: 9407) => l.classroomErrorPlanRequired,
    ClassroomFailure(code: 9408) => l.classroomErrorPlanRequired,
    ClassroomFailure(code: 9422) => l.classroomLiveEnded,
    ClassroomFailure(code: 9423) => l.classroomLiveNotStarted,
    ClassroomFailure(code: 9424) => l.classroomErrorLiveUnavailable,
    ClassroomFailure(code: 9409) => l.classroomErrorNotEnrolling,
    ClassroomFailure(code: 9410) => l.classroomErrorCourseEnded,
    ClassroomFailure(code: 9411) => l.classroomErrorDuplicateRequest,
    ClassroomFailure(code: 9413) => l.classroomErrorRequestNotFound,
    ClassroomFailure(code: 9414) => l.classroomErrorRequestProcessed,
    ClassroomFailure(code: 9415) => l.classroomErrorCourseEnded,
    ClassroomFailure(code: 9416) => l.classroomErrorLiveUnavailable,
    ClassroomFailure(code: -1) => l.classroomViewerUnavailable,
    _ => l.classroomLoadError,
  };
}

String classroomDate(BuildContext context, DateTime date) => DateFormat.yMMMd(
  Localizations.localeOf(context).toLanguageTag(),
).format(date);

final class ClassroomEmpty extends StatelessWidget {
  const ClassroomEmpty({
    required this.title,
    this.description,
    this.compact = false,
    super.key,
  });
  final String title;
  final String? description;
  final bool compact;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: compact ? 20 : 48, horizontal: 20),
    child: Column(
      children: [
        Icon(
          Icons.school_outlined,
          size: 40,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (description != null) ...[
          const SizedBox(height: 8),
          Text(
            description!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ],
    ),
  );
}

final class ClassroomLeaderboardEmpty extends StatelessWidget {
  const ClassroomLeaderboardEmpty({
    required this.title,
    required this.description,
    super.key,
  });
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(alpha: .28),
          borderRadius: BorderRadius.circular(AppRadius.large),
          border: Border.all(color: colors.primary.withValues(alpha: .16)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space5),
          child: Column(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space3),
                  child: Icon(
                    Icons.emoji_events_outlined,
                    size: 36,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space3),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.space1),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class ClassroomListView<T> extends StatelessWidget {
  const ClassroomListView({
    required this.cubit,
    required this.empty,
    required this.itemBuilder,
    super.key,
  });
  final ClassroomListCubit<T> cubit;
  final Widget empty;
  final Widget Function(BuildContext, T, int) itemBuilder;
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<ClassroomListCubit<T>, ClassroomListState<T>>(
    bloc: cubit,
    builder: (context, state) => AppErrorFeedback(
      message: state.failure == null
          ? null
          : classroomError(context, state.failure!),
      errorIdentity: state.failure,
      child: NexLingoRefreshIndicator(
        onRefresh: cubit.load,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          itemCount: state.items.length + 1,
          itemBuilder: (context, index) {
            Widget child;
            if (index < state.items.length) {
              child = itemBuilder(context, state.items[index], index);
            } else if (state.loading && state.items.isEmpty) {
              child = const NexLingoSkeleton(rows: 4);
            } else if (state.failure != null) {
              child = TextButton.icon(
                onPressed: () =>
                    cubit.load(more: state.items.isNotEmpty && state.hasMore),
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.vocabRetry),
              );
            } else if (state.items.isEmpty && state.loaded) {
              child = empty;
            } else if (state.hasMore) {
              child = TextButton(
                onPressed: state.loading ? null : () => cubit.load(more: true),
                child: state.loading
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.l10n.notificationsLoadMore),
              );
            } else {
              child = const SizedBox.shrink();
            }
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ContentConstraints.readableMaxWidth,
                ),
                child: SizedBox(width: double.infinity, child: child),
              ),
            );
          },
        ),
      ),
    ),
  );
}

final class CourseTile extends StatelessWidget {
  const CourseTile({
    required this.course,
    required this.onTap,
    this.bottomSpacing = AppSpacing.space3,
    super.key,
  });
  final StudentCourse course;
  final VoidCallback onTap;
  final double bottomSpacing;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AppRadius.xLarge);
    final dateFormat = DateFormat(
      'dd/MM/yyyy',
      Localizations.localeOf(context).toLanguageTag(),
    );
    final dates = [
      if (course.startDate != null) dateFormat.format(course.startDate!),
      if (course.endDate != null) dateFormat.format(course.endDate!),
    ].join(' - ');
    final heading = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            course.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.space1),
        Icon(
          Icons.chevron_right_rounded,
          size: 20,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ],
    );
    final metadata = [
      if (course.teacherName?.trim().isNotEmpty == true) ...[
        const SizedBox(height: AppSpacing.space2),
        ClassroomMetadata(
          icon: Icons.person_outline_rounded,
          text: '${context.l10n.classroomTeacher}: ${course.teacherName}',
        ),
      ],
      if (dates.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.space2),
        ClassroomMetadata(icon: Icons.calendar_today_outlined, text: dates),
      ],
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: NexLingoCard(
        level: NexLingoCardLevel.interactive,
        borderRadius: radius,
        border: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: .08),
        ),
        shadowColor: theme.colorScheme.primary.withValues(alpha: .15),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space3),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stacked =
                    constraints.maxWidth <
                    280 * MediaQuery.textScalerOf(context).scale(14) / 14;
                final coverWidth = stacked ? 80.0 : 108.0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CourseCover(course: course, width: coverWidth),
                        const SizedBox(width: AppSpacing.space3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [heading, if (!stacked) ...metadata],
                          ),
                        ),
                      ],
                    ),
                    if (stacked) ...metadata,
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
