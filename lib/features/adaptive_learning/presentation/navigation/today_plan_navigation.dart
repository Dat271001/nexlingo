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
      RoadmapModuleDestination(:final moduleType, :final topicId) =>
        switch (moduleType) {
          'VOCABULARY' when topicId != null && topicId > 0 =>
            AppRoutes.vocabularyTopic(topicId),
          'PRONUNCIATION' => AppRoutes.pronunciationList,
          'SPEAKING' => AppRoutes.speaking,
          _ => null,
        },
      AssignmentDestination() || UnsupportedDestination() => null,
    };
