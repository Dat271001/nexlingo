import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/data/word_round_mapper.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_round.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/word_round_cubit.dart';

import '../round_fixtures.dart';

void main() {
  late RoundFake repo;
  late VocabularyRevision revision;
  late WordRoundCubit cubit;
  setUp(() {
    repo = RoundFake();
    revision = VocabularyRevision();
    cubit = WordRoundCubit(
      repository: repo,
      vocabularyId: 3,
      revision: revision,
    );
  });
  tearDown(() async {
    await cubit.close();
    await revision.close();
  });
  test(
    'four answers are server gated and complete only after last feedback',
    () async {
      await cubit.load();
      for (var i = 1; i <= 4; i++) {
        expect(cubit.state.question!.position, i);
        await cubit.submit(i <= 2 ? 'B' : 'commute');
        expect(cubit.state.phase, WordRoundPhase.feedback);
        expect(cubit.state.totalXp, 1300 + i * 15);
        await cubit.advance();
      }
      expect(cubit.state.phase, WordRoundPhase.completed);
      expect(repo.attempts.map((a) => a.attemptId).toSet().length, 4);
      expect(repo.completes, 1);
      expect(cubit.state.round!.score, 100);
    },
  );
  test('duplicate taps lock and no local grading occurs', () async {
    final pending = Completer<Result<RoundAnswer>>();
    repo.onAnswer = (_) => pending.future;
    await cubit.load();
    final write = cubit.submit('A');
    await cubit.submit('B');
    expect(repo.attempts.length, 1);
    expect(cubit.state.feedback, isNull);
    pending.complete(
      Result.success(
        WordRoundMapper.answer({
          'answered': questionJson(1, answered: true),
          'speedBonus': false,
          'totalXp': 12,
          'currentStreak': 2,
          'nextQuestion': questionJson(2),
        }),
      ),
    );
    await write;
    expect(cubit.state.feedback!.answered.correct, isTrue);
  });
  test(
    'network retry freezes entire payload even if caller changes selection',
    () async {
      repo.onAnswer = (_) async => const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
      );
      await cubit.load();
      await cubit.submit('A');
      await cubit.submit('B');
      expect(identical(repo.attempts[0], repo.attempts[1]), isTrue);
      expect(repo.attempts.last.answer, 'A');
      expect(cubit.state.canEdit, isFalse);
    },
  );
  test(
    '8015 reloads current question without creating another round',
    () async {
      repo.onAnswer = (_) async => const Result.failure(
        AppFailure(
          code: AppErrorCode.server,
          message: 'Conflict',
          cause: RoundFailureDetails(8015),
        ),
      );
      repo.onRead = () async =>
          Result.success(WordRoundMapper.round(roundJson(position: 2)));
      await cubit.load();
      await cubit.submit('A');
      expect(repo.reads, 1);
      expect(repo.starts, 1);
      expect(cubit.state.question!.position, 2);
      expect(cubit.state.pending, isNull);
    },
  );
  test(
    'complete timeout retries complete without posting last answer again',
    () async {
      repo.onStart = () async =>
          Result.success(WordRoundMapper.round(roundJson(position: 4)));
      repo.onComplete = () async => const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
      );
      await cubit.load();
      await cubit.submit('commute');
      await cubit.advance();
      repo.onComplete = null;
      await cubit.retry();
      expect(repo.attempts.length, 1);
      expect(repo.completes, 2);
      expect(cubit.state.phase, WordRoundPhase.completed);
    },
  );
  test('account replacement discards in-flight start response', () async {
    final pending = Completer<Result<WordRound>>();
    repo.onStart = () => pending.future;
    final load = cubit.load();
    revision.setAccount('another');
    pending.complete(Result.success(WordRoundMapper.round(roundJson())));
    await load;
    expect(cubit.state.round, isNull);
  });
  test('pause prevents submission; resume allows it', () async {
    await cubit.load();
    cubit.pause();
    await cubit.submit('B');
    expect(repo.attempts, isEmpty);
    cubit.resume();
    await cubit.submit('B');
    expect(repo.attempts.length, 1);
  });
  test('invalid word exits rather than fabricating a new game', () async {
    repo.onStart = () async => const Result.failure(
      AppFailure(
        code: AppErrorCode.server,
        message: 'Missing',
        cause: RoundFailureDetails(8016),
      ),
    );
    await cubit.load();
    expect(cubit.state.phase, WordRoundPhase.invalid);
  });
}
