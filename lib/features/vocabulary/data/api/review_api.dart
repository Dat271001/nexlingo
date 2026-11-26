import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'review_api.g.dart';

final class ReviewPayload {
  const ReviewPayload(this.json);
  factory ReviewPayload.fromJson(Map<String, dynamic> json) =>
      ReviewPayload(json);
  final Map<String, dynamic> json;
}

@RestApi()
abstract class ReviewApi {
  factory ReviewApi(Dio dio) = _ReviewApi;
  @POST('/api/v1/gamification/vocabulary-reviews/sessions')
  Future<ReviewPayload> start(@Body() Map<String, dynamic> body);
  @GET('/api/v1/gamification/vocabulary-reviews/sessions/{id}')
  Future<ReviewPayload> session(@Path('id') int id);
  @POST(
    '/api/v1/gamification/vocabulary-reviews/sessions/{id}/exercises/{position}/hint',
  )
  Future<ReviewPayload> hint(
    @Path('id') int id,
    @Path('position') int position,
  );
  @POST(
    '/api/v1/gamification/vocabulary-reviews/sessions/{id}/exercises/{position}',
  )
  Future<ReviewPayload> answer(
    @Path('id') int id,
    @Path('position') int position,
    @Body() Map<String, dynamic> body,
  );
  @POST('/api/v1/gamification/vocabulary-reviews/sessions/{id}/complete')
  Future<ReviewPayload> complete(@Path('id') int id);
  @POST('/api/v1/gamification/vocabulary-reviews/known/{id}')
  Future<ReviewPayload> known(@Path('id') int id);
  @GET('/api/v1/gamification/vocabulary-reviews/words/{id}/history')
  Future<ReviewPayload> history(@Path('id') int id);
}
