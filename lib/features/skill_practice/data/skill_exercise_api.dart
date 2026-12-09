import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'skill_exercise_api.g.dart';

final class SkillPayload {
  const SkillPayload(this.json);
  factory SkillPayload.fromJson(Map<String, dynamic> json) =>
      SkillPayload(json);
  final Map<String, dynamic> json;
}

@RestApi()
abstract class SkillExerciseApi {
  factory SkillExerciseApi(Dio dio) = _SkillExerciseApi;

  @GET('/api/v1/skill-exercises')
  Future<SkillPayload> catalog(
    @Query('skill') String skill,
    @Query('cefr') String? cefr,
    @Query('topicId') int? topicId,
    @Query('grammarPointId') int? grammarPointId,
    @Query('page') int page,
    @Query('size') int size,
  );
  @GET('/api/v1/grammar-points')
  Future<SkillPayload> grammarPoints(@Query('cefr') String? cefr);
  @GET('/api/v1/skill-exercises/{id}/current')
  Future<SkillPayload> current(@Path('id') int id);
  @POST('/api/v1/skill-exercises/{id}/attempts')
  Future<SkillPayload> start(@Path('id') int id);
  @POST('/api/v1/skill-exercises/attempts/{id}/submit')
  Future<SkillPayload> submit(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );
  @GET('/api/v1/skill-exercises/attempts/{id}')
  Future<SkillPayload> result(@Path('id') int id);
  @GET('/api/v1/skill-exercises/attempts')
  Future<SkillPayload> history(
    @Query('skill') String skill,
    @Query('page') int page,
    @Query('size') int size,
  );
}
