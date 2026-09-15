import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../dto/speaking_dtos.dart';

part 'speaking_api.g.dart';

@RestApi()
abstract class SpeakingApi {
  factory SpeakingApi(Dio dio, {String? baseUrl}) = _SpeakingApi;

  @GET('/api/v1/speaking-scenarios')
  Future<SpeakingEnvelopeDto<SpeakingScenarioPageDto>> scenarios(
    @Query('page') int page,
    @Query('size') int size,
    @Query('isActive') bool active,
  );

  @POST('/api/v1/speaking-session/start')
  Future<SpeakingEnvelopeDto<SpeakingStartDto>> start(
    @Header('Idempotency-Key') String key,
    @Body() SpeakingStartRequestDto request,
  );

  @GET('/api/v1/speaking-session/recover')
  Future<SpeakingEnvelopeDto<SpeakingReportDto>> recover(
    @Header('Idempotency-Key') String key,
  );

  @GET('/api/v1/speaking-session/active')
  Future<SpeakingEnvelopeDto<List<SpeakingStartDto>>> active();

  @GET('/api/v1/speaking-session/{id}/report')
  Future<SpeakingEnvelopeDto<SpeakingReportDto>> report(@Path('id') int id);

  @POST('/api/v1/speaking-session/{id}/turns/{turnId}/retry')
  Future<SpeakingAcknowledgementDto> retryTurn(
    @Path('id') int id,
    @Path('turnId') int turnId,
  );

  @POST('/api/v1/speaking-session/{id}/text-input')
  Future<SpeakingEnvelopeDto<SpeakingInputDto>> textInput(
    @Path('id') int id,
    @Header('Idempotency-Key') String key,
    @Body() SpeakingTextRequestDto request,
  );

  @POST('/api/v1/speaking-session/{id}/hints')
  Future<SpeakingEnvelopeDto<SpeakingHintsDto>> hints(
    @Path('id') int id,
    @Header('Idempotency-Key') String key,
  );

  @POST('/api/v1/speaking-session/{id}/retry')
  Future<SpeakingAcknowledgementDto> retrySession(@Path('id') int id);

  @POST('/api/v1/speaking-session/{id}/end')
  Future<SpeakingEnvelopeDto<SpeakingReportDto>> end(@Path('id') int id);
}
