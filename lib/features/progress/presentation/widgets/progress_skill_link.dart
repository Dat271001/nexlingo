import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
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
    final (icon, color) = switch (skill) {
      LearnerSkillType.pronunciation => (
        Icons.mic_rounded,
        context.appColors.success,
      ),
      LearnerSkillType.speaking => (
        Icons.forum_rounded,
        theme.colorScheme.tertiary,
      ),
      _ => (Icons.menu_book_rounded, theme.colorScheme.primary),
    };
    return Material(
      color: compact ? color.withValues(alpha: .055) : Colors.transparent,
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
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                    child: Icon(icon, size: 23, color: color),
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
