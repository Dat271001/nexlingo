import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/device_class.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_exercise_repository.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

/// Screen displaying list of pronunciation exercises for selection.
final class PronunciationExerciseListScreen extends StatelessWidget {
  const PronunciationExerciseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.pronunciationExercises),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.push(AppRoutes.pronunciationHistory),
            icon: const Icon(Icons.history),
            tooltip: context.l10n.viewHistory,
          ),
        ],
      ),
      body: _ExerciseListContent(),
    );
  }
}

class _ExerciseListContent extends StatefulWidget {
  @override
  State<_ExerciseListContent> createState() => _ExerciseListContentState();
}

class _ExerciseListContentState extends State<_ExerciseListContent> {
  late final PronunciationExerciseRepository _repository;
  List<PronunciationExercise>? _exercises;
  String? _error;
  bool _isLoading = true;
  _DifficultyFilter _filter = _DifficultyFilter.all;

  @override
  void initState() {
    super.initState();
    _repository = getIt<PronunciationExerciseRepository>();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _repository.getExercises();

    if (!mounted) return;

    result.fold(
      onSuccess: (exercises) {
        setState(() {
          _exercises = exercises;
          _isLoading = false;
        });
      },
      onFailure: (failure) {
        setState(() {
          _error = failure.message;
          _isLoading = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (_isLoading) {
      return AppLoadingIndicator(label: l10n.loadingExercises);
    }

    if (_error != null) {
      return AppErrorState(
        title: l10n.errorUnexpected,
        message: _error!,
        onRetry: _loadExercises,
      );
    }

    final exercises = _exercises;
    if (exercises == null || exercises.isEmpty) {
      return AppEmptyState(
        title: l10n.noExercisesAvailable,
        message: l10n.selectExercise,
      );
    }

    return ResponsiveBuilder(
      builder: (context, info) {
        final filteredExercises = _filteredExercises(exercises);
        return ListView.builder(
          padding: EdgeInsets.all(
            info.deviceClass == DeviceClass.compact
                ? AppSpacing.md
                : AppSpacing.lg,
          ),
          itemCount: filteredExercises.isEmpty
              ? 2
              : filteredExercises.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _ExerciseListHeader(totalCount: exercises.length),
                    const SizedBox(height: AppSpacing.lg),
                    _DifficultyFilterBar(
                      selected: _filter,
                      onSelected: (filter) => setState(() => _filter = filter),
                    ),
                  ],
                ),
              );
            }
            if (filteredExercises.isEmpty) {
              return AppEmptyState(
                title: l10n.noExercisesAvailable,
                message: l10n.selectExercise,
              );
            }
            final exercise = filteredExercises[index - 1];
            return _ExerciseCard(
              exercise: exercise,
              onTap: () =>
                  context.push(AppRoutes.pronunciationPractice(exercise.id)),
            );
          },
        );
      },
    );
  }

  List<PronunciationExercise> _filteredExercises(
    List<PronunciationExercise> exercises,
  ) {
    final difficulty = _filter.difficulty;
    if (difficulty == null) {
      return exercises;
    }
    return exercises
        .where((exercise) => exercise.difficulty == difficulty)
        .toList(growable: false);
  }
}

enum _DifficultyFilter {
  all(null),
  beginner(DifficultyLevel.beginner),
  intermediate(DifficultyLevel.intermediate),
  advanced(DifficultyLevel.advanced);

  const _DifficultyFilter(this.difficulty);

  final DifficultyLevel? difficulty;
}

class _ExerciseListHeader extends StatelessWidget {
  const _ExerciseListHeader({required this.totalCount});

  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.large),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primary, AppColors.secondary],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(AppRadius.medium),
                border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
              ),
              child: const Icon(Icons.graphic_eq_rounded, color: Colors.white),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.l10n.pronunciationPractice,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.selectExercise,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.82),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
              ),
              child: Text(
                '$totalCount',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DifficultyFilterBar extends StatelessWidget {
  const _DifficultyFilterBar({
    required this.selected,
    required this.onSelected,
  });

  final _DifficultyFilter selected;
  final ValueChanged<_DifficultyFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.l10n.exerciseFilterDifficulty,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _DifficultyFilter.values.map((filter) {
              final selectedFilter = selected == filter;
              final color = _filterColor(context, filter.difficulty);
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ChoiceChip(
                  selected: selectedFilter,
                  showCheckmark: false,
                  avatar: Icon(
                    filter == _DifficultyFilter.all ? Icons.tune : Icons.circle,
                    size: 14,
                    color: selectedFilter
                        ? color
                        : color.withValues(alpha: 0.8),
                  ),
                  label: Text(_filterLabel(context, filter)),
                  onSelected: (_) => onSelected(filter),
                  selectedColor: color.withValues(alpha: 0.16),
                  backgroundColor: theme.colorScheme.surface,
                  side: BorderSide(
                    color: selectedFilter
                        ? color.withValues(alpha: 0.70)
                        : theme.colorScheme.outlineVariant,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  labelStyle: theme.textTheme.labelLarge?.copyWith(
                    color: selectedFilter
                        ? color
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.exercise, required this.onTap});

  final PronunciationExercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _difficultyColor(context, exercise.difficulty);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink900.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.large),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: <Widget>[
                Container(
                  width: 4,
                  height: 68,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                  child: Icon(Icons.record_voice_over_rounded, color: accent),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        exercise.targetText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.ink900,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (exercise.translation != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          exercise.translation!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (exercise.difficulty != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _DifficultyBadge(difficulty: exercise.difficulty!),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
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

String _filterLabel(BuildContext context, _DifficultyFilter filter) {
  final l10n = context.l10n;
  return switch (filter) {
    _DifficultyFilter.all => l10n.exerciseDifficultyAll,
    _DifficultyFilter.beginner => l10n.exerciseDifficultyBeginner,
    _DifficultyFilter.intermediate => l10n.exerciseDifficultyIntermediate,
    _DifficultyFilter.advanced => l10n.exerciseDifficultyAdvanced,
  };
}

Color _filterColor(BuildContext context, DifficultyLevel? difficulty) {
  return difficulty == null
      ? Theme.of(context).colorScheme.primary
      : _difficultyColor(context, difficulty);
}

Color _difficultyColor(BuildContext context, DifficultyLevel? difficulty) {
  final colorScheme = Theme.of(context).colorScheme;
  return switch (difficulty) {
    DifficultyLevel.beginner => AppColors.secondaryDark,
    DifficultyLevel.intermediate => AppColors.accentDark,
    DifficultyLevel.advanced => colorScheme.error,
    null => colorScheme.primary,
  };
}

class _DifficultyBadge extends StatelessWidget {
  const _DifficultyBadge({required this.difficulty});

  final DifficultyLevel difficulty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final label = switch (difficulty) {
      DifficultyLevel.beginner => l10n.exerciseDifficultyBeginner,
      DifficultyLevel.intermediate => l10n.exerciseDifficultyIntermediate,
      DifficultyLevel.advanced => l10n.exerciseDifficultyAdvanced,
    };

    final color = _difficultyColor(context, difficulty);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
