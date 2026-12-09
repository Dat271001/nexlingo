import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/adaptive_learning/data/adaptive_mapper.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/navigation/today_plan_navigation.dart';
import 'package:nexlingo/features/learning/domain/learning_module_type.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_module_destination.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/presentation/navigation/assignment_navigation.dart';

void main() {
  test(
    'vocabulary opens the topic from Roadmap and the word list from Today Plan',
    () {
      const type = ' vocabulary ';
      expect(
        roadmapModuleDestination(
          const OnboardingRoadmapModule(
            type: type,
            topicId: 9,
            status: RoadmapModuleStatus.available,
          ),
        ),
        '/learning/vocabulary/topics/9',
      );
      expect(
        todayPlanLocation(
          const RoadmapModuleDestination(
            moduleKey: 'module-1',
            moduleType: type,
            topicId: 9,
          ),
        ),
        '/learning/vocabulary/games/topic/9',
      );
    },
  );
  for (final (type, path) in [
    ('PRONUNCIATION', '/practice/pronunciation'),
    ('IPA_PRONUNCIATION', '/practice/pronunciation'),
    ('SPEAKING', '/practice/speaking'),
    ('READING', '/practice/exercises/reading'),
    ('LISTENING', '/practice/exercises/listening'),
    ('GRAMMAR', '/practice/exercises/grammar'),
  ]) {
    test('$type has the same destination in roadmap and Today Plan', () {
      final raw = ' ${type.toLowerCase()} ';
      expect(
        roadmapModuleDestination(
          OnboardingRoadmapModule(
            type: raw,
            topicId: 9,
            status: RoadmapModuleStatus.available,
          ),
        ),
        path,
      );
      expect(
        todayPlanLocation(
          RoadmapModuleDestination(
            moduleKey: 'module-1',
            moduleType: raw,
            topicId: 9,
          ),
        ),
        path,
      );
    });
  }
  test('new wire type survives without inventing an engine or destination', () {
    final type = LearningModuleType.fromApi(' future_writing ');
    expect(type.code, 'FUTURE_WRITING');
    expect(type.supported, isFalse);
    expect(type, LearningModuleType.fromApi('FUTURE_WRITING'));
    expect(
      roadmapModuleDestination(
        OnboardingRoadmapModule(type: type.code, isAccessible: true),
      ),
      isNull,
    );
    expect(
      assignmentPracticeLocation(
        const WordAssignment(
          id: 1,
          courseId: 2,
          title: 'Future',
          moduleType: 'FUTURE_WRITING',
          refId: 9,
        ),
      ),
      isNull,
    );
  });
  test(
    'access metadata handles new statuses but explicit denials always win',
    () {
      for (final status in RoadmapModuleStatus.values) {
        expect(
          roadmapModuleDestination(
            OnboardingRoadmapModule(
              type: 'READING',
              status: status,
              isAccessible: false,
            ),
          ),
          isNull,
        );
      }
      expect(
        roadmapModuleDestination(
          const OnboardingRoadmapModule(type: 'READING', isAccessible: true),
        ),
        '/practice/exercises/reading',
      );
      expect(
        roadmapModuleDestination(
          const OnboardingRoadmapModule(
            type: 'READING',
            isAccessible: true,
            status: RoadmapModuleStatus.locked,
          ),
        ),
        isNull,
      );
    },
  );
  test(
    'new recommendation types reuse known validated routes, not arbitrary URLs',
    () {
      final destination = mapPlanDestination(
        PlanActivityType.unknown,
        {'route': 'SKILL_EXERCISE', 'exerciseId': 7},
        {'exerciseId': 9},
      );
      expect(todayPlanLocation(destination), '/practice/exercises/start/9');
      for (final nav in [
        {'route': 'SKILL_EXERCISE', 'exerciseId': -1},
        {'route': 'SKILL_EXERCISE', 'exerciseId': '9'},
        {'route': 'https://untrusted.test', 'exerciseId': 9},
        {'route': 'FUTURE_ENGINE', 'exerciseId': 9},
      ]) {
        expect(
          mapPlanDestination(PlanActivityType.unknown, nav, null),
          isA<UnsupportedDestination>(),
        );
      }
    },
  );
  for (final type in ['reading', 'listening', 'grammar']) {
    test('assignment $type retains assignment identity and correct skill', () {
      final location = assignmentPracticeLocation(
        WordAssignment(
          id: 1,
          courseId: 2,
          title: 'Exercise',
          moduleType: ' $type ',
          refId: 9,
        ),
      );
      final uri = Uri.parse(location!);
      expect(uri.path, '/practice/exercises/start/9');
      expect(uri.queryParameters, {
        'skill': type,
        'courseId': '2',
        'assignmentId': '1',
      });
    });
  }
}
