import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_minimal_pair.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/minimal_pairs_cubit.dart';

void main() {
  test('load requests minimal pairs and emits ready data', () async {
    final pairs = <IpaMinimalPair>[minimalPair()];
    final repository = _FakePronunciationLearningRepository(
      Result<List<IpaMinimalPair>>.success(pairs),
    );
    final cubit = MinimalPairsCubit(repository: repository);
    addTearDown(cubit.close);

    await cubit.load();

    expect(repository.minimalPairsCalls, 1);
    expect(cubit.state.status, MinimalPairsStatus.ready);
    expect(cubit.state.pairs, pairs);
    expect(cubit.state.failure, isNull);
  });

  test('retry reloads after a failure', () async {
    final repository = _FakePronunciationLearningRepository(
      const Result<List<IpaMinimalPair>>.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'offline'),
      ),
    );
    final cubit = MinimalPairsCubit(repository: repository);
    addTearDown(cubit.close);

    await cubit.load();
    repository.result = Result<List<IpaMinimalPair>>.success(<IpaMinimalPair>[
      minimalPair(id: 2),
    ]);
    await cubit.retry();

    expect(repository.minimalPairsCalls, 2);
    expect(cubit.state.status, MinimalPairsStatus.ready);
    expect(cubit.state.pairs.single.id, 2);
    expect(cubit.state.failure, isNull);
  });
}

final class _FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  _FakePronunciationLearningRepository(this.result);

  Result<List<IpaMinimalPair>> result;
  int minimalPairsCalls = 0;

  @override
  Future<Result<List<IpaMinimalPair>>> getMinimalPairs() async {
    minimalPairsCalls += 1;
    return result;
  }
}

IpaMinimalPair minimalPair({int id = 1}) {
  return IpaMinimalPair(
    id: id,
    title: 'Long i versus short i',
    description: 'Backend supplied sound contrast.',
    phoneme1Id: 10,
    phoneme1Symbol: '/i:/',
    word1: 'sheep',
    ipa1: '/\u0283i:p/',
    audio1Url: 'https://audio.example.test/sheep.mp3',
    phoneme2Id: 11,
    phoneme2Symbol: '/\u026a/',
    word2: 'ship',
    ipa2: '/\u0283\u026ap/',
    audio2Url: 'https://audio.example.test/ship.mp3',
  );
}
