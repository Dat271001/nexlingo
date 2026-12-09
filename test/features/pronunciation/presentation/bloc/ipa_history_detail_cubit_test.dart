import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_history_detail_cubit.dart';

void main() {
  test(
    'invalid practiceId enters invalidRoute without calling repository',
    () async {
      final repository = _FakePronunciationLearningRepository();
      final cubit = IpaHistoryDetailCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.load(0);

      expect(repository.calls, isEmpty);
      expect(cubit.state.status, IpaHistoryDetailStatus.invalidRoute);
    },
  );

  test(
    'loads exact practiceId on demand and supports retry after failure',
    () async {
      final repository = _FakePronunciationLearningRepository(
        resultsById: <int, Result<IpaPracticeHistoryDetail>>{
          52: const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'Offline',
            ),
          ),
        },
      );
      final cubit = IpaHistoryDetailCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.load(52);
      expect(cubit.state.status, IpaHistoryDetailStatus.failure);
      expect(cubit.state.detail, isNull);

      repository.resultsById[52] = Result.success(_detail(52));
      await cubit.retry();

      expect(repository.calls, <int>[52, 52]);
      expect(cubit.state.status, IpaHistoryDetailStatus.ready);
      expect(cubit.state.detail?.practiceId, 52);
    },
  );

  test(
    'maps error 9105 to notFound and never shows stale detail from previous practiceId',
    () async {
      final slow52 = Completer<Result<IpaPracticeHistoryDetail>>();
      final repository = _FakePronunciationLearningRepository(
        pendingById: <int, Future<Result<IpaPracticeHistoryDetail>>>{
          52: slow52.future,
        },
        resultsById: <int, Result<IpaPracticeHistoryDetail>>{
          99: const Result.failure(
            AppFailure(
              code: AppErrorCode.unknown,
              message: 'Not found',
              cause: IpaApiError(code: 9105, message: 'Practice log not found'),
            ),
          ),
        },
      );
      final cubit = IpaHistoryDetailCubit(repository: repository);
      addTearDown(cubit.close);

      final firstLoad = cubit.load(52);
      await cubit.load(99);

      expect(cubit.state.status, IpaHistoryDetailStatus.notFound);
      expect(cubit.state.practiceId, 99);
      expect(cubit.state.detail, isNull);

      slow52.complete(Result.success(_detail(52)));
      await firstLoad;

      // Stale response from practiceId 52 must be ignored.
      expect(cubit.state.status, IpaHistoryDetailStatus.notFound);
      expect(cubit.state.practiceId, 99);
      expect(cubit.state.detail, isNull);
    },
  );
}

IpaPracticeHistoryDetail _detail(int id) => IpaPracticeHistoryDetail(
  practiceId: id,
  exampleWordId: 20,
  phonemeId: 10,
  word: 'ball',
  scoreColor: 'GREEN',
  result: IpaPracticeResult(
    practiceId: id,
    exampleWordId: 20,
    phonemeId: 10,
    overallScore: 88,
    scoreLevel: 'GOOD',
    phonemeScores: const <IpaPhonemeScore>[],
    syllableScores: const <IpaSyllableScore>[],
  ),
);

final class _FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  _FakePronunciationLearningRepository({
    Map<int, Result<IpaPracticeHistoryDetail>>? resultsById,
    Map<int, Future<Result<IpaPracticeHistoryDetail>>>? pendingById,
  }) : resultsById = resultsById ?? <int, Result<IpaPracticeHistoryDetail>>{},
       pendingById =
           pendingById ?? <int, Future<Result<IpaPracticeHistoryDetail>>>{};

  final Map<int, Result<IpaPracticeHistoryDetail>> resultsById;
  final Map<int, Future<Result<IpaPracticeHistoryDetail>>> pendingById;
  final List<int> calls = <int>[];

  @override
  Future<Result<IpaPracticeHistoryDetail>> getPracticeHistoryDetail(
    int practiceId,
  ) async {
    calls.add(practiceId);
    final pending = pendingById[practiceId];
    if (pending != null) {
      return pending;
    }
    return resultsById[practiceId] ?? Result.success(_detail(practiceId));
  }
}
