import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/placement_test/presentation/bloc/placement_test_bloc.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';

void main() {
  group('PlacementTestBloc', () {
    blocTest<PlacementTestBloc, PlacementTestState>(
      'completed start without IDs reads canonical result and never submits',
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
        expect(bloc.state.result?.cefrLevel, 'B2');
        expect(bloc.state.question?.sessionId, isNull);
        expect(bloc.state.question?.id, isNull);
        expect(_repository.startCalls, 1);
        expect(_repository.getPlacementResultCalls, 1);
        expect(_repository.completeCalls, 0);
        expect(_repository.submitCalls, 0);
        expect(_repository.pronunciationSubmitCalls, 0);
      },
    );

    blocTest<PlacementTestBloc, PlacementTestState>(
      'completed start without IDs retries only result GET after failure',
      build: () => _bloc(
        _FakePlacementRepository(
          startQuestion: _question(
            sessionId: null,
            id: null,
            isCompleted: true,
            result: _placementResult(),
          ),
          resultResults: [
            const Result.failure(
              AppFailure(
                code: AppErrorCode.networkUnavailable,
                message: 'fixture',
              ),
            ),
            Result.success(_placementResult(cefrLevel: 'B2')),
          ],
        ),
      ),
      act: (bloc) async {
        bloc.add(const PlacementTestStarted());
        await bloc.stream.firstWhere(
          (state) => state.failedAction == PlacementTestAction.result,
        );
        bloc
          ..add(const PlacementAnswerSubmitted())
          ..add(const PlacementTestRetried());
      },
      expect: () => [
        _hasStatus(PlacementTestStatus.loading),
        isA<PlacementTestState>().having(
          (state) => state.failedAction,
          'retry target',
          PlacementTestAction.result,
        ),
        _hasStatus(PlacementTestStatus.result),
      ],
      verify: (_) {
        expect(_repository.startCalls, 1);
        expect(_repository.getPlacementResultCalls, 2);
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
      'final completion failure keeps current question, answer, and retry action',
      () async {
        const failure = AppFailure(
          code: AppErrorCode.server,
          message: 'Completion failed',
        );
        final repository = _FakePlacementRepository(
          startQuestion: _question(),
          submitQuestion: _question(isCompleted: true),
          completePlacementResult: const Result<void>.failure(failure),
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
                  PlacementTestAction.complete,
                ),
          ),
        );
      },
    );

    test('completed answer fetches dedicated placement result', () async {
      final repository = _FakePlacementRepository(
        startQuestion: _question(),
        submitQuestion: _question(isCompleted: true),
        completePlacementResult: const Result<void>.success(null),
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

      expect(repository.completeCalls, 1);
      expect(repository.getPlacementResultCalls, 1);
      expect(bloc.state.result?.cefrLevel, 'C1');
    });

    test(
      'embedded completion result is not used as local final result when GET result succeeds',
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
        expect(repository.getPlacementResultCalls, 1);
        expect(bloc.state.result?.cefrLevel, 'C1');
      },
    );

    test(
      'retrying a final completion failure does not resubmit the answer',
      () async {
        const failure = AppFailure(
          code: AppErrorCode.server,
          message: 'Completion failed',
        );
        final repository = _FakePlacementRepository(
          startQuestion: _question(),
          submitQuestion: _question(isCompleted: true),
          completePlacementResults: <Result<void>>[
            const Result<void>.failure(failure),
            const Result<void>.success(null),
          ],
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
            isA<PlacementTestState>().having(
              (state) => state.failure,
              'completion failure',
              failure,
            ),
          ),
        );

        bloc.add(const PlacementTestRetried());
        await Future<void>.delayed(const Duration(milliseconds: 10));

        expect(bloc.state.status, PlacementTestStatus.result);
        expect(repository.submitCalls, 1);
        expect(repository.completeCalls, 2);
      },
    );

    test(
      'final pronunciation completion failure preserves recording for retry',
      () async {
        const failure = AppFailure(
          code: AppErrorCode.server,
          message: 'Completion failed',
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
          submitQuestion: _question(
            isCompleted: true,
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
          completePlacementResult: const Result<void>.failure(failure),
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
          emitsThrough(_hasStatus(PlacementTestStatus.question)),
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
                  PlacementTestAction.complete,
                ),
          ),
        );
        expect(recordingRepository.deletedPaths, isEmpty);
      },
    );

    test(
      'retrying a final pronunciation completion failure does not re-upload audio',
      () async {
        const failure = AppFailure(
          code: AppErrorCode.server,
          message: 'Completion failed',
        );
        final repository = _FakePlacementRepository(
          startQuestion: _pronunciationQuestion(),
          submitQuestion: _pronunciationQuestion(isCompleted: true),
          completePlacementResults: <Result<void>>[
            const Result<void>.failure(failure),
            const Result<void>.success(null),
          ],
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
              (state) => state.failure,
              'completion failure',
              failure,
            ),
          ),
        );

        bloc.add(const PlacementTestRetried());
        await Future<void>.delayed(const Duration(milliseconds: 10));

        expect(bloc.state.status, PlacementTestStatus.result);
        expect(repository.pronunciationSubmitCalls, 1);
        expect(repository.completeCalls, 2);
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
      'loads result endpoint data for backend completed question without local scoring',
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
            .having((state) => state.result?.cefrLevel, 'cefr', 'C1')
            .having((state) => state.result?.correctAnswers, 'correct', 10),
      ],
      verify: (_) {
        expect(_repository.completeCalls, 0);
        expect(_repository.getPlacementResultCalls, 1);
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
        expect(repository.lastPronunciationSubmission?.word, 'hello');
        expect(repository.lastPronunciationSubmission?.wordIndex, 0);
        expect(recordingRepository.deletedPaths, <String>[
          '/tmp/placement.wav',
        ]);
      },
    );

    test(
      'uses zero word index when backend pronunciation prompt omits it',
      () async {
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
        expect(repository.lastPronunciationSubmission?.word, 'ubiquitous');
        expect(repository.lastPronunciationSubmission?.wordIndex, 0);
      },
    );
  });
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
    this.resultResults,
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

  final PlacementQuestion _startQuestion;
  final PlacementQuestion _submitQuestion;
  final Result<PlacementQuestion>? _submitResult;
  final Result<PlacementQuestion>? _pronunciationSubmitResult;
  final Result<void>? _skipResult;
  final Result<void>? _completePlacementResult;
  final List<Result<void>>? _completePlacementResults;
  final Result<PlacementResult>? _resultResult;
  final List<Result<PlacementResult>>? resultResults;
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
    return Result<PlacementQuestion>.success(_startQuestion);
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  ) {
    submitCalls++;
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
    lastPronunciationSubmission = submission;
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
    progress: PlacementProgress(current: index, total: 12),
    previousAnswerCorrect: null,
    previousCorrectAnswer: null,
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
    totalQuestions: 12,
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
