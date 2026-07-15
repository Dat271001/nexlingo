import 'dart:io';

import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart' as http_parser;
import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/app_failure_extensions.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart';

@LazySingleton(as: PronunciationAssessmentRepository)
final class PronunciationAssessmentRepositoryImpl
    implements PronunciationAssessmentRepository {
  const PronunciationAssessmentRepositoryImpl(this._api, this._dio);

  final PronunciationAssessmentApi _api;
  final Dio _dio;

  @override
  Future<Result<AssessmentResult>> assessPronunciation({
    required String targetText,
    required RecordedAudio audio,
    void Function(double progress)? onProgress,
  }) async {
    CancelToken? cancelToken;
    try {
      final audioFile = File(audio.filePath);

      // Create multipart file from path (stream-based, memory efficient)
      final multipartFile = await MultipartFile.fromFile(
        audio.filePath,
        filename: audioFile.uri.pathSegments.last,
        contentType: http_parser.MediaType.parse(audio.format.mimeType),
      );

      // Configure cancel token for potential cancellation
      cancelToken = CancelToken();

      // Note: Progress callback would be configured via Dio interceptor
      // For now, we omit it as BaseOptions doesn't support onSendProgress directly

      final response = await _api.assessPronunciation(
        targetText: targetText,
        audio: multipartFile,
      );

      return Result.success(response.toEntity());
    } on DioException catch (e) {
      return Result.failure(_mapDioException(e));
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  AppFailure _mapDioException(DioException e) {
    // Handle MODEL_NOT_READY (503) specially
    if (e.response?.statusCode == 503) {
      final errorCode = e.response?.data?['code'] as String?;
      if (errorCode == 'MODEL_NOT_READY') {
        return AppFailureExtensions.modelNotReady();
      }
    }

    // Handle specific HTTP status codes
    switch (e.response?.statusCode) {
      case 400:
        final message =
            e.response?.data?['message'] as String? ?? 'Invalid input';
        return AppFailure(
          code: AppErrorCode.validation,
          message: message,
        );
      case 413:
        return AppFailureExtensions.payloadTooLarge('Recording is too long');
      case 415:
        return AppFailureExtensions.unsupportedMediaType(
          'Audio format not supported',
        );
      case null:
        // Handle timeout errors
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout) {
          return AppFailure(
              code: AppErrorCode.timeout, message: 'Request timeout');
        }
        // Handle connection errors
        if (e.type == DioExceptionType.connectionError) {
          return AppFailure(
            code: AppErrorCode.networkUnavailable,
            message: 'Network connection error',
          );
        }
        return ExceptionMapper.toFailure(e);
      default:
        return ExceptionMapper.toFailure(e);
    }
  }
}
