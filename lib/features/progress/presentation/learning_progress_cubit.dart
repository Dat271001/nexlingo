import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import '../domain/learning_progress.dart';

final class ProgressSection<T> {
  const ProgressSection({this.data, this.loading = false, this.failure});
  final T? data;
  final bool loading;
  final AppFailure? failure;
  bool get needsPlacement =>
      failure?.cause is ProgressFailureDetails &&
      (failure!.cause! as ProgressFailureDetails).code == 5017;
}

final class LearningProgressState {
  const LearningProgressState({
    this.profile = const ProgressSection(),
    this.summary = const ProgressSection(),
    this.milestones = const ProgressSection(),
    this.range = ProgressRange.week,
    this.histories = const {},
  });
  final ProgressSection<LearnerProfile> profile;
  final ProgressSection<LearningProgressSummary> summary;
  final ProgressSection<LearningMilestones> milestones;
  final ProgressRange range;
  final Map<ProgressRange, ProgressSection<LearningProgressHistory>> histories;
  ProgressSection<LearningProgressHistory> get history =>
      histories[range] ?? const ProgressSection();
  bool get needsPlacement =>
      profile.needsPlacement ||
      summary.needsPlacement ||
      history.needsPlacement ||
      milestones.needsPlacement;

  LearningProgressState copyWith({
    ProgressSection<LearnerProfile>? profile,
    ProgressSection<LearningProgressSummary>? summary,
    ProgressSection<LearningMilestones>? milestones,
    ProgressRange? range,
    Map<ProgressRange, ProgressSection<LearningProgressHistory>>? histories,
  }) => LearningProgressState(
    profile: profile ?? this.profile,
    summary: summary ?? this.summary,
    milestones: milestones ?? this.milestones,
    range: range ?? this.range,
    histories: histories ?? this.histories,
  );
}

final class LearningProgressCubit extends Cubit<LearningProgressState> {
  LearningProgressCubit(
    this.repository, {
    LearningProgressSummary? summary,
    LearnerProfile? profile,
    LearningProgressHistory? history,
  }) : super(
         LearningProgressState(
           summary: ProgressSection(data: summary),
           profile: ProgressSection(data: profile),
           range: history?.range ?? ProgressRange.week,
           histories: {
             if (history != null) history.range: ProgressSection(data: history),
           },
         ),
       );
  final LearningProgressRepository repository;
  final _pending = <String, Future<void>>{};

  Future<void> refresh() async {
    await Future.wait([
      loadProfile(),
      loadSummary(),
      loadHistory(state.range),
      loadMilestones(),
    ]);
  }

  Future<void> selectRange(ProgressRange range) {
    if (isClosed || range == state.range) return Future.value();
    emit(state.copyWith(range: range));
    return loadHistory(range);
  }

  Future<void> loadProfile() => _load(
    'profile',
    state.profile,
    repository.profile,
    (section) => emit(state.copyWith(profile: section)),
  );
  Future<void> loadSummary() => _load(
    'summary',
    state.summary,
    repository.summary,
    (section) => emit(state.copyWith(summary: section)),
  );
  Future<void> loadMilestones() => _load(
    'milestones',
    state.milestones,
    repository.milestones,
    (section) => emit(state.copyWith(milestones: section)),
  );
  Future<void> loadHistory(ProgressRange range) => _load(
    'history-${range.apiValue}',
    state.histories[range] ?? const ProgressSection<LearningProgressHistory>(),
    () => repository.history(range),
    (section) => emit(
      state.copyWith(
        histories: Map.unmodifiable({...state.histories, range: section}),
      ),
    ),
  );

  Future<void> _load<T extends Object>(
    String key,
    ProgressSection<T> section,
    Future<Result<T>> Function() read,
    void Function(ProgressSection<T>) update,
  ) {
    if (isClosed) return Future.value();
    if (_pending[key] case final future?) return future;
    final retained =
        section.data ??
        (repository is ProgressSnapshotRepository
            ? (repository as ProgressSnapshotRepository).cached<T>(key)
            : null);
    update(ProgressSection(data: retained, loading: true));
    final future = () async {
      Result<T> result;
      try {
        result = await read();
      } catch (_) {
        result = const Result.failure(
          AppFailure(
            code: AppErrorCode.unknown,
            message: 'Unable to read progress',
          ),
        );
      }
      if (isClosed) return;
      update(
        ProgressSection(
          data: result.dataOrNull ?? retained,
          failure: result.failureOrNull,
        ),
      );
    }();
    _pending[key] = future;
    return future.whenComplete(() => _pending.remove(key));
  }
}
