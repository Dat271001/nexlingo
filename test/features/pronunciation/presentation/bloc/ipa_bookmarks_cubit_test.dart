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
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_bookmarks_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_detail_cubit.dart';

void main() {
  test('loads bookmark list into ready state', () async {
    final repository = FakePronunciationLearningRepository(
      bookmarks: <IpaBookmark>[sampleBookmark(phonemeId: 5)],
    );
    final cubit = IpaBookmarksCubit(repository: repository);

    await cubit.load();

    expect(cubit.state.status, IpaBookmarksStatus.ready);
    expect(cubit.state.items.single.phonemeId, 5);
    expect(repository.bookmarkListCalls, 1);
  });

  test(
    'rapid bookmark taps for the same phoneme create one mutation',
    () async {
      final repository = SlowPronunciationLearningRepository();
      final cubit = IpaBookmarksCubit(repository: repository);

      unawaited(cubit.toggleBookmark(5));
      await cubit.toggleBookmark(5);

      expect(repository.toggleCalls, <int>[5]);

      repository.completeToggle(
        const Result<IpaBookmarkState>.success(
          IpaBookmarkState(phonemeId: 5, isBookmarked: false),
        ),
      );
      await pumpEventQueue();
    },
  );

  test(
    'ambiguous bookmark response keeps previous state and emits action failure',
    () async {
      final repository = FakePronunciationLearningRepository(
        bookmarks: <IpaBookmark>[sampleBookmark(phonemeId: 5)],
        bookmarkFailure: const AppFailure(
          code: AppErrorCode.unknown,
          message: 'Ambiguous bookmark response',
        ),
      );
      final cubit = IpaBookmarksCubit(repository: repository);

      await cubit.load();
      await cubit.toggleBookmark(5);

      expect(cubit.state.items.single.phonemeId, 5);
      expect(cubit.state.actionFailure, isNotNull);
    },
  );

  test(
    'successful unbookmark removes only the affected visible item',
    () async {
      final repository = FakePronunciationLearningRepository(
        bookmarks: <IpaBookmark>[
          sampleBookmark(phonemeId: 5),
          sampleBookmark(phonemeId: 8, symbol: '/a/'),
        ],
        bookmarkState: const IpaBookmarkState(
          phonemeId: 5,
          isBookmarked: false,
        ),
      );
      final cubit = IpaBookmarksCubit(repository: repository);

      await cubit.load();
      await cubit.toggleBookmark(5);

      expect(cubit.state.items.map((item) => item.phonemeId), <int>[8]);
      expect(repository.invalidatedBookmarkIds, <int>[5]);
    },
  );

  test(
    'detail bookmark membership starts unknown and resolves from bookmarks list',
    () async {
      final repository = FakePronunciationLearningRepository(
        detail: sampleIpaDetail(phonemeId: 5),
        bookmarks: <IpaBookmark>[sampleBookmark(phonemeId: 5)],
      );
      final cubit = IpaDetailCubit(repository: repository);

      expect(cubit.state.bookmarkStatus, IpaDetailBookmarkStatus.unknown);

      await cubit.load(5);

      expect(repository.bookmarkListCalls, 1);
      expect(cubit.state.bookmarkStatus, IpaDetailBookmarkStatus.ready);
      expect(cubit.state.isBookmarked, isTrue);
    },
  );

  test('detail bookmark lookup failure does not block core detail', () async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(phonemeId: 5),
      bookmarksFailure: const AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'offline',
      ),
    );
    final cubit = IpaDetailCubit(repository: repository);

    await cubit.load(5);

    expect(cubit.state.status, IpaDetailStatus.ready);
    expect(cubit.state.bookmarkStatus, IpaDetailBookmarkStatus.failure);
    expect(cubit.state.isBookmarked, isNull);
  });
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    IpaPhonemeDetail? detail,
    this.bookmarks = const <IpaBookmark>[],
    this.bookmarksFailure,
    this.bookmarkState = const IpaBookmarkState(
      phonemeId: 5,
      isBookmarked: false,
    ),
    this.bookmarkFailure,
  }) : detail = detail ?? sampleIpaDetail();

  final IpaPhonemeDetail detail;
  final List<IpaBookmark> bookmarks;
  final AppFailure? bookmarksFailure;
  final IpaBookmarkState bookmarkState;
  final AppFailure? bookmarkFailure;
  int bookmarkListCalls = 0;
  final List<int> toggleCalls = <int>[];
  final List<int> invalidatedBookmarkIds = <int>[];

  @override
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id) async {
    return Result<IpaPhonemeDetail>.success(detail);
  }

  @override
  Future<Result<List<IpaPracticeHistoryItem>>> getPhonemeHistory(
    int phonemeId,
  ) async {
    return const Result<List<IpaPracticeHistoryItem>>.success(
      <IpaPracticeHistoryItem>[],
    );
  }

  @override
  Future<Result<List<IpaBookmark>>> getBookmarks() async {
    bookmarkListCalls += 1;
    final failure = bookmarksFailure;
    if (failure != null) {
      return Result<List<IpaBookmark>>.failure(failure);
    }
    return Result<List<IpaBookmark>>.success(bookmarks);
  }

  @override
  Future<Result<IpaBookmarkState>> toggleBookmark(int phonemeId) async {
    toggleCalls.add(phonemeId);
    final failure = bookmarkFailure;
    if (failure != null) {
      return Result<IpaBookmarkState>.failure(failure);
    }
    return Result<IpaBookmarkState>.success(bookmarkState);
  }

  @override
  void invalidateAfterBookmarkSuccess({required int phonemeId}) {
    invalidatedBookmarkIds.add(phonemeId);
  }
}

final class SlowPronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  final List<int> toggleCalls = <int>[];
  final Completer<Result<IpaBookmarkState>> _toggleCompleter =
      Completer<Result<IpaBookmarkState>>();

  @override
  Future<Result<IpaBookmarkState>> toggleBookmark(int phonemeId) {
    toggleCalls.add(phonemeId);
    return _toggleCompleter.future;
  }

  void completeToggle(Result<IpaBookmarkState> result) {
    if (!_toggleCompleter.isCompleted) {
      _toggleCompleter.complete(result);
    }
  }

  @override
  void invalidateAfterBookmarkSuccess({required int phonemeId}) {}
}

IpaBookmark sampleBookmark({required int phonemeId, String symbol = '/i:/'}) {
  return IpaBookmark(
    phonemeId: phonemeId,
    symbol: symbol,
    type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
    name: const BackendLocalizedText(en: 'Long ee'),
    isCommonVietnameseError: true,
  );
}

IpaPhonemeDetail sampleIpaDetail({int phonemeId = 1}) {
  return IpaPhonemeDetail(
    phoneme: IpaPhoneme(
      id: phonemeId,
      symbol: '/i:/',
      type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
      name: const BackendLocalizedText(en: 'Long ee'),
    ),
    examples: const <IpaExampleWord>[],
  );
}
