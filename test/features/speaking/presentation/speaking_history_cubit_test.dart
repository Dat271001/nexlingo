import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_report_summary.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_history_cubit.dart';
import '../speaking_fakes.dart';

SpeakingReportPageResult page(int index, List<int> ids, {int pages = 2}) =>
    SpeakingReportPageResult(
      items: ids.map((id) => SpeakingReportSummary(sessionId: id)).toList(),
      page: index,
      pageSize: 20,
      totalPages: pages,
      totalElements: pages == 0 ? 0 : 3,
    );

void main() {
  const failure = AppFailure(
    code: AppErrorCode.networkUnavailable,
    message: 'private error',
  );
  test('page zero, pagination deduplication and final-page guard', () async {
    final repo = SpeakingFakeRepository()
      ..historyPages[0] = Result.success(page(0, [1, 2]))
      ..historyPages[1] = Result.success(page(1, [2, 3]));
    final cubit = SpeakingHistoryCubit(repo);
    await cubit.refresh();
    await cubit.loadMore();
    await cubit.loadMore();
    expect(repo.historyRequests, [(0, 20), (1, 20)]);
    expect(cubit.state.items.map((e) => e.sessionId), [1, 2, 3]);
    expect(cubit.state.hasMore, false);
    await cubit.close();
  });
  test('initial loading, empty, error and retry', () async {
    final repo = SpeakingFakeRepository()..historyPending = Completer();
    final cubit = SpeakingHistoryCubit(repo);
    final request = cubit.refresh();
    expect(cubit.state.phase, SpeakingHistoryPhase.loading);
    repo.historyPending!.complete(const Result.failure(failure));
    await request;
    expect(cubit.state.phase, SpeakingHistoryPhase.failure);
    repo.historyPending = null;
    await cubit.refresh();
    expect(cubit.state.phase, SpeakingHistoryPhase.loaded);
    expect(cubit.state.items, isEmpty);
    expect(cubit.state.failure, isNull);
    await cubit.close();
  });
  test(
    'pagination failure preserves cards and retries the same page',
    () async {
      final repo = SpeakingFakeRepository()
        ..historyPages[0] = Result.success(page(0, [1]))
        ..historyPages[1] = const Result.failure(failure);
      final cubit = SpeakingHistoryCubit(repo);
      await cubit.refresh();
      await cubit.loadMore();
      expect(cubit.state.items.single.sessionId, 1);
      expect(cubit.state.failedMore, true);
      repo.historyPages[1] = Result.success(page(1, [2]));
      await cubit.loadMore();
      expect(repo.historyRequests, [(0, 20), (1, 20), (1, 20)]);
      expect(cubit.state.failure, isNull);
      await cubit.refresh();
      expect(cubit.state.items.map((e) => e.sessionId), [1]);
      await cubit.close();
    },
  );
  test('load more single-flight and refresh serializes behind it', () async {
    final repo = SpeakingFakeRepository()
      ..historyPages[0] = Result.success(page(0, [1]));
    final cubit = SpeakingHistoryCubit(repo);
    await cubit.refresh();
    repo.historyPending = Completer();
    final more = cubit.loadMore();
    final duplicate = cubit.loadMore();
    final refresh = cubit.refresh();
    expect(repo.historyRequests.length, 2);
    repo.historyPending!.complete(Result.success(page(1, [2])));
    repo.historyPending = null;
    await Future.wait([more, duplicate, refresh]);
    expect(repo.historyRequests, [(0, 20), (1, 20), (0, 20)]);
    expect(cubit.state.items.single.sessionId, 1);
    await cubit.close();
  });
  test('closing ignores late page response', () async {
    final repo = SpeakingFakeRepository()..historyPending = Completer();
    final cubit = SpeakingHistoryCubit(repo);
    final request = cubit.refresh();
    await cubit.close();
    repo.historyPending!.complete(Result.success(page(0, [1])));
    await request;
    expect(cubit.state.items, isEmpty);
  });
}
