import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/home/presentation/home_overview_cubit.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_reads.dart';

import '../../adaptive_learning/adaptive_fixtures.dart';
import '../../progress/progress_fixtures.dart';
import '../../vocabulary/helpers/vocabulary_fakes.dart';

class _Vocabulary extends VocabularyFakeRepository {
  Completer<Result<VocabularySummary>>? pending;
  VocabularySummary summary = const VocabularySummary(dueTodayCount: 5);

  @override
  Future<Result<VocabularySummary>> getSummary() async {
    summaries++;
    return pending == null ? Result.success(summary) : pending!.future;
  }
}

class _CachedVocabulary extends _Vocabulary
    implements VocabularyReadRepository {
  final revalidated = Completer<Result<VocabularySummary>>();

  @override
  Stream<Result<VocabularySummary>> watchSummary({bool force = false}) async* {
    summaries++;
    yield Result.success(summary);
    yield await revalidated.future;
  }
}

class _CachedProgress extends Fake
    implements LearningProgressRepository, ProgressSnapshotRepository {
  final revalidated = Completer<Result<LearningProgressSummary>>();
  final snapshot = const LearningProgressSummary(streak: 2, todayMinutes: 10);

  @override
  T? cached<T extends Object>(String section) =>
      section == 'summary' ? snapshot as T : null;

  @override
  Future<Result<LearningProgressSummary>> summary() => revalidated.future;
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  testWidgets('cold Home timing with staggered repository responses', (
    tester,
  ) async {
    final vocabulary = _Vocabulary()..pending = Completer();
    final progress = ProgressFake()..pendingSummary = Completer();
    final pendingPlan = Completer<Result<TodayPlan>>();
    final adaptive = AdaptiveFakeRepository()
      ..onLoad = () => pendingPlan.future;
    final plan = TodayPlanCubit(adaptive);
    final home = HomeOverviewCubit(
      vocabulary: vocabulary,
      progress: progress,
      plan: plan,
    );
    addTearDown(plan.close);
    addTearDown(home.close);
    final start = tester.binding.clock.now();
    Duration? first;
    final subscription = home.stream.listen((s) {
      if (s.plan.plan != null) {
        first ??= tester.binding.clock.now().difference(start);
      }
    });
    addTearDown(subscription.cancel);
    final load = home.refresh(initial: true);
    await tester.pump(const Duration(milliseconds: 40));
    pendingPlan.complete(adaptive.result);
    await tester.pump(const Duration(milliseconds: 80));
    progress.pendingSummary!.complete(Result.success(progress.overview));
    await tester.pump(const Duration(milliseconds: 680));
    vocabulary.pending!.complete(Result.success(vocabulary.summary));
    await load;
    await tester.pump();
    // ignore: avoid_print
    print(
      'Home fixture: plan visible at ${first?.inMilliseconds}ms; reads ${adaptive.calls}/${progress.summaryCalls}/${vocabulary.summaries}',
    );
    expect(first, const Duration(milliseconds: 40));
    expect(
      [adaptive.calls, progress.summaryCalls, vocabulary.summaries],
      [1, 1, 1],
    );
  });
  test(
    'starts all reads together and reveals each completed section',
    () async {
      final vocabulary = _Vocabulary()..pending = Completer();
      final progress = ProgressFake()..pendingSummary = Completer();
      final pendingPlan = Completer<Result<TodayPlan>>();
      final adaptive = AdaptiveFakeRepository()
        ..onLoad = () => pendingPlan.future;
      final plan = TodayPlanCubit(adaptive);
      final home = HomeOverviewCubit(
        vocabulary: vocabulary,
        progress: progress,
        plan: plan,
      );
      addTearDown(home.close);
      addTearDown(plan.close);
      final request = home.refresh(initial: true);
      final duplicate = home.refresh();
      await _flush();
      expect(identical(request, duplicate), isTrue);
      expect(adaptive.calls, 1);
      expect(progress.summaryCalls, 1);
      expect(vocabulary.summaries, 1);
      expect(progress.profileCalls, 0);
      pendingPlan.complete(adaptive.result);
      progress.pendingSummary!.complete(Result.success(progress.overview));
      await _flush();
      expect(home.state.plan.plan, adaptive.result.dataOrNull);
      expect(home.state.rhythm.data, progress.overview);
      expect(home.state.review.data, isNull);
      vocabulary.pending!.complete(Result.success(vocabulary.summary));
      await request;
      expect(home.state.plan.plan, adaptive.result.dataOrNull);
      expect(home.state.rhythm.data, progress.overview);
      expect(home.state.review.data, vocabulary.summary);
    },
  );

  test(
    'return after an activity reuses the shared plan but updates both summaries',
    () async {
      final vocabulary = _Vocabulary();
      final progress = ProgressFake();
      final adaptive = AdaptiveFakeRepository();
      final plan = TodayPlanCubit(adaptive);
      final home = HomeOverviewCubit(
        vocabulary: vocabulary,
        progress: progress,
        plan: plan,
      );
      addTearDown(plan.close);
      addTearDown(home.close);
      await home.refresh(initial: true);
      final onLeave = plan.state;
      adaptive.result = Result.success(fixturePlan(completed: true));
      await plan.refresh();
      await home.refresh(planOnLeave: onLeave);
      expect(home.state.plan.plan!.isCompleted, isTrue);
      expect(
        [adaptive.calls, progress.summaryCalls, vocabulary.summaries],
        [2, 2, 2],
      );
    },
  );

  test('warm refresh holds old values only in pending sections', () async {
    final vocabulary = _Vocabulary();
    final progress = ProgressFake();
    final adaptive = AdaptiveFakeRepository();
    final plan = TodayPlanCubit(adaptive);
    final home = HomeOverviewCubit(
      vocabulary: vocabulary,
      progress: progress,
      plan: plan,
    );
    addTearDown(home.close);
    addTearDown(plan.close);
    await home.refresh(initial: true);
    final previous = home.state;
    vocabulary.pending = Completer();
    progress.pendingSummary = Completer();
    adaptive.result = Result.success(fixturePlan(completed: true));
    final request = home.refresh(force: true);
    progress.pendingSummary!.complete(
      const Result.success(
        LearningProgressSummary(streak: 9, todayMinutes: 45),
      ),
    );
    await _flush();
    expect(home.state.review.data, same(previous.review.data));
    expect(home.state.rhythm.data!.todayMinutes, 45);
    vocabulary.pending!.complete(
      const Result.success(VocabularySummary(dueTodayCount: 0)),
    );
    await request;
    expect(home.state.plan.plan!.isCompleted, isTrue);
    expect(home.state.rhythm.data!.todayMinutes, 45);
    expect(home.state.review.data!.dueTodayCount, 0);
    expect(adaptive.calls, 2);
  });

  test(
    'complete cached snapshot is visible while network revalidates',
    () async {
      final vocabulary = _CachedVocabulary();
      final progress = _CachedProgress();
      final adaptive = AdaptiveFakeRepository();
      final plan = TodayPlanCubit(adaptive);
      await plan.ensureLoaded();
      final home = HomeOverviewCubit(
        vocabulary: vocabulary,
        progress: progress,
        plan: plan,
      );
      addTearDown(home.close);
      addTearDown(plan.close);
      final request = home.refresh(initial: true);
      await _flush();
      expect(home.state.rhythm.data, progress.snapshot);
      expect(home.state.review.data, vocabulary.summary);
      expect(adaptive.calls, 1);
      final cached = home.state;
      progress.revalidated.complete(
        const Result.success(
          LearningProgressSummary(streak: 3, todayMinutes: 30),
        ),
      );
      await _flush();
      expect(home.state.review.data, same(cached.review.data));
      expect(home.state.rhythm.data!.todayMinutes, 30);
      vocabulary.revalidated.complete(
        const Result.success(VocabularySummary(dueTodayCount: 1)),
      );
      await request;
      expect(home.state.rhythm.data!.todayMinutes, 30);
      expect(home.state.review.data!.dueTodayCount, 1);
    },
  );

  test(
    'failed section keeps prior data while successful sections update',
    () async {
      final vocabulary = _Vocabulary();
      final progress = ProgressFake();
      final home = HomeOverviewCubit(
        vocabulary: vocabulary,
        progress: progress,
      );
      addTearDown(home.close);
      await home.refresh(initial: true);
      final previous = home.state.rhythm.data;
      progress.summaryFailure = progressNetworkFailure;
      vocabulary.summary = const VocabularySummary(dueTodayCount: 0);
      await home.refresh();
      expect(home.state.rhythm.data, previous);
      expect(home.state.rhythm.failure, progressNetworkFailure);
      expect(home.state.review.data!.dueTodayCount, 0);
    },
  );

  test(
    'cold failure settles and unexpected errors do not lock retry',
    () async {
      final vocabulary = _Vocabulary()..pending = Completer();
      final progress = ProgressFake()..summaryFailure = progressNetworkFailure;
      final adaptive = AdaptiveFakeRepository()
        ..onLoad = () => throw StateError('fixture');
      final plan = TodayPlanCubit(adaptive);
      final home = HomeOverviewCubit(
        vocabulary: vocabulary,
        progress: progress,
        plan: plan,
      );
      addTearDown(home.close);
      addTearDown(plan.close);
      final request = home.refresh(initial: true);
      vocabulary.pending!.completeError(StateError('fixture'));
      await request;
      expect(home.state.plan.failure, isNotNull);
      expect(home.state.review.failure, isNotNull);
      expect(home.state.rhythm.failure, isNotNull);
      vocabulary.pending = null;
      adaptive.onLoad = null;
      progress.summaryFailure = null;
      await home.refresh(force: true);
      expect(home.state.plan.failure, isNull);
      expect(home.state.review.data, isNotNull);
    },
  );

  test(
    'closing Home ignores late results without closing the shared plan',
    () async {
      final vocabulary = _Vocabulary()..pending = Completer();
      final progress = ProgressFake()..pendingSummary = Completer();
      final plan = TodayPlanCubit(AdaptiveFakeRepository());
      final home = HomeOverviewCubit(
        vocabulary: vocabulary,
        progress: progress,
        plan: plan,
      );
      addTearDown(plan.close);
      final request = home.refresh(initial: true);
      await home.close();
      final stopped = home.state;
      vocabulary.pending!.complete(Result.success(vocabulary.summary));
      progress.pendingSummary!.complete(Result.success(progress.overview));
      await request;
      expect(home.state, same(stopped));
      expect(plan.isClosed, isFalse);
    },
  );
}
