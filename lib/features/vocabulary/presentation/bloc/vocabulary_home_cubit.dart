import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';

final class VocabularyHomeSection<T> {
  const VocabularyHomeSection({this.data, this.loading = false, this.failure});
  final T? data;
  final bool loading;
  final AppFailure? failure;
}

final class VocabularyHomeState {
  const VocabularyHomeState({
    this.summary = const VocabularyHomeSection(),
    this.stats = const VocabularyHomeSection(),
    this.topics = const VocabularyHomeSection(),
    this.progress = const VocabularyHomeSection(),
  });
  final VocabularyHomeSection<VocabularySummary> summary;
  final VocabularyHomeSection<VocabularyStats> stats;
  final VocabularyHomeSection<VocabPage<VocabularyTopic>> topics;
  final VocabularyHomeSection<VocabPage<VocabularyProgress>> progress;

  VocabularyHomeState copyWith({
    VocabularyHomeSection<VocabularySummary>? summary,
    VocabularyHomeSection<VocabularyStats>? stats,
    VocabularyHomeSection<VocabPage<VocabularyTopic>>? topics,
    VocabularyHomeSection<VocabPage<VocabularyProgress>>? progress,
  }) => VocabularyHomeState(
    summary: summary ?? this.summary,
    stats: stats ?? this.stats,
    topics: topics ?? this.topics,
    progress: progress ?? this.progress,
  );
}

final class VocabularyHomeCubit extends Cubit<VocabularyHomeState> {
  VocabularyHomeCubit({required VocabularyRepository repository})
    : _repository = repository,
      super(const VocabularyHomeState());
  final VocabularyRepository _repository;
  final Map<String, int> _generations = {};

  Future<void> load() async {
    await Future.wait([
      loadSummary(),
      loadStats(),
      loadTopics(),
      loadProgress(),
    ]);
  }

  // Topic cards also include account-specific mastery counters.
  Future<void> refreshProgress() async {
    await Future.wait([
      loadSummary(),
      loadStats(),
      loadProgress(),
      loadTopics(),
    ]);
  }

  Future<void> loadSummary() => _load(
    'summary',
    state.summary,
    _repository.getSummary,
    (value) => state.copyWith(summary: value),
  );
  Future<void> loadStats() => _load(
    'stats',
    state.stats,
    _repository.getStats,
    (value) => state.copyWith(stats: value),
  );
  Future<void> loadTopics() => _load(
    'topics',
    state.topics,
    () => _repository.getTopics(size: 6),
    (value) => state.copyWith(topics: value),
  );
  Future<void> loadProgress() => _load('progress', state.progress, () async {
    final learning = await _repository.getProgress(
      size: 3,
      status: VocabularyStatus.learning,
    );
    if (learning.isFailure ||
        learning.dataOrNull!.items.isNotEmpty ||
        isClosed) {
      return learning;
    }
    return _repository.getProgress(size: 3, status: VocabularyStatus.reviewing);
  }, (value) => state.copyWith(progress: value));

  Future<void> _load<T>(
    String key,
    VocabularyHomeSection<T> previous,
    Future<Result<T>> Function() fetch,
    VocabularyHomeState Function(VocabularyHomeSection<T>) update,
  ) async {
    if (isClosed) return;
    final generation = (_generations[key] ?? 0) + 1;
    _generations[key] = generation;
    emit(update(VocabularyHomeSection(data: previous.data, loading: true)));
    final result = await fetch();
    if (isClosed || _generations[key] != generation) return;
    emit(
      update(
        VocabularyHomeSection(
          data: result.dataOrNull ?? previous.data,
          failure: result.failureOrNull,
        ),
      ),
    );
  }
}
