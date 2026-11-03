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
  static AppFailure _business(int code) => AppFailure(
    code: AppErrorCode.unknown,
    message: 'Classroom request rejected',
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
          return Result.failure(_business(code));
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
          return _business(code);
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
    if (result.dataOrNull?.active == false) {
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
}
