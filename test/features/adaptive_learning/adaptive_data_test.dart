import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/features/adaptive_learning/data/adaptive_mapper.dart';
import 'package:nexlingo/features/adaptive_learning/data/api/adaptive_learning_api.dart';
import 'package:nexlingo/features/adaptive_learning/data/data_sources/adaptive_learning_remote_data_source.dart';
import 'package:nexlingo/features/adaptive_learning/data/dto/adaptive_dtos.dart';
import 'package:nexlingo/features/adaptive_learning/data/repositories/adaptive_learning_repository_impl.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/navigation/today_plan_navigation.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_words_page.dart';

import 'adaptive_fixtures.dart';

void main() {
  test(
    'full plan preserves backend metrics, order, date and nullable metadata',
    () {
      final second = activityJson()..['recommendationId'] = 'second';
      final plan = fixturePlan(activities: [activityJson(), second]);
      expect(plan.date, DateTime(2026, 10, 7));
      expect(plan.timezone, 'Asia/Ho_Chi_Minh');
      expect(plan.revision, 2);
      expect(plan.profileVersion, 17);
      expect(plan.rulesVersion, '2026-10-06.1');
      expect(plan.generatedAt, DateTime(2026, 10, 7, 8, 10));
      expect(plan.expiresAt, DateTime(2026, 10, 8));
      expect(plan.budgetMinutes, 20);
      expect(plan.estimatedMinutes, 18);
      expect(plan.completedMinutes, 5);
      expect(plan.progressPercent, 27.78);
      expect(plan.isCompleted, false);
      expect(plan.nextRecommendationId, 'ipa-17');
      expect(plan.activities.map((a) => a.recommendationId), [
        'ipa-17',
        'second',
      ]);
      final a = plan.activities.first;
      expect(a.title, isNull);
      expect(a.priority, isNull);
      expect(a.reasonParams.avgScore, 48);
      expect(a.target.phonemeId, 17);
      expect(a.navigation, isA<IpaPhonemeDestination>());
      expect(a.skill, LearnerSkillType.pronunciation);
      expect(a.completedUnits, 1);
      expect(a.totalUnits, 3);
      expect(a.progressPercent, 33.33);
      expect(a.completedAt, isNull);
    },
  );
  test('empty is distinct from completed; completedAt preserved', () {
    final empty = fixturePlan(activities: []);
    expect(empty.emptyReason, 'NO_ELIGIBLE_ACTIVITIES');
    expect(empty.isCompleted, false);
    final complete = fixturePlan(
      completed: true,
      activities: [activityJson(status: 'COMPLETED')],
    );
    expect(complete.isCompleted, true);
    expect(
      complete.activities.single.completedAt,
      DateTime(2026, 10, 7, 10, 15),
    );
  });
  final cases = <(String, String, Map<String, dynamic>, Type)>[
    (
      'VOCABULARY_REVIEW',
      'VOCABULARY_REVIEW',
      {'mode': 'SRS'},
      VocabularyReviewDestination,
    ),
    (
      'ROADMAP_MODULE',
      'ROADMAP_MODULE',
      {'roadmapVersion': 2, 'moduleKey': 'week/1 vocabulary'},
      RoadmapModuleDestination,
    ),
    ('PRONUNCIATION', 'IPA_PHONEME', {'phonemeId': 17}, IpaPhonemeDestination),
    (
      'SPEAKING',
      'SPEAKING_SESSION',
      {'scenarioId': 4},
      SpeakingSessionDestination,
    ),
    (
      'ASSIGNMENT',
      'ASSIGNMENT',
      {'courseId': 2, 'assignmentId': 3},
      AssignmentDestination,
    ),
    (
      'VOCABULARY_TOPIC',
      'VOCABULARY_TOPIC',
      {'topicId': 5},
      VocabularyTopicDestination,
    ),
  ];
  for (final (type, route, payload, destinationType) in cases) {
    test('typed destination $route combines target and navigation', () {
      final activity = fixturePlan(
        activities: [activityJson(type: type, route: route, payload: payload)],
      ).activities.single;
      expect(activity.navigation.runtimeType, destinationType);
      if (type == 'ROADMAP_MODULE') {
        expect(todayPlanLocation(activity.navigation), isNull);
      } else {
        final location = Uri.parse(todayPlanLocation(activity.navigation)!);
        expect(location.path, switch (route) {
          'VOCABULARY_REVIEW' => AppRoutes.vocabularyReview,
          'IPA_PHONEME' => AppRoutes.pronunciationIpaDetail(17),
          'SPEAKING_SESSION' => AppRoutes.speaking,
          'VOCABULARY_TOPIC' => RoundLocations.words(5),
          'ASSIGNMENT' => '/learning/assignments/2/3',
          _ => throw StateError('Unexpected fixture route'),
        });
        if (route == 'SPEAKING_SESSION') {
          expect(location.queryParameters, {'scenarioId': '4'});
        }
      }
      for (final (target, navigation) in [
        (payload, {'route': route}),
        (<String, dynamic>{}, {'route': route, ...payload}),
        for (final key in payload.keys)
          ({key: payload[key]}, {'route': route, ...payload}..remove(key)),
        // Valid target identity wins over stale/invalid navigation identity.
        (payload, {'route': route, for (final key in payload.keys) key: -1}),
      ]) {
        final result = mapPlanDestination(activity.type, navigation, target);
        expect(result.runtimeType, destinationType);
        expect(
          todayPlanLocation(result),
          todayPlanLocation(activity.navigation),
        );
        if (result case AssignmentDestination(
          :final courseId,
          :final assignmentId,
        )) {
          expect(courseId, 2);
          expect(assignmentId, 3);
        }
      }
      for (final key in payload.keys.where((key) => key != 'roadmapVersion')) {
        for (final invalidValue in [null, -1, '', 1.5]) {
          final invalid = {...payload, key: invalidValue};
          expect(
            mapPlanDestination(activity.type, {
              'route': route,
              ...invalid,
            }, invalid),
            isA<UnsupportedDestination>(),
          );
        }
      }
      expect(
        mapPlanDestination(activity.type, payload, {
          'route': route,
          ...payload,
        }),
        isA<UnsupportedDestination>(),
      );
    });
  }
  test(
    'production ROADMAP_MODULE identity and metadata form a supported destination',
    () {
      final activity = fixturePlan(
        activities: [roadmapRecommendationJson()],
      ).activities.single;
      expect(activity.navigation, isA<RoadmapModuleDestination>());
      expect(activity.navigation, isNot(isA<UnsupportedDestination>()));
      final destination = activity.navigation as RoadmapModuleDestination;
      expect(destination.moduleKey, 'VOCABULARY:1');
      expect(destination.roadmapVersion, 1);
      expect(destination.topicId, 1);
      expect(destination.moduleType, 'VOCABULARY');
      expect(activity.status, PlanActivityStatus.todo);
      final location = Uri.parse(todayPlanLocation(destination)!);
      expect(location.path, RoundLocations.words(1));
      expect(location.queryParameters, isEmpty);
    },
  );
  test(
    'Roadmap uses target identity first and navigation metadata independently',
    () {
      final destination =
          mapPlanDestination(
                PlanActivityType.roadmapModule,
                {
                  'route': 'ROADMAP_MODULE',
                  'moduleKey': 'VOCABULARY:9',
                  'roadmapVersion': 9,
                  'topicId': 1,
                  'moduleType': 'VOCABULARY',
                },
                {'moduleKey': 'VOCABULARY:1', 'roadmapVersion': 1},
              )
              as RoadmapModuleDestination;
      expect(destination.moduleKey, 'VOCABULARY:1');
      expect(destination.roadmapVersion, 1);
      expect(destination.topicId, 1);
      expect(destination.moduleType, 'VOCABULARY');
    },
  );
  test(
    'roadmap destination opens the exact backend-selected content route',
    () {
      final destination = mapPlanDestination(
        PlanActivityType.roadmapModule,
        {
          'route': 'ROADMAP_MODULE',
          'moduleKey': 'VOCABULARY:12',
          'destination': {
            'route': 'VOCABULARY_TOPIC',
            'topicId': 12,
            'vocabularyIds': [104, 105],
          },
        },
        {'moduleKey': 'VOCABULARY:12', 'week': 1, 'day': 3},
      );
      expect(destination, isA<VocabularyTopicDestination>());
      final topic = destination as VocabularyTopicDestination;
      expect(topic.topicId, 12);
      expect(topic.vocabularyIds, [104, 105]);
    },
  );
  test('Roadmap identity alone does not guess missing navigation metadata', () {
    final destination =
        mapPlanDestination(
              PlanActivityType.roadmapModule,
              {'route': 'ROADMAP_MODULE'},
              {'moduleKey': 'VOCABULARY:1'},
            )
            as RoadmapModuleDestination;
    expect(destination.roadmapVersion, isNull);
    expect(destination.topicId, isNull);
    expect(destination.moduleType, isNull);
    expect(todayPlanLocation(destination), isNull);
  });
  test('Roadmap falls back to parsed navigation identity', () {
    final destination =
        mapPlanDestination(
              PlanActivityType.roadmapModule,
              {
                'route': 'ROADMAP_MODULE',
                'moduleKey': 'VOCABULARY:1',
                'roadmapVersion': 1,
              },
              {'moduleKey': ' ', 'roadmapVersion': null},
            )
            as RoadmapModuleDestination;
    expect(destination.moduleKey, 'VOCABULARY:1');
    expect(destination.roadmapVersion, 1);
  });
  for (final (moduleType, topicId, expected) in [
    ('VOCABULARY', 1, AppRoutes.vocabularyTopic(1)),
    ('VOCABULARY', 7, AppRoutes.vocabularyTopic(7)),
    ('VOCABULARY', null, null),
    ('VOCABULARY', 0, null),
    ('VOCABULARY', -1, null),
    ('PRONUNCIATION', null, AppRoutes.pronunciationList),
    ('IPA_PRONUNCIATION', null, AppRoutes.pronunciationList),
    ('SPEAKING', null, AppRoutes.speaking),
    ('UNKNOWN', 1, null),
    (null, 1, null),
  ]) {
    test(
      'Roadmap metadata opens $moduleType/$topicId without an intermediary',
      () {
        final destination = RoadmapModuleDestination(
          moduleKey: 'VOCABULARY:1',
          moduleType: moduleType,
          topicId: topicId,
        );
        expect(todayPlanLocation(destination), expected);
      },
    );
  }
  test('priority and over-budget activities preserve authoritative order', () {
    final plan = mapTodayPlan(
      TodayPlanDto.fromJson({
        ...planJson(),
        'budgetMinutes': 5,
        'estimatedMinutes': 33,
        'activities': [
          activityJson()..['estimatedMinutes'] = 3,
          activityJson(
              type: 'ASSIGNMENT',
              route: 'ASSIGNMENT',
              payload: {'courseId': 2, 'assignmentId': 3},
              reason: 'ASSIGNMENT_OVERDUE',
            )
            ..['recommendationId'] = 'overdue'
            ..['priority'] = 'P0'
            ..['estimatedMinutes'] = 30,
        ],
      }),
    );
    expect(plan.activities.map((a) => a.recommendationId), [
      'ipa-17',
      'overdue',
    ]);
    expect(plan.activities.last.priority, PlanPriority.p0);
    expect(plan.estimatedMinutes, 33);
    expect(plan.budgetMinutes, 5);
  });
  for (final (status, expected) in [
    ('TODO', PlanActivityStatus.todo),
    ('IN_PROGRESS', PlanActivityStatus.inProgress),
    ('COMPLETED', PlanActivityStatus.completed),
    ('REMOVED', PlanActivityStatus.removed),
  ]) {
    test(
      'status $status',
      () => expect(
        fixturePlan(
          activities: [activityJson(status: status)],
        ).activities.single.status,
        expected,
      ),
    );
  }
  for (final (reason, expected) in [
    'SRS_DUE',
    'ROADMAP_NEXT',
    'WEAK_PHONEME',
    'WEAK_SKILL',
    'GOAL_FOCUS',
    'ASSIGNMENT_OVERDUE',
    'ASSIGNMENT_DUE',
    'COURSE_SYLLABUS',
    'KEEP_STREAK',
  ].indexed) {
    test(
      'reason $expected',
      () => expect(
        fixturePlan(
          activities: [activityJson(reason: expected)],
        ).activities.single.reasonCode,
        PlanReason.values[reason],
      ),
    );
  }
  test('unknown enums and JSON-like payloads never reinterpret a route', () {
    final json = activityJson()
      ..addAll({
        'type': 'NEW',
        'status': 'NEW',
        'skill': 'NEW',
        'priority': 'NEW',
        'reasonCode': 'NEW',
        'navigation': ['invalid'],
        'reasonParams': {'avgScore': 'not-number'},
      });
    final a = fixturePlan(activities: [json]).activities.single;
    expect(a.type, PlanActivityType.unknown);
    expect(a.rawType, 'NEW');
    expect(a.status, PlanActivityStatus.unknown);
    expect(a.skill, LearnerSkillType.unknown);
    expect(a.priority, PlanPriority.unknown);
    expect(a.reasonCode, PlanReason.unknown);
    expect(a.navigation, isA<UnsupportedDestination>());
    expect(
      mapPlanDestination(
        PlanActivityType.pronunciation,
        {'route': 'SPEAKING_SESSION', 'scenarioId': 4},
        {'phonemeId': 17},
      ),
      isA<UnsupportedDestination>(),
    );
    expect(
      mapPlanDestination(PlanActivityType.pronunciation, {
        'route': 'NEW',
        'phonemeId': 17,
      }, null),
      isA<UnsupportedDestination>(),
    );
    expect(
      mapPlanDestination(PlanActivityType.pronunciation, {
        'route': 'IPA_PHONEME',
        'phonemeId': 17.5,
      }, null),
      isA<UnsupportedDestination>(),
    );
  });
  test('writing skill maps independently from recommendation type', () {
    final json = activityJson(
      type: 'ASSIGNMENT',
      route: 'ASSIGNMENT',
      payload: {'courseId': 2, 'assignmentId': 3},
    )..['skill'] = 'WRITING';
    expect(
      fixturePlan(activities: [json]).activities.single.skill,
      LearnerSkillType.writing,
    );
  });
  test('malformed calendar date and duplicate identity are rejected', () {
    expect(
      () => mapTodayPlan(
        TodayPlanDto.fromJson(planJson()..['date'] = '2026-02-31'),
      ),
      throwsFormatException,
    );
    expect(
      () => fixturePlan(activities: [activityJson(), activityJson()]),
      throwsFormatException,
    );
  });
  test('learner profile maps skills, nullable scores and future enums', () {
    final p = mapLearnerProfile(LearnerProfileDto.fromJson(profileJson));
    expect(p.cefr, 'A2');
    expect(p.cefrSource, LearnerEvidenceSource.placement);
    expect(p.cefrAssessedAt, DateTime(2026, 10, 1));
    expect(p.overallMastery, 54.2);
    expect(p.profileVersion, 17);
    expect(p.totalActivities, 8);
    expect(p.skills.first.skill, LearnerSkillType.vocabulary);
    expect(p.skills.first.source, LearnerEvidenceSource.practice);
    expect(p.skills.first.trend, LearnerTrend.up);
    expect(p.skills.first.recentScore, 67);
    expect(p.skills.first.confidence, .8);
    expect(p.skills.first.evidenceCount, 4);
    expect(p.skills.last.skill, LearnerSkillType.unknown);
    expect(p.skills.last.source, LearnerEvidenceSource.unknown);
    expect(p.skills.last.trend, LearnerTrend.unknown);
    expect(p.skills.last.recentScore, isNull);
  });
  group('API and repository', () {
    late Dio dio;
    late _Adapter adapter;
    late AdaptiveLearningRepositoryImpl repo;
    setUp(() {
      adapter = _Adapter();
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      repo = AdaptiveLearningRepositoryImpl(
        AdaptiveLearningRemoteDataSource(AdaptiveLearningApi(dio)),
      );
    });
    tearDown(() => dio.close(force: true));
    test('omits budget by default; no persistent caching', () async {
      expect((await repo.getTodayPlan()).dataOrNull?.progressPercent, 27.78);
      expect(adapter.requests.single.path, '/api/v1/recommendations/today');
      expect(adapter.requests.single.queryParameters, isEmpty);
      await repo.getTodayPlan();
      expect(adapter.requests.length, 2);
    });
    test(
      'sends explicit budget and rejects invalid budget before HTTP',
      () async {
        for (final n in [5, 20, 120]) {
          await repo.getTodayPlan(budgetMinutes: n);
          expect(adapter.requests.last.queryParameters, {'budgetMinutes': n});
        }
        for (final n in [4, 121]) {
          expect(
            (await repo.getTodayPlan(budgetMinutes: n)).failureOrNull?.code,
            AppErrorCode.validation,
          );
        }
        expect(adapter.requests.length, 3);
      },
    );
    test('profile unwraps ApiResponse.data', () async {
      expect((await repo.getLearnerProfile()).dataOrNull?.cefr, 'A2');
      expect(adapter.requests.single.path, '/api/v1/learner/profile');
    });
    test('HTTP and transport errors use existing failure mapper', () async {
      adapter.status = 401;
      expect(
        (await repo.getTodayPlan()).failureOrNull?.code,
        AppErrorCode.unauthorized,
      );
      adapter.status = 500;
      expect(
        (await repo.getTodayPlan()).failureOrNull?.code,
        AppErrorCode.server,
      );
      adapter.timeout = true;
      expect(
        (await repo.getTodayPlan()).failureOrNull?.code,
        AppErrorCode.timeout,
      );
    });
    test('rejects unsuccessful envelopes and malformed data', () async {
      adapter.success = false;
      expect(
        (await repo.getTodayPlan()).failureOrNull?.code,
        AppErrorCode.parsing,
      );
      adapter.success = true;
      adapter.malformed = true;
      expect(
        (await repo.getTodayPlan()).failureOrNull?.code,
        AppErrorCode.parsing,
      );
    });
  });
}

final profileJson = <String, dynamic>{
  'cefr': 'A2',
  'cefrSource': 'PLACEMENT',
  'cefrAssessedAt': '2026-10-01T00:00:00',
  'overallMastery': 54.2,
  'profileVersion': 17,
  'totalActivities': 8,
  'skills': [
    {
      'skill': 'VOCABULARY',
      'cefrLevel': 'A2',
      'source': 'PRACTICE',
      'mastery': 42,
      'recentScore': 67,
      'confidence': .8,
      'trend': 'UP',
      'evidenceCount': 4,
      'lastPracticedAt': '2026-10-06T12:00:00',
    },
    {'skill': 'NEW', 'source': 'NEW', 'trend': 'NEW'},
  ],
};

final class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  int status = 200;
  bool timeout = false, success = true, malformed = false;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (timeout) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.receiveTimeout,
      );
    }
    return ResponseBody.fromString(
      jsonEncode({
        'success': success,
        'data': malformed
            ? {'date': 42}
            : options.path.endsWith('/profile')
            ? profileJson
            : planJson(),
      }),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        'cache-control': ['no-store'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
