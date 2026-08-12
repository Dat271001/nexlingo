import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_exercise_card.dart';

final class PronunciationExerciseFilter extends StatelessWidget {
  const PronunciationExerciseFilter({
    required this.availableDifficulties,
    required this.selectedDifficulty,
    required this.onSelected,
    super.key,
  });

  final List<DifficultyLevel> availableDifficulties;
  final DifficultyLevel? selectedDifficulty;
  final ValueChanged<DifficultyLevel?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (availableDifficulties.isEmpty) {
      return const SizedBox.shrink();
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          _FilterChipButton(
            label: context.l10n.exerciseDifficultyAll,
            selected: selectedDifficulty == null,
            onTap: () => onSelected(null),
          ),
          for (final difficulty in availableDifficulties) ...<Widget>[
            const SizedBox(width: AppSpacing.space2),
            _FilterChipButton(
              label: difficulty.localizedLabel(context),
              selected: selectedDifficulty == difficulty,
              onTap: () => onSelected(difficulty),
            ),
          ],
        ],
      ),
    );
  }
}

final class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColorScheme>()!;
    final background = selected
        ? theme.colorScheme.secondary
        : appColors.surface;
    final foreground = selected
        ? theme.colorScheme.onSecondary
        : appColors.body;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 40, minWidth: 48),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space4,
              vertical: AppSpacing.space2,
            ),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(
                color: selected
                    ? theme.colorScheme.secondary
                    : appColors.outline,
              ),
            ),
            child: Center(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
