import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum PronunciationRuleDetailStatus {
  initial,
  loading,
  ready,
  failure,
  invalidRoute,
}

final class PronunciationRuleDetailState {
  const PronunciationRuleDetailState({
    required this.status,
    this.detail,
    this.error,
  });

  const PronunciationRuleDetailState.initial()
    : status = PronunciationRuleDetailStatus.initial,
      detail = null,
      error = null;

  final PronunciationRuleDetailStatus status;
  final PronunciationRuleDetail? detail;
  final AppFailure? error;

  bool get isError => status == PronunciationRuleDetailStatus.failure;
}

final class PronunciationRuleDetailCubit
    extends Cubit<PronunciationRuleDetailState> {
  PronunciationRuleDetailCubit({
    required PronunciationLearningRepository repository,
  }) : _repository = repository,
       super(const PronunciationRuleDetailState.initial());

  final PronunciationLearningRepository _repository;
  int _loadGeneration = 0;

  Future<void> load(int ruleId) async {
    if (ruleId <= 0) {
      _loadGeneration += 1;
      emit(
        const PronunciationRuleDetailState(
          status: PronunciationRuleDetailStatus.invalidRoute,
        ),
      );
      return;
    }

    final generation = ++_loadGeneration;
    emit(
      const PronunciationRuleDetailState(
        status: PronunciationRuleDetailStatus.loading,
      ),
    );

    final result = await _repository.getRuleDetail(ruleId);
    if (isClosed || generation != _loadGeneration) {
      return;
    }

    emit(
      result.fold(
        onSuccess: (detail) => PronunciationRuleDetailState(
          status: PronunciationRuleDetailStatus.ready,
          detail: detail,
        ),
        onFailure: (error) => PronunciationRuleDetailState(
          status: PronunciationRuleDetailStatus.failure,
          error: error,
        ),
      ),
    );
  }
}
