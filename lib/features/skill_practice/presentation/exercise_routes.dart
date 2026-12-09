import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';

import '../data/exercise_draft_store.dart';
import '../data/just_audio_exercise_player.dart';
import '../domain/skill_exercise.dart';
import '../domain/skill_exercise_repository.dart';
import 'exercise_catalog_page.dart';
import 'exercise_page.dart';
import 'exercise_presentation.dart';
import 'exercise_result_page.dart';

List<RouteBase> exerciseRoutes() => [
  GoRoute(
    path: '${ExerciseLocations.root}/start/:id',
    builder: (context, state) {
      final id = int.tryParse(state.pathParameters['id'] ?? '');
      final courseId = int.tryParse(
        state.uri.queryParameters['courseId'] ?? '',
      );
      final assignmentId = int.tryParse(
        state.uri.queryParameters['assignmentId'] ?? '',
      );
      if (id == null || id <= 0) return const NotFoundPage();
      return _ExerciseEntry(
        builder: (context, account) {
          final tokens = getIt<TokenManager>(),
              revision = getIt<TokenManager>().sessionRevision;
          return ExercisePageView(
            repository: getIt<SkillExerciseRepository>(),
            exerciseId: id,
            initialSkill: ExerciseSkill.values
                .where(
                  (skill) => skill.name == state.uri.queryParameters['skill'],
                )
                .firstOrNull,
            store: PreferencesExerciseDraftStore(
              account,
              isCurrent: () =>
                  tokens.sessionRevision == revision &&
                  tokens.currentTokenPair?.snapshot?.userId == account,
            ),
            assignment:
                courseId != null &&
                    assignmentId != null &&
                    courseId > 0 &&
                    assignmentId > 0
                ? ExerciseAssignment(
                    courseId,
                    assignmentId,
                    createdAt: DateTime.tryParse(
                      state.uri.queryParameters['createdAt'] ?? '',
                    ),
                  )
                : null,
            createAudio: JustAudioExercisePlayer.new,
            onCompleted: () {
              unawaited(context.read<TodayPlanCubit?>()?.refresh());
              if (getIt.isRegistered<LearningProgressRepository>()) {
                final repo = getIt<LearningProgressRepository>();
                unawaited(
                  Future.wait([
                    repo.profile(),
                    repo.summary(),
                    repo.history(ProgressRange.week),
                    repo.milestones(),
                  ]),
                );
              }
            },
          );
        },
      );
    },
  ),
  GoRoute(
    path: '${ExerciseLocations.root}/results/:id',
    builder: (context, state) {
      final id = int.tryParse(state.pathParameters['id'] ?? '');
      return id == null || id <= 0
          ? const NotFoundPage()
          : _ExerciseEntry(
              builder: (_, _) => ExerciseResultPage(
                repository: getIt<SkillExerciseRepository>(),
                attemptId: id,
              ),
            );
    },
  ),
  for (final skill in ExerciseSkill.values) ...[
    GoRoute(
      path: ExerciseLocations.catalog(skill),
      builder: (_, state) => _ExerciseEntry(
        builder: (_, _) => ExerciseCatalogPage(
          repository: getIt<SkillExerciseRepository>(),
          skill: skill,
          initialGrammarPointId: skill == ExerciseSkill.grammar
              ? int.tryParse(state.uri.queryParameters['grammarPointId'] ?? '')
              : null,
        ),
      ),
    ),
    GoRoute(
      path: ExerciseLocations.history(skill),
      builder: (_, _) => _ExerciseEntry(
        builder: (_, _) => ExerciseCatalogPage(
          repository: getIt<SkillExerciseRepository>(),
          skill: skill,
          history: true,
        ),
      ),
    ),
  ],
];

final class _ExerciseEntry extends StatelessWidget {
  const _ExerciseEntry({required this.builder});
  final Widget Function(BuildContext, String) builder;
  @override
  Widget build(BuildContext context) => BlocBuilder<SessionBloc, SessionState>(
    builder: (context, state) {
      if (state is! SessionAuthenticated) return const SizedBox.shrink();
      return KeyedSubtree(
        key: ValueKey(state.user.id),
        child: Builder(builder: (context) => builder(context, state.user.id)),
      );
    },
  );
}
