import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';

import '../domain/skill_exercise.dart';
import '../domain/skill_exercise_repository.dart';

final class ExerciseCatalogState {
  const ExerciseCatalogState({
    this.items = const [],
    this.points = const [],
    this.page = -1,
    this.hasMore = false,
    this.loading = false,
    this.cefr,
    this.grammarPointId,
    this.failure,
    this.pointsFailure,
  });
  final List<ExerciseSummary> items;
  final List<GrammarPoint> points;
  final int page;
  final bool hasMore, loading;
  final String? cefr;
  final int? grammarPointId;
  final AppFailure? failure, pointsFailure;
}

final class ExerciseCatalogCubit extends Cubit<ExerciseCatalogState> {
  ExerciseCatalogCubit(this.repository, this.skill, {this.history = false})
    : super(const ExerciseCatalogState());
  final SkillExerciseRepository repository;
  final ExerciseSkill skill;
  final bool history;
  int _generation = 0;
  Future<void> load({
    bool more = false,
    String? cefr,
    int? grammarPointId,
    bool filter = false,
  }) async {
    if (isClosed || (more && (state.loading || !state.hasMore))) return;
    final generation = ++_generation;
    final previous = state;
    final level = filter ? cefr : previous.cefr;
    final point = filter ? grammarPointId : previous.grammarPointId;
    final items = filter ? <ExerciseSummary>[] : previous.items;
    emit(
      ExerciseCatalogState(
        items: items,
        points: previous.points,
        page: previous.page,
        hasMore: previous.hasMore,
        loading: true,
        cefr: level,
        grammarPointId: point,
      ),
    );
    final response = history
        ? await repository.history(skill, page: more ? previous.page + 1 : 0)
        : await repository.catalog(
            skill,
            cefr: level,
            grammarPointId: point,
            page: more ? previous.page + 1 : 0,
          );
    if (isClosed || generation != _generation) return;
    final data = response.dataOrNull;
    emit(
      ExerciseCatalogState(
        items: data == null
            ? items
            : List.unmodifiable([if (more) ...items, ...data.items]),
        points: previous.points,
        page: data?.page ?? previous.page,
        hasMore: data?.hasMore ?? previous.hasMore,
        cefr: level,
        grammarPointId: point,
        failure: response.failureOrNull,
      ),
    );
    if (!more && !history && skill == ExerciseSkill.grammar) {
      final points = await repository.grammarPoints(cefr: level);
      if (isClosed || generation != _generation) return;
      emit(
        ExerciseCatalogState(
          items: state.items,
          page: state.page,
          hasMore: state.hasMore,
          cefr: level,
          grammarPointId: point,
          failure: state.failure,
          points: points.dataOrNull ?? previous.points,
          pointsFailure: points.failureOrNull,
        ),
      );
    }
  }
}
