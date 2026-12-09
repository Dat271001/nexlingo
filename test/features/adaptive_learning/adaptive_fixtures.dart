import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/adaptive_learning/data/adaptive_mapper.dart';
import 'package:nexlingo/features/adaptive_learning/data/dto/adaptive_dtos.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';

Map<String, dynamic> planJson({
  List<Map<String, dynamic>>? activities,
  bool completed = false,
}) => {
  'date': '2026-10-07',
  'timezone': 'Asia/Ho_Chi_Minh',
  'revision': 2,
  'generatedAt': '2026-10-07T08:10:00',
  'expiresAt': '2026-10-08T00:00:00',
  'profileVersion': 17,
  'rulesVersion': '2026-10-06.1',
  'budgetMinutes': 20,
  'estimatedMinutes': 18,
  'completedMinutes': 5,
  'progressPercent': completed ? 100 : 27.78,
  'isCompleted': completed,
  'nextRecommendationId': completed ? null : 'ipa-17',
  'emptyReason': activities?.isEmpty == true ? 'NO_ELIGIBLE_ACTIVITIES' : null,
  'activities': activities ?? [activityJson()],
};
Map<String, dynamic> activityJson({
  String type = 'PRONUNCIATION',
  String route = 'IPA_PHONEME',
  Map<String, dynamic> payload = const {'phonemeId': 17},
  String skill = 'PRONUNCIATION',
  String status = 'IN_PROGRESS',
  String reason = 'WEAK_PHONEME',
}) => {
  'recommendationId': 'ipa-17',
  'type': type,
  'title': null,
  'skill': skill,
  'estimatedMinutes': 3,
  'target': payload,
  'navigation': {'route': route, ...payload},
  'reasonCode': reason,
  'reasonParams': {'phonemeId': 17, 'avgScore': 48},
  'priority': null,
  'status': status,
  'completedUnits': 1,
  'totalUnits': 3,
  'progressPercent': 33.33,
  'isCompleted': status == 'COMPLETED',
  'completedAt': status == 'COMPLETED' ? '2026-10-07T10:15:00' : null,
};
TodayPlan fixturePlan({
  List<Map<String, dynamic>>? activities,
  bool completed = false,
}) => mapTodayPlan(
  TodayPlanDto.fromJson(planJson(activities: activities, completed: completed)),
);

Map<String, dynamic> roadmapRecommendationJson() => {
  ...activityJson(
    type: 'ROADMAP_MODULE',
    route: 'ROADMAP_MODULE',
    status: 'TODO',
  ),
  'recommendationId': 'roadmap-vocabulary-1',
  'target': {'moduleKey': 'VOCABULARY:1', 'roadmapVersion': 1},
  'navigation': {
    'route': 'ROADMAP_MODULE',
    'topicId': 1,
    'moduleKey': 'VOCABULARY:1',
    'moduleType': 'VOCABULARY',
  },
};

final class AdaptiveFakeRepository implements AdaptiveLearningRepository {
  Result<TodayPlan> result = Result.success(fixturePlan());
  int calls = 0;
  Future<Result<TodayPlan>> Function()? onLoad;
  @override
  Future<Result<TodayPlan>> getTodayPlan({int? budgetMinutes}) async {
    calls++;
    return onLoad == null ? result : onLoad!();
  }

  @override
  Future<Result<LearnerProfile>> getLearnerProfile() async => Result.success(
    LearnerProfile(
      cefrSource: LearnerEvidenceSource.placement,
      skills: const [],
    ),
  );
}
