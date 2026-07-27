import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';

final class PronunciationExerciseCard extends StatelessWidget {
  const PronunciationExerciseCard({
    required this.exercise,
    required this.onTap,
    super.key,
  });

  final PronunciationExercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColorScheme>()!;
    final difficulty = exercise.difficulty;
    final translation = exercise.translation?.trim();
    return Semantics(
      label: _semanticLabel(context, difficulty),
      button: true,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: appColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
          border: Border.all(color: appColors.outline),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.ink900.withValues(alpha: 0.035),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.xLarge),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      if (difficulty != null)
                        PronunciationDifficultyBadge(difficulty: difficulty),
                      const Spacer(),
                      _PracticeAffordance(color: theme.colorScheme.secondary),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  Text(
                    exercise.targetText,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: appColors.title,
                      fontSize: 18,
                      height: 1.32,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (translation != null && translation.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      translation,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: appColors.muted,
                        fontSize: 15,
                        height: 1.42,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _semanticLabel(BuildContext context, DifficultyLevel? difficulty) {
    if (difficulty == null) {
      return exercise.targetText;
    }
    return '${difficulty.localizedLabel(context)} exercise. ${exercise.targetText}';
  }
}

final class PronunciationDifficultyBadge extends StatelessWidget {
  const PronunciationDifficultyBadge({required this.difficulty, super.key});

  final DifficultyLevel difficulty;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsFor(difficulty);
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space2,
        vertical: AppSpacing.space1,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.foreground,
              shape: BoxShape.circle,
            ),
            child: const SizedBox.square(dimension: 6),
          ),
          const SizedBox(width: AppSpacing.space2),
          Text(
            difficulty.localizedLabel(context),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  _DifficultyColors _colorsFor(DifficultyLevel difficulty) {
    return switch (difficulty) {
      DifficultyLevel.beginner => const _DifficultyColors(
        foreground: AppColors.secondaryDark,
        background: AppColors.secondaryLight,
      ),
      DifficultyLevel.intermediate => const _DifficultyColors(
        foreground: AppColors.accentDark,
        background: AppColors.accentLight,
      ),
      DifficultyLevel.advanced => const _DifficultyColors(
        foreground: AppColors.error,
        background: AppColors.errorBackground,
      ),
    };
  }
}

final class _PracticeAffordance extends StatelessWidget {
  const _PracticeAffordance({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 38,
        child: Icon(Icons.arrow_forward_rounded, color: color, size: 21),
      ),
    );
  }
}

final class _DifficultyColors {
  const _DifficultyColors({required this.foreground, required this.background});

  final Color foreground;
  final Color background;
}

extension DifficultyLevelPresentation on DifficultyLevel {
  String localizedLabel(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      DifficultyLevel.beginner => l10n.exerciseDifficultyBeginner,
      DifficultyLevel.intermediate => l10n.exerciseDifficultyIntermediate,
      DifficultyLevel.advanced => l10n.exerciseDifficultyAdvanced,
    };
  }
}
