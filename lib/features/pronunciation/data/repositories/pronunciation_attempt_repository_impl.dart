import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';

@LazySingleton(as: PronunciationAttemptRepository)
final class PronunciationAttemptRepositoryImpl
    implements PronunciationAttemptRepository {
  const PronunciationAttemptRepositoryImpl(this._api);

  final PronunciationAssessmentApi _api;

  @override
  Future<Result<PronunciationAttemptPage>> listAttempts(
    PronunciationAttemptQuery query,
  ) async {
    if (query.page < 1 || query.pageSize < 1 || query.pageSize > 100) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Pagination parameters are invalid.',
        ),
      );
    }
    try {
      final response = await _api.listAttempts(
        page: query.page,
        pageSize: query.pageSize,
        status: _statusToApi(query.status),
        classification: query.classification?.toApiString(),
        exerciseId: query.exerciseId,
        dateFrom: query.dateFrom?.toUtc().toIso8601String(),
        dateTo: query.dateTo?.toUtc().toIso8601String(),
        sortBy: _sortByToApi(query.sortBy),
        sortDirection: _sortDirectionToApi(query.sortDirection),
      );
      return Result.success(response.toEntity());
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<PronunciationAttemptDetail>> getAttempt(
    String attemptId,
  ) async {
    try {
      final response = await _api.getAttempt(attemptId);
      return Result.success(response.toEntity());
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  String? _statusToApi(PronunciationAttemptStatus? status) {
    return switch (status) {
      null => null,
      PronunciationAttemptStatus.completed => 'COMPLETED',
      PronunciationAttemptStatus.failed => 'FAILED',
      PronunciationAttemptStatus.processing => 'PROCESSING',
      PronunciationAttemptStatus.unknown => null,
    };
  }

  String _sortByToApi(AttemptSortBy sortBy) {
    return switch (sortBy) {
      AttemptSortBy.createdAt => 'createdAt',
      AttemptSortBy.completedAt => 'completedAt',
    };
  }

  String _sortDirectionToApi(SortDirection direction) {
    return switch (direction) {
      SortDirection.asc => 'asc',
      SortDirection.desc => 'desc',
    };
  }
}
