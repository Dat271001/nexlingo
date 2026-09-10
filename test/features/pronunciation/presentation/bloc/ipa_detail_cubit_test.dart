import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_detail_cubit.dart';

void main() {
  test('detail load succeeds even when recent history fails', () async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(),
      historyFailure: const AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'offline',
      ),
    );
    final cubit = IpaDetailCubit(repository: repository);

    await cubit.load(1);

    expect(cubit.state.status, IpaDetailStatus.ready);
    expect(cubit.state.detail, isNotNull);
    expect(cubit.state.historyStatus, IpaDetailHistoryStatus.failure);
    expect(cubit.state.historyFailure?.message, 'offline');
  });

  test('invalid route id does not call repository', () async {
    final repository = FakePronunciationLearningRepository();
    final cubit = IpaDetailCubit(repository: repository);

    await cubit.load(-1);

    expect(cubit.state.status, IpaDetailStatus.invalidRoute);
    expect(repository.detailCalls, isEmpty);
    expect(repository.historyCalls, isEmpty);
  });

  test('identity detail failure blocks history loading', () async {
    final repository = FakePronunciationLearningRepository(
      detailFailure: const AppFailure(
        code: AppErrorCode.server,
        message: 'detail unavailable',
      ),
    );
    final cubit = IpaDetailCubit(repository: repository);

    await cubit.load(1);

    expect(cubit.state.status, IpaDetailStatus.failure);
    expect(cubit.state.failure?.message, 'detail unavailable');
    expect(repository.historyCalls, isEmpty);
  });

  test('practice success refreshes history for the loaded phoneme', () async {
    final historyRefresh = Completer<Result<List<IpaPracticeHistoryItem>>>();
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(),
      queuedHistoryResults: <Future<Result<List<IpaPracticeHistoryItem>>>>[
        Future<Result<List<IpaPracticeHistoryItem>>>.value(
          const Result<List<IpaPracticeHistoryItem>>.success(
            <IpaPracticeHistoryItem>[],
          ),
        ),
        historyRefresh.future,
      ],
    );
    final cubit = IpaDetailCubit(repository: repository);

    await cubit.load(1);
    cubit.onPracticeSucceeded(1);

    expect(repository.historyCalls, <int>[1, 1]);
    expect(repository.invalidatedPhonemeIds, <int>[1]);

    historyRefresh.complete(
      const Result<List<IpaPracticeHistoryItem>>.success(
        <IpaPracticeHistoryItem>[IpaPracticeHistoryItem(id: 99, word: 'sheep')],
      ),
    );
    await pumpEventQueue();

    expect(cubit.state.historyStatus, IpaDetailHistoryStatus.ready);
    expect(cubit.state.history.single.id, 99);
  });
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    IpaPhonemeDetail? detail,
    this.detailFailure,
    this.history = const <IpaPracticeHistoryItem>[],
    this.historyFailure,
    List<Future<Result<List<IpaPracticeHistoryItem>>>>? queuedHistoryResults,
  }) : detail = detail ?? sampleIpaDetail(),
       _queuedHistoryResults =
           queuedHistoryResults ??
           <Future<Result<List<IpaPracticeHistoryItem>>>>[];

  final IpaPhonemeDetail detail;
  final AppFailure? detailFailure;
  final List<IpaPracticeHistoryItem> history;
  final AppFailure? historyFailure;
  final List<Future<Result<List<IpaPracticeHistoryItem>>>>
  _queuedHistoryResults;
  final List<int> detailCalls = <int>[];
  final List<int> historyCalls = <int>[];
  final List<int> invalidatedPhonemeIds = <int>[];

  @override
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id) async {
    detailCalls.add(id);
    final failure = detailFailure;
    if (failure != null) {
      return Result<IpaPhonemeDetail>.failure(failure);
    }
    return Result<IpaPhonemeDetail>.success(detail);
  }

  @override
  Future<Result<List<IpaPracticeHistoryItem>>> getPhonemeHistory(
    int phonemeId,
  ) async {
    historyCalls.add(phonemeId);
    final failure = historyFailure;
    if (failure != null) {
      return Result<List<IpaPracticeHistoryItem>>.failure(failure);
    }
    if (_queuedHistoryResults.isNotEmpty) {
      return _queuedHistoryResults.removeAt(0);
    }
    return Result<List<IpaPracticeHistoryItem>>.success(history);
  }

  @override
  Future<Result<List<IpaBookmark>>> getBookmarks() async {
    return const Result<List<IpaBookmark>>.success(<IpaBookmark>[]);
  }

  @override
  void invalidateAfterPracticeSuccess({required int phonemeId}) {
    invalidatedPhonemeIds.add(phonemeId);
  }
}

IpaPhonemeDetail sampleIpaDetail({int phonemeId = 1}) {
  return IpaPhonemeDetail(
    phoneme: IpaPhoneme(
      id: phonemeId,
      symbol: '/i:/',
      type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
      name: const BackendLocalizedText(en: 'Long ee'),
      isCommonVietnameseError: true,
      audioMaleUrl: 'https://audio.example.test/i-male.mp3',
    ),
    pronunciationTip: const BackendLocalizedText(en: 'Keep the sound long.'),
    examples: const <IpaExampleWord>[
      IpaExampleWord(
        id: 10,
        word: 'sheep',
        ipaTranscription: '/shi:p/',
        audioUrl: 'https://audio.example.test/sheep.mp3',
      ),
    ],
  );
}
