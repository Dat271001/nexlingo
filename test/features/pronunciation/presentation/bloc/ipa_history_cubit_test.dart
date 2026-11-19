import 'dart:async';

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
  test('valid phoneme ID loads page 0 from getPhonemeHistoryPage', () async {
    final item = IpaPracticeHistoryItem(
      id: 7,
      exampleWordId: 20,
      phonemeId: 42,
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
    expect(repository.requests.single, (
      phonemeId: 42,
      page: 0,
      size: 20,
      exampleWordId: null,
      forceRefresh: false,
    ));
    expect(cubit.state.status, IpaHistoryStatus.ready);
    expect(cubit.state.phonemeId, 42);
    expect(cubit.state.items, <IpaPracticeHistoryItem>[item]);
    expect(cubit.state.hasMore, isFalse);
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

  test(
    'appends page 1, deduplicates item IDs, and stops when currentPage + 1 >= totalPages',
    () async {
      final repository = _FakePronunciationLearningRepository(
        scriptedPages: <int, Result<IpaPracticeHistoryPage>>{
          0: const Result.success(
            IpaPracticeHistoryPage(
              currentPage: 0,
              pageSize: 2,
              totalPages: 2,
              totalElements: 3,
              items: <IpaPracticeHistoryItem>[
                IpaPracticeHistoryItem(id: 52, word: 'ball'),
                IpaPracticeHistoryItem(id: 51, word: 'call'),
              ],
            ),
          ),
          1: const Result.success(
            IpaPracticeHistoryPage(
              currentPage: 1,
              pageSize: 2,
              totalPages: 2,
              totalElements: 3,
              items: <IpaPracticeHistoryItem>[
                IpaPracticeHistoryItem(id: 51, word: 'call'),
                IpaPracticeHistoryItem(id: 50, word: 'tall'),
              ],
            ),
          ),
        },
      );
      final cubit = IpaHistoryCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.load(10, size: 2);
      expect(cubit.state.hasMore, isTrue);
      expect(cubit.state.items.map((item) => item.id).toList(), <int>[52, 51]);

      await cubit.loadMore();
      expect(cubit.state.hasMore, isFalse);
      expect(cubit.state.items.map((item) => item.id).toList(), <int>[
        52,
        51,
        50,
      ]);

      // No further calls once last page is reached.
      await cubit.loadMore();
      expect(repository.requests, hasLength(2));
    },
  );

  test(
    'blocks duplicate concurrent loadMore requests and preserves items on next-page failure with retryLoadMore',
    () async {
      final page1Completer = Completer<Result<IpaPracticeHistoryPage>>();
      final repository = _FakePronunciationLearningRepository(
        scriptedPages: <int, Result<IpaPracticeHistoryPage>>{
          0: const Result.success(
            IpaPracticeHistoryPage(
              currentPage: 0,
              pageSize: 2,
              totalPages: 2,
              totalElements: 4,
              items: <IpaPracticeHistoryItem>[
                IpaPracticeHistoryItem(id: 10, word: 'ball'),
                IpaPracticeHistoryItem(id: 9, word: 'hall'),
              ],
            ),
          ),
        },
        pendingPages: <int, Future<Result<IpaPracticeHistoryPage>>>{
          1: page1Completer.future,
        },
      );
      final cubit = IpaHistoryCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.load(10, size: 2);

      final firstLoadMore = cubit.loadMore();
      final duplicateLoadMore = cubit.loadMore();
      expect(cubit.state.isLoadingMore, isTrue);
      expect(repository.requests, hasLength(2));

      page1Completer.complete(
        const Result.failure(
          AppFailure(
            code: AppErrorCode.networkUnavailable,
            message: 'Next page failed.',
          ),
        ),
      );
      await Future.wait(<Future<void>>[firstLoadMore, duplicateLoadMore]);

      expect(cubit.state.status, IpaHistoryStatus.ready);
      expect(cubit.state.items.map((item) => item.id).toList(), <int>[10, 9]);
      expect(cubit.state.isLoadingMore, isFalse);
      expect(cubit.state.loadMoreFailure?.message, 'Next page failed.');

      // Auto-scroll loadMore is blocked until explicit retryLoadMore.
      await cubit.loadMore();
      expect(repository.requests, hasLength(2));

      repository.pendingPages.clear();
      repository.scriptedPages[1] = const Result.success(
        IpaPracticeHistoryPage(
          currentPage: 1,
          pageSize: 2,
          totalPages: 2,
          totalElements: 3,
          items: <IpaPracticeHistoryItem>[
            IpaPracticeHistoryItem(id: 8, word: 'wall'),
          ],
        ),
      );

      await cubit.retryLoadMore();
      expect(cubit.state.loadMoreFailure, isNull);
      expect(cubit.state.items.map((item) => item.id).toList(), <int>[
        10,
        9,
        8,
      ]);
    },
  );

  test(
    'refresh reloads page 0 with forceRefresh while keeping visible items during in-flight refresh',
    () async {
      final refreshCompleter = Completer<Result<IpaPracticeHistoryPage>>();
      final repository = _FakePronunciationLearningRepository(
        scriptedPages: <int, Result<IpaPracticeHistoryPage>>{
          0: const Result.success(
            IpaPracticeHistoryPage(
              currentPage: 0,
              pageSize: 20,
              totalPages: 1,
              totalElements: 1,
              items: <IpaPracticeHistoryItem>[
                IpaPracticeHistoryItem(id: 1, word: 'ball'),
              ],
            ),
          ),
        },
      );
      final cubit = IpaHistoryCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.load(10);
      repository.pendingPages[0] = refreshCompleter.future;

      final refreshFuture = cubit.refresh();
      expect(cubit.state.status, IpaHistoryStatus.ready);
      expect(cubit.state.isRefreshing, isTrue);
      expect(cubit.state.items.single.word, 'ball');

      refreshCompleter.complete(
        const Result.success(
          IpaPracticeHistoryPage(
            currentPage: 0,
            pageSize: 20,
            totalPages: 1,
            totalElements: 2,
            items: <IpaPracticeHistoryItem>[
              IpaPracticeHistoryItem(id: 2, word: 'mall'),
              IpaPracticeHistoryItem(id: 1, word: 'ball'),
            ],
          ),
        ),
      );
      await refreshFuture;

      expect(cubit.state.isRefreshing, isFalse);
      expect(cubit.state.items.map((item) => item.id).toList(), <int>[2, 1]);
      expect(repository.requests.last.forceRefresh, isTrue);
      expect(repository.requests.last.page, 0);
    },
  );

  test(
    'changing exampleWordId filter or phonemeId resets pagination, clears stale items, and ignores stale responses',
    () async {
      final stalePage1Completer = Completer<Result<IpaPracticeHistoryPage>>();
      final repository = _FakePronunciationLearningRepository(
        scriptedPages: <int, Result<IpaPracticeHistoryPage>>{
          0: const Result.success(
            IpaPracticeHistoryPage(
              currentPage: 0,
              pageSize: 2,
              totalPages: 2,
              totalElements: 4,
              items: <IpaPracticeHistoryItem>[
                IpaPracticeHistoryItem(id: 52, exampleWordId: 20, word: 'ball'),
                IpaPracticeHistoryItem(id: 51, exampleWordId: 21, word: 'call'),
              ],
            ),
          ),
        },
        pendingPages: <int, Future<Result<IpaPracticeHistoryPage>>>{
          1: stalePage1Completer.future,
        },
      );
      final cubit = IpaHistoryCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.load(10, size: 2);
      final staleLoadMore = cubit.loadMore();

      repository.pendingPages.clear();
      repository.scriptedPages[0] = const Result.success(
        IpaPracticeHistoryPage(
          currentPage: 0,
          pageSize: 2,
          totalPages: 1,
          totalElements: 1,
          items: <IpaPracticeHistoryItem>[
            IpaPracticeHistoryItem(id: 52, exampleWordId: 20, word: 'ball'),
          ],
        ),
      );

      await cubit.setExampleWordFilter(20);
      expect(cubit.state.exampleWordId, 20);
      expect(cubit.state.currentPage, 0);
      expect(cubit.state.items.map((item) => item.id).toList(), <int>[52]);

      // Complete stale page-1 request from previous unfiltered state; must be ignored.
      stalePage1Completer.complete(
        const Result.success(
          IpaPracticeHistoryPage(
            currentPage: 1,
            pageSize: 2,
            totalPages: 2,
            totalElements: 4,
            items: <IpaPracticeHistoryItem>[
              IpaPracticeHistoryItem(id: 99, exampleWordId: 21, word: 'stale'),
            ],
          ),
        ),
      );
      await staleLoadMore;

      expect(cubit.state.items.map((item) => item.id).toList(), <int>[52]);
    },
  );
}

final class _FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  _FakePronunciationLearningRepository({
    this.items = const <IpaPracticeHistoryItem>[],
    this.failure,
    Map<int, Result<IpaPracticeHistoryPage>>? scriptedPages,
    Map<int, Future<Result<IpaPracticeHistoryPage>>>? pendingPages,
  }) : scriptedPages = scriptedPages ?? <int, Result<IpaPracticeHistoryPage>>{},
       pendingPages =
           pendingPages ?? <int, Future<Result<IpaPracticeHistoryPage>>>{};

  List<IpaPracticeHistoryItem> items;
  AppFailure? failure;
  final Map<int, Result<IpaPracticeHistoryPage>> scriptedPages;
  final Map<int, Future<Result<IpaPracticeHistoryPage>>> pendingPages;
  final List<int> historyCalls = <int>[];
  final List<
    ({int phonemeId, int page, int size, int? exampleWordId, bool forceRefresh})
  >
  requests =
      <
        ({
          int phonemeId,
          int page,
          int size,
          int? exampleWordId,
          bool forceRefresh,
        })
      >[];

  @override
  Future<Result<IpaPracticeHistoryPage>> getPhonemeHistoryPage(
    int phonemeId, {
    int page = 0,
    int size = 20,
    int? exampleWordId,
    bool forceRefresh = false,
  }) async {
    historyCalls.add(phonemeId);
    requests.add((
      phonemeId: phonemeId,
      page: page,
      size: size,
      exampleWordId: exampleWordId,
      forceRefresh: forceRefresh,
    ));
    final pending = pendingPages[page];
    if (pending != null) {
      return pending;
    }
    final scripted = scriptedPages[page];
    if (scripted != null) {
      return scripted;
    }
    final currentFailure = failure;
    if (currentFailure != null) {
      return Result<IpaPracticeHistoryPage>.failure(currentFailure);
    }
    return Result<IpaPracticeHistoryPage>.success(
      IpaPracticeHistoryPage(
        currentPage: page,
        pageSize: size,
        totalPages: items.isEmpty ? 0 : 1,
        totalElements: items.length,
        items: items,
      ),
    );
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
