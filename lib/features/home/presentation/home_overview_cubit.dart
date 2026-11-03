import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/progress/presentation/learning_progress_cubit.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';

final class HomeOverviewState {
  const HomeOverviewState({
    this.ready = false,
    this.plan = const TodayPlanState(status: TodayPlanStatus.loading),
    this.rhythm = const ProgressSection(loading: true),
    this.review = const VocabularyHomeSection(loading: true),
    this.classrooms,
  });

  final bool ready;
  final TodayPlanState plan;
  final ProgressSection<LearningProgressSummary> rhythm;
  final VocabularyHomeSection<VocabularySummary> review;
  final Result<ClassroomPage<StudentCourse>>? classrooms;
}

/// Home commits one presentation snapshot, not each endpoint's intermediate state.
final class HomeOverviewCubit extends Cubit<HomeOverviewState> {
  HomeOverviewCubit({
    required VocabularyRepository vocabulary,
    required LearningProgressRepository progress,
    TodayPlanCubit? plan,
    ClassroomUseCases? classrooms,
  }) : _vocabulary = VocabularyHomeCubit(repository: vocabulary),
       _progress = LearningProgressCubit(progress),
       _plan = plan,
       _classrooms = classrooms,
       super(const HomeOverviewState()) {
    _subscriptions.addAll([
      _vocabulary.stream.listen((_) => _revealInitialSnapshot()),
      _progress.stream.listen((_) => _revealInitialSnapshot()),
      if (plan != null) plan.stream.listen((_) => _revealInitialSnapshot()),
    ]);
  }

  final VocabularyHomeCubit _vocabulary;
  final LearningProgressCubit _progress;
  final TodayPlanCubit? _plan;
  final ClassroomUseCases? _classrooms;
  final _subscriptions = <StreamSubscription<Object?>>[];
  Future<void>? _request;
  bool _closing = false;

  TodayPlanState get _currentPlan =>
      _plan?.state ?? const TodayPlanState(status: TodayPlanStatus.empty);

  void _revealInitialSnapshot() {
    if (_closing || isClosed || state.ready || _request == null) return;
    if (_classrooms != null) return;
    if ((_plan == null || _currentPlan.plan != null) &&
        _progress.state.summary.data != null &&
        _vocabulary.state.summary.data != null) {
      emit(
        HomeOverviewState(
          ready: true,
          plan: _currentPlan,
          rhythm: _progress.state.summary,
          review: _vocabulary.state.summary,
        ),
      );
    }
  }

  Future<void> refresh({bool force = false, bool initial = false}) {
    if (_closing || isClosed) return Future.value();
    return _request ??= _load(
      force: force,
      initial: initial,
    ).whenComplete(() => _request = null);
  }

  Future<T> _settle<T>(
    Future<void> Function() load,
    T Function() current,
    T Function(AppFailure) failed,
  ) async {
    try {
      await load();
      return current();
    } catch (_) {
      return failed(
        const AppFailure(
          code: AppErrorCode.unknown,
          message: 'Unable to refresh Home',
        ),
      );
    }
  }

  Future<void> _load({required bool force, required bool initial}) async {
    final classrooms = _classrooms?.getCourses();
    final plan = _settle(
      () =>
          (initial ? _plan?.ensureLoaded() : _plan?.refresh()) ??
          Future.value(),
      () => _currentPlan,
      (failure) => TodayPlanState(
        status: TodayPlanStatus.failure,
        plan: _currentPlan.plan,
        failure: failure,
      ),
    );
    final rhythm = _settle(
      _progress.loadSummary,
      () => _progress.state.summary,
      (failure) => ProgressSection<LearningProgressSummary>(
        data: _progress.state.summary.data,
        failure: failure,
      ),
    );
    final review = _settle(
      () => _vocabulary.loadSummary(force: force),
      () => _vocabulary.state.summary,
      (failure) => VocabularyHomeSection<VocabularySummary>(
        data: _vocabulary.state.summary.data,
        failure: failure,
      ),
    );
    // All requests above have started; awaiting their results cannot serialize I/O.
    final next = HomeOverviewState(
      ready: true,
      plan: await plan,
      rhythm: await rhythm,
      review: await review,
      classrooms: await classrooms,
    );
    if (!_closing && !isClosed) emit(next);
  }

  @override
  Future<void> close() async {
    _closing = true;
    await Future.wait(
      _subscriptions.map((subscription) => subscription.cancel()),
    );
    await Future.wait([_vocabulary.close(), _progress.close()]);
    await super.close();
  }
}
