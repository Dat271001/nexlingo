import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../dto/adaptive_dtos.dart';

part 'adaptive_learning_api.g.dart';

@RestApi()
abstract class AdaptiveLearningApi {
  factory AdaptiveLearningApi(Dio dio) = _AdaptiveLearningApi;

  @GET('/api/v1/recommendations/today')
  Future<AdaptiveEnvelopeDto<TodayPlanDto>> today({
    @Query('budgetMinutes') int? budgetMinutes,
  });

  @GET('/api/v1/learner/profile')
  Future<AdaptiveEnvelopeDto<LearnerProfileDto>> profile();
}
