import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/data/dto/review_mapper.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/review_session.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/review_session_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import '../review_v2_fixtures.dart';

const offline = AppFailure(
  code: AppErrorCode.networkUnavailable,
  message: 'offline',
);
void main() {
  late ReviewFakeRepository repo;
  late ReviewSessionCubit cubit;
  late VocabularyRevision revision;
  late MemoryReviewStore store;
  late ReviewClock clock;
  setUp(() {
    repo = ReviewFakeRepository();
    revision = VocabularyRevision();
    store = MemoryReviewStore();
    clock = ReviewClock();
    cubit = ReviewSessionCubit(
      repo,
      store: store,
      revision: revision,
      clock: clock,
    );
  });
  tearDown(() async {
    await cubit.close();
    await revision.close();
  });
  test('single flight start and account scoped recovery', () async {
    repo.startPending = Completer();
    final load = cubit.start();
    await Future<void>.delayed(Duration.zero);
    await cubit.start();
    expect(repo.starts, 1);
    repo.startPending!.complete(Result.success(repo.value));
    await load;
    expect(store.id, 41);
    expect(cubit.state.phase, ReviewPhase.exercise);
  });
  test(
    'first meaningful character freezes typing time and exact payload',
    () async {
      await cubit.start();
      clock.ms = 100;
      cubit.edit(' ');
      clock.ms = 450;
      cubit.edit('h');
      clock.ms = 9000;
      cubit.edit(' harvest ');
      await cubit.submit();
      expect(repo.submissions.single.$3.responseMs, 450);
      expect(repo.submissions.single.$3.answer, ' harvest ');
      expect(cubit.state.phase, ReviewPhase.feedback);
      expect(repo.completes, 0);
      await cubit.next();
      expect(repo.completes, 1);
      expect(cubit.state.summary!.xpEarned, 4);
      expect(store.id, isNull);
    },
  );
  test('retry reconciles before replaying original frozen answer', () async {
    await cubit.start();
    cubit.edit('h');
    repo.answerFailure = offline;
    await cubit.submit();
    final original = repo.submissions.single.$3;
    cubit.edit('different');
    expect(cubit.state.answer, 'h');
    repo.answerFailure = null;
    clock.ms = 10000;
    await cubit.retry();
    expect(repo.reads, 1);
    expect(identical(repo.submissions.last.$3, original), isTrue);
    expect(revision.state, 1);
  });
  test('already graded recovery does not submit or award twice', () async {
    await cubit.start();
    cubit.edit('harvest');
    repo.answerFailure = offline;
    await cubit.submit();
    repo.value = ReviewMapper.session(
      reviewSessionJson(
        status: 'COMPLETED',
        exercises: [reviewExerciseJson('TYPE_FROM_MEANING', answered: true)],
      ),
    );
    await cubit.retry();
    expect(repo.submissions.length, 1);
    expect(cubit.state.phase, ReviewPhase.feedback);
    await cubit.next();
    expect(cubit.state.phase, ReviewPhase.summary);
  });
  test(
    'uses nextPosition, not list index, and locks duplicate submit',
    () async {
      repo.value = ReviewMapper.session(
        reviewSessionJson(
          position: 7,
          exercises: [
            reviewExerciseJson('PICK_IPA', position: 2),
            reviewExerciseJson('PICK_IPA', position: 7),
          ],
        ),
      );
      await cubit.start();
      cubit.choose('B');
      clock.ms = 1234;
      repo.answerPending = Completer();
      final send = cubit.submit();
      await cubit.submit();
      expect(repo.submissions.length, 1);
      expect(repo.submissions.single.$2, 7);
      expect(repo.submissions.single.$3.answer, 'B');
      expect(repo.submissions.single.$3.responseMs, 1234);
      repo.answerPending!.complete(
        Result.success(
          ReviewMapper.answer(reviewAnswerJson(position: 7, nextPosition: 2)),
        ),
      );
      await send;
      await cubit.next();
      expect(cubit.state.exercise!.position, 2);
    },
  );
  test('hints remove selection; failed hints retain answer', () async {
    repo.value = ReviewMapper.session(reviewSessionJson(type: 'PICK_IPA'));
    await cubit.start();
    cubit.choose('B');
    repo.hintFailure = const AppFailure(
      code: AppErrorCode.validation,
      message: 'hint',
      cause: ReviewProblem.hint,
    );
    await cubit.hint();
    expect(cubit.state.answer, 'B');
    expect(cubit.state.editable, isTrue);
    repo.hintFailure = null;
    await cubit.hint();
    expect(cubit.state.answer, '');
    cubit.choose('B');
    expect(cubit.state.answer, '');
    await cubit.hint();
    expect(repo.hints, 2);
  });
  test(
    'matching is bijective and repeated scramble letters keep identity',
    () async {
      repo.value = ReviewMapper.session(reviewSessionJson(type: 'MATCH_PAIRS'));
      await cubit.start();
      cubit.pair(1, 'A');
      cubit.pair(2, 'A');
      expect(cubit.state.pairs.single.vocabularyId, 2);
      cubit.pair(2, 'A');
      expect(cubit.state.pairs, isEmpty);
      for (var i = 1; i <= 4; i++) {
        cubit.pair(i, ['A', 'B', 'C', 'D'][i - 1]);
      }
      await cubit.submit();
      expect(repo.submissions.single.$3.answer, isNull);
      expect(repo.submissions.single.$3.pairs.length, 4);
      await cubit.close();
      cubit = ReviewSessionCubit(repo, revision: revision);
      repo.value = ReviewMapper.session(reviewSessionJson(type: 'SCRAMBLE'));
      await cubit.start();
      cubit.tile(2);
      cubit.tile(3);
      expect(cubit.state.answer, 'tt');
      cubit.tile(2);
      expect(cubit.state.tiles, [3]);
    },
  );
  test('completion failure retries completion without resubmitting', () async {
    await cubit.start();
    cubit.edit('h');
    await cubit.submit();
    repo.completeFailure = offline;
    await cubit.next();
    expect(cubit.state.phase, ReviewPhase.completing);
    expect(cubit.state.busy, isFalse);
    repo.completeFailure = null;
    await cubit.retry();
    expect(repo.completes, 2);
    expect(repo.submissions.length, 1);
  });
  test('expired sessions retrieve truthful summary', () async {
    repo.value = ReviewMapper.session(reviewSessionJson(status: 'EXPIRED'));
    await cubit.start();
    expect(cubit.state.summary!.status, ReviewSessionStatus.expired);
    expect(repo.completes, 1);
  });
  test('no due and missing references are recoverable', () async {
    repo.startFailure = const AppFailure(
      code: AppErrorCode.validation,
      message: 'none',
      cause: ReviewProblem.noDue,
    );
    await cubit.start();
    expect(cubit.state.phase, ReviewPhase.empty);
    store.id = 41;
    repo.readFailure = const AppFailure(
      code: AppErrorCode.validation,
      message: 'missing',
      cause: ReviewProblem.missing,
    );
    await cubit.start();
    expect(store.id, isNull);
    expect(cubit.state.phase, ReviewPhase.unavailable);
  });
  test(
    'position conflict reconciles server exercise and validation preserves input',
    () async {
      await cubit.start();
      cubit.edit('h');
      repo.answerFailure = const AppFailure(
        code: AppErrorCode.validation,
        message: 'answer',
        cause: ReviewProblem.answer,
      );
      await cubit.submit();
      expect(cubit.state.editable, isTrue);
      expect(cubit.state.answer, 'h');
      repo.answerFailure = const AppFailure(
        code: AppErrorCode.validation,
        message: 'position',
        cause: ReviewProblem.position,
      );
      repo.value = ReviewMapper.session(reviewSessionJson(position: 3));
      await cubit.submit();
      expect(cubit.state.exercise!.position, 3);
      expect(repo.reads, 1);
    },
  );
  test(
    'unknown content never submits and account change ignores late writes',
    () async {
      repo.value = ReviewMapper.session(reviewSessionJson(type: 'FUTURE'));
      await cubit.start();
      cubit.edit('answer');
      await cubit.submit();
      expect(repo.submissions, isEmpty);
      await cubit.close();
      cubit = ReviewSessionCubit(repo, revision: revision);
      repo.value = ReviewMapper.session(reviewSessionJson());
      await cubit.start();
      cubit.edit('h');
      repo.answerPending = Completer();
      final send = cubit.submit();
      revision.setAccount('another');
      repo.answerPending!.complete(Result.success(repo.grade));
      await send;
      expect(cubit.state.result, isNull);
      expect(revision.state, 0);
    },
  );
  test('leaving preserves resumability and never completes', () async {
    await cubit.start();
    await cubit.close();
    expect(store.id, 41);
    expect(repo.completes, 0);
    cubit = ReviewSessionCubit(repo, store: store, revision: revision);
    await cubit.start();
    expect(repo.reads, 1);
    expect(repo.starts, 1);
  });
  test('known check uses its endpoint and never requests a hint', () async {
    await cubit.close();
    cubit = ReviewSessionCubit(repo, knownWordId: 5, revision: revision);
    await cubit.start();
    expect(repo.knowns, 1);
    expect(repo.starts, 0);
    await cubit.hint();
    expect(repo.hints, 0);
    cubit.edit('harvest');
    await cubit.submit();
    expect(cubit.state.phase, ReviewPhase.feedback);
    await cubit.next();
    expect(cubit.state.phase, ReviewPhase.summary);
  });
  test('already scheduled known word invalidates presentation once', () async {
    await cubit.close();
    cubit = ReviewSessionCubit(repo, knownWordId: 5, revision: revision);
    repo.knownFailure = const AppFailure(
      code: AppErrorCode.validation,
      message: 'known',
      cause: ReviewProblem.alreadyKnown,
    );
    await cubit.start();
    expect(cubit.state.phase, ReviewPhase.unavailable);
    expect(revision.state, 1);
    expect(repo.submissions, isEmpty);
  });
  test(
    'missing during completion clears recovery instead of retrying forever',
    () async {
      await cubit.start();
      cubit.edit('harvest');
      await cubit.submit();
      repo.completeFailure = const AppFailure(
        code: AppErrorCode.validation,
        message: 'missing',
        cause: ReviewProblem.missing,
      );
      await cubit.next();
      expect(cubit.state.phase, ReviewPhase.unavailable);
      expect(store.id, isNull);
      expect(repo.completes, 1);
    },
  );
  test('hint and completion are single-flight', () async {
    await cubit.start();
    repo.hintPending = Completer();
    final hint = cubit.hint();
    await cubit.hint();
    expect(repo.hints, 1);
    repo.hintPending!.complete(
      const Result.success(ReviewHint(firstLetter: 'h')),
    );
    await hint;
    cubit.edit('harvest');
    await cubit.submit();
    repo.completePending = Completer();
    final complete = cubit.next();
    await cubit.next();
    await cubit.complete();
    expect(repo.completes, 1);
    repo.completePending!.complete(
      Result.success(ReviewMapper.summary(reviewSummaryJson())),
    );
    await complete;
    expect(cubit.state.phase, ReviewPhase.summary);
  });
  test(
    'reloading the same exercise preserves draft and first-character time',
    () async {
      await cubit.start();
      clock.ms = 600;
      cubit.edit('h');
      clock.ms = 3000;
      await cubit.retry();
      cubit.edit('harvest');
      await cubit.submit();
      expect(repo.submissions.single.$3.responseMs, 600);
      expect(repo.submissions.single.$3.answer, 'harvest');
    },
  );
  test(
    'recovered grade continues to backend currentPosition before completion',
    () async {
      await cubit.start();
      cubit.edit('h');
      repo.answerFailure = offline;
      await cubit.submit();
      repo.value = ReviewMapper.session(
        reviewSessionJson(
          position: 4,
          exercises: [
            reviewExerciseJson('TYPE_FROM_MEANING', answered: true),
            reviewExerciseJson('CLOZE_TYPE', position: 4),
          ],
        ),
      );
      await cubit.retry();
      expect(cubit.hasNext, isTrue);
      await cubit.next();
      expect(cubit.state.exercise!.position, 4);
      expect(repo.completes, 0);
      expect(repo.submissions.length, 1);
    },
  );
  test(
    'session with all answers and no current position retrieves summary',
    () async {
      repo.value = ReviewMapper.session({
        ...reviewSessionJson(
          exercises: [reviewExerciseJson('TYPE_FROM_MEANING', answered: true)],
        ),
        'currentPosition': null,
      });
      await cubit.start();
      expect(cubit.state.phase, ReviewPhase.summary);
      expect(repo.completes, 1);
    },
  );
  test(
    'ended conflict recovers once; a disposed pending answer has no side effects',
    () async {
      await cubit.start();
      cubit.edit('h');
      repo.answerFailure = const AppFailure(
        code: AppErrorCode.validation,
        message: 'ended',
        cause: ReviewProblem.ended,
      );
      repo.value = ReviewMapper.session(reviewSessionJson(status: 'EXPIRED'));
      await cubit.submit();
      expect(repo.reads, 1);
      expect(cubit.state.phase, ReviewPhase.summary);
      await cubit.close();
      repo.value = ReviewMapper.session(reviewSessionJson());
      cubit = ReviewSessionCubit(repo, revision: revision);
      await cubit.start();
      cubit.edit('h');
      repo.answerPending = Completer();
      final send = cubit.submit();
      final before = revision.state;
      await cubit.close();
      repo.answerPending!.complete(Result.success(repo.grade));
      await send;
      expect(revision.state, before);
    },
  );
}
