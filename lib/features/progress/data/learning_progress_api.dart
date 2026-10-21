import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'learning_progress_api.g.dart';

final class ProgressPayload {
  const ProgressPayload(this.json);
  factory ProgressPayload.fromJson(Map<String, dynamic> json) =>
      ProgressPayload(json);
  final Map<String, dynamic> json;
}

@RestApi()
abstract class LearningProgressApi {
  factory LearningProgressApi(Dio dio) = _LearningProgressApi;

  @GET('/api/v1/learner/progress/summary')
  Future<ProgressPayload> summary();

  @GET('/api/v1/learner/progress/history')
  Future<ProgressPayload> history(@Query('range') String range);

  @GET('/api/v1/learner/milestones')
  Future<ProgressPayload> milestones();
}
