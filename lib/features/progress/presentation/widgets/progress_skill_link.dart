import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';

/// Shared visual identity for practice shortcuts and learning reports.
class ProgressSkillLink extends StatelessWidget {
  const ProgressSkillLink({
    required this.skill,
    required this.title,
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final LearnerSkillType skill;
  final String title;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    final icon = switch (skill) {
      LearnerSkillType.vocabulary => CupertinoIcons.square_stack,
      LearnerSkillType.pronunciation => CupertinoIcons.mic,
      LearnerSkillType.speaking => CupertinoIcons.chat_bubble,
      LearnerSkillType.reading => CupertinoIcons.doc_text,
      LearnerSkillType.listening => CupertinoIcons.headphones,
      LearnerSkillType.grammar => CupertinoIcons.textformat_abc,
      LearnerSkillType.writing => CupertinoIcons.pencil,
      LearnerSkillType.unknown => CupertinoIcons.question_circle,
    };
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space2,
              vertical: AppSpacing.space2,
            ),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: 36,
                    child: Icon(icon, size: 22, color: color),
                  ),
                ),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Text(
                    title,
                    style:
                        (compact
                                ? theme.textTheme.labelLarge
                                : theme.textTheme.titleSmall)
                            ?.copyWith(color: theme.colorScheme.onSurface),
                  ),
                ),
                const SizedBox(width: AppSpacing.space1),
                ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: color,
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
