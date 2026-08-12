import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_error_response_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart';

@LazySingleton(as: PronunciationAssessmentRepository)
final class PronunciationAssessmentRepositoryImpl
    implements PronunciationAssessmentRepository {
  const PronunciationAssessmentRepositoryImpl(this._api);

  final PronunciationAssessmentApi _api;

  @override
  Future<Result<AssessmentResult>> assessPronunciation(
    AssessmentSubmissionCommand command,
  ) async {
    try {
      final audioFile = File(command.audio.filePath);
      final multipartFile = await MultipartFile.fromFile(
        command.audio.filePath,
        filename: audioFile.uri.pathSegments.last,
        contentType: DioMediaType.parse(command.audio.format.mimeType),
      );
      final response = await _api.assessPronunciation(
        idempotencyKey: command.idempotencyKey,
        clientId: command.clientId,
        requestId: command.requestId,
        targetText: command.targetText,
        exerciseId: command.exerciseId,
        audio: multipartFile,
        cancelToken: command.cancelToken,
        onSendProgress: (sent, total) {
          if (total > 0) {
            command.onProgress?.call(sent / total);
          }
        },
      );
      return Result.success(response.toEntity());
    } on DioException catch (error) {
      return Result.failure(_mapPronunciationDioException(error));
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<AssessmentResult>> assessDialogueTurn(
    DialogueTurnAssessmentSubmissionCommand command,
  ) async {
    try {
      final multipartFile = await _multipartFile(command.audio);
      final response = await _api.assessDialogueTurn(
        dialogueId: command.dialogueId,
        turnId: command.turnId,
        idempotencyKey: command.idempotencyKey,
        clientId: command.clientId,
        requestId: command.requestId,
        audio: multipartFile,
        cancelToken: command.cancelToken,
        onSendProgress: (sent, total) {
          if (total > 0) {
            command.onProgress?.call(sent / total);
          }
        },
      );
      return Result.success(response.toEntity());
    } on DioException catch (error) {
      return Result.failure(_mapPronunciationDioException(error));
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  Future<MultipartFile> _multipartFile(RecordedAudio audio) async {
    final audioFile = File(audio.filePath);
    return MultipartFile.fromFile(
      audio.filePath,
      filename: audioFile.uri.pathSegments.last,
      contentType: DioMediaType.parse(audio.format.mimeType),
    );
  }

  AppFailure _mapPronunciationDioException(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final response = PronunciationErrorResponseDto.fromJson(data);
      return AppFailure(
        code: _appErrorCodeForStatus(error.response?.statusCode),
        message: response.message,
        cause: response.toDetails(),
      );
    }
    return ExceptionMapper.toFailure(error);
  }

  AppErrorCode _appErrorCodeForStatus(int? statusCode) {
    if (statusCode == 400 || statusCode == 413 || statusCode == 415) {
      return AppErrorCode.validation;
    }
    if (statusCode != null && statusCode >= 500) {
      return AppErrorCode.server;
    }
    return AppErrorCode.unknown;
  }
}
