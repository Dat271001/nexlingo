import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/progress/data/learning_progress_mapper.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/progress/presentation/learning_progress_cubit.dart';
import 'progress_fixtures.dart';

void main() {
  test(
    'independent sections finish while one is pending; duplicate reads coalesce',
    () async {
      final repo = ProgressFake()..pendingSummary = Completer();
      final cubit = LearningProgressCubit(repo);
      final first = cubit.refresh();
      final second = cubit.refresh();
      await Future<void>.delayed(Duration.zero);
      expect(repo.summaryCalls, 1);
      expect(repo.profileCalls, 1);
      expect(repo.historyCalls, [ProgressRange.week]);
      expect(cubit.state.profile.data, isNotNull);
      expect(cubit.state.summary.loading, isTrue);
      repo.pendingSummary!.complete(Result.success(repo.overview));
      await Future.wait([first, second]);
      expect(cubit.state.summary.data!.overallMastery, 54.51);
      await cubit.close();
    },
  );
  test(
    'refresh failure retains data and retry only reads its section',
    () async {
      final repo = ProgressFake();
      final cubit = LearningProgressCubit(repo);
      await cubit.refresh();
      repo.summaryFailure = progressNetworkFailure;
      await cubit.loadSummary();
      expect(cubit.state.summary.data, same(repo.overview));
      expect(cubit.state.summary.failure, progressNetworkFailure);
      expect(repo.profileCalls, 1);
      repo.summaryFailure = null;
      await cubit.loadSummary();
      expect(cubit.state.summary.failure, isNull);
      await cubit.close();
    },
  );
  test(
    'late 30d response never replaces selected 90d and each range retains data',
    () async {
      final repo = ProgressFake()
        ..pendingHistory[ProgressRange.month] = Completer();
      final cubit = LearningProgressCubit(repo);
      await cubit.refresh();
      final month = cubit.selectRange(ProgressRange.month);
      await cubit.selectRange(ProgressRange.quarter);
      repo.pendingHistory[ProgressRange.month]!.complete(
        Result.success(
          LearningProgressMapper.history(
            progressHistoryJson(ProgressRange.month),
            ProgressRange.month,
          ),
        ),
      );
      await month;
      expect(cubit.state.range, ProgressRange.quarter);
      expect(cubit.state.history.data!.days.length, 90);
      expect(cubit.state.histories[ProgressRange.month]!.data!.days.length, 30);
      expect(repo.profileCalls, 1);
      await cubit.close();
    },
  );
  test('closed owner ignores late results', () async {
    final repo = ProgressFake()..pendingSummary = Completer();
    final cubit = LearningProgressCubit(repo);
    final request = cubit.loadSummary();
    await cubit.close();
    repo.pendingSummary!.complete(Result.success(repo.overview));
    await request;
    expect(cubit.state.summary.data, isNull);
  });
}
