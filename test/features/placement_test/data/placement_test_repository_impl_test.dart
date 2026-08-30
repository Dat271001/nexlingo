import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/placement_test/data/placement_test_repository_impl.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';

void main() {
  group('PlacementTestRepositoryImpl', () {
    test(
      'skipPlacementTest maps backend success to void and does not request placement result',
      () async {
        final remote = _FakePlacementRemoteDataSource();
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.skipPlacementTest();

        expect(result, isA<Success<void>>());
        expect(remote.skipCalls, 1);
        expect(remote.resultCalls, 0);
      },
    );

    test(
      'startPlacementTest delegates to backend start endpoint without local question fabrication',
      () async {
        final remote = _FakePlacementRemoteDataSource(
          startQuestion: _questionDto(questionId: 23),
        );
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.startPlacementTest();

        expect(result, isA<Success<PlacementQuestion>>());
        expect(result.dataOrNull!.id, 23);
        expect(result.dataOrNull!.content.prompt, 'Choose the correct answer.');
        expect(remote.startCalls, 1);
      },
    );

    test(
      'completePlacementTest delegates to backend complete endpoint without local result calculation',
      () async {
        final remote = _FakePlacementRemoteDataSource();
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.completePlacementTest(91);

        expect(result, isA<Success<void>>());
        expect(remote.completeCalls, 1);
        expect(remote.completedSessionIds, <int>[91]);
        expect(remote.resultCalls, 0);
      },
    );

    test(
      'getPlacementResult maps backend result without local scoring',
      () async {
        final remote = _FakePlacementRemoteDataSource(
          result: _resultDto(cefrLevel: 'B2', correctAnswers: 9),
        );
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.getPlacementResult();

        expect(result, isA<Success<PlacementResult>>());
        expect(result.dataOrNull!.cefrLevel, 'B2');
        expect(result.dataOrNull!.correctAnswers, 9);
        expect(result.dataOrNull!.strengths, <String>['Grammar']);
        expect(remote.resultCalls, 1);
      },
    );
  });
}

final class _FakePlacementRemoteDataSource
    implements OnboardingRemoteDataSource {
  _FakePlacementRemoteDataSource({
    PlacementQuestionResponseDto? startQuestion,
    PlacementQuestionResponseDto? submitQuestion,
    PlacementResultResponseDto? result,
  }) : startQuestion = startQuestion ?? _questionDto(),
       submitQuestion = submitQuestion ?? _questionDto(questionId: 24),
       result = result ?? _resultDto();

  final PlacementQuestionResponseDto startQuestion;
  final PlacementQuestionResponseDto submitQuestion;
  final PlacementResultResponseDto result;

  int startCalls = 0;
  int skipCalls = 0;
  int completeCalls = 0;
  int resultCalls = 0;
  final List<int> completedSessionIds = <int>[];

  @override
  Future<void> completeOnboarding() async {}

  @override
  Future<PlacementResultResponseDto> completePlacementTest(
    int sessionId,
  ) async {
    completeCalls += 1;
    completedSessionIds.add(sessionId);
    return result;
  }

  @override
  Future<PlacementQuestionResponseDto> getNextQuestion(int sessionId) async {
    return submitQuestion;
  }

  @override
  Future<PlacementResultResponseDto> getPlacementResult() async {
    resultCalls += 1;
    return result;
  }

  @override
  Future<OnboardingStatusResponseDto> getStatus() async {
    return const OnboardingStatusResponseDto(
      goalSurveyCompleted: false,
      placementTestCompleted: false,
      settingsCompleted: false,
      onboardingCompleted: false,
      nextStep: 'PLACEMENT_TEST',
      stepNumber: 1,
      totalSteps: 3,
    );
  }

  @override
  Future<void> saveSettings(OnboardingSettingsRequestDto request) async {}

  @override
  Future<void> skipPlacementTest() async {
    skipCalls += 1;
  }

  @override
  Future<PlacementQuestionResponseDto> startPlacementTest() async {
    startCalls += 1;
    return startQuestion;
  }

  @override
  Future<void> submitGoalSurvey(GoalSurveyRequestDto request) async {}

  @override
  Future<PlacementQuestionResponseDto> submitPlacementAnswer(
    PlacementAnswerRequestDto request,
  ) async {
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
}

PlacementQuestionResponseDto _questionDto({int questionId = 11}) {
  return PlacementQuestionResponseDto(
    sessionId: 91,
    questionId: questionId,
    questionIndex: 1,
    totalQuestions: 12,
    cefrLevel: 'A2',
    skill: 'GRAMMAR',
    questionType: 'MULTIPLE_CHOICE',
    timeoutSeconds: 30,
    content: <String, dynamic>{
      'question': 'Choose the correct answer.',
      'options': <String>['went', 'goed'],
      'explanation': 'Irregular verb.',
    },
  );
}

PlacementResultResponseDto _resultDto({
  String cefrLevel = 'B1',
  int correctAnswers = 8,
}) {
  return PlacementResultResponseDto(
    cefrLevel: cefrLevel,
    totalQuestions: 12,
    correctAnswers: correctAnswers,
    vocabScore: 2,
    grammarScore: 3,
    readingScore: 2,
    listeningScore: 1,
    pronunciationScore: 0,
    radarChartData: const <String, int>{'grammar': 3},
    message: 'Nice work',
    cefrDescription: 'Intermediate',
    strengths: const <String>['Grammar'],
    weaknesses: const <String>['Listening'],
    roadmapGenerated: true,
    suggestedModules: const <String>['Listening basics'],
    diagnosticTips: const <String>['Practice listening daily'],
  );
}
