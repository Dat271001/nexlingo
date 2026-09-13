import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/vocabulary_session_loader.dart';

class Repository extends Mock implements VocabularyRepository {}

void main() {
  test(
    'pool is bounded even when every backend page repeats the same identity',
    () async {
      final repository = Repository();
      var requests = 0;
      when(
        () => repository.getWords(
          page: any(named: 'page'),
          size: any(named: 'size'),
          topicId: any(named: 'topicId'),
          cefrLevel: any(named: 'cefrLevel'),
        ),
      ).thenAnswer((invocation) async {
        requests++;
        return Result.success(
          VocabPage(
            items: const [VocabularyWord(id: 1, word: 'one')],
            page: invocation.namedArguments[#page] as int,
            totalPages: 10000,
            totalElements: 10000,
          ),
        );
      });
      final result = await VocabularySessionLoader(
        repository: repository,
        maxPoolSize: 8,
        pageSize: 4,
      ).gamePool(topicId: 1);
      expect(result.dataOrNull, hasLength(1));
      expect(requests, inInclusiveRange(1, 4));
    },
  );

  test(
    'pool prefers scoped records then broadens using only live records',
    () async {
      final repository = Repository();
      final scopes = <int?>[];
      when(
        () => repository.getWords(
          page: any(named: 'page'),
          size: any(named: 'size'),
          topicId: any(named: 'topicId'),
          cefrLevel: any(named: 'cefrLevel'),
        ),
      ).thenAnswer((invocation) async {
        final topic = invocation.namedArguments[#topicId] as int?;
        scopes.add(topic);
        return Result.success(
          VocabPage(
            items: [
              VocabularyWord(
                id: topic == 9 ? 1 : 2,
                word: topic == 9 ? 'one' : 'two',
              ),
            ],
            page: 0,
            totalPages: 1,
            totalElements: 1,
          ),
        );
      });
      final pool = (await VocabularySessionLoader(
        repository: repository,
      ).gamePool(topicId: 9)).dataOrNull!;
      expect(scopes, [9, null]);
      expect(pool.map((word) => word.id), [1, 2]);
    },
  );

  test(
    'flashcards honor word detail and do not broaden a topic session',
    () async {
      final repository = Repository();
      when(() => repository.getWord(7)).thenAnswer(
        (_) async => const Result.success(VocabularyWord(id: 7, word: 'seven')),
      );
      final loader = VocabularySessionLoader(repository: repository);
      expect((await loader.flashcards(wordId: 7)).dataOrNull!.single.id, 7);
      verify(() => repository.getWord(7)).called(1);
      verifyNoMoreInteractions(repository);
    },
  );

  test(
    'initial fetch failures remain failures instead of fabricated empty pools',
    () async {
      final repository = Repository();
      const failure = AppFailure(code: AppErrorCode.server, message: 'failed');
      when(
        () => repository.getWords(
          page: any(named: 'page'),
          size: any(named: 'size'),
          topicId: any(named: 'topicId'),
          cefrLevel: any(named: 'cefrLevel'),
        ),
      ).thenAnswer((_) async => const Result.failure(failure));
      expect(
        (await VocabularySessionLoader(
          repository: repository,
        ).gamePool()).failureOrNull,
        failure,
      );
    },
  );

  test(
    'due batch requests only page zero with a bounded size before any mutation',
    () async {
      final repository = Repository();
      when(
        () => repository.getDueReviews(
          page: 0,
          size: 8,
          topicId: 3,
          cefrLevel: CefrLevel.c2,
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          VocabularyDuePage(
            items: [],
            dueCount: 45,
            page: 0,
            totalPages: 6,
            totalElements: 45,
          ),
        ),
      );
      final result = await VocabularySessionLoader(
        repository: repository,
        maxPoolSize: 8,
      ).dueBatch(topicId: 3, cefrLevel: CefrLevel.c2, limit: 500);
      expect(result.dataOrNull!.dueCount, 45);
      verify(
        () => repository.getDueReviews(
          page: 0,
          size: 8,
          topicId: 3,
          cefrLevel: CefrLevel.c2,
        ),
      ).called(1);
      verifyNoMoreInteractions(repository);
    },
  );
}
