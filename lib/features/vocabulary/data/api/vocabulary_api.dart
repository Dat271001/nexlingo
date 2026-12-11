import 'package:dio/dio.dart';
import 'package:nexlingo/features/vocabulary/data/dto/vocabulary_dtos.dart';
import 'package:retrofit/retrofit.dart';

part 'vocabulary_api.g.dart';

@RestApi()
abstract class VocabularyApi {
  factory VocabularyApi(Dio dio) = _VocabularyApi;

  @GET('/api/v1/topic')
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyTopicDto>>>
  getTopics({
    @Query('page') int page = 0,
    @Query('size') int size = 20,
    @Query('nameSearch') String? nameSearch,
    @Query('isActive') bool isActive = true,
  });

  @GET('/api/v1/topic/{id}')
  Future<VocabularyEnvelopeDto<VocabularyTopicDto>> getTopic(
    @Path('id') int id,
  );

  @GET('/api/v1/vocabulary')
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyWordDto>>> getWords({
    @Query('page') int page = 0,
    @Query('size') int size = 20,
    @Query('topicId') int? topicId,
    @Query('cefrLevel') String? cefrLevel,
    @Query('wordSearch') String? wordSearch,
    @Query('partOfSpeech') String? partOfSpeech,
  });

  @GET('/api/v1/vocabulary/{id}')
  Future<VocabularyEnvelopeDto<VocabularyWordDto>> getWord(@Path('id') int id);

  @GET('/api/v1/gamification/vocabulary-summary')
  Future<VocabularyEnvelopeDto<VocabularySummaryDto>> getSummary();

  @GET('/api/v1/gamification/stat')
  Future<VocabularyEnvelopeDto<VocabularyStatsDto>> getStats();

  @GET('/api/v1/gamification/vocabulary-progress')
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyProgressDto>>>
  getProgress({
    @Query('page') int page = 0,
    @Query('size') int size = 20,
    @Query('status') String? status,
    @Query('dueOnly') bool dueOnly = false,
  });

  @GET('/api/v1/gamification/vocabulary-reviews/due')
  Future<VocabularyEnvelopeDto<VocabularyDuePageDto>> getDueReviews({
    @Query('page') int page = 0,
    @Query('size') int size = 20,
    @Query('topicId') int? topicId,
    @Query('cefrLevel') String? cefrLevel,
  });

  @POST('/api/v1/gamification/vocabulary-reviews/submit')
  Future<VocabularyEnvelopeDto<VocabularyReviewReceiptDto>> submitReview(
    @Body() VocabularyReviewRequestDto request,
  );

  @POST('/api/v1/vocabularies/minigames/submit')
  Future<VocabularyEnvelopeDto<VocabularyMiniGameReceiptDto>> submitGame(
    @Body() VocabularyMiniGameRequestDto request,
  );

  @GET('/api/v1/gamification/minigame-results')
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyMiniGameHistoryDto>>>
  getGameHistory({@Query('page') int page = 0, @Query('size') int size = 20});
}
