import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/adaptive_learning/data/adaptive_mapper.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/navigation/today_plan_navigation.dart';
import 'package:nexlingo/features/skill_practice/data/exercise_draft_store.dart';
import 'package:nexlingo/features/skill_practice/data/skill_exercise_mapper.dart';
import 'package:nexlingo/features/skill_practice/domain/exercise_audio.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise_repository.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_catalog_cubit.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_cubit.dart';
import 'package:nexlingo/features/skill_practice/presentation/listening_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'open attempt strips all grading fields and sorts stable identities',
    () {
      final json = exerciseJson()
        ..addAll({'transcript': 'secret', 'score': 100});
      final items = (json['items'] as List<Map<String, dynamic>>).reversed
          .toList();
      json['items'] = items
          .map(
            (i) => {
              ...i,
              'expectedAnswer': 'secret',
              'correct': true,
              'explanationVi': 'secret',
            },
          )
          .toList();
      final a = SkillExerciseMapper.attempt(json);
      expect(a.items.map((i) => i.id), [101, 102, 103, 104, 105, 106]);
      final saved = jsonEncode(SkillExerciseMapper.attemptJson(a));
      for (final field in [
        'expectedAnswer',
        'transcript',
        'score',
        'correct',
        'explanationVi',
        'secret',
      ]) {
        expect(saved, isNot(contains('"$field"')));
      }
    },
  );
  test('six exact answer encodings with duplicate ordering tokens', () {
    final a = SkillExerciseMapper.attempt(exerciseJson());
    final answers = completeAnswers();
    expect(
      [for (final i in a.items) answers[i.id]!.encode(i)],
      ['B', 'FALSE', 'goes', 'goes', 'I go where you go', '1-c,2-a'],
    );
    expect(a.items.every((i) => answers[i.id]!.complete(i, a.skill)), isTrue);
    for (final i in a.items) {
      expect(ExerciseAnswer().complete(i, a.skill), isFalse);
    }
    expect(
      ExerciseAnswer(order: [1, 0, 2, 3, 0]).complete(a.items[4], a.skill),
      isFalse,
    );
    expect(
      ExerciseAnswer(pairs: {'1': 'c', '2': 'c'}).complete(a.items[5], a.skill),
      isFalse,
    );
    expect(
      ExerciseAnswer(
        text: 'NOT_GIVEN',
      ).complete(a.items[1], ExerciseSkill.listening),
      isFalse,
    );
    expect(
      ExerciseAnswer(
        text: 'NOT_GIVEN',
      ).complete(a.items[1], ExerciseSkill.reading),
      isTrue,
    );
    expect(
      ExerciseAnswer(text: 'a' * 501).complete(a.items[2], a.skill),
      isFalse,
    );
    expect(ExerciseAnswer(text: 'Cà phê').encode(a.items[2]), 'Cà phê');
  });
  test('page keeps zero-based response and missing optional metrics null', () {
    final p = SkillExerciseMapper.page({
      'currentPage': 0,
      'totalPages': 3,
      'content': [
        {'id': 12, 'skill': 'READING', 'title': 'Title', 'cefrLevel': 'A2'},
      ],
    });
    expect(p.page, 0);
    expect(p.hasMore, isTrue);
    expect(p.items.single.bestScore, isNull);
    expect(p.items.single.lastSubmittedAt, isNull);
  });
  test('editing never submits; incomplete answers disable batch', () async {
    final repo = ExerciseFake(), store = MemoryDraftStore();
    final c = ExerciseCubit(repo, store, 12);
    addTearDown(c.close);
    await c.load();
    c.answer(101, ExerciseAnswer(text: 'A'));
    c.answer(101, ExerciseAnswer(text: 'B'));
    await c.submit();
    expect(repo.submissions, isEmpty);
    expect(c.state.canSubmit, isFalse);
    expect(c.state.draft!.answers[101]!.text, 'B');
    expect(c.state.result, isNull);
    expect(c.state.unanswered, [1, 2, 3, 4, 5]);
  });
  test(
    'one frozen batch, duplicate tap guard, reveal only after server success',
    () async {
      final repo = ExerciseFake()..submitCompleter = Completer();
      final c = ExerciseCubit(repo, MemoryDraftStore(), 12);
      addTearDown(c.close);
      await c.load();
      completeAnswers().forEach(c.answer);
      final sending = c.submit();
      await Future<void>.delayed(Duration.zero);
      await c.submit();
      c.answer(101, ExerciseAnswer(text: 'A'));
      expect(repo.submissions, hasLength(1));
      expect(repo.submissions.single.answers.length, 6);
      expect(c.state.result, isNull);
      expect(c.state.editable, isFalse);
      expect(repo.submissions.single.answers[101], 'B');
      expect(repo.submissions.single.listenCount, isNull);
      repo.submitCompleter!.complete(Result.success(repo.completed));
      await sending;
      expect(c.state.result!.score, 83);
      expect(
        c.state.result!.items.first.explanation,
        'Server explanation only',
      );
    },
  );
  test(
    'unknown submit survives route recreation without starting another attempt',
    () async {
      final repo = ExerciseFake()..submitFailure = networkFailure;
      final store = MemoryDraftStore();
      final first = ExerciseCubit(repo, store, 12);
      await first.load();
      completeAnswers().forEach(first.answer);
      await first.submit();
      final payload = jsonEncode(
        SkillExerciseMapper.submission(repo.submissions.single),
      );
      await first.close();
      final recovered = ExerciseCubit(repo, store, 12);
      addTearDown(recovered.close);
      await recovered.load();
      expect(repo.starts, 1);
      repo.submitFailure = null;
      await recovered.retry();
      expect(repo.submissions.map((s) => s.attemptId), [501, 501]);
      expect(
        jsonEncode(SkillExerciseMapper.submission(repo.submissions.last)),
        payload,
      );
      expect(store.draft, isNull);
    },
  );
  test('restore answers only for matching current attempt content', () async {
    final repo = ExerciseFake(), store = MemoryDraftStore();
    store.draft = ExerciseDraft(
      attempt: repo.attempt,
      answers: completeAnswers(),
    );
    final c = ExerciseCubit(repo, store, 12);
    addTearDown(c.close);
    await c.load();
    expect(c.state.canSubmit, isTrue);
    repo.attempt = SkillExerciseMapper.attempt(exerciseJson(attemptId: 502));
    final next = ExerciseCubit(repo, store, 12);
    addTearDown(next.close);
    await next.load();
    expect(next.state.draft!.answers, isEmpty);
    expect(next.state.draft!.attempt.id, 502);
  });
  test(
    '9208 invalidates obsolete draft and never retries stale submit',
    () async {
      final repo = ExerciseFake()
        ..submitFailure = const AppFailure(
          code: AppErrorCode.server,
          message: 'Changed',
          cause: ExerciseFailure(9208),
        );
      final store = MemoryDraftStore();
      final active = ExerciseCubit(repo, store, 12);
      addTearDown(active.close);
      await active.load();
      completeAnswers().forEach(active.answer);
      await active.submit();
      expect(active.state.invalidated, isTrue);
      expect(store.draft, isNull);
      await active.submit();
      expect(repo.submissions, hasLength(1));
      repo.attempt = SkillExerciseMapper.attempt(exerciseJson(attemptId: 502));
      await active.restart();
      expect(active.state.draft!.attempt.id, 502);
      expect(active.state.draft!.answers, isEmpty);
    },
  );
  test(
    'storage failure blocks network submit without discarding answers',
    () async {
      final repo = ExerciseFake(), store = MemoryDraftStore();
      final c = ExerciseCubit(repo, store, 12);
      addTearDown(c.close);
      await c.load();
      completeAnswers().forEach(c.answer);
      store.failWrite = true;
      await c.submit();
      expect(repo.submissions, isEmpty);
      expect(c.state.draft!.frozen, isNotNull);
      store.failWrite = false;
      await c.retry();
      expect(repo.submissions, hasLength(1));
    },
  );
  test(
    'assignment link retries separately after restart with official result',
    () async {
      final repo = ExerciseFake()..linkFailure = networkFailure;
      final store = MemoryDraftStore();
      final c = ExerciseCubit(
        repo,
        store,
        12,
        assignment: const ExerciseAssignment(1, 3),
      );
      await c.load();
      completeAnswers().forEach(c.answer);
      await c.submit();
      expect(repo.submissions, hasLength(1));
      expect(repo.links, 1);
      expect(c.state.result, isNotNull);
      expect(c.state.linked, isFalse);
      await c.close();
      repo.linkFailure = null;
      final next = ExerciseCubit(
        repo,
        store,
        12,
        assignment: const ExerciseAssignment(1, 3),
      );
      addTearDown(next.close);
      await next.load();
      expect(repo.starts, 1);
      expect(repo.resultReads, 1);
      expect(repo.links, 2);
      expect(repo.submissions, hasLength(1));
      expect(next.state.linked, isTrue);
    },
  );
  test(
    'already graded assignment is reconciled without a second link',
    () async {
      final repo = ExerciseFake()..assignmentDone = true;
      final c = ExerciseCubit(
        repo,
        MemoryDraftStore(),
        12,
        assignment: const ExerciseAssignment(1, 3),
      );
      addTearDown(c.close);
      await c.load();
      completeAnswers().forEach(c.answer);
      await c.submit();
      expect(repo.links, 0);
      expect(c.state.linked, isTrue);
    },
  );
  test(
    'local preferences isolate accounts, expire drafts and clear on logout',
    () async {
      SharedPreferences.setMockInitialValues({});
      var current = true;
      final a = PreferencesExerciseDraftStore('a', isCurrent: () => current),
          b = PreferencesExerciseDraftStore('b', isCurrent: () => true);
      final attempt = SkillExerciseMapper.attempt(exerciseJson());
      await a.write(
        ExerciseDraft(attempt: attempt, answers: completeAnswers()),
      );
      expect((await b.read(12)).dataOrNull, isNull);
      expect((await a.read(12)).dataOrNull!.answers[106]!.pairs, {
        '1': 'c',
        '2': 'a',
      });
      current = false;
      expect(
        (await a.write(ExerciseDraft(attempt: attempt))).isFailure,
        isTrue,
      );
      await PreferencesExerciseDraftStore.clearAll();
      current = true;
      expect((await a.read(12)).dataOrNull, isNull);
      final old = SkillExerciseMapper.attempt({
        ...exerciseJson(),
        'startedAt': DateTime.now()
            .subtract(const Duration(hours: 25))
            .toIso8601String(),
      });
      await a.write(ExerciseDraft(attempt: old));
      expect((await a.read(12)).dataOrNull, isNull);
      await a.write(
        ExerciseDraft(
          attempt: old,
          frozen: ExerciseSubmission(old.id, {101: 'B'}),
        ),
      );
      expect((await a.read(12)).dataOrNull!.frozen, isNotNull);
    },
  );
  test(
    'listening counts beginning/replay, never pause/resume; limit is representable',
    () async {
      final player = FakeExerciseAudio();
      var count = 0;
      final c = ListeningCubit(
        player,
        'https://example.com/audio.mp3',
        () async {
          count++;
          return true;
        },
      );
      addTearDown(c.close);
      await c.toggle();
      await c.toggle();
      await c.toggle();
      expect(count, 1);
      expect(player.plays, 2);
      await c.toggle(restart: true);
      expect(count, 2);
      player.events.add(ExerciseAudioStatus.completed);
      await c.toggle();
      expect(count, 3);
      final repo = ExerciseFake()
        ..attempt = SkillExerciseMapper.attempt(
          exerciseJson(skill: 'LISTENING'),
        );
      final exercise = ExerciseCubit(repo, MemoryDraftStore(), 12);
      addTearDown(exercise.close);
      await exercise.load();
      for (var i = 0; i < 100; i++) {
        expect(await exercise.recordListen(), isTrue);
      }
      expect(await exercise.recordListen(), isFalse);
      completeAnswers().forEach(exercise.answer);
      await exercise.submit();
      expect(repo.submissions.single.listenCount, 100);
    },
  );
  test('Today Plan opens exerciseId and rejects invalid navigation', () {
    final dest = mapPlanDestination(PlanActivityType.skillExercise, {
      'route': 'SKILL_EXERCISE',
      'exerciseId': 12,
    }, null);
    expect(todayPlanLocation(dest), '/practice/exercises/start/12');
    expect(
      mapPlanDestination(PlanActivityType.skillExercise, {
        'route': 'SKILL_EXERCISE',
        'exerciseId': 0,
      }, null),
      isA<UnsupportedDestination>(),
    );
  });
  test(
    'confirmed 4001 returns to editable answers rather than retrying invalid payload',
    () async {
      final repo = ExerciseFake()
        ..submitFailure = const AppFailure(
          code: AppErrorCode.validation,
          message: 'Invalid answer',
          cause: ExerciseFailure(4001),
        );
      final store = MemoryDraftStore();
      final c = ExerciseCubit(repo, store, 12);
      addTearDown(c.close);
      await c.load();
      completeAnswers().forEach(c.answer);
      await c.submit();
      expect(c.state.editable, isTrue);
      expect(c.state.draft!.frozen, isNull);
      expect(store.draft!.answers.length, 6);
      c.answer(101, ExerciseAnswer(text: 'A'));
      repo.submitFailure = null;
      await c.submit();
      expect(repo.submissions.last.answers[101], 'A');
    },
  );
  test(
    'server-rejected assignment result preserves message and allows explicit restart',
    () async {
      final repo = ExerciseFake()
        ..linkFailure = const AppFailure(
          code: AppErrorCode.validation,
          message: 'Result predates assignment content',
          cause: ExerciseFailure(4001),
        );
      final c = ExerciseCubit(
        repo,
        MemoryDraftStore(),
        12,
        assignment: ExerciseAssignment(
          1,
          3,
          createdAt: repo.completed.submittedAt.add(const Duration(minutes: 1)),
        ),
      );
      addTearDown(c.close);
      await c.load();
      completeAnswers().forEach(c.answer);
      await c.submit();
      expect(repo.links, 1);
      expect(c.state.failure!.message, 'Result predates assignment content');
      expect(c.state.assignmentAttemptRejected, isTrue);
      repo.attempt = SkillExerciseMapper.attempt(exerciseJson(attemptId: 502));
      await c.restart();
      expect(c.state.draft!.attempt.id, 502);
      expect(c.state.editable, isTrue);
    },
  );
  test('draft parser rejects an invalid ordering token before rendering', () {
    final a = SkillExerciseMapper.attempt(exerciseJson());
    final data = SkillExerciseMapper.draftJson(
      ExerciseDraft(
        attempt: a,
        answers: {
          105: ExerciseAnswer(order: [-1]),
        },
      ),
    );
    expect(() => SkillExerciseMapper.draft(data), throwsFormatException);
  });
  test(
    'assignment reuses the earliest submitted result without starting a new attempt',
    () async {
      final repo = ExerciseFake()
        ..firstResult = SkillExerciseMapper.result(resultJson(attemptId: 450));
      final c = ExerciseCubit(
        repo,
        MemoryDraftStore(),
        12,
        assignment: const ExerciseAssignment(1, 3),
      );
      addTearDown(c.close);
      await c.load();
      expect(repo.starts, 0);
      expect(repo.linkedAttempts, [450]);
      expect(c.state.result!.attemptId, 450);
      expect(c.state.linked, isTrue);
    },
  );
  test('reconciles a concurrent earlier submission before linking', () async {
    final repo = ExerciseFake();
    final c = ExerciseCubit(
      repo,
      MemoryDraftStore(),
      12,
      assignment: const ExerciseAssignment(1, 3),
    );
    addTearDown(c.close);
    await c.load();
    completeAnswers().forEach(c.answer);
    repo.firstResult = SkillExerciseMapper.result(resultJson(attemptId: 450));
    await c.submit();
    expect(repo.linkedAttempts, [450]);
    expect(c.state.result!.attemptId, 450);
  });
  test(
    'archived practice resolves backend current version on explicit restart',
    () async {
      final repo = ExerciseFake()
        ..startFailure = const AppFailure(
          code: AppErrorCode.server,
          message: 'Archived',
          cause: ExerciseFailure(9205),
        );
      final c = ExerciseCubit(repo, MemoryDraftStore(), 12);
      addTearDown(c.close);
      await c.load();
      repo.currentId = 13;
      repo.startFailure = null;
      repo.attempt = SkillExerciseMapper.attempt({
        ...exerciseJson(),
        'exerciseId': 13,
      });
      await c.restart();
      expect(repo.currentReads, 1);
      expect(c.state.draft!.attempt.exerciseId, 13);
    },
  );
  test('catalog pagination appends and CEFR changes reset selection', () async {
    final c = ExerciseCatalogCubit(ExerciseFake(), ExerciseSkill.grammar);
    addTearDown(c.close);
    await c.load();
    expect(c.state.items, hasLength(1));
    expect(c.state.points, hasLength(1));
    await c.load(more: true);
    expect(c.state.items, hasLength(2));
    await c.load(filter: true, cefr: 'B1');
    expect(c.state.items, hasLength(1));
    expect(c.state.cefr, 'B1');
  });
}
