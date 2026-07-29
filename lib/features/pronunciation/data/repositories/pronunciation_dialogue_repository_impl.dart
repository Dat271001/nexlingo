import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/storage/client_id_store.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_error_response_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';

@LazySingleton(as: PronunciationDialogueRepository)
final class PronunciationDialogueRepositoryImpl
    implements PronunciationDialogueRepository {
  const PronunciationDialogueRepositoryImpl(this._api, this._clientIdStore);

  final PronunciationAssessmentApi _api;
  final ClientIdStore _clientIdStore;

  @override
  Future<Result<PronunciationDialoguePage>> getDialogues(
    DialogueQuery query,
  ) async {
    if (query.page < 1 || query.pageSize < 1 || query.pageSize > 100) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Tham số phân trang không hợp lệ.',
        ),
      );
    }
    try {
      final clientId = await _clientIdStore.readOrCreateClientId();
      final response = await _api.listDialogues(
        clientId: clientId,
        page: query.page,
        pageSize: query.pageSize,
        difficulty: query.difficulty,
        topic: query.topic,
        search: query.search,
      );
      return Result.success(response.toEntity());
    } on DioException catch (error) {
      return Result.failure(_mapPronunciationDioException(error));
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<PronunciationDialogueDetail>> getDialogueDetail(
    String dialogueId,
  ) async {
    try {
      final clientId = await _clientIdStore.readOrCreateClientId();
      final response = await _api.getDialogue(dialogueId, clientId: clientId);
      return Result.success(response.toEntity());
    } on DioException catch (error) {
      return Result.failure(_mapPronunciationDioException(error));
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  AppFailure _mapPronunciationDioException(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final response = PronunciationErrorResponseDto.fromJson(data);
      return AppFailure(
        code: _appErrorCodeForStatus(error.response?.statusCode),
        message: _messageFor(response.code, response.message),
        cause: response.toDetails(),
      );
    }
    return ExceptionMapper.toFailure(error);
  }

  AppErrorCode _appErrorCodeForStatus(int? statusCode) {
    if (statusCode == 400 || statusCode == 404) {
      return AppErrorCode.validation;
    }
    if (statusCode != null && statusCode >= 500) {
      return AppErrorCode.server;
    }
    return AppErrorCode.unknown;
  }

  String _messageFor(String code, String fallback) {
    return switch (code) {
      'DIALOGUE_NOT_FOUND' => 'Không tìm thấy đoạn hội thoại này.',
      'DIALOGUE_TURN_NOT_FOUND' => 'Không tìm thấy lượt thoại cần luyện.',
      'DIALOGUE_TURN_NOT_ASSESSABLE' =>
        'LÆ°á»£t nÃ y lÃ  lá»i thoáº¡i máº«u, báº¡n chá»‰ cáº§n luyá»‡n cÃ¡c lÆ°á»£t cá»§a mÃ¬nh.',
      _ => fallback,
    };
  }
}
