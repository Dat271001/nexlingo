import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';
import 'package:nexlingo/features/roadmap/presentation/bloc/roadmap_cubit.dart';

import '../../../helpers/fakes/fake_onboarding_repository.dart';

void main() {
  const failure = AppFailure(
    code: AppErrorCode.networkUnavailable,
    message: 'offline',
  );

  test(
    'initial load is single flight and stores the authoritative result',
    () async {
      final request = Completer<Result<RoadmapProgress>>();
      final repo = FakeOnboardingRepository(
        progressLoader: () => request.future,
      );
      final cubit = RoadmapCubit(repository: repo);
      addTearDown(cubit.close);
      expect(cubit.state.status, RoadmapLoadStatus.initial);
      final first = cubit.load();
      final second = cubit.load();
      expect(cubit.state.status, RoadmapLoadStatus.loading);
      expect(repo.progressCallCount, 1);
      final data = RoadmapProgress(percentCompleted: 35);
      request.complete(Result.success(data));
      await Future.wait([first, second]);
      expect(cubit.state.status, RoadmapLoadStatus.loaded);
      expect(cubit.state.progress, same(data));
    },
  );

  test('refresh keeps data and failure can be retried', () async {
    final data = RoadmapProgress(percentCompleted: 35);
    var result = Result<RoadmapProgress>.success(data);
    final repo = FakeOnboardingRepository(progressLoader: () async => result);
    final cubit = RoadmapCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.load();
    result = const Result.failure(failure);
    final refresh = cubit.load();
    expect(cubit.state.status, RoadmapLoadStatus.refreshing);
    expect(cubit.state.progress, same(data));
    await refresh;
    expect(cubit.state.status, RoadmapLoadStatus.failure);
    expect(cubit.state.failure, failure);
    expect(cubit.state.progress, same(data));
    result = Result.success(RoadmapProgress(percentCompleted: 72));
    await cubit.load();
    expect(cubit.state.progress!.percentCompleted, 72);
    expect(cubit.state.failure, isNull);
    expect(repo.progressCallCount, 3);
  });

  test('initial failure contains no invented roadmap', () async {
    final cubit = RoadmapCubit(
      repository: FakeOnboardingRepository(
        progressLoader: () async => const Result.failure(failure),
      ),
    );
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.status, RoadmapLoadStatus.failure);
    expect(cubit.state.progress, isNull);
  });

  test(
    'response after disposal cannot repopulate the old account page',
    () async {
      final request = Completer<Result<RoadmapProgress>>();
      final cubit = RoadmapCubit(
        repository: FakeOnboardingRepository(
          progressLoader: () => request.future,
        ),
      );
      final load = cubit.load();
      await cubit.close();
      request.complete(Result.success(RoadmapProgress()));
      await load;
      expect(cubit.state.status, RoadmapLoadStatus.loading);
    },
  );
}
