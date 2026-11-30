import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';

import '../../domain/entities/today_plan.dart';
import '../../domain/repositories/adaptive_learning_repository.dart';

enum TodayPlanStatus {
  initial,
  loading,
  data,
  refreshing,
  empty,
  completed,
  failure,
}

final class TodayPlanState {
  const TodayPlanState({
    this.status = TodayPlanStatus.initial,
    this.plan,
    this.failure,
  });
  final TodayPlanStatus status;
  final TodayPlan? plan;
  final AppFailure? failure;
  bool get busy =>
      status == TodayPlanStatus.loading || status == TodayPlanStatus.refreshing;
}

final class TodayPlanCubit extends Cubit<TodayPlanState> {
  TodayPlanCubit(this._repository) : super(const TodayPlanState());
  final AdaptiveLearningRepository _repository;
  Future<void>? _request;

  Future<void> ensureLoaded() => state.status == TodayPlanStatus.initial
      ? refresh()
      : (_request ?? Future.value());

  // One authoritative read at a time; both Home and detail await the same request.
  Future<void> refresh() {
    if (isClosed) return Future.value();
    return _request ??= _load().whenComplete(() => _request = null);
  }

  Future<void> _load() async {
    final previous = state.plan;
    emit(
      TodayPlanState(
        status: previous == null
            ? TodayPlanStatus.loading
            : TodayPlanStatus.refreshing,
        plan: previous,
      ),
    );
    final Result<TodayPlan> result;
    try {
      result = await _repository.getTodayPlan();
    } catch (error) {
      if (!isClosed) {
        emit(
          TodayPlanState(
            status: TodayPlanStatus.failure,
            plan: previous,
            failure: ExceptionMapper.toFailure(error),
          ),
        );
      }
      return;
    }
    if (isClosed) return;
    final plan = result.dataOrNull ?? previous;
    emit(
      TodayPlanState(
        plan: plan,
        failure: result.failureOrNull,
        status: result.isFailure
            ? TodayPlanStatus.failure
            : plan!.isCompleted
            ? TodayPlanStatus.completed
            : plan.activities.isEmpty
            ? TodayPlanStatus.empty
            : TodayPlanStatus.data,
      ),
    );
  }
}
