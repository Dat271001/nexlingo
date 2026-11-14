import 'package:dio/dio.dart';

final class ClassroomRemoteDataSource {
  const ClassroomRemoteDataSource(this.dio);
  final Dio dio;

  Future<Map<String, dynamic>> read(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final response = await dio.get<Map<String, dynamic>>(
      '/api/v1$path',
      queryParameters: query,
    );
    return response.data ??
        (throw const FormatException('Missing classroom response'));
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/api/v1$path',
      data: data,
    );
    return response.data ??
        (throw const FormatException('Missing classroom response'));
  }

  Future<Map<String, dynamic>> delete(String path) async {
    final response = await dio.delete<Map<String, dynamic>>('/api/v1$path');
    return response.data ??
        (throw const FormatException('Missing classroom response'));
  }

  Future<Map<String, dynamic>> courses(int page) =>
      read('/student/courses', query: {'page': page, 'size': 20});

  Future<Map<String, dynamic>> course(int id) {
    if (id <= 0) throw ArgumentError.value(id, 'courseId');
    return read('/student/courses/$id');
  }

  Future<Map<String, dynamic>> syllabus(int id, int page) =>
      read('/courses/$id/syllabus', query: {'page': page, 'size': 20});

  Future<Map<String, dynamic>> materials(int id) =>
      read('/courses/$id/materials');

  Future<Map<String, dynamic>> availableCourses() =>
      read('/student/courses/available');

  Future<Map<String, dynamic>> catalog(int page) =>
      read('/student/courses/catalog', query: {'page': page, 'size': 20});

  Future<Map<String, dynamic>> enrollmentRequests(int page, {String? status}) =>
      read(
        '/student/enrollment-requests',
        query: {
          if (status != null && status.isNotEmpty) 'status': status,
          'page': page,
          'size': 20,
        },
      );

  Future<Map<String, dynamic>> requestEnrollment(
    int courseId, {
    String? message,
  }) => post(
    '/student/courses/$courseId/enrollment-requests',
    data: {
      if (message != null && message.trim().isNotEmpty)
        'message': message.trim(),
    },
  );

  Future<Map<String, dynamic>> cancelEnrollmentRequest(int requestId) =>
      delete('/student/enrollment-requests/$requestId');

  Future<Map<String, dynamic>> weekDetails(int courseId) =>
      read('/student/courses/$courseId/weeks');

  Future<Map<String, dynamic>> joinLiveSession(int courseId, int activityId) =>
      post('/student/courses/$courseId/activities/$activityId/join-live');

  Future<Map<String, dynamic>> leaderboard(
    int courseId, {
    String period = 'COURSE',
    int? weekId,
  }) => read(
    '/student/courses/$courseId/leaderboard',
    query: {'period': period, 'weekId': ?weekId},
  );

  Future<Map<String, dynamic>> reviews(int courseId) =>
      read('/student/courses/$courseId/reviews');

  Future<Map<String, dynamic>> requestAssignmentExtension(
    int courseId,
    int assignmentId, {
    required String requestedDeadline,
    String? reason,
  }) => post(
    '/student/courses/$courseId/assignments/$assignmentId/extension',
    data: {
      'requestedDeadline': requestedDeadline,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    },
  );
}
