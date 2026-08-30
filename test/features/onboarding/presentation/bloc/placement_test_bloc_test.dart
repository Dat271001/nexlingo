import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/onboarding/presentation/bloc/placement_test_bloc.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';

void main() {
  group('PlacementTestBloc', () {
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
          completePlacementResult: const Result<PlacementResult>.failure(
            failure,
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
          completePlacementResults: <Result<PlacementResult>>[
            const Result<PlacementResult>.failure(failure),
            Result<PlacementResult>.success(_placementResult()),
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
          completePlacementResult: const Result<PlacementResult>.failure(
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
          completePlacementResults: <Result<PlacementResult>>[
            const Result<PlacementResult>.failure(failure),
            Result<PlacementResult>.success(_placementResult()),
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
      'maps backend completed question to placement result without local scoring',
      build: () => _bloc(
        _FakePlacementRepository(
          startQuestion: _question(),
          submitQuestion: _question(
            isCompleted: true,
            result: _placementResult(cefrLevel: 'B1', correctAnswers: 8),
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
  });
}

late _FakePlacementRepository _repository;

PlacementTestBloc _bloc(
  _FakePlacementRepository repository, {
  _FakeRecordingRepository? recordingRepository,
}) {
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

final class _FakePlacementRepository implements OnboardingRepository {
  _FakePlacementRepository({
    required PlacementQuestion startQuestion,
    PlacementQuestion? submitQuestion,
    Result<PlacementQuestion>? submitResult,
    Result<PlacementQuestion>? pronunciationSubmitResult,
    Result<PlacementResult>? completePlacementResult,
    List<Result<PlacementResult>>? completePlacementResults,
    bool submitCompleter = false,
  }) : _startQuestion = startQuestion,
       _submitQuestion = submitQuestion ?? _question(id: 2, index: 2),
       _submitResult = submitResult,
       _pronunciationSubmitResult = pronunciationSubmitResult,
       _completePlacementResult = completePlacementResult,
       _completePlacementResults = completePlacementResults,
       _submitCompleter = submitCompleter
           ? Completer<Result<PlacementQuestion>>()
           : null;

  final PlacementQuestion _startQuestion;
  final PlacementQuestion _submitQuestion;
  final Result<PlacementQuestion>? _submitResult;
  final Result<PlacementQuestion>? _pronunciationSubmitResult;
  final Result<PlacementResult>? _completePlacementResult;
  final List<Result<PlacementResult>>? _completePlacementResults;
  final Completer<Result<PlacementQuestion>>? _submitCompleter;
  int submitCalls = 0;
  int pronunciationSubmitCalls = 0;
  int nextQuestionCalls = 0;
  int completeCalls = 0;
  PlacementPronunciationSubmission? lastPronunciationSubmission;

  void completeSubmit() {
    _submitCompleter?.complete(
      Result<PlacementQuestion>.success(_submitQuestion),
    );
  }

  @override
  Future<Result<void>> completeOnboarding() async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementResult>> completePlacementTest(int sessionId) async {
    completeCalls += 1;
    final results = _completePlacementResults;
    if (results != null && results.isNotEmpty) {
      return results.removeAt(0);
    }
    return _completePlacementResult ??
        Result<PlacementResult>.success(_placementResult());
  }

  @override
  Future<Result<PlacementQuestion>> getNextQuestion(int sessionId) async {
    nextQuestionCalls++;
    return Result<PlacementQuestion>.success(_startQuestion);
  }

  @override
  Future<Result<PlacementResult>> getPlacementResult() async {
    return Result<PlacementResult>.success(_placementResult());
  }

  @override
  Future<Result<OnboardingStatus>> getStatus() async {
    return Result<OnboardingStatus>.success(
      OnboardingStatus(
        goalSurveyCompleted: false,
        placementTestCompleted: false,
        settingsCompleted: false,
        onboardingCompleted: false,
        nextStep: OnboardingStep.fromRaw('PLACEMENT_TEST'),
        stepNumber: 1,
        totalSteps: 3,
        userName: null,
        placementCefrLevel: null,
        dailyGoalXp: null,
        roadmapGenerated: false,
      ),
    );
  }

  @override
  Future<bool> isOnboardingCompleted() async => false;

  @override
  Future<void> resetOnboardingCompleted() async {}

  @override
  Future<Result<void>> saveSettings(
    OnboardingSettingsSubmission submission,
  ) async {
    return const Result<void>.success(null);
  }

  @override
  Future<void> setOnboardingCompleted() async {}

  @override
  Future<Result<PlacementQuestion>> startPlacementTest() async {
    return Result<PlacementQuestion>.success(_startQuestion);
  }

  @override
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission) async {
    return const Result<void>.success(null);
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
  int id = 1,
  int index = 1,
  bool isCompleted = false,
  PlacementResult? result,
  PlacementQuestionType type = PlacementQuestionType.multipleChoice,
  String rawType = 'MULTIPLE_CHOICE',
  PlacementQuestionContent? content,
  List<PlacementAnswer>? answers,
}) {
  return PlacementQuestion(
    sessionId: 91,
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
