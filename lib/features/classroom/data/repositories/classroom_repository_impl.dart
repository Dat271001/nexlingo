import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';

import '../../domain/entities/classroom.dart';
import '../../domain/repositories/classroom_repository.dart';
import '../data_sources/classroom_material_files.dart';
import '../data_sources/classroom_remote_data_source.dart';
import '../dto/classroom_mapper.dart';

final class ClassroomRepositoryImpl implements ClassroomRepository {
  const ClassroomRepositoryImpl(
    this._remote,
    this._tokens, {
    ClassroomMaterialFiles files = const ClassroomMaterialFiles(),
  }) : _files = files;
  final ClassroomRemoteDataSource _remote;
  final TokenManager _tokens;
  final ClassroomMaterialFiles _files;

  static const _sessionFailure = AppFailure(
    code: AppErrorCode.unauthorized,
    message: 'Session changed',
  );
  static AppFailure _business(int code, [String? message]) => AppFailure(
    code: AppErrorCode.unknown,
    message: message ?? 'Classroom request rejected',
    cause: ClassroomFailure(code),
  );

  Future<Result<T>> _read<T>(
    Future<Map<String, dynamic>> Function() request,
    T Function(Object?) map,
  ) async {
    final revision = _tokens.sessionRevision;
    try {
      final json = await request();
      if (revision != _tokens.sessionRevision) {
        return const Result.failure(_sessionFailure);
      }
      if (json['success'] != true) {
        if (json['code'] case final int code) {
          return Result.failure(_business(code, json['message'] as String?));
        }
        throw const FormatException('Unsuccessful classroom response');
      }
      return Result.success(map(json['data']));
    } catch (error) {
      if (revision != _tokens.sessionRevision) {
        return const Result.failure(_sessionFailure);
      }
      return Result.failure(_failure(error));
    }
  }

  static AppFailure _failure(Object error) {
    if (error is DioException) {
      Object? body = error.response?.data;
      // Download failures may contain JSON text instead of a decoded map.
      if (body is String) {
        try {
          body = jsonDecode(body);
        } on FormatException {
          return ExceptionMapper.toFailure(error);
        }
      }
      if (body is Map<String, dynamic>) {
        if (body['code'] case final int code) {
          return _business(code, body['message'] as String?);
        }
      }
    }
    if (error is MaterialViewerException) {
      return _business(-1);
    }
    return ExceptionMapper.toFailure(error);
  }

  @override
  Future<Result<ClassroomPage<StudentCourse>>> courses({int page = 0}) =>
      _read(() => _remote.courses(page), (j) {
        final result = ClassroomMapper.page(j, ClassroomMapper.course);
        if (result.page != page) {
          throw const FormatException('Class page mismatch');
        }
        return result;
      });

  @override
  Future<Result<StudentCourse>> course(int id) async {
    final result = await _read(() => _remote.course(id), (j) {
      final course = ClassroomMapper.course(j);
      if (course.id != id) {
        throw const FormatException('Class identity mismatch');
      }
      return course;
    });
    // Allow ENDED courses (Alumni Mode) while still rejecting soft-deleted/inactive courses.
    if (result.dataOrNull?.active == false &&
        result.dataOrNull?.isEnded != true) {
      return Result.failure(_business(9008));
    }
    return result;
  }

  @override
  Future<Result<ClassroomPage<SyllabusLesson>>> syllabus(
    int courseId, {
    int page = 0,
  }) => _read(() => _remote.syllabus(courseId, page), (j) {
    final result = ClassroomMapper.page(j, ClassroomMapper.lesson);
    if (result.page != page ||
        result.items.any((item) => item.courseId != courseId)) {
      throw const FormatException('Syllabus identity mismatch');
    }
    return result;
  });

  @override
  Future<Result<List<ClassMaterial>>> materials(int courseId) =>
      _read(() => _remote.materials(courseId), (j) {
        final items = ClassroomMapper.list(
          j,
        ).map(ClassroomMapper.material).toList();
        if (items.any((item) => item.courseId != courseId)) {
          throw const FormatException('Material identity mismatch');
        }
        return List.unmodifiable(items);
      });

  @override
  Future<Result<void>> openMaterial(
    ClassMaterial material, {
    ClassroomOperation? operation,
  }) async {
    final revision = _tokens.sessionRevision;
    try {
      await _files.open(
        _remote.dio,
        material,
        () =>
            revision == _tokens.sessionRevision &&
            !(operation?.cancelled ?? false),
      );
      if (revision != _tokens.sessionRevision) {
        return const Result.failure(_sessionFailure);
      }
      return const Result.success(null);
    } catch (error) {
      if (revision != _tokens.sessionRevision) {
        return const Result.failure(_sessionFailure);
      }
      return Result.failure(_failure(error));
    }
  }

  @override
  Future<Result<ClassroomPage<CourseCatalogItem>>> catalog({int page = 0}) =>
      _read(() => _remote.catalog(page), (j) {
        final result = ClassroomMapper.page(j, ClassroomMapper.catalogItem);
        if (result.page != page) {
          throw const FormatException('Catalog page mismatch');
        }
        return result;
      });

  @override
  Future<Result<List<AvailableCourse>>> availableCourses() =>
      _read(_remote.availableCourses, (j) {
        final items = ClassroomMapper.list(
          j ?? const [],
        ).map(ClassroomMapper.availableCourse).toList(growable: false);
        return List.unmodifiable(items);
      });

  @override
  Future<Result<ClassroomPage<EnrollmentRequestItem>>> enrollmentRequests({
    String? status,
    int page = 0,
  }) => _read(() => _remote.enrollmentRequests(page, status: status), (j) {
    final result = ClassroomMapper.page(j, ClassroomMapper.enrollmentRequest);
    if (result.page != page) {
      throw const FormatException('Enrollment request page mismatch');
    }
    return result;
  });

  @override
  Future<Result<EnrollmentRequestItem>> requestEnrollment(
    int courseId, {
    String? message,
  }) => _read(
    () => _remote.requestEnrollment(courseId, message: message),
    ClassroomMapper.enrollmentRequest,
  );

  @override
  Future<Result<void>> cancelEnrollmentRequest(int requestId) => _read(
    () => _remote.cancelEnrollmentRequest(requestId),
    // BLOCKED_BY_BACKEND (BE-03): MD shows `data: null`; OpenAPI shows `EnrollmentRequestResponse`.
    // Accept both `null` and an object payload.
    (_) {},
  );

  @override
  Future<Result<List<CourseWeekDetail>>> weekDetails(int courseId) =>
      _read(() => _remote.weekDetails(courseId), (j) {
        final weeks = ClassroomMapper.list(j ?? const [])
            .map(ClassroomMapper.weekDetail)
            .where((w) => w.status.toUpperCase() == 'PUBLISHED')
            .toList(growable: false);
        if (weeks.any((w) => w.courseId != courseId)) {
          throw const FormatException('Course week identity mismatch');
        }
        return List.unmodifiable(weeks);
      });

  @override
  Future<Result<LiveSessionJoinResult>> joinLiveSession(
    int courseId,
    int activityId,
  ) => _read(() => _remote.joinLiveSession(courseId, activityId), (j) {
    final result = ClassroomMapper.liveSessionJoin(j);
    if (result.activityId != activityId) {
      throw const FormatException('Live activity identity mismatch');
    }
    return result;
  });

  @override
  Future<Result<CourseLeaderboard>> leaderboard(
    int courseId, {
    String period = 'COURSE',
    int? weekId,
  }) => _read(
    () => _remote.leaderboard(courseId, period: period, weekId: weekId),
    ClassroomMapper.leaderboard,
  );

  @override
  Future<Result<List<CourseReview>>> reviews(int courseId) => _read(
    () => _remote.reviews(courseId),
    (j) => List.unmodifiable(
      ClassroomMapper.list(j ?? const []).map(ClassroomMapper.review),
    ),
  );

  @override
  Future<Result<AssignmentExtensionInfo>> requestAssignmentExtension(
    int courseId,
    int assignmentId, {
    required DateTime requestedDeadline,
    String? reason,
  }) => _read(
    () => _remote.requestAssignmentExtension(
      courseId,
      assignmentId,
      requestedDeadline: requestedDeadline.toUtc().toIso8601String(),
      reason: reason,
    ),
    ClassroomMapper.extensionInfo,
  );
}
