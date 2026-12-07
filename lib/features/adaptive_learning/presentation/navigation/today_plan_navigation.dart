import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/features/learning/domain/learning_module_type.dart';
import 'package:nexlingo/features/learning/presentation/learning_module_navigation.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_presentation.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_words_page.dart';

import '../../domain/entities/today_plan.dart';

String? todayPlanLocation(TodayPlanDestination destination) =>
    switch (destination) {
      SkillExerciseDestination(:final exerciseId) => ExerciseLocations.attempt(
        exerciseId,
      ),
      VocabularyReviewDestination() => AppRoutes.vocabularyReview,
      IpaPhonemeDestination(:final phonemeId, :final phonemeIds) => Uri(
        path: AppRoutes.pronunciationIpaDetail(phonemeId),
        queryParameters: {
          if (phonemeIds.isNotEmpty) 'phonemeIds': phonemeIds.join(','),
        },
      ).toString(),
      SpeakingSessionDestination(:final scenarioId) => Uri(
        path: AppRoutes.speaking,
        queryParameters: {'scenarioId': '$scenarioId'},
      ).toString(),
      VocabularyTopicDestination(:final topicId, :final vocabularyIds) =>
        topicId == null
            ? null
            : Uri(
                path: AppRoutes.vocabularyTopic(topicId),
                queryParameters: {
                  if (vocabularyIds.isNotEmpty)
                    'vocabularyIds': vocabularyIds.join(','),
                },
              ).toString(),
      RoadmapModuleDestination(
        :final moduleType,
        :final topicId,
        :final week,
        :final day,
        :final contentItemIds,
        :final remainingContentItemIds,
      ) =>
        _roadmapModuleLocation(
          moduleType: moduleType,
          topicId: topicId,
          week: week,
          day: day,
          contentItemIds: contentItemIds,
          remainingContentItemIds: remainingContentItemIds,
        ),
      AssignmentDestination(:final courseId, :final assignmentId) =>
        RoundLocations.assignment(courseId, assignmentId),
      UnsupportedDestination() => null,
    };

String? _roadmapModuleLocation({
  required String? moduleType,
  required int? topicId,
  required int? week,
  required int? day,
  required List<int> contentItemIds,
  required List<int>? remainingContentItemIds,
}) {
  final location = learningModuleLocation(
    LearningModuleType.fromApi(moduleType),
    topicId: topicId,
    allowVocabularyCatalog: false,
  );
  if (location == null) return null;
  final ids = remainingContentItemIds ?? contentItemIds;
  if (week == null && day == null && ids.isEmpty) return location;
  final uri = Uri.parse(location);
  return uri
      .replace(
        queryParameters: {
          ...uri.queryParameters,
          if (week != null) 'week': '$week',
          if (day != null) 'day': '$day',
          if (ids.isNotEmpty) 'contentItemIds': ids.join(','),
        },
      )
      .toString();
}
