import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/learning/domain/learning_module_type.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';

import '../../domain/entities/word_assignment.dart';
import 'word_round_widgets.dart';

String assignmentModuleLabel(BuildContext context, String type) =>
    switch (LearningModuleType.fromApi(type).code) {
      'VOCABULARY' => context.l10n.roundVocabularyModule,
      'SPEAKING' => context.l10n.roundSpeakingModule,
      'PRONUNCIATION' => context.l10n.roundPronunciationModule,
      'READING' => context.l10n.rlgReading,
      'LISTENING' => context.l10n.rlgListening,
      'GRAMMAR' => context.l10n.rlgGrammar,
      _ => context.l10n.roundAssignments,
    };

IconData assignmentModuleIcon(String type) =>
    switch (LearningModuleType.fromApi(type).code) {
      'SPEAKING' => Icons.forum_outlined,
      'PRONUNCIATION' => Icons.graphic_eq_rounded,
      'LISTENING' => Icons.headphones_rounded,
      'GRAMMAR' => Icons.spellcheck_rounded,
      _ => Icons.auto_stories_outlined,
    };

class AssignmentSummary extends StatelessWidget {
  const AssignmentSummary({
    required this.title,
    this.moduleType = 'VOCABULARY',
    this.description,
    this.courseName,
    this.deadline,
    this.status,
    super.key,
  });
  final String title, moduleType;
  final String? description, courseName, status;
  final DateTime? deadline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      assignmentModuleLabel(context, moduleType),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    Text(title, style: theme.textTheme.titleLarge),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              const LearningArt(LearningArtwork.flashcards, size: 80),
            ],
          ),
          if (courseName != null) ...[
            const SizedBox(height: AppSpacing.space2),
            Text(
              courseName!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          if (description?.trim().isNotEmpty == true) ...[
            const SizedBox(height: AppSpacing.space4),
            Text(description!, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: AppSpacing.space4),
          Wrap(
            spacing: AppSpacing.space3,
            runSpacing: AppSpacing.space2,
            children: [
              _Metadata(
                icon: Icons.schedule_rounded,
                text: deadline == null
                    ? context.l10n.roundNoDeadline
                    : '${context.l10n.roundDeadline}: ${roundDate(context, deadline!)}',
              ),
              _Metadata(
                icon: Icons.assignment_turned_in_outlined,
                text: roundSubmissionStatus(context, status),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AssignmentCard extends StatelessWidget {
  const AssignmentCard({
    required this.assignment,
    required this.onTap,
    this.onRequestExtension,
    this.compact = false,
    super.key,
  });
  final WordAssignment assignment;
  final VoidCallback onTap;
  final VoidCallback? onRequestExtension;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final a = assignment;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.large);
    if (compact) {
      return Card(
        margin: EdgeInsets.zero,
        elevation: 2,
        shadowColor: colors.shadow.withValues(alpha: .12),
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: .6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                      ),
                      child: Icon(
                        assignmentModuleIcon(a.moduleType),
                        size: 25,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            assignmentModuleLabel(context, a.moduleType),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            a.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space1),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space3),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space2,
                  children: [
                    _Metadata(
                      icon: Icons.schedule_rounded,
                      text: a.effectiveDeadline == null
                          ? context.l10n.roundNoDeadline
                          : roundDate(context, a.effectiveDeadline!),
                    ),
                    _AssignmentStatus(assignment: a),
                  ],
                ),
                if (a.extensionStatus != null || onRequestExtension != null)
                  _AssignmentExtensionFooter(
                    assignment: a,
                    onRequestExtension: onRequestExtension,
                  ),
              ],
            ),
          ),
        ),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: .6)),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      assignmentModuleIcon(a.moduleType),
                      size: AppMetrics.iconSmall,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: Text(
                      assignmentModuleLabel(context, a.moduleType),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: AppMetrics.iconSmall,
                    color: colors.onSurfaceVariant.withValues(alpha: .6),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              Text(
                a.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (a.courseName?.trim().isNotEmpty == true) ...[
                const SizedBox(height: AppSpacing.space1),
                Text(
                  a.courseName!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.space3),
                child: Divider(height: 1),
              ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.space3,
                runSpacing: AppSpacing.space2,
                children: [
                  _Metadata(
                    icon: Icons.schedule_rounded,
                    text: a.effectiveDeadline == null
                        ? context.l10n.roundNoDeadline
                        : roundDate(context, a.effectiveDeadline!),
                  ),
                  _AssignmentStatus(assignment: a),
                ],
              ),
              if (a.extensionStatus != null || onRequestExtension != null)
                _AssignmentExtensionFooter(
                  assignment: a,
                  onRequestExtension: onRequestExtension,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _AssignmentExtensionFooter extends StatelessWidget {
  const _AssignmentExtensionFooter({
    required this.assignment,
    this.onRequestExtension,
  });
  final WordAssignment assignment;
  final VoidCallback? onRequestExtension;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final status = assignment.extensionStatus;
    final submitted =
        assignment.submissionStatus == 'GRADED' ||
        assignment.submissionStatus == 'SUBMITTED';
    final canRequest =
        onRequestExtension != null &&
        !submitted &&
        !assignment.hasPendingExtension &&
        !assignment.hasApprovedExtension;

    if (status == null && !canRequest) return const SizedBox.shrink();

    final badgeLabel = switch (status) {
      'PENDING' || 'REQUESTED' => l.classroomExtensionPending,
      'APPROVED' => l.classroomExtensionApproved,
      'REJECTED' => l.classroomExtensionRejected,
      _ => null,
    };
    final badgeColor = switch (status) {
      'APPROVED' => const Color(0xFF16A34A),
      'REJECTED' => colors.error,
      _ => colors.primary,
    };

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.space2),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.space2,
        runSpacing: AppSpacing.space1,
        children: [
          if (badgeLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space2,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                badgeLabel,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: badgeColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (canRequest)
            TextButton.icon(
              key: ValueKey('requestExtension-${assignment.id}'),
              onPressed: onRequestExtension,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space2,
                  vertical: 2,
                ),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.more_time_rounded, size: 15),
              label: Text(l.classroomExtensionRequest),
            ),
        ],
      ),
    );
  }
}

final class _AssignmentStatus extends StatelessWidget {
  const _AssignmentStatus({required this.assignment});
  final WordAssignment assignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = assignment.submissionStatus;
    final submitted = status == 'GRADED' || status == 'SUBMITTED';
    final color = submitted
        ? roundFeedbackColor(context, true)
        : status == 'LATE'
        ? colors.error
        : colors.onSurfaceVariant;
    final label = [
      roundSubmissionStatus(context, status),
      if (assignment.wordCount case final count?)
        context.l10n.vocabWordCount(count),
    ].join(' • ');
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space3,
        vertical: AppSpacing.space1,
      ),
      decoration: BoxDecoration(
        color: Color.alphaBlend(color.withValues(alpha: .06), colors.surface),
        border: Border.all(color: color.withValues(alpha: .14)),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(
              submitted ? Icons.check_rounded : Icons.assignment_outlined,
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: AppSpacing.space1),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metadata extends StatelessWidget {
  const _Metadata({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        icon,
        size: 16,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: AppSpacing.space1),
      Flexible(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
    ],
  );
}
