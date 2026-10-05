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

  @GET('/api/v1/onboarding/roadmap/progress')
  Future<ApiResponseRoadmapProgressDto> getRoadmapProgress();

  @GET('/api/v1/onboarding/roadmap')
  Future<ApiResponseOnboardingRoadmapDto> getRoadmap();

  @GET('/api/v1/onboarding/roadmap/status')
  Future<ApiResponseRoadmapGenerationStatusDto> getRoadmapStatus();

  @POST('/api/v1/onboarding/roadmap/retry')
  Future<ApiResponseVoidDto> retryRoadmap();

  @POST('/api/v1/onboarding/placement-test/start')
  Future<ApiResponsePlacementQuestionResponseDto> startPlacementTest();

  @POST('/api/v1/onboarding/placement-test/skip')
  Future<ApiResponseVoidDto> skipPlacementTest();

  @POST('/api/v1/onboarding/placement-test/submit-answer')
  Future<ApiResponsePlacementQuestionResponseDto> submitAnswer(
    @Body() PlacementAnswerRequestDto request,
  );

  @POST('/api/v1/onboarding/placement-test/pronunciation/submit-answer')
  @MultiPart()
  Future<ApiResponsePlacementQuestionResponseDto> submitPronunciationAnswer({
    @Part(name: 'submissionId') required String submissionId,
    @Part(name: 'sessionId') required int sessionId,
    @Part(name: 'questionId') required int questionId,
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
