import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';

import '../../domain/entities/learner_profile.dart';
import '../../domain/entities/today_plan.dart';
import '../../domain/repositories/adaptive_learning_repository.dart';
import '../adaptive_mapper.dart';
import '../data_sources/adaptive_learning_remote_data_source.dart';
import '../dto/adaptive_dtos.dart';

final class AdaptiveLearningRepositoryImpl
    implements AdaptiveLearningRepository {
  const AdaptiveLearningRepositoryImpl(this._remote);
  final AdaptiveLearningRemoteDataSource _remote;

  @override
  Future<Result<TodayPlan>> getTodayPlan({int? budgetMinutes}) => _call(
    () async {
      if (budgetMinutes != null && (budgetMinutes < 5 || budgetMinutes > 120)) {
        throw const AppFailure(
          code: AppErrorCode.validation,
          message: 'Budget must be between 5 and 120 minutes.',
        );
      }
      return mapTodayPlan(
        _data(await _remote.today(budgetMinutes: budgetMinutes)),
      );
    },
  );

  @override
  Future<Result<LearnerProfile>> getLearnerProfile() =>
      _call(() async => mapLearnerProfile(_data(await _remote.profile())));

  T _data<T>(AdaptiveEnvelopeDto<T> envelope) {
    if (envelope.success != true || envelope.data == null) {
      throw const FormatException('Invalid adaptive response.');
    }
    return envelope.data as T;
  }

  Future<Result<T>> _call<T>(Future<T> Function() operation) async {
    try {
      return Result.success(await operation());
    } on AppFailure catch (failure) {
      return Result.failure(failure);
    } on CheckedFromJsonException catch (_) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.parsing,
          message: 'Invalid adaptive response.',
        ),
      );
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }
}
