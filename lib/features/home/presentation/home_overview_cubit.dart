import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/progress/presentation/learning_progress_cubit.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';

final class HomeOverviewState {
  const HomeOverviewState({
    this.plan = const TodayPlanState(status: TodayPlanStatus.loading),
    this.rhythm = const ProgressSection(loading: true),
    this.review = const VocabularyHomeSection(loading: true),
  });

  final TodayPlanState plan;
  final ProgressSection<LearningProgressSummary> rhythm;
  final VocabularyHomeSection<VocabularySummary> review;
}

final class HomeOverviewCubit extends Cubit<HomeOverviewState> {
  HomeOverviewCubit({
    required VocabularyRepository vocabulary,
    required LearningProgressRepository progress,
    TodayPlanCubit? plan,
  }) : _vocabulary = VocabularyHomeCubit(repository: vocabulary),
       _progress = LearningProgressCubit(progress),
       _plan = plan,
       super(
         HomeOverviewState(
           plan:
               plan?.state ??
               const TodayPlanState(status: TodayPlanStatus.empty),
         ),
       ) {
    _subscriptions.addAll([
      _vocabulary.stream.listen((_) => _publish()),
      _progress.stream.listen((_) => _publish()),
      if (plan != null) plan.stream.listen((_) => _publish()),
    ]);
  }

  final VocabularyHomeCubit _vocabulary;
  final LearningProgressCubit _progress;
  final TodayPlanCubit? _plan;
  final _subscriptions = <StreamSubscription<Object?>>[];
  Future<void>? _request;
  bool _closing = false;

  void _publish() {
    if (_closing || isClosed) return;
    final plan = _plan?.state ?? state.plan;
    final rhythm = _progress.state.summary;
    final review = _vocabulary.state.summary;
    if (plan == state.plan &&
        rhythm == state.rhythm &&
        review == state.review) {
      return;
    }
    emit(HomeOverviewState(plan: plan, rhythm: rhythm, review: review));
  }

  Future<void> refresh({
    bool force = false,
    bool initial = false,
    TodayPlanState? planOnLeave,
  }) {
    if (_closing || isClosed) return Future.value();
    return _request ??= Future.wait<void>([
      if (_plan case final plan?)
        initial ||
                (planOnLeave != null &&
                    plan.state.plan != null &&
                    plan.state.plan != planOnLeave.plan &&
                    plan.state.failure == null)
            ? plan.ensureLoaded()
            : plan.refresh(),
      _progress.loadSummary(),
      _vocabulary.loadSummary(force: force),
    ]).then<void>((_) => _publish()).whenComplete(() => _request = null);
  }

  @override
  Future<void> close() async {
    _closing = true;
    await Future.wait(_subscriptions.map((s) => s.cancel()));
    await Future.wait([_vocabulary.close(), _progress.close()]);
    await super.close();
  }
}
