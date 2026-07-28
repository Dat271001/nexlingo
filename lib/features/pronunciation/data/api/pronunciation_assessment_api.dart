import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_detail_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_dialogue_dto.dart';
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
    @Header('Idempotency-Key') required String idempotencyKey,
    @Header('X-Client-ID') required String clientId,
    @Header('X-Request-ID') required String requestId,
    @Part(name: 'audio') required MultipartFile audio,
    @Part(name: 'target_text') required String targetText,
    @Part(name: 'exercise_id') String? exerciseId,
    @CancelRequest() CancelToken? cancelToken,
    @SendProgress() ProgressCallback? onSendProgress,
  });

  @GET('/api/v1/pronunciation/dialogues')
  Future<DialogueListResponseDto> listDialogues({
    @Header('X-Client-ID') String? clientId,
    @Query('page') int? page,
    @Query('pageSize') int? pageSize,
    @Query('difficulty') String? difficulty,
    @Query('topic') String? topic,
    @Query('search') String? search,
  });

  @GET('/api/v1/pronunciation/dialogues/{dialogueId}')
  Future<DialogueDetailResponseDto> getDialogue(
    @Path('dialogueId') String dialogueId, {
    @Header('X-Client-ID') String? clientId,
  });

  @POST('/api/v1/pronunciation/dialogues/{dialogueId}/turns/{turnId}/assess')
  @MultiPart()
  Future<AssessmentResponseDto> assessDialogueTurn({
    @Path('dialogueId') required String dialogueId,
    @Path('turnId') required String turnId,
    @Header('Idempotency-Key') required String idempotencyKey,
    @Header('X-Client-ID') required String clientId,
    @Header('X-Request-ID') required String requestId,
    @Part(name: 'audio') required MultipartFile audio,
    @CancelRequest() CancelToken? cancelToken,
    @SendProgress() ProgressCallback? onSendProgress,
  });

  @GET('/api/v1/pronunciation/attempts')
  Future<AttemptListResponseDto> listAttempts({
    @Query('page') int? page,
    @Query('pageSize') int? pageSize,
    @Query('status') String? status,
    @Query('classification') String? classification,
    @Query('exerciseId') String? exerciseId,
    @Query('dateFrom') String? dateFrom,
    @Query('dateTo') String? dateTo,
    @Query('sortBy') String? sortBy,
    @Query('sortDirection') String? sortDirection,
  });

  @GET('/api/v1/pronunciation/attempts/{attemptId}')
  Future<AttemptDetailResponseDto> getAttempt(
    @Path('attemptId') String attemptId,
  );
}
