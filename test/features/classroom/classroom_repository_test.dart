import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/features/classroom/data/data_sources/classroom_remote_data_source.dart';
import 'package:nexlingo/features/classroom/data/dto/classroom_mapper.dart';
import 'package:nexlingo/features/classroom/data/repositories/classroom_repository_impl.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';

import '../../helpers/fakes/fake_token_storage.dart';

Map<String, dynamic> courseJson(int id) => {
  'id': id,
  'name': 'Class $id',
  'isActive': true,
  'teacher': {'fullName': 'Teacher'},
  'requiredPlan': 'PREMIUM',
  'cefrTarget': 'B1',
};
Map<String, dynamic> pageJson(
  List<Object> items, {
  int page = 0,
  int pages = 1,
  int? total,
}) => {
  'currentPage': page,
  'pageSize': 20,
  'totalPages': pages,
  'totalElements': total ?? items.length,
  'content': items,
};

void main() {
  late Dio dio;
  late TokenManager tokens;
  late ClassroomRepositoryImpl repository;
  final requests = <RequestOptions>[];
  late FutureOr<Object?> Function(RequestOptions) respond;
  setUp(() {
    requests.clear();
    dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    tokens = TokenManager(FakeTokenStorage());
    repository = ClassroomRepositoryImpl(
      ClassroomRemoteDataSource(dio),
      tokens,
    );
    respond = (_) => pageJson([courseJson(10)]);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          requests.add(options);
          final data = await respond(options);
          if (data is DioException) {
            handler.reject(data);
            return;
          }
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'success': true, 'data': data},
            ),
          );
        },
      ),
    );
    addTearDown(dio.close);
  });
  test('documented student endpoint and zero-based pagination', () async {
    final result = await repository.courses();
    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull!.items.single.requiredPlan, 'PREMIUM');
    expect(requests.single.path, '/api/v1/student/courses');
    expect(requests.single.queryParameters, {'page': 0, 'size': 20});
  });
  test(
    'Catalog uses paginated promotional endpoint and preserves server CTA/order',
    () async {
      respond = (_) => pageJson(
        [
          {
            'id': 91,
            'name': 'Featured',
            'featured': true,
            'requiredPlan': 'PRO_MAX',
            'planEligible': false,
            'cefrMatch': true,
            'teacher': {'fullName': 'Lan'},
            'cta': {'action': 'UPGRADE_PLAN', 'label': 'Upgrade'},
          },
          {
            'id': 3,
            'name': 'Beginner',
            'requiredPlan': 'BASIC',
            'planEligible': true,
            'full': true,
            'requestId': 70,
            'requestStatus': 'WAITLISTED',
            'cta': {'action': 'VIEW_REQUEST', 'label': 'View request'},
          },
        ],
        page: 1,
        pages: 3,
        total: 45,
      );
      final result = (await repository.catalog(page: 1)).dataOrNull!;
      expect(requests.single.path, '/api/v1/student/courses/catalog');
      expect(requests.single.queryParameters, {'page': 1, 'size': 20});
      expect(result.items.map((i) => i.course.id), [91, 3]);
      expect(result.hasMore, true);
      expect(result.items.first.planEligible, false);
      expect(result.items.first.course.teacherName, 'Lan');
      expect(result.items.first.ctaAction, 'UPGRADE_PLAN');
      expect(result.items.last.ctaAction, 'VIEW_REQUEST');
      expect(result.items.last.course.requestId, 70);
      expect(result.items.last.thumbnailUrl, isNull);
    },
  );

  test('student weeks are nested, published only and fetched once', () async {
    respond = (_) => [
      {
        'week': {
          'id': 5,
          'classId': 10,
          'weekNumber': 2,
          'status': 'PUBLISHED',
          'activityCount': 0,
        },
        'activities': <Object>[],
      },
      {
        'week': {'id': 6, 'classId': 10, 'weekNumber': 3, 'status': 'DRAFT'},
        'activities': <Object>[],
      },
    ];
    final weeks = (await repository.weekDetails(10)).dataOrNull!;
    expect(requests.map((r) => r.path), ['/api/v1/student/courses/10/weeks']);
    expect(weeks.single.courseId, 10);
    expect(weeks.single.weekNumber, 2);
    expect(weeks.single.activityCount, 0);
    respond = (_) => [];
    expect((await repository.weekDetails(10)).dataOrNull, isEmpty);
    expect(requests, hasLength(2));
  });

  test(
    'mixed course week identifiers preserve response order and ownership',
    () async {
      final owners = [
        {'courseId': 10},
        {'classId': 10},
        {'courseId': null, 'classId': 10},
        {'courseId': 10, 'classId': 99},
      ];
      respond = (_) => [
        for (final (index, owner) in owners.indexed)
          {
            'week': {'id': 8 - index, ...owner, 'status': 'PUBLISHED'},
            'activities': <Object>[],
          },
      ];
      final weeks = (await repository.weekDetails(10)).dataOrNull!;
      expect(weeks.map((w) => w.id), [8, 7, 6, 5]);
      expect(weeks.map((w) => w.courseId), everyElement(10));
      expect(requests.single.path, '/api/v1/student/courses/10/weeks');
      expect(requests.single.method, 'GET');
      expect(requests.single.queryParameters, isEmpty);

      for (final invalid in [
        <String, int>{},
        {'courseId': 99, 'classId': 10},
      ]) {
        respond = (_) => [
          {
            'week': {'id': 8, ...invalid, 'status': 'PUBLISHED'},
            'activities': <Object>[],
          },
        ];
        expect((await repository.weekDetails(10)).isFailure, isTrue);
      }
    },
  );

  test(
    'assignment flags, personal deadline and Vietnam LocalTime follow wire values',
    () {
      Map<String, Object?> activity(bool hasAssignment, int? id) => {
        'id': 1,
        'title': 'Lesson',
        'activityType': 'VOCABULARY',
        'hasAssignment': hasAssignment,
        'assignmentId': id,
        'effectiveDeadlineAt': '2026-11-16T23:59:59',
        'customDeadlineAt': '2026-11-01T08:00:00',
        'vocabularyIds': [4, 9],
        'grammarPointId': 7,
        'liveStartsAt': {'hour': 19, 'minute': 30, 'second': 0, 'nano': 0},
        'exactStartsAt': '2026-11-15T19:30:00',
      };
      expect(
        ClassroomMapper.weekActivity(activity(false, 8)).hasAssignment,
        false,
      );
      expect(
        ClassroomMapper.weekActivity(activity(true, null)).assignmentId,
        isNull,
      );
      final item = ClassroomMapper.weekActivity(activity(true, 8));
      expect(item.assignmentId, 8);
      expect(item.effectiveDeadlineAt, DateTime.utc(2026, 11, 16, 16, 59, 59));
      expect(item.exactStartsAt, DateTime.utc(2026, 11, 15, 12, 30));
      expect(item.liveStartsAt?.hour, 19);
      expect(item.liveStartsAt?.minute, 30);
      expect(item.vocabularyIds, [4, 9]);
      expect(item.grammarPointId, 7);
      expect(
        ClassroomMapper.vietnamDateTime('2026-11-15T19:30:00+07:00'),
        item.exactStartsAt,
      );
      expect(
        ClassroomMapper.vietnamDateTime('2026-11-15T12:30:00Z'),
        item.exactStartsAt,
      );
      expect(
        () => ClassroomMapper.localTime({'hour': 25, 'minute': 0}),
        throwsFormatException,
      );
    },
  );

  test('join-live maps authorized URL, attendance and total minutes', () async {
    respond = (_) => {
      'activityId': 301,
      'activityTitle': 'Live',
      'meetingUrl': 'https://meet.google.com/example',
      'attendanceStatus': 'LATE',
      'startsAt': '2026-11-15T19:30:00',
      'endsAt': '2026-11-15T21:00:00',
      'joinedAt': '2026-11-15T19:46:00',
      'studyMinutes': 90,
    };
    final joined = (await repository.joinLiveSession(10, 301)).dataOrNull!;
    expect(requests.single.method, 'POST');
    expect(
      requests.single.path,
      '/api/v1/student/courses/10/activities/301/join-live',
    );
    expect(joined.meetingUrl, 'https://meet.google.com/example');
    expect(joined.attendanceStatus, 'LATE');
    expect(joined.studyMinutes, 90);
    expect(joined.joinedAt, DateTime.utc(2026, 11, 15, 12, 46));
  });
  test(
    'detail uses Swagger 8 endpoint without fetching the class list',
    () async {
      respond = (_) => courseJson(10);
      expect((await repository.course(10)).dataOrNull!.id, 10);
      expect(requests.single.path, '/api/v1/student/courses/10');
      expect(requests.single.queryParameters, isEmpty);
    },
  );
  test('inactive class denies access even in successful envelope', () async {
    respond = (_) => {...courseJson(10), 'isActive': false};
    expect(
      (await repository.course(10)).failureOrNull!.cause,
      isA<ClassroomFailure>().having((f) => f.code, 'code', 9008),
    );
  });
  for (final (code, status) in [
    (9001, 404),
    (9007, 403),
    (9008, 403),
    (9013, 409),
  ]) {
    test('detail preserves $code without list fallback', () async {
      respond = (request) => DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: status,
          data: {'code': code},
        ),
        type: DioExceptionType.badResponse,
      );
      final result = await repository.course(10);
      expect(
        result.failureOrNull!.cause,
        isA<ClassroomFailure>().having((f) => f.code, 'code', code),
      );
      expect(requests.single.path, '/api/v1/student/courses/10');
    });
  }
  test('detail rejects a different class ID and invalid input', () async {
    respond = (_) => courseJson(99);
    expect((await repository.course(10)).isFailure, isTrue);
    requests.clear();
    expect((await repository.course(0)).isFailure, isTrue);
    expect(requests, isEmpty);
  });
  test('JSON text errors retain the backend access denial code', () async {
    respond = (request) => DioException(
      requestOptions: request,
      response: Response(
        requestOptions: request,
        statusCode: 403,
        data: '{"success":false,"code":9007}',
      ),
      type: DioExceptionType.badResponse,
    );
    expect(
      (await repository.materials(10)).failureOrNull!.cause,
      isA<ClassroomFailure>().having((f) => f.code, 'code', 9007),
    );
  });
  test('detail rejects late response after session changes', () async {
    final pending = Completer<Object>();
    respond = (_) => pending.future;
    final request = repository.course(10);
    await Future<void>.delayed(Duration.zero);
    await tokens.clear();
    pending.complete(courseJson(10));
    expect((await request).isFailure, isTrue);
  });
  test('session changes discard pending reads', () async {
    final pending = Completer<Object>();
    respond = (_) => pending.future;
    final request = repository.courses();
    await Future<void>.delayed(Duration.zero);
    await tokens.clear();
    pending.complete(pageJson([courseJson(10)]));
    expect((await request).isFailure, isTrue);
  });
  test('course identities and page mismatches fail closed', () async {
    respond = (_) => pageJson([courseJson(10)], page: 1, pages: 2);
    expect((await repository.courses()).isFailure, isTrue);
    respond = (_) => [
      {'id': 7, 'courseId': 99, 'title': 'File', 'fileType': 'PDF'},
    ];
    expect((await repository.materials(10)).isFailure, isTrue);
  });
  test(
    'business failures preserve distinct membership and plan codes',
    () async {
      for (final code in [9007, 9008, 9012, 9013]) {
        respond = (request) => DioException(
          requestOptions: request,
          response: Response(
            requestOptions: request,
            statusCode: 403,
            data: {'code': code},
          ),
          type: DioExceptionType.badResponse,
        );
        expect(
          (await repository.materials(10)).failureOrNull!.cause,
          isA<ClassroomFailure>().having((f) => f.code, 'code', code),
        );
      }
    },
  );
  test('material mapping retains metadata without exposing fileUrl', () {
    final item = ClassroomMapper.material({
      'id': 7,
      'courseId': 10,
      'title': 'File',
      'fileType': 'PDF',
      'fileUrl': 'http://internal-secret/file',
      'fileSizeKb': 42,
    });
    expect(item.id, 7);
    expect(item.sizeKb, 42);
  });
  test('invalid pagination and incomplete identities are rejected', () {
    expect(
      () => ClassroomMapper.page(
        pageJson([courseJson(10)], pages: 0),
        ClassroomMapper.course,
      ),
      throwsFormatException,
    );
    expect(
      () =>
          ClassroomMapper.course({'id': 0, 'name': 'Class', 'isActive': true}),
      throwsFormatException,
    );
  });
  test(
    'maps available courses, enrollment requests, weeks, live join, leaderboard, reviews and extensions',
    () async {
      respond = (_) => [
        {
          'id': 12,
          'name': 'IELTS Foundation B1',
          'cefrTarget': 'B1',
          'requiredPlan': 'PREMIUM',
          'status': 'ENROLLING',
          'teacherName': 'Ms. Lan',
          'seatsLeft': 0,
          'full': true,
          'canRequest': true,
          'requestStatus': 'WAITLISTED',
          'requestId': 88,
        },
      ];
      final available = (await repository.availableCourses()).dataOrNull!;
      expect(available.single.id, 12);
      expect(available.single.canRequest, isTrue);
      expect(available.single.isPendingOrWaitlisted, isTrue);

      respond = (_) => null;
      expect((await repository.cancelEnrollmentRequest(88)).isSuccess, isTrue);

      respond = (_) => [
        {
          'week': {
            'id': 201,
            'classId': 10,
            'weekNumber': 1,
            'title': 'Week 1',
            'goal': 'Daily speaking',
            'status': 'PUBLISHED',
          },
          'activities': [
            {
              'id': 301,
              'dayOfWeek': 2,
              'sortOrder': 1,
              'activityType': 'VOCABULARY',
              'title': 'Food words',
              'assignmentId': 99,
              'hasAssignment': true,
              'effectiveDeadlineAt': '2026-11-15T16:59:59Z',
            },
          ],
        },
      ];
      final weeks = (await repository.weekDetails(10)).dataOrNull!;
      expect(weeks.single.courseId, 10);
      expect(weeks.single.goal, 'Daily speaking');
      expect(weeks.single.activities.single.hasAssignment, isTrue);
      expect(weeks.single.activities.single.effectiveDeadlineAt, isNotNull);

      respond = (_) => {
        'id': 10,
        'name': 'Ended Course',
        'isActive': false,
        'status': 'ENDED',
      };
      final endedCourse = (await repository.course(10)).dataOrNull!;
      expect(endedCourse.isEnded, isTrue);
    },
  );
}
