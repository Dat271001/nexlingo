import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_exercise_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_exercise_card.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_exercise_filter.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';

/// Screen displaying list of pronunciation exercises for selection.
final class PronunciationExerciseListScreen extends StatelessWidget {
  const PronunciationExerciseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(
        context,
      ).extension<AppColorScheme>()!.background,
      appBar: AppBar(
        toolbarHeight: 72,
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.practice);
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        titleSpacing: 0,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              context.l10n.pronunciationTitle,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 23,
                height: 1.15,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              context.l10n.pronunciationExerciseListSubtitle,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.space3),
            child: IconButton.filledTonal(
              onPressed: () => context.push(_legacyPronunciationHistoryRoute),
              icon: const Icon(Icons.history_rounded),
              tooltip: context.l10n.viewHistory,
            ),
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
  bool _isLoading = true;
  bool _hasError = false;
  DifficultyLevel? _selectedDifficulty;

  @override
  void initState() {
    super.initState();
    _repository = getIt<PronunciationExerciseRepository>();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    final result = await _repository.getExercises();

    if (!mounted) return;

    result.fold(
      onSuccess: (exercises) {
        final availableDifficulties = _availableDifficulties(exercises);
        setState(() {
          _exercises = exercises;
          _isLoading = false;
          if (!availableDifficulties.contains(_selectedDifficulty)) {
            _selectedDifficulty = null;
          }
        });
      },
      onFailure: (_) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (_isLoading) {
      return const _ExerciseLoadingView();
    }

    if (_hasError) {
      return AppErrorState(
        title: l10n.pronunciationExerciseErrorTitle,
        message: l10n.pronunciationExerciseErrorMessage,
        onRetry: _loadExercises,
        retryLabel: l10n.tryAgain,
      );
    }

    final exercises = _exercises;
    if (exercises == null || exercises.isEmpty) {
      return AppEmptyState(
        icon: Icons.record_voice_over_outlined,
        title: l10n.pronunciationExerciseEmptyTitle,
        message: l10n.pronunciationExerciseEmptyMessage,
      );
    }

    final availableDifficulties = _availableDifficulties(exercises);
    final visibleExercises = _visibleExercises(exercises);

    return ListView(
      key: const Key('pronunciationExerciseList'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space4,
        AppSpacing.space4,
        0,
      ),
      children: <Widget>[
        const _ExerciseIntroCard(),
        const SizedBox(height: AppSpacing.space4),
        PronunciationExerciseFilter(
          availableDifficulties: availableDifficulties,
          selectedDifficulty: _selectedDifficulty,
          onSelected: (difficulty) {
            setState(() => _selectedDifficulty = difficulty);
          },
        ),
        const SizedBox(height: AppSpacing.space3),
        for (final exercise in visibleExercises) ...<Widget>[
          PronunciationExerciseCard(
            exercise: exercise,
            onTap: () =>
                context.push(AppRoutes.pronunciationPractice(exercise.id)),
          ),
          const SizedBox(height: AppSpacing.space3),
        ],
        SizedBox(
          key: const Key('pronunciationExerciseListBottomPadding'),
          height: 96 + MediaQuery.paddingOf(context).bottom,
        ),
      ],
    );
  }

  List<PronunciationExercise> _visibleExercises(
    List<PronunciationExercise> exercises,
  ) {
    final selectedDifficulty = _selectedDifficulty;
    if (selectedDifficulty == null) {
      return exercises;
    }
    return exercises
        .where((exercise) => exercise.difficulty == selectedDifficulty)
        .toList();
  }

  List<DifficultyLevel> _availableDifficulties(
    List<PronunciationExercise> exercises,
  ) {
    return DifficultyLevel.values
        .where(
          (difficulty) =>
              exercises.any((exercise) => exercise.difficulty == difficulty),
        )
        .toList();
  }
}

final class _ExerciseIntroCard extends StatelessWidget {
  const _ExerciseIntroCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColorScheme>()!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        border: Border.all(color: appColors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.secondaryLight,
                borderRadius: BorderRadius.circular(AppRadius.large),
              ),
              child: const SizedBox.square(
                dimension: 46,
                child: Icon(
                  Icons.record_voice_over_rounded,
                  color: AppColors.secondaryDark,
                  size: 25,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.l10n.pronunciationExerciseIntroTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: appColors.title,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space1),
                  Text(
                    context.l10n.pronunciationExerciseIntroMessage,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: appColors.muted,
                      height: 1.42,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _ExerciseLoadingView extends StatelessWidget {
  const _ExerciseLoadingView();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loadingExercises,
      liveRegion: true,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.space4),
        children: <Widget>[
          const _SkeletonBox(height: 94, radius: AppRadius.xLarge),
          const SizedBox(height: AppSpacing.space4),
          const Row(
            children: <Widget>[
              Flexible(
                flex: 3,
                child: _SkeletonBox(height: 38, radius: AppRadius.pill),
              ),
              SizedBox(width: AppSpacing.space2),
              Flexible(
                flex: 4,
                child: _SkeletonBox(height: 38, radius: AppRadius.pill),
              ),
              SizedBox(width: AppSpacing.space2),
              Flexible(
                flex: 5,
                child: _SkeletonBox(height: 38, radius: AppRadius.pill),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          for (var index = 0; index < 4; index++) ...const <Widget>[
            _SkeletonBox(
              key: Key('pronunciationExerciseLoadingSkeleton'),
              height: 118,
              radius: AppRadius.xLarge,
            ),
            SizedBox(height: AppSpacing.space3),
          ],
        ],
      ),
    );
  }
}

final class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.height, required this.radius, super.key});

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.neutral200.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: SizedBox(height: height),
    );
  }
}

const String _legacyPronunciationHistoryRoute =
    '/practice/pronunciation/history';
