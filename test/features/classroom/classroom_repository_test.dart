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
  late FutureOr<Object> Function(RequestOptions) respond;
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
}
