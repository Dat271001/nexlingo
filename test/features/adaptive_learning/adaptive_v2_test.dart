import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/adaptive_learning/data/adaptive_mapper.dart';
import 'package:nexlingo/features/adaptive_learning/data/dto/adaptive_dtos.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/navigation/today_plan_navigation.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/today_plan_presentation.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'adaptive_fixtures.dart';

void main() {
  TodayPlan decode(List<Map<String, dynamic>> activities) =>
      mapTodayPlan(TodayPlanDto.fromJson(planJson(activities: activities)));
  test('optional metrics are safe and unknown reasons stay generic', () {
    final p = decode([
      {
        ...activityJson(reason: 'SKILL_REFRESH'),
        'reasonParams': {
          'recallPct': 68,
          'need': 32,
          'masteryPct': null,
          'predictedCorrectPct': '85',
          'grammarCode': 'G1',
        },
      },
      {
        ...activityJson(reason: 'FUTURE'),
        'recommendationId': 'second',
        'reasonParams': false,
      },
    ]);
    expect(p.activities.first.reasonCode, PlanReason.skillRefresh);
    expect(p.activities.first.reasonParams.recallPct, 68);
    expect(p.activities.first.reasonParams.masteryPct, isNull);
    expect(p.activities.first.reasonParams.predictedCorrectPct, isNull);
    expect(p.activities.last.reasonCode, PlanReason.unknown);
    final bad = decode([
      {
        ...activityJson(),
        'reasonParams': {
          'recallPct': -1,
          'need': 101,
          'masteryPct': double.infinity,
        },
      },
    ]);
    expect(bad.activities.single.reasonParams.recallPct, isNull);
    expect(bad.activities.single.reasonParams.need, isNull);
    expect(bad.activities.single.reasonParams.masteryPct, isNull);
  });
  test('ROADMAP_NEXT speaking uses scenario and preserves backend order', () {
    final p = decode([
      activityJson(
        type: 'SPEAKING',
        route: 'SPEAKING_SESSION',
        reason: 'ROADMAP_NEXT',
        payload: {'scenarioId': 9},
      ),
      {
        ...activityJson(
          type: 'SKILL_EXERCISE',
          route: 'SKILL_EXERCISE',
          payload: {'exerciseId': 3},
        ),
        'recommendationId': 'skill',
      },
    ]);
    expect(p.activities.map((a) => a.type), [
      PlanActivityType.speaking,
      PlanActivityType.skillExercise,
    ]);
    expect(
      todayPlanLocation(p.activities.first.navigation),
      contains('scenarioId=9'),
    );
    expect(todayPlanLocation(p.activities.last.navigation), contains('3'));
    expect(
      todayPlanLocation(const VocabularyReviewDestination('SRS')),
      contains('/vocabulary/review'),
    );
  });
  for (final locale in ['en', 'vi']) {
    testWidgets(
      'mixed syllabus reasons keep order, progress and destinations: $locale',
      (tester) async {
        final reasons = [
          'COURSE_SYLLABUS',
          'CLASS_SYLLABUS',
          'FUTURE',
          null,
          47,
        ];
        final plan = decode([
          for (final (index, reason) in reasons.indexed)
            {
              ...activityJson(
                type: 'ASSIGNMENT',
                route: 'ASSIGNMENT',
                status: index == 0 ? 'COMPLETED' : 'IN_PROGRESS',
                payload: {'courseId': 15, 'assignmentId': 22},
              ),
              'recommendationId': 'a$index',
              'reasonCode': reason,
              'reasonParams': {'courseId': 89},
            },
          activityJson(
              type: 'VOCABULARY_REVIEW',
              route: 'VOCABULARY_REVIEW',
              payload: {'mode': 'SRS'},
            )
            ..remove('reasonCode')
            ..['reasonParams'] = {'recallPct': 75},
        ]);
        expect(plan.activities.map((a) => a.recommendationId), [
          'a0',
          'a1',
          'a2',
          'a3',
          'a4',
          'ipa-17',
        ]);
        expect(plan.nextRecommendationId, 'ipa-17');
        expect(plan.activities.first.isCompleted, isTrue);
        expect(plan.activities.last.isCompleted, isFalse);
        expect(plan.activities.first.progressPercent, 33.33);
        for (final item in plan.activities.take(reasons.length)) {
          expect(item.reasonParams.courseId, 89);
          final destination = item.navigation as AssignmentDestination;
          expect((destination.courseId, destination.assignmentId), (15, 22));
        }
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: Column(
                  children: [
                    for (final item in plan.activities)
                      Text(planExplanation(context, item)),
                  ],
                ),
              ),
            ),
          ),
        );
        final l = AppLocalizations.of(tester.element(find.byType(Text).first));
        expect(
          find.text(l.todayPlanSkillPronunciationDescription),
          findsNWidgets(plan.activities.length),
        );
        expect(find.text(l.todayPlanReasonCourse), findsNothing);
        expect(find.text(l.todayPlanReasonDefault), findsNothing);
      },
    );
    testWidgets('reason text is localized and no internal statistics $locale', (
      tester,
    ) async {
      final activity = decode([
        {
          ...activityJson(
            type: 'VOCABULARY_REVIEW',
            route: 'VOCABULARY_REVIEW',
            payload: {'mode': 'SRS'},
          ),
          'reasonParams': {'recallPct': 68, 'need': 32},
        },
      ]).activities.single;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  Text(planExplanation(context, activity)),
                  Text(planReason(context, PlanReason.skillRefresh)),
                  Text(planReason(context, PlanReason.unknown)),
                ],
              ),
            ),
          ),
        ),
      );
      final l = AppLocalizations.of(tester.element(find.byType(Text).first));
      expect(
        find.text(l.todayPlanSkillPronunciationDescription),
        findsOneWidget,
      );
      expect(find.text(l.todayPlanReasonRefresh), findsOneWidget);
      expect(find.textContaining('68%'), findsNothing);
      expect(find.textContaining('SKILL_REFRESH'), findsNothing);
    });
  }
}
