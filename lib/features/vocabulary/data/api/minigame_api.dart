import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'minigame_api.g.dart';

final class MinigamePayload {
  const MinigamePayload(this.json);
  factory MinigamePayload.fromJson(Map<String, dynamic> json) =>
      MinigamePayload(json);
  final Map<String, dynamic> json;
}

@RestApi()
abstract class MinigameApi {
  @GET('/api/v1/student/courses/{courseId}/assignments')
  Future<MinigamePayload> courseAssignments(
    @Path('courseId') int courseId,
    @Query('page') int page,
    @Query('size') int size,
  );
  factory MinigameApi(Dio dio) = _MinigameApi;

  @GET('/api/v1/vocabularies/topics/{id}/words')
  Future<MinigamePayload> words(@Path('id') int id);
  @POST('/api/v1/vocabularies/minigames/rounds')
  Future<MinigamePayload> start(@Body() Map<String, dynamic> body);
  @GET('/api/v1/vocabularies/minigames/rounds/{id}')
  Future<MinigamePayload> round(@Path('id') int id);
  @POST(
    '/api/v1/vocabularies/minigames/rounds/{id}/questions/{question}/answer',
  )
  Future<MinigamePayload> answer(
    @Path('id') int id,
    @Path('question') int question,
    @Body() Map<String, dynamic> body,
  );
  @POST('/api/v1/vocabularies/minigames/rounds/{id}/complete')
  Future<MinigamePayload> complete(@Path('id') int id);
  @GET('/api/v1/vocabularies/minigames/rounds')
  Future<MinigamePayload> history({
    @Query('topicId') int? topicId,
    @Query('vocabularyId') int? vocabularyId,
    @Query('page') int page = 0,
    @Query('size') int size = 20,
  });
  @GET('/api/v1/vocabularies/topics/{id}/history')
  Future<MinigamePayload> topicHistory(@Path('id') int id);
  @GET('/api/v1/student/assignments')
  Future<MinigamePayload> assignments({
    @Query('status') String status = 'ALL',
    @Query('page') int page = 0,
    @Query('size') int size = 20,
  });
  @GET('/api/v1/student/courses/{course}/assignments/{id}/vocabulary-progress')
  Future<MinigamePayload> assignmentWords(
    @Path('course') int course,
    @Path('id') int id,
  );
  @POST('/api/v1/student/courses/{course}/assignments/{id}/submit')
  Future<MinigamePayload> submitAssignment(
    @Path('course') int course,
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );
  @GET('/api/v1/student/courses/{course}/assignments/{id}/my-submission')
  Future<MinigamePayload> submission(
    @Path('course') int course,
    @Path('id') int id,
  );
}
