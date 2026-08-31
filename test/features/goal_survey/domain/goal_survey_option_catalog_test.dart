import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/goal_survey/domain/goal_survey_option_catalog.dart';

void main() {
  group('GoalSurveyOptionCatalog', () {
    test('catalog uses approved stable option codes from Task 7 brief', () {
      expect(_codes(GoalSurveyOptionCatalog.learningPurposes), <String>[
        'daily_communication',
        'career',
        'travel',
        'study_exam',
        'self_improvement',
      ]);
      expect(_codes(GoalSurveyOptionCatalog.focusSkills), <String>[
        'speaking',
        'listening',
        'pronunciation',
        'vocabulary',
        'grammar',
        'reading',
        'writing',
      ]);
      expect(_codes(GoalSurveyOptionCatalog.preferredEnvironments), <String>[
        'mobile',
        'guided',
        'practice_first',
        'balanced',
      ]);
      expect(_codes(GoalSurveyOptionCatalog.previousExperiences), <String>[
        'beginner',
        'basic',
        'intermediate',
        'returning',
      ]);
      expect(GoalSurveyOptionCatalog.dailyStudyMinutes, <int>[
        10,
        20,
        30,
        45,
        60,
      ]);
      expect(GoalSurveyOptionCatalog.maxFocusSkills, 5);
    });

    test(
      'catalog contains no functional Other/custom option without backend support',
      () {
        final stableValues = <String>[
          ..._codes(GoalSurveyOptionCatalog.learningPurposes),
          ..._codes(GoalSurveyOptionCatalog.focusSkills),
          ..._codes(GoalSurveyOptionCatalog.preferredEnvironments),
          ..._codes(GoalSurveyOptionCatalog.previousExperiences),
          ...GoalSurveyOptionCatalog.dailyStudyMinutes.map(
            (minutes) => minutes.toString(),
          ),
        ];

        expect(stableValues, hasLength(25));
        expect(stableValues, isNot(contains('other')));
        expect(stableValues, isNot(contains('customText')));
        expect(stableValues, isNot(contains('customGoal')));
      },
    );
  });
}

List<String> _codes(List<GoalSurveyOption> options) {
  return options.map((option) => option.code).toList(growable: false);
}
