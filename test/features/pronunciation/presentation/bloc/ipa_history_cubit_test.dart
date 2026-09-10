import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_history_cubit.dart';

void main() {
  test('valid phoneme ID calls getPhonemeHistory(id)', () async {
    final item = IpaPracticeHistoryItem(
      id: 7,
      word: 'ship',
      ipaTranscription: '/ship/',
      overallScore: 86,
      practicedAt: DateTime(2026, 9, 1, 14, 5),
    );
    final repository = _FakePronunciationLearningRepository(
      items: <IpaPracticeHistoryItem>[item],
    );
    final cubit = IpaHistoryCubit(repository: repository);
    addTearDown(cubit.close);

    await cubit.load(42);

    expect(repository.historyCalls, <int>[42]);
    expect(cubit.state.status, IpaHistoryStatus.ready);
    expect(cubit.state.phonemeId, 42);
    expect(cubit.state.items, <IpaPracticeHistoryItem>[item]);
  });

  test(
    'invalid phoneme ID enters invalidRoute without repository calls',
    () async {
      final repository = _FakePronunciationLearningRepository();
      final cubit = IpaHistoryCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.load(0);

      expect(repository.historyCalls, isEmpty);
      expect(cubit.state.status, IpaHistoryStatus.invalidRoute);
      expect(cubit.state.phonemeId, isNull);
    },
  );

  test('retry reloads the last valid phoneme ID after failure', () async {
    final repository = _FakePronunciationLearningRepository(
      failure: const AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'Network unavailable.',
      ),
    );
    final cubit = IpaHistoryCubit(repository: repository);
    addTearDown(cubit.close);

    await cubit.load(42);
    repository.failure = null;
    repository.items = const <IpaPracticeHistoryItem>[
      IpaPracticeHistoryItem(id: 8, word: 'sheep'),
    ];
    await cubit.retry();

    expect(repository.historyCalls, <int>[42, 42]);
    expect(cubit.state.status, IpaHistoryStatus.ready);
    expect(cubit.state.items.single.word, 'sheep');
  });
}

final class _FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  _FakePronunciationLearningRepository({
    this.items = const <IpaPracticeHistoryItem>[],
    this.failure,
  });

  List<IpaPracticeHistoryItem> items;
  AppFailure? failure;
  final List<int> historyCalls = <int>[];

  @override
  Future<Result<List<IpaPracticeHistoryItem>>> getPhonemeHistory(
    int phonemeId,
  ) async {
    historyCalls.add(phonemeId);
    final failure = this.failure;
    if (failure != null) {
      return Result<List<IpaPracticeHistoryItem>>.failure(failure);
    }
    return Result<List<IpaPracticeHistoryItem>>.success(items);
  }

  @override
  Future<Result<List<IpaBookmark>>> getBookmarks() async {
    return const Result<List<IpaBookmark>>.success(<IpaBookmark>[]);
  }

  @override
  Future<Result<List<IpaPhoneme>>> getPhonemes({
    IpaPhonemeTypeValue? type,
    bool? isCommonError,
  }) async {
    return const Result<List<IpaPhoneme>>.success(<IpaPhoneme>[]);
  }
}
