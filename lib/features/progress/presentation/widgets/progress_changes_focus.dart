import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_presentation.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import '../../domain/learning_progress.dart';
import '../progress_presentation.dart';
import 'progress_comparison_date.dart';
import 'progress_skill_link.dart';

class ProgressChangesFocus extends StatelessWidget {
  const ProgressChangesFocus({required this.summary, super.key});
  final LearningProgressSummary summary;

  static String? _practiceRoute(LearnerSkillType skill) => switch (skill) {
    LearnerSkillType.pronunciation => AppRoutes.pronunciationList,
    LearnerSkillType.vocabulary => AppRoutes.vocabulary,
    LearnerSkillType.speaking => AppRoutes.speaking,
    LearnerSkillType.reading => ExerciseLocations.catalog(
      ExerciseSkill.reading,
    ),
    LearnerSkillType.listening => ExerciseLocations.catalog(
      ExerciseSkill.listening,
    ),
    LearnerSkillType.grammar => ExerciseLocations.catalog(
      ExerciseSkill.grammar,
    ),
    LearnerSkillType.writing => null,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), l = context.l10n;
    final changes = summary.comparedWith == null
        ? <SkillChange>[]
        : summary.changes
              .where(
                (c) => c.skill != LearnerSkillType.unknown && c.delta != null,
              )
              .toList();
    final focus = summary.focusSkills
        .where((s) => _practiceRoute(s) != null)
        .toSet()
        .toList();
    if (summary.comparedWith == null && focus.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.space5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            key: const Key('progressChangesHeader'),
            children: [
              Expanded(
                flex: 5,
                child: Text(
                  l.progressChanges,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (summary.comparedWith case final date?) ...[
                const SizedBox(width: AppSpacing.space3),
                Expanded(flex: 4, child: ProgressComparisonDate(date: date)),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          DecoratedBox(
            key: const Key('progressChangesSurface'),
            decoration: BoxDecoration(
              color: context.appColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: .7),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (changes.isNotEmpty)
                    LayoutBuilder(
                      builder: (context, box) {
                        final columns =
                            box.maxWidth >= 280 &&
                                MediaQuery.textScalerOf(context).scale(14) <= 20
                            ? 2
                            : 1;
                        return Wrap(
                          spacing: AppSpacing.space3,
                          runSpacing: AppSpacing.space3,
                          children: [
                            for (final change in changes)
                              SizedBox(
                                width:
                                    (box.maxWidth -
                                        (columns - 1) * AppSpacing.space3) /
                                    columns,
                                child: _ChangeTile(change: change),
                              ),
                          ],
                        );
                      },
                    )
                  else if (summary.comparedWith != null)
                    Text(
                      l.progressNoChanges,
                      style: theme.textTheme.bodyMedium,
                    ),
                  if (focus.isNotEmpty) ...[
                    if (summary.comparedWith != null)
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: AppSpacing.space3,
                        ),
                        child: Divider(height: 1),
                      ),
                    Row(
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            Icons.track_changes_rounded,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Expanded(
                          child: Text(
                            l.progressFocus,
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns =
                            constraints.maxWidth >= 340 &&
                                MediaQuery.textScalerOf(context).scale(14) <= 18
                            ? 2
                            : 1;
                        return Wrap(
                          spacing: AppSpacing.space2,
                          runSpacing: AppSpacing.space2,
                          children: [
                            for (final skill in focus)
                              SizedBox(
                                width:
                                    (constraints.maxWidth -
                                        (columns - 1) * AppSpacing.space2) /
                                    columns,
                                child: ProgressSkillLink(
                                  key: Key('progressFocus-${skill.name}'),
                                  skill: skill,
                                  title: progressSkillName(context, skill),
                                  compact: true,
                                  onTap: () =>
                                      context.push(_practiceRoute(skill)!),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangeTile extends StatelessWidget {
  const _ChangeTile({required this.change});
  final SkillChange change;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), delta = change.delta!;
    final color = delta > 0
        ? context.appColors.success
        : delta < 0
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    return NexLingoCard(
      key: Key('progressChange-${change.skill.name}'),
      borderRadius: BorderRadius.circular(AppRadius.large),
      border: BorderSide(color: color.withValues(alpha: .2)),
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              progressSkillName(context, change.skill),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.space1),
            Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    delta > 0
                        ? Icons.keyboard_arrow_up
                        : delta < 0
                        ? Icons.keyboard_arrow_down
                        : Icons.remove,
                    size: 20,
                    color: color,
                  ),
                ),
                const SizedBox(width: AppSpacing.space1),
                Expanded(
                  child: Text(
                    context.l10n.progressDelta(
                      '${delta > 0 ? '+' : ''}${progressNumber(context, delta)}',
                    ),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
