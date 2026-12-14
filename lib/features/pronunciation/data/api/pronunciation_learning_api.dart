import 'package:dio/dio.dart' hide Headers;
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_learning_dtos.dart';
import 'package:retrofit/retrofit.dart';

part 'pronunciation_learning_api.g.dart';

@RestApi()
abstract class PronunciationLearningApi {
  factory PronunciationLearningApi(Dio dio) = _PronunciationLearningApi;

  @GET('/api/v1/ipa/phonemes')
  Future<IpaPhonemeListEnvelopeDto> getPhonemes({
    @Query('type') String? type,
    @Query('isCommonError') bool? isCommonError,
  });

  @GET('/api/v1/ipa/phonemes/{id}')
  Future<IpaPhonemeDetailEnvelopeDto> getPhonemeDetail(@Path('id') int id);

  @POST('/api/v1/ipa/phonemes/{id}/bookmark')
  Future<BooleanMapEnvelopeDto> toggleBookmark(@Path('id') int id);

  @GET('/api/v1/ipa/phonemes/{id}/history')
  Future<IpaPracticeHistoryEnvelopeDto> getPhonemeHistory(
    @Path('id') int id, {
    @Query('page') int page = 0,
    @Query('size') int size = 20,
    @Query('exampleWordId') int? exampleWordId,
  });

  @GET('/api/v1/ipa/phonemes/history/{practiceId}')
  Future<IpaPracticeHistoryDetailEnvelopeDto> getPracticeHistoryDetail(
    @Path('practiceId') int practiceId,
  );

  @GET('/api/v1/ipa/phonemes/bookmarks')
  Future<IpaBookmarksEnvelopeDto> getBookmarks();

  @GET('/api/v1/ipa/phonemes/mastery')
  Future<IpaMasteryEnvelopeDto> getMastery();

  @GET('/api/v1/ipa/phonemes/minimal-pairs')
  Future<IpaMinimalPairsEnvelopeDto> getMinimalPairs();

  @POST('/api/v1/ipa/phonemes/practice')
  @MultiPart()
  Future<IpaPracticeResultEnvelopeDto> submitPractice({
    @Query('exampleWordId') required int exampleWordId,
    @Part(name: 'audio') required MultipartFile audio,
  });

  @GET('/api/v1/ipa/phonemes/rules')
  Future<PronunciationRulesEnvelopeDto> getRules({
    @Query('category') String? category,
  });

  @GET('/api/v1/ipa/phonemes/rules/{id}')
  Future<PronunciationRuleDetailEnvelopeDto> getRuleDetail(@Path('id') int id);

  @GET('/api/v1/ipa/phonemes/tts/stream')
  @Headers({'Accept': 'audio/mpeg'})
  @DioResponseType(ResponseType.bytes)
  Future<HttpResponse<List<int>>> getTtsStream({
    @Query('text') required String text,
    @Query('type') String type = 'WORD',
    @Query('voice') String voice = 'MALE',
  });
}
