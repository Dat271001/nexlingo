import 'package:dio/dio.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_api_envelopes.dart';
import 'package:retrofit/retrofit.dart';

part 'onboarding_api.g.dart';

@RestApi()
abstract class OnboardingApi {
  factory OnboardingApi(Dio dio, {String baseUrl}) = _OnboardingApi;

  @GET('/api/v1/onboarding/status')
  Future<ApiResponseOnboardingStatusResponseDto> getStatus();

  @POST('/api/v1/onboarding/placement-test/start')
  Future<ApiResponsePlacementQuestionResponseDto> startPlacementTest();

  @POST('/api/v1/onboarding/placement-test/skip')
  Future<ApiResponseVoidDto> skipPlacementTest();

  @GET('/api/v1/onboarding/placement-test/next-question')
  Future<ApiResponsePlacementQuestionResponseDto> getNextQuestion(
    @Query('sessionId') int sessionId,
  );

  @POST('/api/v1/onboarding/placement-test/submit-answer')
  Future<ApiResponsePlacementQuestionResponseDto> submitAnswer(
    @Body() PlacementAnswerRequestDto request,
  );

  @POST('/api/v1/onboarding/placement-test/pronunciation/submit-answer')
  @MultiPart()
  Future<ApiResponsePronunciationScoreResultDto> submitPronunciationAnswer({
    @Query('sessionId') required int sessionId,
    @Query('questionId') required int questionId,
    @Query('word') required String word,
    @Query('wordIndex') required int wordIndex,
    @Part(name: 'audioFile') required MultipartFile audioFile,
  });

  @POST('/api/v1/onboarding/placement-test/complete')
  Future<ApiResponsePlacementResultResponseDto> completePlacementTest(
    @Query('sessionId') int sessionId,
  );

  @GET('/api/v1/onboarding/placement-test/result')
  Future<ApiResponsePlacementResultResponseDto> getPlacementResult();

  @POST('/api/v1/onboarding/goal-survey')
  Future<ApiResponseVoidDto> submitGoalSurvey(
    @Body() GoalSurveyRequestDto request,
  );

  @POST('/api/v1/onboarding/settings')
  Future<ApiResponseVoidDto> saveSettings(
    @Body() OnboardingSettingsRequestDto request,
  );

  @POST('/api/v1/onboarding/complete')
  Future<ApiResponseVoidDto> completeOnboarding();
}
