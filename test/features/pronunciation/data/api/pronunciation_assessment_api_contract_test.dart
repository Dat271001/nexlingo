import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart';

void main() {
  test('assessment endpoint sends exact multipart fields and headers',
      () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final adapter = _MultipartCaptureAdapter();
    dio.httpClientAdapter = adapter;
    final api = PronunciationAssessmentApi(dio);
    final file = MultipartFile.fromBytes(
      <int>[1, 2, 3],
      filename: 'recording.wav',
      contentType: DioMediaType('audio', 'wav'),
    );

    await api.assessPronunciation(
      idempotencyKey: 'idem-1',
      clientId: 'client-1',
      requestId: 'request-1',
      targetText: 'Hello world',
      exerciseId: 'ex001',
      audio: file,
      cancelToken: CancelToken(),
      onSendProgress: (sent, total) {},
    );

    expect(adapter.path, '/api/v1/pronunciation/assess');
    expect(adapter.headers['Idempotency-Key'], 'idem-1');
    expect(adapter.headers['X-Client-ID'], 'client-1');
    expect(adapter.headers['X-Request-ID'], 'request-1');
    expect(adapter.formFields['target_text'], 'Hello world');
    expect(adapter.formFields['exercise_id'], 'ex001');
    expect(adapter.fileFieldNames, contains('audio'));
  });
}

final class _MultipartCaptureAdapter implements HttpClientAdapter {
  String? path;
  Map<String, dynamic> headers = const <String, dynamic>{};
  Map<String, String> formFields = const <String, String>{};
  List<String> fileFieldNames = const <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    path = options.path;
    headers = Map<String, dynamic>.from(options.headers);
    final formData = options.data as FormData;
    formFields = Map<String, String>.fromEntries(formData.fields);
    fileFieldNames = formData.files.map((entry) => entry.key).toList();
    return ResponseBody.fromString(
      '{"attemptId":"a","targetText":"Hello world","score":91,"classification":"CORRECT","confidence":0.86,"probabilities":{"WRONG":0.01,"NEARLY_CORRECT":0.13,"CORRECT":0.86},"model":{"name":"wav2vec2-pronunciation","version":"v1","dataFreezeVersion":"df1","scoreMappingVersion":"sm1"},"createdAt":"2026-07-15T13:32:09Z"}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
