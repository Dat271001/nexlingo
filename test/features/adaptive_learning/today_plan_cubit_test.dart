import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';

import 'adaptive_fixtures.dart';

const failure = AppFailure(code: AppErrorCode.timeout, message: 'fixture');
void main() {
  for (final (plan, status) in [
    (fixturePlan(), TodayPlanStatus.data),
    (fixturePlan(activities: []), TodayPlanStatus.empty),
    (fixturePlan(completed: true), TodayPlanStatus.completed),
  ]) {
    test('first load $status and ensureLoaded is idempotent', () async {
      final repo = AdaptiveFakeRepository()..result = Result.success(plan);
      final cubit = TodayPlanCubit(repo);
      final states = <TodayPlanState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.ensureLoaded();
      await cubit.ensureLoaded();
      expect(repo.calls, 1);
      expect(cubit.state.plan, same(plan));
      expect(cubit.state.status, status);
      expect(states.first.status, TodayPlanStatus.loading);
      await sub.cancel();
      await cubit.close();
    });
  }
  test(
    'initial failure can retry; refreshing failure retains good data',
    () async {
      final repo = AdaptiveFakeRepository()
        ..result = const Result.failure(failure);
      final cubit = TodayPlanCubit(repo);
      await cubit.refresh();
      expect(cubit.state.plan, isNull);
      expect(cubit.state.status, TodayPlanStatus.failure);
      final plan = fixturePlan();
      repo.result = Result.success(plan);
      await cubit.refresh();
      expect(cubit.state.plan, same(plan));
      repo.result = const Result.failure(failure);
      await cubit.refresh();
      expect(cubit.state.plan, same(plan));
      expect(cubit.state.busy, false);
      expect(cubit.state.failure, failure);
      repo.result = Result.success(fixturePlan(completed: true));
      await cubit.refresh();
      expect(cubit.state.status, TodayPlanStatus.completed);
      expect(cubit.state.failure, isNull);
      await cubit.close();
    },
  );
  test(
    'overlapping reads share a request; late response cannot emit after close',
    () async {
      final pending = Completer<Result<TodayPlan>>();
      final repo = AdaptiveFakeRepository()..onLoad = (() => pending.future);
      final cubit = TodayPlanCubit(repo);
      final first = cubit.refresh();
      final second = cubit.refresh();
      expect(repo.calls, 1);
      expect(identical(first, second), true);
      await cubit.close();
      pending.complete(Result.success(fixturePlan()));
      await first;
      expect(cubit.state.plan, isNull);
      expect(cubit.isClosed, true);
    },
  );
}
