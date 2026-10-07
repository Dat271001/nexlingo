import 'package:nexlingo/app/router/app_router.dart';

import '../../domain/entities/today_plan.dart';

String? todayPlanLocation(TodayPlanDestination destination) =>
    switch (destination) {
      VocabularyReviewDestination() => AppRoutes.vocabularyReview,
      IpaPhonemeDestination(:final phonemeId) =>
        AppRoutes.pronunciationIpaDetail(phonemeId),
      SpeakingSessionDestination(:final scenarioId) => Uri(
        path: AppRoutes.speaking,
        queryParameters: {'scenarioId': '$scenarioId'},
      ).toString(),
      VocabularyTopicDestination(:final topicId) => AppRoutes.vocabularyTopic(
        topicId,
      ),
      RoadmapModuleDestination(:final roadmapVersion, :final moduleKey) => Uri(
        path: AppRoutes.todayPlanRoadmapModule,
        queryParameters: {
          'roadmapVersion': '$roadmapVersion',
          'moduleKey': moduleKey,
        },
      ).toString(),
      AssignmentDestination() || UnsupportedDestination() => null,
    };
