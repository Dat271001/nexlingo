import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

enum RoadmapLoadStatus { initial, loading, loaded, refreshing, failure }

final class RoadmapState {
  const RoadmapState({
    this.status = RoadmapLoadStatus.initial,
    this.progress,
    this.failure,
  });

  final RoadmapLoadStatus status;
  final RoadmapProgress? progress;
  final AppFailure? failure;
}

final class RoadmapCubit extends Cubit<RoadmapState> {
  RoadmapCubit({required OnboardingRepository repository})
    : _repository = repository,
      super(const RoadmapState());

  final OnboardingRepository _repository;
  Future<void>? _request;

  Future<void> load() {
    if (isClosed) return Future.value();
    return _request ??= _load().whenComplete(() => _request = null);
  }

  Future<void> _load() async {
    final previous = state.progress;
    emit(
      RoadmapState(
        status: previous == null
            ? RoadmapLoadStatus.loading
            : RoadmapLoadStatus.refreshing,
        progress: previous,
      ),
    );
    final result = await _repository.getRoadmapProgress();
    if (isClosed) return;
    emit(
      RoadmapState(
        status: result.isSuccess
            ? RoadmapLoadStatus.loaded
            : RoadmapLoadStatus.failure,
        progress: result.dataOrNull ?? previous,
        failure: result.failureOrNull,
      ),
    );
  }
}
