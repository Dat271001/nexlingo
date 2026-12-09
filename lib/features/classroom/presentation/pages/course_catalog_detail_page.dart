import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/app_avatar.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';

import '../../domain/entities/classroom.dart';
import '../widgets/course_dashboard_widgets.dart';

/// Catalog information only; enrolled curriculum and materials stay protected.
final class CourseCatalogDetailPage extends StatelessWidget {
  const CourseCatalogDetailPage({
    required this.item,
    required this.busy,
    required this.onAction,
    this.request,
    super.key,
  });

  final CourseCatalogItem item;
  final bool busy;
  final VoidCallback? onAction;
  final EnrollmentRequestItem? request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final l = context.l10n, course = item.course;
    final dates = [
      if (course.startDate != null)
        DateFormat.yMMMd(l.localeName).format(course.startDate!),
      if (course.endDate != null)
        DateFormat.yMMMd(l.localeName).format(course.endDate!),
    ].join(' - ');
    final label = request != null
        ? l.classroomRequestsTab
        : item.ctaLabel ??
              switch (item.ctaAction) {
                'REQUEST_ENROLLMENT' => l.classroomRequestEnroll,
                'VIEW_REQUEST' => l.classroomRequestsTab,
                'UPGRADE_PLAN' => l.classroomUpgradeCta,
                _ => l.classroomNotAvailable,
              };
    return Scaffold(
      key: const Key('courseCatalogDetail'),
      appBar: nexLingoAppBar(context, title: Text(l.classroomDetailTitle)),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.readableMaxWidth,
            ),
            child: SingleChildScrollView(
              key: const PageStorageKey('courseCatalogDetailScroll'),
              padding: const EdgeInsets.all(AppSpacing.space5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (item.thumbnailUrl?.trim().isNotEmpty == true) ...[
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: AppNetworkImage(
                        url: item.thumbnailUrl,
                        width: double.infinity,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space5),
                  ],
                  Wrap(
                    spacing: AppSpacing.space3,
                    runSpacing: AppSpacing.space2,
                    children: [
                      if (course.cefrTarget?.isNotEmpty == true)
                        Text(
                          course.cefrTarget!,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      if (course.requiredPlan?.isNotEmpty == true)
                        Text(
                          course.requiredPlan == 'PRO_MAX'
                              ? 'Pro Max'
                              : course.requiredPlan!,
                          style: theme.textTheme.labelLarge,
                        ),
                      if (course.badgeLabel?.isNotEmpty == true)
                        Text(
                          course.badgeLabel!,
                          style: theme.textTheme.labelLarge,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    course.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (course.teacherName?.trim().isNotEmpty == true) ...[
                    const SizedBox(height: AppSpacing.space5),
                    Row(
                      children: [
                        AppAvatar(url: course.teacherAvatarUrl, size: 44),
                        const SizedBox(width: AppSpacing.space3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.classroomTeacher,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                course.teacherName!,
                                style: theme.textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (dates.isNotEmpty || course.seatsLeft != null) ...[
                    const SizedBox(height: AppSpacing.space5),
                    if (dates.isNotEmpty)
                      _DetailLine(
                        icon: Icons.calendar_today_outlined,
                        text: dates,
                      ),
                    if (course.seatsLeft != null)
                      _DetailLine(
                        icon: Icons.groups_outlined,
                        text: course.full
                            ? l.classroomFull
                            : l.classroomSeatsLeft(course.seatsLeft!),
                      ),
                  ],
                  if (course.description?.trim().isNotEmpty == true) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: AppSpacing.space5,
                      ),
                      child: Divider(height: 1),
                    ),
                    SelectableText(
                      course.description!,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: colors.surface,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (request != null) ...[
                  Text(
                    enrollmentStatusLabel(context, request!.status),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                ],
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: ContentConstraints.readableMaxWidth,
                  ),
                  child: NexLingoPrimaryButton(
                    buttonKey: const Key('catalogDetailAction'),
                    label: label,
                    loading: busy,
                    onPressed: busy || onAction == null
                        ? null
                        : () {
                            onAction!();
                          },
                    icon: request != null
                        ? Icons.pending_actions_outlined
                        : Icons.arrow_forward_rounded,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.space1),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: AppSpacing.space3),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    ),
  );
}
