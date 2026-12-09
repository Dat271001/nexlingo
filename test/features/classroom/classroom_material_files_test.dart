import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/classroom/data/data_sources/classroom_material_files.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'classroom_fixtures.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;
  @override
  Future<String?> getTemporaryPath() async => path;
}

class _ContentAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  int status = 200;
  List<int> bytes = utf8.encode('%PDF-1.7\nclassroom fixture');
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromBytes(
      bytes,
      status,
      headers: {
        Headers.contentLengthHeader: ['${bytes.length}'],
        Headers.contentTypeHeader: ['application/pdf'],
        if (status == 302) 'location': ['https://untrusted.example/file'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late PathProviderPlatform oldPaths;
  late Dio dio;
  late _ContentAdapter adapter;
  final opened = <String>[];
  const files = ClassroomMaterialFiles();
  var viewerStatus = 0;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('nexlingo_classroom_test_');
    oldPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(root.path);
    opened.clear();
    viewerStatus = 0;
    adapter = _ContentAdapter();
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://backend.example',
        headers: {'Authorization': 'Bearer test-only'},
      ),
    )..httpClientAdapter = adapter;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('open_file'), (
          call,
        ) async {
          final args = call.arguments as Map<Object?, Object?>;
          opened.add(args['file_path']! as String);
          return jsonEncode({'type': viewerStatus, 'message': 'fixture'});
        });
  });
  tearDown(() async {
    dio.close();
    PathProviderPlatform.instance = oldPaths;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('open_file'), null);
    if (await root.exists()) await root.delete(recursive: true);
  });
  test(
    'authenticated content opens as a private file and is purged at logout',
    () async {
      await files.open(dio, materialFixture, () => true);
      expect(
        adapter.requests.single.path,
        '/api/v1/courses/10/materials/7/view',
      );
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer test-only',
      );
      expect(adapter.requests.single.followRedirects, isFalse);
      expect(opened.single, startsWith(root.path));
      expect(opened.single, endsWith('7.pdf'));
      expect(await File(opened.single).readAsBytes(), adapter.bytes);
      await ClassroomMaterialFiles.purge();
      expect(await File(opened.single).exists(), isFalse);
    },
  );
  test('cancelled route/session never downloads or opens a viewer', () async {
    await expectLater(
      files.open(dio, materialFixture, () => false),
      throwsA(isA<MaterialSessionException>()),
    );
    expect(adapter.requests, isEmpty);
    expect(opened, isEmpty);
  });
  test(
    'redirects never forward authenticated content to external hosts',
    () async {
      adapter.status = 302;
      await expectLater(
        files.open(dio, materialFixture, () => true),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests.length, 1);
      expect(opened, isEmpty);
      expect(
        await Directory('${root.path}/classroom_materials').list().length,
        0,
      );
    },
  );
  test(
    'empty content and unavailable viewers remove temporary files',
    () async {
      adapter.bytes = [];
      await expectLater(
        files.open(dio, materialFixture, () => true),
        throwsFormatException,
      );
      expect(opened, isEmpty);
      adapter.bytes = utf8.encode('%PDF-1.7');
      viewerStatus = -1;
      await expectLater(
        files.open(dio, materialFixture, () => true),
        throwsA(isA<MaterialViewerException>()),
      );
      expect(
        await Directory('${root.path}/classroom_materials').list().length,
        0,
      );
    },
  );
}
