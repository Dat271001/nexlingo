import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/device_class.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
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
        return ListView.builder(
          padding: EdgeInsets.all(
            info.deviceClass == DeviceClass.compact
                ? AppSpacing.md
                : AppSpacing.lg,
          ),
          itemCount: exercises.length,
          itemBuilder: (context, index) {
            return _ExerciseCard(
              exercise: exercises[index],
              onTap: () => context.push(
                AppRoutes.pronunciationPractice(exercises[index].id),
              ),
            );
          },
        );
      },
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onTap,
  });

  final PronunciationExercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Target text
              Text(
                exercise.targetText,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),

              // Translation (if available)
              if (exercise.translation != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  exercise.translation!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],

              // Difficulty badge (if available)
              if (exercise.difficulty != null) ...[
                const SizedBox(height: AppSpacing.md),
                _DifficultyBadge(difficulty: exercise.difficulty!),
              ],
            ],
          ),
        ),
      ),
    );
  }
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

    final color = switch (difficulty) {
      DifficultyLevel.beginner => Colors.green,
      DifficultyLevel.intermediate => Colors.orange,
      DifficultyLevel.advanced => Colors.red,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
