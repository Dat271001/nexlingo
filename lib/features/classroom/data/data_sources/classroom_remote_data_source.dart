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
}
