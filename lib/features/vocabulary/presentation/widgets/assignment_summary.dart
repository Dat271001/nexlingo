import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';

import '../../domain/entities/word_assignment.dart';
import 'word_round_widgets.dart';

String assignmentModuleLabel(BuildContext context, String type) =>
    switch (type) {
      'VOCABULARY' => context.l10n.roundVocabularyModule,
      'SPEAKING' => context.l10n.roundSpeakingModule,
      'PRONUNCIATION' => context.l10n.roundPronunciationModule,
      _ => context.l10n.roundAssignments,
    };

IconData assignmentModuleIcon(String type) => switch (type) {
  'SPEAKING' => Icons.forum_outlined,
  'PRONUNCIATION' => Icons.graphic_eq_rounded,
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
    super.key,
  });
  final WordAssignment assignment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = assignment;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.large);
    return Card(
      margin: EdgeInsets.zero,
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
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.space2),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.small),
                    ),
                    child: Icon(
                      assignmentModuleIcon(a.moduleType),
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: Text(
                      assignmentModuleLabel(context, a.moduleType),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              Text(a.title, style: theme.textTheme.titleMedium),
              if (a.courseName != null) ...[
                const SizedBox(height: AppSpacing.space1),
                Text(
                  a.courseName!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.space3),
              Wrap(
                spacing: AppSpacing.space3,
                runSpacing: AppSpacing.space2,
                children: [
                  _Metadata(
                    icon: Icons.schedule_rounded,
                    text: a.deadlineAt == null
                        ? context.l10n.roundNoDeadline
                        : roundDate(context, a.deadlineAt!),
                  ),
                  _Metadata(
                    icon: Icons.assignment_turned_in_outlined,
                    text: roundSubmissionStatus(context, a.submissionStatus),
                  ),
                  if (a.wordCount != null)
                    Text(
                      context.l10n.vocabWordCount(a.wordCount!),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ],
          ),
        ),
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
