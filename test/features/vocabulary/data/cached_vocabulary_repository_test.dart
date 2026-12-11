import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/cached_vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import '../helpers/vocabulary_fakes.dart';

void main() {
  test(
    'word cache isolates exact verb filters and preserves ordered metadata',
    () async {
      final cache = SwrCache();
      await cache.activateAccount('a');
      final remote = VocabularyFakeRepository()
        ..words = const [
          VocabularyWord(id: 1, word: 'run', partsOfSpeech: ['VERB', 'NOUN']),
          VocabularyWord(
            id: 2,
            word: 'give up',
            partsOfSpeech: ['PHRASAL_VERB'],
          ),
        ];
      final repository = CachedVocabularyRepository(remote, cache);
      final verbs = (await repository.getWords(
        partOfSpeech: 'VERB',
      )).dataOrNull!;
      final phrasal = (await repository.getWords(
        partOfSpeech: 'PHRASAL_VERB',
      )).dataOrNull!;
      final all = (await repository.getWords()).dataOrNull!;
      expect(verbs.items.single.id, 1);
      expect(verbs.items.single.partsOfSpeech, ['VERB', 'NOUN']);
      expect(phrasal.items.single.id, 2);
      expect(all.items, hasLength(2));
      await repository.getWords(partOfSpeech: 'VERB');
      expect(remote.searches, hasLength(3));
    },
  );

  test(
    'Home and Progress share stats; refresh error preserves newest snapshot',
    () async {
      var now = DateTime.utc(2026, 9, 19);
      final cache = SwrCache(now: () => now);
      await cache.activateAccount('a');
      final remote = _StatsRemote();
      final repository = CachedVocabularyRepository(remote, cache);
      final home = VocabularyHomeCubit(repository: repository);
      final progress = VocabularyHomeCubit(repository: repository);
      await Future.wait([home.loadStats(), progress.loadStats()]);
      expect(remote.calls, 1);
      now = now.add(const Duration(seconds: 61));
      final pending = remote.pending = Completer<Result<VocabularyStats>>();
      final refresh = home.loadStats();
      await Future<void>.delayed(Duration.zero);
      expect(home.state.stats.data!.totalXp, 10);
      expect(home.state.stats.loading, false);
      pending.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'offline'),
        ),
      );
      await refresh;
      expect(home.state.stats.data!.totalXp, 10);
      expect(home.state.stats.failure, isNotNull);
      await home.close();
      await progress.close();
    },
  );

  test(
    'successful review invalidates affected snapshots but not history or other word detail',
    () async {
      final cache = SwrCache();
      await cache.activateAccount('a');
      final remote = VocabularyFakeRepository();
      final repository = CachedVocabularyRepository(remote, cache);
      await repository.getSummary();
      await repository.getStats();
      await repository.getTopics();
      await repository.getWord(1);
      await repository.getWord(2);
      await repository.getGameHistory();
      await repository.submitReview(
        vocabularyId: 1,
        rating: ReviewRating.good,
        attemptId: 'fixture',
        durationSeconds: 1,
      );
      expect(
        cache
            .get<VocabularySummary>(CacheKeys.summary, CachePolicies.metrics)!
            .invalidated,
        true,
      );
      expect(
        cache
            .get<VocabularyWord>(CacheKeys.word(1), CachePolicies.vocabulary)!
            .invalidated,
        true,
      );
      expect(
        cache
            .get<VocabularyWord>(CacheKeys.word(2), CachePolicies.vocabulary)!
            .invalidated,
        false,
      );
      expect(
        cache
            .get<VocabPage<MiniGameHistoryItem>>(
              CacheKeys.gameHistory(0, 20),
              CachePolicies.metrics,
            )!
            .invalidated,
        false,
      );
      await repository.submitGame(
        vocabularyId: 1,
        gameType: MiniGameType.wordScramble,
        isCorrect: true,
        attemptId: 'fixture',
        durationSeconds: 1,
      );
      expect(
        cache
            .get<VocabPage<MiniGameHistoryItem>>(
              CacheKeys.gameHistory(0, 20),
              CachePolicies.metrics,
            )!
            .invalidated,
        true,
      );
    },
  );
}

class _StatsRemote extends VocabularyFakeRepository {
  int calls = 0;
  Completer<Result<VocabularyStats>>? pending;
  @override
  Future<Result<VocabularyStats>> getStats() {
    calls++;
    return pending?.future ?? super.getStats();
  }
}
