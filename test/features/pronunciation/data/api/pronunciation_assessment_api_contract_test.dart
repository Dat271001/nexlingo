import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_response_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';

void main() {
  test(
    'assessment endpoint sends exact multipart fields and headers',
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
    },
  );

  test('assessment response maps content match diagnostics additively', () {
    final dto = AssessmentResponseDto.fromJson(contentGatedAssessmentJson);

    final result = dto.toEntity();

    expect(result.score, 20);
    expect(result.contentMatch?.status, ContentMatchStatus.mismatched);
    expect(result.contentMatch?.recognizedText, 'i would like coffee');
    expect(result.rawPronunciationScore, 78);
    expect(result.finalScore, 20);
    expect(
      result.scoreStatus,
      PronunciationScoreStatus.rejectedContentMismatch,
    );
    expect(result.contentMatch?.missingWords.single.word, 'i');
    expect(result.contentMatch?.extraWords.single.word, 'i');
  });

  test('unknown content status maps to unverifiable', () {
    final json = Map<String, Object?>.from(contentGatedAssessmentJson);
    json['contentMatch'] = Map<String, Object?>.from(
      json['contentMatch']! as Map<String, Object?>,
    )..['status'] = 'NEW_STATUS';

    final result = AssessmentResponseDto.fromJson(json).toEntity();

    expect(result.contentMatch?.status, ContentMatchStatus.unverifiable);
  });
}

const contentGatedAssessmentJson = <String, Object?>{
  'attemptId': 'attempt-1',
  'targetText': 'I think this is good',
  'score': 20,
  'classification': 'WRONG',
  'confidence': 0.86,
  'probabilities': <String, Object?>{
    'WRONG': 0.04,
    'NEARLY_CORRECT': 0.86,
    'CORRECT': 0.10,
  },
  'model': <String, Object?>{
    'name': 'wav2vec2-pronunciation',
    'version': 'v1',
    'dataFreezeVersion': 'df1',
    'scoreMappingVersion': 'sm1',
  },
  'contentMatch': <String, Object?>{
    'version': 'content-match-gate-v1',
    'status': 'MISMATCHED',
    'recognizedText': 'i would like coffee',
    'normalizedTargetText': 'i think this is good',
    'normalizedRecognizedText': 'i would like coffee',
    'asrConfidence': 0.82,
    'alignmentConfidence': 0.13,
    'wordErrorRate': 1.0,
    'characterErrorRate': 0.91,
    'targetWordCoverage': 0.0,
    'matchedWordRatio': 0.0,
    'missingWordRatio': 1.0,
    'substitutionRatio': 0.0,
    'extraWordRatio': 1.0,
    'speechCoverage': 0.91,
    'wordOperations': <Object?>[],
    'missingWords': <Object?>[
      <String, Object?>{'targetIndex': 0, 'word': 'i'},
    ],
    'substitutedWords': <Object?>[],
    'extraWords': <Object?>[
      <String, Object?>{'recognizedIndex': 0, 'word': 'i'},
    ],
  },
  'rawPronunciationScore': 78,
  'rawPronunciationClassification': 'NEARLY_CORRECT',
  'rawPronunciationConfidence': 0.86,
  'rawPronunciationProbabilities': <String, Object?>{
    'WRONG': 0.04,
    'NEARLY_CORRECT': 0.86,
    'CORRECT': 0.10,
  },
  'finalScore': 20,
  'finalClassification': 'WRONG',
  'scoreValid': true,
  'scoreStatus': 'REJECTED_CONTENT_MISMATCH',
  'createdAt': '2026-07-15T13:32:09Z',
};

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
