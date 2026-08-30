import 'package:dio/dio.dart';
import 'package:nexlingo/features/onboarding/data/api/onboarding_api.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';

abstract interface class OnboardingRemoteDataSource {
  Future<OnboardingStatusResponseDto> getStatus();

  Future<PlacementQuestionResponseDto> startPlacementTest();

  Future<void> skipPlacementTest();

  Future<PlacementQuestionResponseDto> getNextQuestion(int sessionId);

  Future<PlacementQuestionResponseDto> submitPlacementAnswer(
    PlacementAnswerRequestDto request,
  );

  Future<PronunciationScoreResultDto> submitPronunciationAnswer({
    required int sessionId,
    required int questionId,
    required String word,
    required int wordIndex,
    required MultipartFile audioFile,
  });

  Future<PlacementResultResponseDto> completePlacementTest(int sessionId);

  Future<PlacementResultResponseDto> getPlacementResult();

  Future<void> submitGoalSurvey(GoalSurveyRequestDto request);

  Future<void> saveSettings(OnboardingSettingsRequestDto request);

  Future<void> completeOnboarding();
}

final class ApiOnboardingRemoteDataSource
    implements OnboardingRemoteDataSource {
  const ApiOnboardingRemoteDataSource(this._api);

  final OnboardingApi _api;

  @override
  Future<void> completeOnboarding() async {
    final response = await _api.completeOnboarding();
    response.requireSuccess();
  }

  @override
  Future<PlacementResultResponseDto> completePlacementTest(
    int sessionId,
  ) async {
    final response = await _api.completePlacementTest(sessionId);
    return response.requireData();
  }

  @override
  Future<PlacementQuestionResponseDto> getNextQuestion(int sessionId) async {
    final response = await _api.getNextQuestion(sessionId);
    return response.requireData();
  }

  @override
  Future<PlacementResultResponseDto> getPlacementResult() async {
    final response = await _api.getPlacementResult();
    return response.requireData();
  }

  @override
  Future<OnboardingStatusResponseDto> getStatus() async {
    final response = await _api.getStatus();
    return response.requireData();
  }

  @override
  Future<void> saveSettings(OnboardingSettingsRequestDto request) async {
    final response = await _api.saveSettings(request);
    response.requireSuccess();
  }

  @override
  Future<PlacementQuestionResponseDto> startPlacementTest() async {
    final response = await _api.startPlacementTest();
    return response.requireData();
  }

  @override
  Future<void> skipPlacementTest() async {
    final response = await _api.skipPlacementTest();
    response.requireSuccess();
  }

  @override
  Future<void> submitGoalSurvey(GoalSurveyRequestDto request) async {
    final response = await _api.submitGoalSurvey(request);
    response.requireSuccess();
  }

  @override
  Future<PlacementQuestionResponseDto> submitPlacementAnswer(
    PlacementAnswerRequestDto request,
  ) async {
    final response = await _api.submitAnswer(request);
    return response.requireData();
  }

  @override
  Future<PronunciationScoreResultDto> submitPronunciationAnswer({
    required int sessionId,
    required int questionId,
    required String word,
    required int wordIndex,
    required MultipartFile audioFile,
  }) async {
    final response = await _api.submitPronunciationAnswer(
      sessionId: sessionId,
      questionId: questionId,
      word: word,
      wordIndex: wordIndex,
      audioFile: audioFile,
    );
    return response.requireData();
  }
}
