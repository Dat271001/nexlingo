import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/placement_test/presentation/bloc/placement_test_bloc.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';

void main() {
  for (final cause in [
    OnboardingFailure.goalRequired,
    OnboardingFailure.goalLocked,
    OnboardingFailure.roadmapGenerating,
    OnboardingFailure.roadmapFailed,
  ]) {
    for (final skip in [false, true]) {
      test('start/skip resyncs backend flow for $cause skip=$skip', () async {
        final failure = AppFailure(
          code: AppErrorCode.validation,
          message: 'fixture',
          cause: cause,
        );
        final repository = _FakePlacementRepository(
          startQuestion: _question(),
          startResult: Result.failure(failure),
          skipResult: Result.failure(failure),
        );
        final bloc = _bloc(repository);
        addTearDown(bloc.close);
        await _dispatch(
          bloc,
          skip ? const PlacementTestSkipped() : const PlacementTestStarted(),
          (s) => s.status == PlacementTestStatus.syncRequired,
        );
        expect(repository.startCalls + repository.skipCalls, 1);
        expect(repository.submitCalls, 0);
      });
    }
  }
  for (final pronunciation in [false, true]) {
    test(
      '5020 requires resync instead of a new UUID retry audio=$pronunciation',
      () async {
        const failure = AppFailure(
          code: AppErrorCode.validation,
          message: 'fixture',
          cause: OnboardingFailure.submissionConflict,
        );
        final repository = _FakePlacementRepository(
          startQuestion: pronunciation ? _pronunciationQuestion() : _question(),
          submitResult: const Result.failure(failure),
          pronunciationSubmitResult: const Result.failure(failure),
        );
        final bloc = _bloc(repository);
        addTearDown(bloc.close);
        await _startQuestion(bloc);
        if (pronunciation) {
          await _recordAnswer(bloc);
        } else {
          await _selectAnswer(bloc, 'went');
        }
        await _dispatch(
          bloc,
          const PlacementAnswerSubmitted(),
          (s) => s.failure == failure,
        );
        expect(bloc.state.failedAction, PlacementTestAction.start);
        bloc.add(const PlacementAnswerSubmitted());
        bloc.add(const PlacementAnswerChanged('changed'));
        bloc.add(const PlacementRecordingStarted());
        await Future<void>.delayed(Duration.zero);
        expect(repository.submitCalls + repository.pronunciationSubmitCalls, 1);
        expect(bloc.state.isRecording, false);
        expect(repository.startCalls, 1);
        await _dispatch(
          bloc,
          const PlacementTestRetried(),
          (s) =>
              repository.startCalls == 2 &&
              s.status == PlacementTestStatus.question,
        );
        expect(repository.submitCalls + repository.pronunciationSubmitCalls, 1);
        expect(bloc.state.selectedAnswer, isNull);
      },
    );
  }

  test(
    'twenty-question progress never completes from the counter alone',
    () async {
      final repository = _FakePlacementRepository(
        startQuestion: _question(),
        submitResults: [
          for (var i = 2; i <= 20; i++)
            Result.success(_question(id: i, index: i)),
          Result.success(
            _question(
              id: null,
              index: 20,
              isCompleted: true,
              result: _placementResult(),
            ),
          ),
        ],
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);
      await _startQuestion(bloc);
      for (var i = 1; i <= 20; i++) {
        expect(bloc.state.question?.progress.total, 20);
        expect(bloc.state.question?.isCompleted, false);
        expect(bloc.state.status, PlacementTestStatus.question);
        await _selectAnswer(bloc, 'went');
        await _dispatch(
          bloc,
          const PlacementAnswerSubmitted(),
          (s) => i == 20
              ? s.status == PlacementTestStatus.result
              : s.question?.id == i + 1,
        );
      }
      expect(
        repository.answerSubmissions.map((a) => a.submissionId).toSet().length,
        20,
      );
      expect(repository.completeCalls, 0);
      expect(repository.getPlacementResultCalls, 0);
    },
  );

  test(
    'start resumes backend session rather than resetting question progress',
    () async {
      final repository = _FakePlacementRepository(
        startQuestion: _question(id: 8, index: 8),
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);
      await _startQuestion(bloc);
      await _dispatch(
        bloc,
        const PlacementTestExited(),
        (s) => s.status == PlacementTestStatus.initial,
      );
      await _startQuestion(bloc);
      expect(repository.startCalls, 2);
      expect(bloc.state.question?.sessionId, 91);
      expect(bloc.state.question?.id, 8);
    },
  );

  for (final cause in [
    OnboardingFailure.questionMismatch,
    OnboardingFailure.incompleteTest,
  ]) {
    test('$cause resyncs start without sending a second answer', () async {
      final repository = _FakePlacementRepository(
        startQuestion: _question(),
        submitResult: Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'fixture',
            cause: cause,
          ),
        ),
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);
      await _startQuestion(bloc);
      await _selectAnswer(bloc, 'went');
      await _dispatch(
        bloc,
        const PlacementAnswerSubmitted(),
        (s) =>
            repository.startCalls == 2 &&
            s.status == PlacementTestStatus.question,
      );
      expect(repository.submitCalls, 1);
      expect(bloc.state.selectedAnswer, isNull);
    });
  }

  for (final pronunciation in [false, true]) {
    test(
      '5021 retries once with identical payload pronunciation=$pronunciation',
      () async {
        final repository = _FakePlacementRepository(
          startQuestion: pronunciation ? _pronunciationQuestion() : _question(),
          submitResults: [
            const Result.failure(
              AppFailure(
                code: AppErrorCode.validation,
                message: 'fixture',
                cause: OnboardingFailure.submissionProcessing,
              ),
            ),
            Result.success(_question(id: 2, index: 2)),
          ],
        );
        final bloc = _bloc(repository);
        addTearDown(bloc.close);
        await _startQuestion(bloc);
        if (pronunciation) {
          await _recordAnswer(bloc);
        } else {
          await _selectAnswer(bloc, 'went');
        }
        await _dispatch(
          bloc,
          const PlacementAnswerSubmitted(),
          (s) => s.question?.id == 2,
        );
        final attempts = pronunciation
            ? repository.pronunciationSubmissions
            : repository.answerSubmissions;
        expect(attempts, hasLength(2));
        expect(attempts[0], same(attempts[1]));
      },
    );
  }

  for (final cause in [
    OnboardingFailure.invalidAudio,
    OnboardingFailure.pronunciationUnavailable,
  ]) {
    test('$cause preserves retry audio only when valid', () async {
      final recording = _FakeRecordingRepository();
      final repository = _FakePlacementRepository(
        startQuestion: _pronunciationQuestion(),
        pronunciationSubmitResult: Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'fixture',
            cause: cause,
          ),
        ),
      );
      final bloc = _bloc(repository, recordingRepository: recording);
      addTearDown(bloc.close);
      await _startQuestion(bloc);
      await _recordAnswer(bloc);
      await _dispatch(
        bloc,
        const PlacementAnswerSubmitted(),
        (s) => s.failure?.cause == cause,
      );
      expect(bloc.state.status, PlacementTestStatus.question);
      expect(
        bloc.state.recordedAudio != null,
        cause != OnboardingFailure.invalidAudio,
      );
      expect(
        recording.deletedPaths.isNotEmpty,
        cause == OnboardingFailure.invalidAudio,
      );
    });
  }

  test(
    'only accepted POST feedback advances coaching, not start or retry',
    () async {
      const failure = AppFailure(
        code: AppErrorCode.timeout,
        message: 'fixture',
      );
      final repository = _FakePlacementRepository(
        startQuestion: _question(correct: true),
        submitResults: [
          const Result.failure(failure),
          Result.success(_question(id: 2, index: 2, correct: true)),
          Result.success(_question(id: 3, index: 3, correct: false)),
        ],
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);
      await _startQuestion(bloc);
      expect(bloc.state.coach.correctStreak, 0);
      await _selectAnswer(bloc, 'went');
      await _dispatch(
        bloc,
        const PlacementAnswerSubmitted(),
        (s) => s.failure == failure,
      );
      expect(bloc.state.coach.correctStreak, 0);
      expect(bloc.state.coach.correct, isNull);
      await _dispatch(
        bloc,
        const PlacementTestRetried(),
        (s) => s.question?.id == 2,
      );
      expect(bloc.state.coach.correctStreak, 1);
      expect(
        repository.answerSubmissions[0],
        same(repository.answerSubmissions[1]),
      );
      await _selectAnswer(bloc, 'went');
      await _dispatch(
        bloc,
        const PlacementAnswerSubmitted(),
        (s) => s.question?.id == 3,
      );
      expect(bloc.state.coach.correctStreak, 0);
      expect(bloc.state.coach.wrongStreak, 1);
      expect(repository.nextQuestionCalls, 0);
    },
  );

  group('PlacementTestBloc', () {
    blocTest<PlacementTestBloc, PlacementTestState>(
      'completed start uses embedded result and never submits',
      build: () => _bloc(
        _FakePlacementRepository(
          startQuestion: _question(
            sessionId: null,
            id: null,
            isCompleted: true,
            result: _placementResult(cefrLevel: 'B1'),
          ),
          resultResult: Result.success(_placementResult(cefrLevel: 'B2')),
        ),
      ),
      act: (bloc) async {
        bloc.add(const PlacementTestStarted());
        await bloc.stream.firstWhere(
          (state) => state.status == PlacementTestStatus.result,
        );
        bloc.add(const PlacementAnswerSubmitted());
      },
      expect: () => [
        _hasStatus(PlacementTestStatus.loading),
        _hasStatus(PlacementTestStatus.result),
      ],
      verify: (bloc) {
        expect(bloc.state.result?.cefrLevel, 'B1');
        expect(bloc.state.question?.sessionId, isNull);
        expect(bloc.state.question?.id, isNull);
        expect(_repository.startCalls, 1);
        expect(_repository.getPlacementResultCalls, 0);
        expect(_repository.completeCalls, 0);
        expect(_repository.submitCalls, 0);
        expect(_repository.pronunciationSubmitCalls, 0);
      },
    );

    blocTest<PlacementTestBloc, PlacementTestState>(
      'skip calls repository once and emits skip succeeded without result',
      build: () => _bloc(_FakePlacementRepository(startQuestion: _question())),
      act: (bloc) => bloc.add(const PlacementTestSkipped()),
      expect: () => <Matcher>[
        _hasStatus(PlacementTestStatus.loading),
        isA<PlacementTestState>()
            .having(
              (state) => state.status,
              'status',
              PlacementTestStatus.skipSucceeded,
            )
            .having((state) => state.result, 'result', isNull),
      ],
      verify: (_) {
        expect(_repository.skipCalls, 1);
      },
    );

    blocTest<PlacementTestBloc, PlacementTestState>(
      'skip success does not call getPlacementResult',
      build: () => _bloc(_FakePlacementRepository(startQuestion: _question())),
      act: (bloc) => bloc.add(const PlacementTestSkipped()),
      wait: const Duration(milliseconds: 10),
      verify: (_) {
        expect(_repository.skipCalls, 1);
        expect(_repository.getPlacementResultCalls, 0);
        expect(_repository.completeCalls, 0);
      },
    );

    test('rapid skip does not duplicate repository calls', () async {
      final repository = _FakePlacementRepository(
        startQuestion: _question(),
        skipCompleter: true,
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);

      bloc
        ..add(const PlacementTestSkipped())
        ..add(const PlacementTestSkipped());
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(repository.skipCalls, 1);
      repository.completeSkip();
      await expectLater(
        bloc.stream,
        emitsThrough(_hasStatus(PlacementTestStatus.skipSucceeded)),
      );
    });

    blocTest<PlacementTestBloc, PlacementTestState>(
      'skip failure keeps intro failure retryable',
      build: () => _bloc(
        _FakePlacementRepository(
          startQuestion: _question(),
          skipResult: const Result<void>.failure(
            AppFailure(code: AppErrorCode.server, message: 'Skip failed'),
          ),
        ),
      ),
      act: (bloc) => bloc.add(const PlacementTestSkipped()),
      expect: () => <Matcher>[
        _hasStatus(PlacementTestStatus.loading),
        isA<PlacementTestState>()
            .having(
              (state) => state.status,
              'status',
              PlacementTestStatus.failure,
            )
            .having(
              (state) => state.failedAction,
              'failed action',
              PlacementTestAction.skip,
            )
            .having(
              (state) => state.failure?.message,
              'failure message',
              'Skip failed',
            ),
      ],
      verify: (_) {
        expect(_repository.skipCalls, 1);
      },
    );

    blocTest<PlacementTestBloc, PlacementTestState>(
      'starts the backend placement test and emits the returned question',
      build: () => _bloc(_FakePlacementRepository(startQuestion: _question())),
      act: (bloc) => bloc.add(const PlacementTestStarted()),
      expect: () => <Matcher>[
        _hasStatus(PlacementTestStatus.loading),
        isA<PlacementTestState>()
            .having(
              (state) => state.status,
              'status',
              PlacementTestStatus.question,
            )
            .having((state) => state.question?.id, 'question id', 1),
      ],
    );

    test(
      'does not call the repository when submitting without an answer',
      () async {
        final repository = _FakePlacementRepository(startQuestion: _question());
        final bloc = _bloc(repository)..add(const PlacementTestStarted());
        addTearDown(bloc.close);
        await expectLater(
          bloc.stream,
          emitsThrough(_hasStatus(PlacementTestStatus.question)),
        );

        bloc.add(const PlacementAnswerSubmitted());
        await expectLater(
          bloc.stream,
          emits(
            isA<PlacementTestState>().having(
              (state) => state.answerRequiredVisible,
              'answer required',
              true,
            ),
          ),
        );

        expect(repository.submitCalls, 0);
      },
    );

    test(
      'does not submit a pronunciation question through the text answer endpoint without a recording',
      () async {
        final repository = _FakePlacementRepository(
          startQuestion: _question(
            type: PlacementQuestionType.pronunciation,
            rawType: 'PRONUNCIATION',
          ),
        );
        final bloc = _bloc(repository)..add(const PlacementTestStarted());
        addTearDown(bloc.close);
        await expectLater(
          bloc.stream,
          emitsThrough(_hasStatus(PlacementTestStatus.question)),
        );

        bloc.add(const PlacementAnswerSubmitted());
        await expectLater(
          bloc.stream,
          emits(
            isA<PlacementTestState>().having(
              (state) => state.answerRequiredVisible,
              'recording required',
              true,
            ),
          ),
        );

        expect(repository.submitCalls, 0);
      },
    );

    test(
      'submit failure keeps current question, selected answer, and retry action',
      () async {
        const failure = AppFailure(
          code: AppErrorCode.server,
          message: 'Submit failed',
        );
        final repository = _FakePlacementRepository(
          startQuestion: _question(),
          submitResult: const Result<PlacementQuestion>.failure(failure),
        );
        final bloc = _bloc(repository)..add(const PlacementTestStarted());
        addTearDown(bloc.close);
        await expectLater(
          bloc.stream,
          emitsThrough(_hasStatus(PlacementTestStatus.question)),
        );

        bloc
          ..add(const PlacementAnswerChanged('went'))
          ..add(const PlacementAnswerSubmitted());

        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<PlacementTestState>()
                .having(
                  (state) => state.status,
                  'status',
                  PlacementTestStatus.question,
                )
                .having((state) => state.question?.id, 'question id', 1)
                .having((state) => state.selectedAnswer, 'answer', 'went')
                .having((state) => state.failure, 'failure', failure)
                .having(
                  (state) => state.failedAction,
                  'failed action',
                  PlacementTestAction.submit,
                ),
          ),
        );
      },
    );

    test(
      'pronunciation submit failure keeps current question and recorded audio',
      () async {
        const failure = AppFailure(
          code: AppErrorCode.server,
          message: 'Pronunciation submit failed',
        );
        final repository = _FakePlacementRepository(
          startQuestion: _question(
            type: PlacementQuestionType.pronunciation,
            rawType: 'PRONUNCIATION',
            content: const PlacementQuestionContent(
              prompt: 'Say the word clearly.',
              passage: null,
              audioUrl: null,
              word: 'hello',
              wordIndex: 0,
              ipaTranscription: '/hÉ™ËˆloÊŠ/',
              instruction: 'Say the word clearly.',
              audioGuideUrl: null,
              explanation: null,
              raw: <String, dynamic>{},
            ),
            answers: const <PlacementAnswer>[],
          ),
          pronunciationSubmitResult: const Result<PlacementQuestion>.failure(
            failure,
          ),
        );
        final recordingRepository = _FakeRecordingRepository();
        final bloc = _bloc(repository, recordingRepository: recordingRepository)
          ..add(const PlacementTestStarted());
        addTearDown(bloc.close);
        await expectLater(
          bloc.stream,
          emitsThrough(_hasStatus(PlacementTestStatus.question)),
        );

        bloc.add(const PlacementRecordingStarted());
        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<PlacementTestState>().having(
              (state) => state.isRecording,
              'recording',
              true,
            ),
          ),
        );
        bloc.add(const PlacementRecordingStopped());
        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<PlacementTestState>().having(
              (state) => state.recordedAudio,
              'recorded audio',
              isNotNull,
            ),
          ),
        );

        bloc.add(const PlacementAnswerSubmitted());
        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<PlacementTestState>()
                .having(
                  (state) => state.status,
                  'status',
                  PlacementTestStatus.question,
                )
                .having((state) => state.question?.id, 'question id', 1)
                .having(
                  (state) => state.recordedAudio,
                  'recorded audio',
                  isNotNull,
                )
                .having((state) => state.failure, 'failure', failure)
                .having(
                  (state) => state.failedAction,
                  'failed action',
                  PlacementTestAction.submit,
                ),
          ),
        );
        expect(recordingRepository.deletedPaths, isEmpty);
      },
    );

    test(
      'accepted submission uses its embedded result without another request',
      () async {
        final repository = _FakePlacementRepository(
          startQuestion: _question(),
          submitQuestion: _question(
            isCompleted: true,
            result: _placementResult(cefrLevel: 'B1'),
          ),
          resultResult: Result<PlacementResult>.success(
            _placementResult(cefrLevel: 'C1'),
          ),
        );
        final bloc = _bloc(repository)..add(const PlacementTestStarted());
        addTearDown(bloc.close);
        await expectLater(
          bloc.stream,
          emitsThrough(_hasStatus(PlacementTestStatus.question)),
        );

        bloc
          ..add(const PlacementAnswerChanged('went'))
          ..add(const PlacementAnswerSubmitted());
        await expectLater(
          bloc.stream,
          emitsThrough(_hasStatus(PlacementTestStatus.result)),
        );

        expect(repository.completeCalls, 0);
        expect(repository.getPlacementResultCalls, 0);
        expect(bloc.state.result?.cefrLevel, 'B1');
      },
    );

    blocTest<PlacementTestBloc, PlacementTestState>(
      'submits selected answer and uses the returned next question',
      setUp: () {
        _repository = _FakePlacementRepository(
          startQuestion: _question(),
          submitQuestion: _question(id: 2, index: 2),
        );
      },
      build: () => _bloc(_repository),
      act: (bloc) {
        bloc
          ..add(const PlacementTestStarted())
          ..add(const PlacementAnswerChanged('went'))
          ..add(const PlacementAnswerSubmitted());
      },
      wait: const Duration(milliseconds: 10),
      expect: () => <Matcher>[
        _hasStatus(PlacementTestStatus.loading),
        _hasStatus(PlacementTestStatus.question),
        isA<PlacementTestState>()
            .having(
              (state) => state.status,
              'status',
              PlacementTestStatus.question,
            )
            .having((state) => state.selectedAnswer, 'answer', 'went'),
        _hasStatus(PlacementTestStatus.submitting),
        isA<PlacementTestState>()
            .having(
              (state) => state.status,
              'status',
              PlacementTestStatus.question,
            )
            .having((state) => state.question?.id, 'question id', 2)
            .having((state) => state.selectedAnswer, 'answer', isNull),
      ],
      verify: (bloc) {
        expect(_repository.submitCalls, 1);
        expect(_repository.nextQuestionCalls, 0);
      },
    );

    blocTest<PlacementTestBloc, PlacementTestState>(
      'uses submitted placement result without local scoring or result GET',
      build: () => _bloc(
        _FakePlacementRepository(
          startQuestion: _question(),
          submitQuestion: _question(
            isCompleted: true,
            result: _placementResult(cefrLevel: 'B1', correctAnswers: 8),
          ),
          resultResult: Result<PlacementResult>.success(
            _placementResult(cefrLevel: 'C1', correctAnswers: 10),
          ),
        ),
      ),
      act: (bloc) {
        bloc
          ..add(const PlacementTestStarted())
          ..add(const PlacementAnswerChanged('went'))
          ..add(const PlacementAnswerSubmitted());
      },
      wait: const Duration(milliseconds: 10),
      expect: () => <Matcher>[
        _hasStatus(PlacementTestStatus.loading),
        _hasStatus(PlacementTestStatus.question),
        isA<PlacementTestState>()
            .having(
              (state) => state.status,
              'status',
              PlacementTestStatus.question,
            )
            .having((state) => state.selectedAnswer, 'answer', 'went'),
        _hasStatus(PlacementTestStatus.submitting),
        isA<PlacementTestState>()
            .having(
              (state) => state.status,
              'status',
              PlacementTestStatus.result,
            )
            .having((state) => state.result?.cefrLevel, 'cefr', 'B1')
            .having((state) => state.result?.correctAnswers, 'correct', 8),
      ],
      verify: (_) {
        expect(_repository.completeCalls, 0);
        expect(_repository.getPlacementResultCalls, 0);
      },
    );

    test(
      'submit failure keeps current question and selected answer visible',
      () async {
        const failure = AppFailure(
          code: AppErrorCode.server,
          message: 'Submit failed',
        );
        final repository = _FakePlacementRepository(
          startQuestion: _question(),
          submitResult: const Result<PlacementQuestion>.failure(failure),
        );
        final bloc = _bloc(repository)..add(const PlacementTestStarted());
        addTearDown(bloc.close);
        await expectLater(
          bloc.stream,
          emitsThrough(_hasStatus(PlacementTestStatus.question)),
        );

        bloc
          ..add(const PlacementAnswerChanged('went'))
          ..add(const PlacementAnswerSubmitted());
        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<PlacementTestState>()
                .having(
                  (state) => state.status,
                  'status',
                  PlacementTestStatus.question,
                )
                .having((state) => state.question?.id, 'question id', 1)
                .having((state) => state.selectedAnswer, 'answer', 'went')
                .having((state) => state.failure, 'failure', failure)
                .having(
                  (state) => state.failedAction,
                  'failed action',
                  PlacementTestAction.submit,
                ),
          ),
        );
      },
    );

    test('ignores duplicate submit while a submit is in flight', () async {
      final repository = _FakePlacementRepository(
        startQuestion: _question(),
        submitQuestion: _question(id: 2, index: 2),
        submitCompleter: true,
      );
      final bloc = _bloc(repository)..add(const PlacementTestStarted());
      addTearDown(bloc.close);
      await expectLater(
        bloc.stream,
        emitsThrough(_hasStatus(PlacementTestStatus.question)),
      );

      bloc
        ..add(const PlacementAnswerChanged('went'))
        ..add(const PlacementAnswerSubmitted())
        ..add(const PlacementAnswerSubmitted());
      await expectLater(
        bloc.stream,
        emitsThrough(_hasStatus(PlacementTestStatus.submitting)),
      );

      expect(repository.submitCalls, 1);
      repository.completeSubmit();
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<PlacementTestState>().having(
            (state) => state.question?.id,
            'question id',
            2,
          ),
        ),
      );
    });

    test(
      'records and submits pronunciation audio through the backend path',
      () async {
        final repository = _FakePlacementRepository(
          startQuestion: _question(
            type: PlacementQuestionType.pronunciation,
            rawType: 'PRONUNCIATION',
            content: const PlacementQuestionContent(
              prompt: 'Say the word clearly.',
              passage: null,
              audioUrl: null,
              word: 'hello',
              wordIndex: 0,
              ipaTranscription: '/həˈloʊ/',
              instruction: 'Say the word clearly.',
              audioGuideUrl: null,
              explanation: null,
              raw: <String, dynamic>{},
            ),
            answers: const <PlacementAnswer>[],
          ),
          submitQuestion: _question(id: 2, index: 2),
        );
        final recordingRepository = _FakeRecordingRepository();
        final bloc = _bloc(repository, recordingRepository: recordingRepository)
          ..add(const PlacementTestStarted());
        addTearDown(bloc.close);
        await expectLater(
          bloc.stream,
          emitsThrough(_hasStatus(PlacementTestStatus.question)),
        );

        bloc.add(const PlacementRecordingStarted());
        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<PlacementTestState>().having(
              (state) => state.isRecording,
              'recording',
              true,
            ),
          ),
        );

        bloc.add(const PlacementRecordingStopped());
        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<PlacementTestState>().having(
              (state) => state.recordedAudio,
              'recorded audio',
              isNotNull,
            ),
          ),
        );

        bloc.add(const PlacementAnswerSubmitted());
        await expectLater(
          bloc.stream,
          emitsThrough(
            isA<PlacementTestState>().having(
              (state) => state.question?.id,
              'next question id',
              2,
            ),
          ),
        );

        expect(repository.submitCalls, 0);
        expect(repository.pronunciationSubmitCalls, 1);
        expect(recordingRepository.deletedPaths, <String>[
          '/tmp/placement.wav',
        ]);
      },
    );

    test('submits pronunciation by identity without word metadata', () async {
      final repository = _FakePlacementRepository(
        startQuestion: _question(
          type: PlacementQuestionType.pronunciation,
          rawType: 'PRONUNCIATION',
          content: const PlacementQuestionContent(
            prompt: 'Say the word clearly.',
            passage: null,
            audioUrl: null,
            word: 'ubiquitous',
            ipaTranscription: null,
            instruction: 'Say the word clearly.',
            audioGuideUrl: null,
            explanation: null,
            raw: <String, dynamic>{'word': 'ubiquitous'},
          ),
          answers: const <PlacementAnswer>[],
        ),
        submitQuestion: _question(id: 2, index: 2),
      );
      final recordingRepository = _FakeRecordingRepository();
      final bloc = _bloc(repository, recordingRepository: recordingRepository)
        ..add(const PlacementTestStarted());
      addTearDown(bloc.close);
      await expectLater(
        bloc.stream,
        emitsThrough(_hasStatus(PlacementTestStatus.question)),
      );

      bloc.add(const PlacementRecordingStarted());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<PlacementTestState>().having(
            (state) => state.isRecording,
            'recording',
            true,
          ),
        ),
      );
      bloc.add(const PlacementRecordingStopped());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<PlacementTestState>().having(
            (state) => state.recordedAudio,
            'recorded audio',
            isNotNull,
          ),
        ),
      );

      bloc.add(const PlacementAnswerSubmitted());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<PlacementTestState>().having(
            (state) => state.question?.id,
            'next question id',
            2,
          ),
        ),
      );

      expect(repository.pronunciationSubmitCalls, 1);
    });
  });

  group('Placement submission idempotency', () {
    const failure = AppFailure(
      code: AppErrorCode.timeout,
      message: 'Submission timed out',
    );

    test(
      'text retry retains UUID v4 and the entire original payload',
      () async {
        final repository = _FakePlacementRepository(
          startQuestion: _question(),
          submitResult: const Result<PlacementQuestion>.failure(failure),
        );
        final bloc = _bloc(repository);
        addTearDown(bloc.close);
        await _startQuestion(bloc);
        await _selectAnswer(bloc, 'went');
        await _dispatch(
          bloc,
          const PlacementAnswerSubmitted(),
          (state) => state.failure == failure,
        );
        final first = repository.answerSubmissions.single;
        expect(first.submissionId, _uuidV4);
        expect(first.questionId, 1);
        expect(first.answer, 'went');
        expect(first.timeSpentMs, isNonNegative);

        // Equivalent UI text is still the same attempt.
        await _selectAnswer(bloc, ' went ');
        await _dispatch(
          bloc,
          const PlacementTestRetried(),
          (state) => state.failure == failure,
        );
        expect(repository.answerSubmissions, hasLength(2));
        expect(repository.answerSubmissions.last, same(first));
      },
    );

    test('changing the answer creates a fresh UUID', () async {
      final repository = _FakePlacementRepository(
        startQuestion: _question(),
        submitResult: const Result<PlacementQuestion>.failure(failure),
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);
      await _startQuestion(bloc);
      await _selectAnswer(bloc, 'went');
      await _dispatch(
        bloc,
        const PlacementAnswerSubmitted(),
        (state) => state.failure == failure,
      );
      final first = repository.answerSubmissions.single;
      await _selectAnswer(bloc, 'goed');
      await _dispatch(
        bloc,
        const PlacementAnswerSubmitted(),
        (state) => state.failure == failure,
      );
      final second = repository.answerSubmissions.last;
      expect(second.submissionId, _uuidV4);
      expect(second.submissionId, isNot(first.submissionId));
      expect(second.answer, 'goed');
    });

    test(
      'next question receives a new UUID even with the same answer',
      () async {
        final repository = _FakePlacementRepository(startQuestion: _question());
        final bloc = _bloc(repository);
        addTearDown(bloc.close);
        await _startQuestion(bloc);
        await _selectAnswer(bloc, 'went');
        await _dispatch(
          bloc,
          const PlacementAnswerSubmitted(),
          (state) => state.question?.id == 2,
        );
        await _selectAnswer(bloc, 'went');
        await _dispatch(
          bloc,
          const PlacementAnswerSubmitted(),
          (state) => state.status == PlacementTestStatus.question,
        );
        final first = repository.answerSubmissions.first;
        final second = repository.answerSubmissions.last;
        expect(repository.answerSubmissions, hasLength(2));
        expect(first.submissionId, _uuidV4);
        expect(second.submissionId, _uuidV4);
        expect(second.submissionId, isNot(first.submissionId));
        expect(second.questionId, 2);
      },
    );

    test(
      'recording retry retains UUID; recording again creates a new one',
      () async {
        final recording = _FakeRecordingRepository();
        final repository = _FakePlacementRepository(
          startQuestion: _pronunciationQuestion(),
          pronunciationSubmitResult: const Result<PlacementQuestion>.failure(
            failure,
          ),
        );
        final bloc = _bloc(repository, recordingRepository: recording);
        addTearDown(bloc.close);
        await _startQuestion(bloc);
        await _recordAnswer(bloc);
        await _dispatch(
          bloc,
          const PlacementAnswerSubmitted(),
          (state) => state.failure == failure,
        );
        final first = repository.pronunciationSubmissions.single;
        expect(first.submissionId, _uuidV4);
        await _dispatch(
          bloc,
          const PlacementTestRetried(),
          (state) => state.failure == failure,
        );
        expect(repository.pronunciationSubmissions, hasLength(2));
        expect(repository.pronunciationSubmissions.last, same(first));
        expect(recording.deletedPaths, isEmpty);

        // The recorder may reuse a file path; a new recording is a new attempt.
        await _recordAnswer(bloc);
        await _dispatch(
          bloc,
          const PlacementAnswerSubmitted(),
          (state) => state.failure == failure,
        );
        final fresh = repository.pronunciationSubmissions.last;
        expect(repository.pronunciationSubmissions, hasLength(3));
        expect(fresh.audio.filePath, first.audio.filePath);
        expect(fresh.submissionId, _uuidV4);
        expect(fresh.submissionId, isNot(first.submissionId));
      },
    );

    for (final pronunciation in [false, true]) {
      test(
        'double submit has one in-flight request (audio=$pronunciation)',
        () async {
          final repository = _FakePlacementRepository(
            startQuestion: pronunciation
                ? _pronunciationQuestion()
                : _question(),
            submitCompleter: true,
          );
          final bloc = _bloc(repository);
          addTearDown(bloc.close);
          await _startQuestion(bloc);
          if (pronunciation) {
            await _recordAnswer(bloc);
          } else {
            await _selectAnswer(bloc, 'went');
          }
          final submitting = bloc.stream.firstWhere((state) => state.isBusy);
          bloc
            ..add(const PlacementAnswerSubmitted())
            ..add(const PlacementAnswerSubmitted());
          await submitting;
          expect(
            repository.submitCalls + repository.pronunciationSubmitCalls,
            1,
          );
          final next = bloc.stream.firstWhere(
            (state) => state.question?.id == 2,
          );
          repository.completeSubmit();
          await next;
          expect(
            repository.submitCalls + repository.pronunciationSubmitCalls,
            1,
          );
        },
      );
    }
  });
}

final _uuidV4 = matches(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

Future<void> _dispatch(
  PlacementTestBloc bloc,
  PlacementTestEvent event,
  bool Function(PlacementTestState) ready,
) async {
  final next = bloc.stream.firstWhere(ready);
  bloc.add(event);
  await next;
}

Future<void> _startQuestion(PlacementTestBloc bloc) => _dispatch(
  bloc,
  const PlacementTestStarted(),
  (state) => state.status == PlacementTestStatus.question,
);

Future<void> _selectAnswer(PlacementTestBloc bloc, String answer) => _dispatch(
  bloc,
  PlacementAnswerChanged(answer),
  (state) => state.selectedAnswer == answer,
);

Future<void> _recordAnswer(PlacementTestBloc bloc) async {
  await _dispatch(
    bloc,
    const PlacementRecordingStarted(),
    (state) => state.isRecording && !state.isRecordingTransition,
  );
  await _dispatch(
    bloc,
    const PlacementRecordingStopped(),
    (state) => state.recordedAudio != null && !state.isRecordingTransition,
  );
}

late _FakePlacementRepository _repository;

PlacementTestBloc _bloc(
  _FakePlacementRepository repository, {
  _FakeRecordingRepository? recordingRepository,
}) {
  _repository = repository;
  return PlacementTestBloc(
    repository: repository,
    recordingRepository: recordingRepository ?? _FakeRecordingRepository(),
  );
}

Matcher _hasStatus(PlacementTestStatus status) {
  return isA<PlacementTestState>().having(
    (state) => state.status,
    'status',
    status,
  );
}

final class _FakePlacementRepository implements PlacementTestRepository {
  _FakePlacementRepository({
    required PlacementQuestion startQuestion,
    PlacementQuestion? submitQuestion,
    Result<PlacementQuestion>? submitResult,
    Result<PlacementQuestion>? pronunciationSubmitResult,
    Result<void>? skipResult,
    Result<void>? completePlacementResult,
    List<Result<void>>? completePlacementResults,
    Result<PlacementResult>? resultResult,
    this.submitResults,
    this.startResult,
    bool skipCompleter = false,
    bool submitCompleter = false,
  }) : _startQuestion = startQuestion,
       _submitQuestion = submitQuestion ?? _question(id: 2, index: 2),
       _submitResult = submitResult,
       _pronunciationSubmitResult = pronunciationSubmitResult,
       _skipResult = skipResult,
       _completePlacementResult = completePlacementResult,
       _completePlacementResults = completePlacementResults,
       _resultResult = resultResult,
       _skipCompleter = skipCompleter ? Completer<Result<void>>() : null,
       _submitCompleter = submitCompleter
           ? Completer<Result<PlacementQuestion>>()
           : null;

  final Result<PlacementQuestion>? startResult;
  final PlacementQuestion _startQuestion;
  final PlacementQuestion _submitQuestion;
  final Result<PlacementQuestion>? _submitResult;
  final Result<PlacementQuestion>? _pronunciationSubmitResult;
  final Result<void>? _skipResult;
  final Result<void>? _completePlacementResult;
  final List<Result<void>>? _completePlacementResults;
  final Result<PlacementResult>? _resultResult;
  final List<Result<PlacementResult>>? resultResults = null;
  final List<Result<PlacementQuestion>>? submitResults;
  final Completer<Result<void>>? _skipCompleter;
  final Completer<Result<PlacementQuestion>>? _submitCompleter;
  int skipCalls = 0;
  int startCalls = 0;
  int submitCalls = 0;
  int pronunciationSubmitCalls = 0;
  int nextQuestionCalls = 0;
  int completeCalls = 0;
  int getPlacementResultCalls = 0;
  PlacementPronunciationSubmission? lastPronunciationSubmission;
  final answerSubmissions = <PlacementAnswerSubmission>[];
  final pronunciationSubmissions = <PlacementPronunciationSubmission>[];

  void completeSkip() {
    _skipCompleter?.complete(const Result<void>.success(null));
  }

  void completeSubmit() {
    _submitCompleter?.complete(
      Result<PlacementQuestion>.success(_submitQuestion),
    );
  }

  @override
  Future<Result<void>> completePlacementTest(int sessionId) async {
    completeCalls += 1;
    final results = _completePlacementResults;
    if (results != null && results.isNotEmpty) {
      return results.removeAt(0);
    }
    return _completePlacementResult ?? const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementResult>> getPlacementResult() async {
    getPlacementResultCalls += 1;
    final results = resultResults;
    if (results != null && results.isNotEmpty) return results.removeAt(0);
    return _resultResult ?? Result<PlacementResult>.success(_placementResult());
  }

  @override
  Future<Result<void>> skipPlacementTest() {
    skipCalls += 1;
    final completer = _skipCompleter;
    if (completer != null) {
      return completer.future;
    }
    return Future<Result<void>>.value(
      _skipResult ?? const Result<void>.success(null),
    );
  }

  @override
  Future<Result<PlacementQuestion>> startPlacementTest() async {
    startCalls++;
    return startResult ?? Result<PlacementQuestion>.success(_startQuestion);
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  ) {
    submitCalls++;
    answerSubmissions.add(submission);
    if (submitResults case final results? when results.isNotEmpty) {
      return Future.value(results.removeAt(0));
    }
    final completer = _submitCompleter;
    if (completer != null) {
      return completer.future;
    }
    if (_submitResult != null) {
      return Future<Result<PlacementQuestion>>.value(_submitResult);
    }
    return Future<Result<PlacementQuestion>>.value(
      Result<PlacementQuestion>.success(_submitQuestion),
    );
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  ) async {
    pronunciationSubmitCalls++;
    pronunciationSubmissions.add(submission);
    lastPronunciationSubmission = submission;
    if (submitResults case final results? when results.isNotEmpty) {
      return results.removeAt(0);
    }
    if (_submitCompleter != null) return _submitCompleter.future;
    return _pronunciationSubmitResult ??
        Result<PlacementQuestion>.success(_submitQuestion);
  }
}

PlacementQuestion _question({
  int? sessionId = 91,
  int? id = 1,
  int index = 1,
  bool isCompleted = false,
  PlacementResult? result,
  PlacementQuestionType type = PlacementQuestionType.multipleChoice,
  String rawType = 'MULTIPLE_CHOICE',
  PlacementQuestionContent? content,
  List<PlacementAnswer>? answers,
  bool? correct,
}) {
  return PlacementQuestion(
    sessionId: sessionId,
    id: id,
    type: type,
    rawType: rawType,
    cefrLevel: 'A2',
    skill: 'GRAMMAR',
    timeoutSeconds: 30,
    content:
        content ??
        const PlacementQuestionContent(
          prompt: 'What is the past tense of go?',
          passage: null,
          audioUrl: null,
          word: null,
          ipaTranscription: null,
          instruction: null,
          audioGuideUrl: null,
          explanation: null,
          raw: <String, dynamic>{},
        ),
    answers:
        answers ??
        const <PlacementAnswer>[
          PlacementAnswer(id: '0', label: 'A', value: 'went'),
          PlacementAnswer(id: '1', label: 'B', value: 'goed'),
        ],
    progress: PlacementProgress(current: index, total: 20),
    previousAnswerCorrect: correct,
    previousExplanation: null,
    isCompleted: isCompleted,
    result: result,
  );
}

PlacementQuestion _pronunciationQuestion({bool isCompleted = false}) {
  return _question(
    isCompleted: isCompleted,
    type: PlacementQuestionType.pronunciation,
    rawType: 'PRONUNCIATION',
    content: const PlacementQuestionContent(
      prompt: 'Say the word clearly.',
      passage: null,
      audioUrl: null,
      word: 'hello',
      wordIndex: 0,
      ipaTranscription: '/hello/',
      instruction: 'Say the word clearly.',
      audioGuideUrl: null,
      explanation: null,
      raw: <String, dynamic>{},
    ),
    answers: const <PlacementAnswer>[],
  );
}

final class _FakeRecordingRepository implements AudioRecordingRepository {
  int startCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;
  final List<String> deletedPaths = <String>[];

  @override
  Stream<double> get amplitude => const Stream<double>.empty();

  @override
  Stream<Duration> get recordingDuration => const Stream<Duration>.empty();

  @override
  Future<Result<void>> cancelRecording() async {
    cancelCalls++;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    deletedPaths.add(filePath);
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> startRecording() async {
    startCalls++;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<RecordedAudio>> stopRecording() async {
    stopCalls++;
    return Result<RecordedAudio>.success(
      RecordedAudio(
        filePath: '/tmp/placement.wav',
        duration: const Duration(seconds: 2),
        format: AudioFormat.standard(),
      ),
    );
  }
}

PlacementResult _placementResult({
  String cefrLevel = 'A2',
  int correctAnswers = 1,
}) {
  return PlacementResult(
    cefrLevel: cefrLevel,
    totalQuestions: 20,
    correctAnswers: correctAnswers,
    vocabScore: 2,
    grammarScore: 3,
    readingScore: 2,
    listeningScore: 1,
    pronunciationScore: 0,
    radarChartData: const <String, int>{},
    message: 'Nice work',
    cefrDescription: 'Elementary',
    strengths: const <String>['Grammar'],
    weaknesses: const <String>['Listening'],
    roadmapGenerated: true,
    suggestedModules: const <String>['Listening basics'],
    diagnosticTips: const <String>['Practice listening daily'],
  );
}
