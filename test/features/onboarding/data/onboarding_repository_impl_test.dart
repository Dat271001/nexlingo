import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_api_envelopes.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_repository_impl.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

void main() {
  group('OnboardingRepositoryImpl', () {
    test('start maps completed result without fabricated identities', () async {
      final json =
          Map<String, dynamic>.from(
              _completedSessionEnvelopeJson()['data']! as Map,
            )
            ..['sessionId'] = null
            ..['submittedQuestionId'] = null;
      final repository = OnboardingRepositoryImpl(
        remoteDataSource: _FakeOnboardingRemoteDataSource(
          startQuestion: PlacementQuestionResponseDto.fromJson(json),
        ),
      );

      final result = await repository.startPlacementTest();

      expect(result, isA<Success<PlacementQuestion>>());
      expect(result.dataOrNull!.isCompleted, isTrue);
      expect(result.dataOrNull!.sessionId, isNull);
      expect(result.dataOrNull!.id, isNull);
      expect(result.dataOrNull!.result?.cefrLevel, 'A1');
    });

    for (final field in ['sessionId', 'questionId']) {
      for (final value in <int?>[null, 0, -1]) {
        test('active start rejects $field=$value', () async {
          final json = _questionDto().toJson()..[field] = value;
          final repository = OnboardingRepositoryImpl(
            remoteDataSource: _FakeOnboardingRemoteDataSource(
              startQuestion: PlacementQuestionResponseDto.fromJson(json),
            ),
          );

          final result = await repository.startPlacementTest();

          expect(result, isA<Failure<PlacementQuestion>>());
          expect(result.failureOrNull?.code, AppErrorCode.parsing);
        });
      }
    }

    test('maps backend multiple-choice content into domain answers', () async {
      final repository = OnboardingRepositoryImpl(
        remoteDataSource: _FakeOnboardingRemoteDataSource(
          startQuestion: _questionDto(),
        ),
      );

      final result = await repository.startPlacementTest();

      final question = result.dataOrNull;
      expect(result, isA<Success<PlacementQuestion>>());
      expect(question!.id, 11);
      expect(question.sessionId, 91);
      expect(question.type, PlacementQuestionType.multipleChoice);
      expect(question.content.prompt, 'What is the past tense of go?');
      expect(question.answers.map((answer) => answer.value), <String>[
        'went',
        'goed',
        'gone',
        'going',
      ]);
      expect(question.progress.current, 1);
      expect(question.progress.total, 12);
    });

    test(
      'submit answer uses the returned next question without fetching again',
      () async {
        final remote = _FakeOnboardingRemoteDataSource(
          submitQuestion: _questionDto(questionId: 12, questionIndex: 2),
        );
        final repository = OnboardingRepositoryImpl(remoteDataSource: remote);

        final result = await repository.submitPlacementAnswer(
          const PlacementAnswerSubmission(
            sessionId: 91,
            questionId: 11,
            answer: 'went',
            timeSpentMs: 1400,
          ),
        );

        expect(result.dataOrNull!.id, 12);
        expect(remote.submitAnswerCalls, 1);
        expect(remote.nextQuestionCalls, 0);
      },
    );

    test(
      'submit answer maps backend completion result without client scoring',
      () async {
        final repository = OnboardingRepositoryImpl(
          remoteDataSource: _FakeOnboardingRemoteDataSource(
            submitQuestion: _questionDto(
              testCompleted: true,
              placementResult: _resultDto(),
            ),
          ),
        );

        final result = await repository.submitPlacementAnswer(
          const PlacementAnswerSubmission(
            sessionId: 91,
            questionId: 12,
            answer: 'school',
            timeSpentMs: 1800,
          ),
        );

        final completed = result.dataOrNull!;
        expect(completed.isCompleted, true);
        expect(completed.result!.cefrLevel, 'B1');
        expect(completed.result!.correctAnswers, 8);
      },
    );

    test(
      'submit answer maps completed session response with nullable question fields',
      () async {
        final repository = OnboardingRepositoryImpl(
          remoteDataSource: _FakeOnboardingRemoteDataSource(
            submitQuestionEnvelopeJson: _completedSessionEnvelopeJson(),
          ),
        );

        final result = await repository.submitPlacementAnswer(
          const PlacementAnswerSubmission(
            sessionId: 91,
            questionId: 68,
            answer: 'fastest',
            timeSpentMs: 1324,
          ),
        );

        final completed = result.dataOrNull;
        expect(result, isA<Success<PlacementQuestion>>());
        expect(completed!.sessionId, 91);
        expect(completed.id, 68);
        expect(completed.isCompleted, true);
        expect(completed.type, PlacementQuestionType.unknown);
        expect(completed.answers, isEmpty);
        expect(completed.content.prompt, isEmpty);
        expect(completed.result!.cefrLevel, 'A1');
        expect(completed.result!.totalQuestions, 14);
        expect(completed.result!.correctAnswers, 5);
      },
    );

    test(
      'submits pronunciation audio then fetches the backend next question',
      () async {
        final audioFile = File(
          '${Directory.systemTemp.path}/placement_repository_test.wav',
        );
        await audioFile.writeAsBytes(<int>[1, 2, 3]);
        addTearDown(() async {
          if (await audioFile.exists()) {
            await audioFile.delete();
          }
        });
        final remote = _FakeOnboardingRemoteDataSource(
          startQuestion: _questionDto(questionId: 14, questionIndex: 3),
        );
        final repository = OnboardingRepositoryImpl(remoteDataSource: remote);

        final result = await repository.submitPlacementPronunciationAnswer(
          PlacementPronunciationSubmission(
            sessionId: 91,
            questionId: 13,
            word: 'hello',
            wordIndex: 0,
            audio: RecordedAudio(
              filePath: audioFile.path,
              duration: const Duration(seconds: 2),
              format: AudioFormat.standard(),
            ),
          ),
        );

        expect(result, isA<Success<PlacementQuestion>>());
        expect(result.dataOrNull!.id, 14);
        expect(remote.submitPronunciationCalls, 1);
        expect(remote.nextQuestionCalls, 1);
        expect(remote.lastPronunciationWord, 'hello');
        expect(remote.lastPronunciationWordIndex, 0);
      },
    );

    test('maps onboarding status next step without inventing enums', () async {
      final repository = OnboardingRepositoryImpl(
        remoteDataSource: _FakeOnboardingRemoteDataSource(
          status: const OnboardingStatusResponseDto(
            goalSurveyCompleted: false,
            placementTestCompleted: false,
            settingsCompleted: false,
            onboardingCompleted: false,
            nextStep: 'PLACEMENT_TEST',
            stepNumber: 1,
            totalSteps: 3,
            userName: 'Demo Learner',
            roadmapGenerated: false,
          ),
        ),
      );

      final result = await repository.getStatus();

      final status = result.dataOrNull;
      expect(result, isA<Success<OnboardingStatus>>());
      expect(status!.nextStep.rawValue, 'PLACEMENT_TEST');
      expect(status.nextStep.kind, OnboardingStepKind.placementTest);
      expect(status.onboardingCompleted, false);
    });
  });
}

final class _FakeOnboardingRemoteDataSource
    implements OnboardingRemoteDataSource {
  _FakeOnboardingRemoteDataSource({
    PlacementQuestionResponseDto? startQuestion,
    PlacementQuestionResponseDto? submitQuestion,
    Map<String, Object?>? submitQuestionEnvelopeJson,
    OnboardingStatusResponseDto? status,
  }) : startQuestion = startQuestion ?? _questionDto(),
       submitQuestion = submitQuestion ?? _questionDto(questionId: 12),
       submitQuestionEnvelopeJson = submitQuestionEnvelopeJson,
       status =
           status ??
           const OnboardingStatusResponseDto(
             goalSurveyCompleted: false,
             placementTestCompleted: false,
             settingsCompleted: false,
             onboardingCompleted: false,
             nextStep: 'PLACEMENT_TEST',
             stepNumber: 1,
             totalSteps: 3,
           );

  final PlacementQuestionResponseDto startQuestion;
  final PlacementQuestionResponseDto submitQuestion;
  final Map<String, Object?>? submitQuestionEnvelopeJson;
  final OnboardingStatusResponseDto status;
  int submitAnswerCalls = 0;
  int submitPronunciationCalls = 0;
  int nextQuestionCalls = 0;
  String? lastPronunciationWord;
  int? lastPronunciationWordIndex;

  @override
  Future<PlacementQuestionResponseDto> startPlacementTest() async {
    return startQuestion;
  }

  @override
  Future<void> skipPlacementTest() async {}

  @override
  Future<PlacementQuestionResponseDto> getNextQuestion(int sessionId) async {
    nextQuestionCalls++;
    return startQuestion;
  }

  @override
  Future<PlacementQuestionResponseDto> submitPlacementAnswer(
    PlacementAnswerRequestDto request,
  ) async {
    submitAnswerCalls++;
    final envelopeJson = submitQuestionEnvelopeJson;
    if (envelopeJson != null) {
      return ApiResponsePlacementQuestionResponseDto.fromJson(
        Map<String, dynamic>.from(envelopeJson),
      ).requireData();
    }
    return submitQuestion;
  }

  @override
  Future<PronunciationScoreResultDto> submitPronunciationAnswer({
    required int sessionId,
    required int questionId,
    required String word,
    required int wordIndex,
    required MultipartFile audioFile,
  }) async {
    submitPronunciationCalls++;
    lastPronunciationWord = word;
    lastPronunciationWordIndex = wordIndex;
    return const PronunciationScoreResultDto(
      word: 'hello',
      overallScore: 82,
      accuracyScore: 80,
      fluencyScore: 84,
      completenessScore: 90,
      scoreColor: 'green',
      status: 'GOOD',
    );
  }

  @override
  Future<PlacementResultResponseDto> completePlacementTest(
    int sessionId,
  ) async {
    return _resultDto();
  }

  @override
  Future<PlacementResultResponseDto> getPlacementResult() async {
    return _resultDto();
  }

  @override
  Future<OnboardingStatusResponseDto> getStatus() async {
    return status;
  }

  @override
  Future<void> submitGoalSurvey(GoalSurveyRequestDto request) async {}

  @override
  Future<void> saveSettings(OnboardingSettingsRequestDto request) async {}

  @override
  Future<void> completeOnboarding() async {}
}

PlacementQuestionResponseDto _questionDto({
  int questionId = 11,
  int questionIndex = 1,
  bool testCompleted = false,
  PlacementResultResponseDto? placementResult,
}) {
  return PlacementQuestionResponseDto(
    sessionId: 91,
    questionId: questionId,
    questionIndex: questionIndex,
    totalQuestions: 12,
    cefrLevel: 'A2',
    skill: 'GRAMMAR',
    questionType: 'MULTIPLE_CHOICE',
    timeoutSeconds: 30,
    content: <String, dynamic>{
      'question': 'What is the past tense of go?',
      'options': <String>['went', 'goed', 'gone', 'going'],
      'explanation': 'Irregular verb: go -> went',
    },
    testCompleted: testCompleted,
    placementResult: placementResult,
  );
}

PlacementResultResponseDto _resultDto() {
  return const PlacementResultResponseDto(
    cefrLevel: 'B1',
    totalQuestions: 12,
    correctAnswers: 8,
    vocabScore: 2,
    grammarScore: 3,
    readingScore: 2,
    listeningScore: 1,
    pronunciationScore: 0,
    message: 'Nice work',
    cefrDescription: 'Intermediate',
    strengths: <String>['Grammar'],
    weaknesses: <String>['Listening'],
    roadmapGenerated: true,
    suggestedModules: <String>['Listening basics'],
    diagnosticTips: <String>['Practice listening daily'],
  );
}

Map<String, Object?> _completedSessionEnvelopeJson() {
  return <String, Object?>{
    'success': true,
    'message': 'Thành công',
    'data': <String, Object?>{
      'sessionId': 91,
      'submittedQuestionId': 68,
      'sessionStatus': 'COMPLETED',
      'questionId': null,
      'questionIndex': 0,
      'totalQuestions': 0,
      'cefrLevel': null,
      'skill': null,
      'questionType': null,
      'timeoutSeconds': null,
      'content': null,
      'nextQuestion': null,
      'placementResult': <String, Object?>{
        'cefrLevel': 'A1',
        'totalQuestions': 14,
        'correctAnswers': 5,
        'vocabScore': 0,
        'grammarScore': 50,
        'readingScore': 0,
        'listeningScore': 0,
        'pronunciationScore': 0,
        'radarChartData': <String, Object?>{'grammar': 50},
        'message': 'Nice work',
        'cefrDescription': 'Beginner',
        'strengths': <String>['Grammar'],
        'weaknesses': <String>['Listening'],
        'roadmapGenerated': true,
        'suggestedModules': <String>['Basics'],
        'diagnosticTips': <String>['Keep practicing'],
      },
    },
    'timestamp': '2026-09-10T00:00:00Z',
  };
}
