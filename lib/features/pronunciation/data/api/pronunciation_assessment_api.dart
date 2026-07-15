import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_response_dto.dart';
import 'package:retrofit/retrofit.dart';

part 'pronunciation_assessment_api.g.dart';

@lazySingleton
@RestApi()
abstract class PronunciationAssessmentApi {
  @factoryMethod
  factory PronunciationAssessmentApi(Dio dio) = _PronunciationAssessmentApi;

  @POST('/api/v1/pronunciation/assess')
  @MultiPart()
  Future<AssessmentResponseDto> assessPronunciation({
    @Part(name: 'target_text') required String targetText,
    @Part(name: 'audio') required MultipartFile audio,
  });
}
