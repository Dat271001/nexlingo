import 'package:nexlingo/core/error/result.dart';

import '../entities/learner_profile.dart';
import '../entities/today_plan.dart';

abstract interface class AdaptiveLearningRepository {
  Future<Result<TodayPlan>> getTodayPlan({int? budgetMinutes});
  Future<Result<LearnerProfile>> getLearnerProfile();
}
