import '../api/adaptive_learning_api.dart';
import '../dto/adaptive_dtos.dart';

final class AdaptiveLearningRemoteDataSource {
  const AdaptiveLearningRemoteDataSource(this._api);
  final AdaptiveLearningApi _api;
  Future<AdaptiveEnvelopeDto<TodayPlanDto>> today({int? budgetMinutes}) =>
      _api.today(budgetMinutes: budgetMinutes);
  Future<AdaptiveEnvelopeDto<LearnerProfileDto>> profile() => _api.profile();
}
