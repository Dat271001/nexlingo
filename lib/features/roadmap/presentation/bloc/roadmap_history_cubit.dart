import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import '../../domain/roadmap_history.dart';

final class RoadmapHistoryState {
  const RoadmapHistoryState({
    this.versions = const [],
    this.detail,
    this.loading = false,
    this.failure,
    this.loaded = false,
  });
  final List<RoadmapVersion> versions;
  final HistoricalRoadmap? detail;
  final bool loading, loaded;
  final AppFailure? failure;
}

final class RoadmapHistoryCubit extends Cubit<RoadmapHistoryState> {
  RoadmapHistoryCubit(this.repository, this.version)
    : super(const RoadmapHistoryState());
  final RoadmapHistoryRepository repository;
  final int? version;
  Future<void>? _request;
  Future<void> load() =>
      _request ??= _load().whenComplete(() => _request = null);
  Future<void> _load() async {
    if (isClosed) return;
    emit(
      RoadmapHistoryState(
        versions: state.versions,
        detail: state.detail,
        loading: true,
        loaded: state.loaded,
      ),
    );
    if (version case final id?) {
      final result = await repository.version(id);
      if (!isClosed) {
        emit(
          RoadmapHistoryState(
            detail: result.dataOrNull ?? state.detail,
            loaded: true,
            failure: result.failureOrNull,
          ),
        );
      }
    } else {
      final result = await repository.versions();
      if (!isClosed) {
        emit(
          RoadmapHistoryState(
            versions: result.dataOrNull ?? state.versions,
            loaded: true,
            failure: result.failureOrNull,
          ),
        );
      }
    }
  }
}
