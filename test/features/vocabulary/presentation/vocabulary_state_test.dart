import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/cached_vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/mini_game_question.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/mini_game_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/srs_review_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_list_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/word_session_state.dart';

import '../helpers/vocabulary_fakes.dart';

void main() {
  test('latest filter wins when prior HTTP request completes later', () async {
    final repo = _PendingCatalog();
    final cubit = VocabularyListCubit(repository: repo);
    addTearDown(cubit.close);
    final old = cubit.load();
    final fresh = cubit.selectLevel(CefrLevel.c2);
    repo.pending[1].complete(_page([vocabularyTestWords[1]], 0, 1));
    await fresh;
    repo.pending[0].complete(_page([vocabularyTestWords[0]], 0, 1));
    await old;
    expect(cubit.state.items.single.id, 2);
    expect(cubit.level, CefrLevel.c2);
  });
  test(
    'load-more locks duplicates and failure preserves existing records',
    () async {
      final repo = _PendingCatalog();
      final cubit = VocabularyListCubit(repository: repo);
      addTearDown(cubit.close);
      final initial = cubit.load();
      repo.pending[0].complete(_page([vocabularyTestWords[0]], 0, 2));
      await initial;
      final more = cubit.loadMore();
      await cubit.loadMore();
      expect(repo.pending, hasLength(2));
      repo.pending[1].complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.server, message: 'failed'),
        ),
      );
      await more;
      expect(cubit.state.items.single.id, 1);
      expect(cubit.state.moreFailure, isNotNull);
      final retry = cubit.loadMore();
      repo.pending[2].complete(_page([vocabularyTestWords[1]], 1, 2));
      await retry;
      expect(cubit.state.items.map((w) => w.id), [1, 2]);
      expect(cubit.state.hasMore, isFalse);
    },
  );
  test('refresh retains visible content until response arrives', () async {
    final repo = _PendingCatalog();
    final cubit = VocabularyListCubit(repository: repo);
    addTearDown(cubit.close);
    final initial = cubit.load();
    repo.pending[0].complete(_page([vocabularyTestWords[0]], 0, 1));
    await initial;
    final refresh = cubit.load();
    expect(cubit.state.items, isNotEmpty);
    expect(cubit.state.loading, isTrue);
    repo.pending[1].complete(_page([], 0, 0));
    await refresh;
    expect(cubit.state.items, isEmpty);
  });
  test('closed catalog ignores outstanding responses', () async {
    final repo = _PendingCatalog();
    final cubit = VocabularyListCubit(repository: repo);
    final pending = cubit.load();
    await cubit.close();
    repo.pending[0].complete(_page([vocabularyTestWords[0]], 0, 1));
    await pending;
    expect(cubit.state.items, isEmpty);
  });
  test(
    'cached next page survives revalidation error and forced refresh keeps all rows',
    () async {
      var now = DateTime.utc(2026, 9, 20);
      final cache = SwrCache(now: () => now);
      await cache.activateAccount('learner');
      await cache.put(
        CacheKeys.words(0, 20, null, null, null),
        _page([vocabularyTestWords[0]], 0, 2).dataOrNull!,
      );
      await cache.put(
        CacheKeys.words(1, 20, null, null, null),
        _page([vocabularyTestWords[1]], 1, 2).dataOrNull!,
      );
      final remote = _PendingCatalog();
      final cubit = VocabularyListCubit(
        repository: CachedVocabularyRepository(remote, cache),
      );
      addTearDown(cubit.close);
      await cubit.load();
      expect(remote.pending, isEmpty);
      now = now.add(const Duration(minutes: 21));
      final more = cubit.loadMore();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.items.map((v) => v.id), [1, 2]);
      const failed = Result<VocabPage<VocabularyWord>>.failure(
        AppFailure(code: AppErrorCode.timeout, message: 'timeout'),
      );
      remote.pending[0].complete(failed);
      await more;
      expect(cubit.state.page, 1);
      expect(cubit.state.failure, isNotNull);
      expect(cubit.state.moreFailure, isNull);
      final refresh = cubit.refresh();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.items.map((v) => v.id), [1, 2]);
      remote.pending[1].complete(failed);
      await refresh;
      expect(cubit.state.items.map((v) => v.id), [1, 2]);
    },
  );
  test(
    'SRS success after account reset cannot award the next account',
    () async {
      final repo = VocabularyFakeRepository()..reviewPending = Completer();
      final revision = VocabularyRevision()..setAccount('first');
      final cubit = SrsReviewCubit(repository: repo, revision: revision);
      addTearDown(cubit.close);
      addTearDown(revision.close);
      await cubit.load();
      cubit.reveal();
      final submit = cubit.rate(ReviewRating.good);
      revision.setAccount('second');
      repo.reviewPending!.complete(
        const Result.success(ReviewReceipt(vocabularyId: 1, xpEarned: 100)),
      );
      await submit;
      expect(revision.state, 0);
      expect(cubit.state.receipt, isNull);
    },
  );
  test('rating advances bounded queue only after acknowledgement', () async {
    final repo = VocabularyFakeRepository()..words = [vocabularyTestWords[0]];
    final cubit = SrsReviewCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.load();
    cubit.next();
    expect(cubit.state.index, 0);
    cubit.reveal();
    await cubit.rate(ReviewRating.again);
    cubit.next();
    expect(cubit.state.status, WordSessionStatus.complete);
    expect(cubit.state.earnedXp, 5);
    expect(repo.reviews, hasLength(1));
  });
  testWidgets(
    'matching wrong retry retains attempt; automatic next evaluation gets a fresh ID',
    (tester) async {
      final repo = VocabularyFakeRepository()..failWrites = true;
      final cubit = MiniGameCubit(
        repository: repo,
        gameType: MiniGameType.matchingFlash,
      );
      addTearDown(cubit.close);
      await cubit.load();
      final q = cubit.state.current! as MatchingFlashQuestion;
      cubit.selectWord(q.pairs.first.id);
      await cubit.selectMeaning(q.pairs.last.id);
      expect(repo.games.single.$3, isFalse);
      expect(cubit.state.matched, isEmpty);
      repo.failWrites = false;
      await tester.pump(const Duration(seconds: 1));
      expect(repo.games[1], repo.games[0]);
      cubit.selectWord(q.pairs.first.id);
      await cubit.selectMeaning(q.pairs.first.id);
      expect(repo.games.last.$4, isNot(repo.games.first.$4));
      expect(cubit.state.matched, contains(q.pairs.first.id));
      await tester.pump(MiniGameCubit.feedbackDuration);
      cubit.selectWord(q.pairs.first.id);
      expect(cubit.state.selectedWordId, isNull);
    },
  );
  test(
    'server response after game disposal has no revision side effect',
    () async {
      final repo = VocabularyFakeRepository()..gamePending = Completer();
      final revision = VocabularyRevision();
      addTearDown(revision.close);
      final cubit = MiniGameCubit(
        repository: repo,
        gameType: MiniGameType.listenChoose,
        revision: revision,
      );
      await cubit.load();
      final submit = cubit.choose(cubit.state.current!.target.id);
      await cubit.close();
      repo.gamePending!.complete(
        const Result.success(MiniGameReceipt(xpEarned: 20)),
      );
      await submit;
      expect(revision.state, 0);
    },
  );
}

Result<VocabPage<VocabularyWord>> _page(
  List<VocabularyWord> words,
  int page,
  int pages,
) => Result.success(
  VocabPage(
    items: words,
    page: page,
    totalPages: pages,
    totalElements: words.length,
  ),
);

class _PendingCatalog extends VocabularyFakeRepository {
  final pending = <Completer<Result<VocabPage<VocabularyWord>>>>[];
  @override
  Future<Result<VocabPage<VocabularyWord>>> getWords({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
  }) {
    final c = Completer<Result<VocabPage<VocabularyWord>>>();
    pending.add(c);
    return c.future;
  }
}
