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
        learningModuleLocation(
          LearningModuleType.fromApi(moduleType),
          topicId: topicId,
          allowVocabularyCatalog: false,
        ),
      AssignmentDestination(:final courseId, :final assignmentId) =>
        RoundLocations.assignment(courseId, assignmentId),
      UnsupportedDestination() => null,
    };
