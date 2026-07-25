import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_model_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/probabilities_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_failure_details.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart';

class MockPronunciationAssessmentApi extends Mock
    implements PronunciationAssessmentApi {}

class FakeMultipartFile extends Fake implements MultipartFile {}

void main() {
  late MockPronunciationAssessmentApi mockApi;
  late PronunciationAssessmentRepositoryImpl repository;
  late Directory tempDirectory;
  late RecordedAudio audio;

  const responseDto = AssessmentResponseDto(
    attemptId: 'attempt-123',
    targetText: 'Hello',
    score: 91,
    classification: 'CORRECT',
    confidence: 0.86,
    probabilities: ProbabilitiesResponseDto(
      wrong: 0.01,
      nearlyCorrect: 0.13,
      correct: 0.86,
    ),
    model: AssessmentModelDto(
      name: 'wav2vec2-pronunciation',
      version: 'v1',
      dataFreezeVersion: 'df1',
      scoreMappingVersion: 'sm1',
    ),
    createdAt: '2026-07-15T13:32:09Z',
  );

  setUpAll(() {
    registerFallbackValue(FakeMultipartFile());
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'pronunciation_test_',
    );
    final audioFile = File(
      '${tempDirectory.path}${Platform.pathSeparator}test.wav',
    );
    await audioFile.writeAsBytes(<int>[1, 2, 3]);
    audio = RecordedAudio(
      filePath: audioFile.path,
      duration: const Duration(seconds: 2),
      format: AudioFormat.standard(),
    );
    mockApi = MockPronunciationAssessmentApi();
    repository = PronunciationAssessmentRepositoryImpl(mockApi);
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  AssessmentSubmissionCommand command({
    CancelToken? cancelToken,
    void Function(double progress)? onProgress,
  }) {
    return AssessmentSubmissionCommand(
      targetText: 'Hello',
      exerciseId: 'ex001',
      audio: audio,
      idempotencyKey: 'idem-1',
      clientId: 'client-1',
      requestId: 'request-1',
      cancelToken: cancelToken,
      onProgress: onProgress,
    );
  }

  void whenAssessmentCallThrows(Object error) {
    when(
      () => mockApi.assessPronunciation(
        idempotencyKey: any(named: 'idempotencyKey'),
        clientId: any(named: 'clientId'),
        requestId: any(named: 'requestId'),
        targetText: any(named: 'targetText'),
        exerciseId: any(named: 'exerciseId'),
        audio: any(named: 'audio'),
        cancelToken: any(named: 'cancelToken'),
        onSendProgress: any(named: 'onSendProgress'),
      ),
    ).thenThrow(error);
  }

  group('PronunciationAssessmentRepositoryImpl', () {
    test(
      'passes idempotency, client, request, progress, and cancel token to API',
      () async {
        final cancelToken = CancelToken();
        final submission = command(
          cancelToken: cancelToken,
          onProgress: (_) {},
        );
        when(
          () => mockApi.assessPronunciation(
            idempotencyKey: any(named: 'idempotencyKey'),
            clientId: any(named: 'clientId'),
            requestId: any(named: 'requestId'),
            targetText: any(named: 'targetText'),
            exerciseId: any(named: 'exerciseId'),
            audio: any(named: 'audio'),
            cancelToken: any(named: 'cancelToken'),
            onSendProgress: any(named: 'onSendProgress'),
          ),
        ).thenAnswer((_) async => responseDto);

        final result = await repository.assessPronunciation(submission);

        expect(result.isSuccess, isTrue);
        verify(
          () => mockApi.assessPronunciation(
            idempotencyKey: 'idem-1',
            clientId: 'client-1',
            requestId: 'request-1',
            targetText: 'Hello',
            exerciseId: 'ex001',
            audio: any(named: 'audio'),
            cancelToken: cancelToken,
            onSendProgress: any(named: 'onSendProgress'),
          ),
        ).called(1);
      },
    );

    test('reports normalized send progress', () async {
      final progress = <double>[];
      when(
        () => mockApi.assessPronunciation(
          idempotencyKey: any(named: 'idempotencyKey'),
          clientId: any(named: 'clientId'),
          requestId: any(named: 'requestId'),
          targetText: any(named: 'targetText'),
          exerciseId: any(named: 'exerciseId'),
          audio: any(named: 'audio'),
          cancelToken: any(named: 'cancelToken'),
          onSendProgress: any(named: 'onSendProgress'),
        ),
      ).thenAnswer((invocation) async {
        final callback =
            invocation.namedArguments[#onSendProgress] as ProgressCallback?;
        callback?.call(25, 100);
        callback?.call(1, 0);
        return responseDto;
      });

      await repository.assessPronunciation(command(onProgress: progress.add));

      expect(progress, <double>[0.25]);
    });

    test('maps MODEL_NOT_READY to pronunciation failure details', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
        response: Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
          statusCode: 503,
          data: <String, dynamic>{
            'code': 'MODEL_NOT_READY',
            'message': 'Assessment is temporarily unavailable.',
            'retryable': true,
          },
        ),
      );
      whenAssessmentCallThrows(exception);

      final result = await repository.assessPronunciation(command());

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull?.cause, isA<PronunciationFailureDetails>());
    });

    test('maps REQUEST_IN_PROGRESS with attempt ID', () async {
      whenAssessmentCallThrows(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/pronunciation/assess'),
          response: Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(
              path: '/api/v1/pronunciation/assess',
            ),
            statusCode: 400,
            data: <String, dynamic>{
              'code': 'REQUEST_IN_PROGRESS',
              'message': 'Request is already in progress.',
              'retryable': true,
              'attemptId': 'attempt-1',
              'requestId': 'request-1',
            },
          ),
        ),
      );

      final result = await repository.assessPronunciation(command());
      final details =
          result.failureOrNull?.cause as PronunciationFailureDetails;

      expect(details.code, 'REQUEST_IN_PROGRESS');
      expect(details.attemptId, 'attempt-1');
    });

    test(
      'maps EMPTY_AUDIO and UNSUPPORTED_AUDIO as validation failures',
      () async {
        for (final code in <String>['EMPTY_AUDIO', 'UNSUPPORTED_AUDIO']) {
          whenAssessmentCallThrows(
            DioException(
              requestOptions: RequestOptions(
                path: '/api/v1/pronunciation/assess',
              ),
              response: Response<Map<String, dynamic>>(
                requestOptions: RequestOptions(
                  path: '/api/v1/pronunciation/assess',
                ),
                statusCode: code == 'EMPTY_AUDIO' ? 400 : 415,
                data: <String, dynamic>{
                  'code': code,
                  'message': 'Audio request failed.',
                },
              ),
            ),
          );

          final result = await repository.assessPronunciation(command());

          expect(result.isFailure, isTrue);
          expect(result.failureOrNull?.message, 'Audio request failed.');
          expect(result.failureOrNull?.code, AppErrorCode.validation);
        }
      },
    );

    test(
      'maps ASSESSMENT_UNAVAILABLE as retryable preserved-recording failure',
      () async {
        whenAssessmentCallThrows(
          DioException(
            requestOptions: RequestOptions(
              path: '/api/v1/pronunciation/assess',
            ),
            response: Response<Map<String, dynamic>>(
              requestOptions: RequestOptions(
                path: '/api/v1/pronunciation/assess',
              ),
              statusCode: 503,
              data: <String, dynamic>{
                'code': 'ASSESSMENT_UNAVAILABLE',
                'message': 'Assessment service is unavailable.',
                'retryable': true,
                'attemptId': 'attempt-1',
                'requestId': 'request-1',
              },
            ),
          ),
        );

        final result = await repository.assessPronunciation(command());
        final details =
            result.failureOrNull?.cause as PronunciationFailureDetails;

        expect(details.preservesRecording, isTrue);
        expect(details.retryable, isTrue);
      },
    );

    test(
      'maps cancel token cancellation without fake Backend result',
      () async {
        whenAssessmentCallThrows(
          DioException(
            requestOptions: RequestOptions(
              path: '/api/v1/pronunciation/assess',
            ),
            type: DioExceptionType.cancel,
          ),
        );

        final result = await repository.assessPronunciation(command());

        expect(result.isFailure, isTrue);
        expect(result.dataOrNull, isNull);
      },
    );

    test('maps malformed JSON as parsing failure', () async {
      whenAssessmentCallThrows(const FormatException('bad response'));

      final result = await repository.assessPronunciation(command());

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull?.code, AppErrorCode.parsing);
    });
  });
}
