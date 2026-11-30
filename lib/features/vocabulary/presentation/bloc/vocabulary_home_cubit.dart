import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_reads.dart';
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

  Future<void> load({bool force = false}) async {
    await Future.wait([
      loadSummary(force: force),
      loadStats(force: force),
      loadTopics(force: force),
      loadProgress(force: force),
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

  Future<void> loadSummary({bool force = false}) => _load(
    'summary',
    state.summary,
    () => _repository.watchSummary(force: force),
    (value) => state.copyWith(summary: value),
  );
  Future<void> loadStats({bool force = false}) => _load(
    'stats',
    state.stats,
    () => _repository.watchStats(force: force),
    (value) => state.copyWith(stats: value),
  );
  Future<void> loadTopics({bool force = false}) => _load(
    'topics',
    state.topics,
    () => _repository.watchTopics(size: 6, force: force),
    (value) => state.copyWith(topics: value),
  );
  Future<void> loadProgress({bool force = false}) =>
      _load<VocabPage<VocabularyProgress>>(
        'progress',
        state.progress,
        () async* {
          await for (final learning in _repository.watchProgress(
            size: 3,
            status: VocabularyStatus.learning,
            force: force,
          )) {
            if (learning.isFailure ||
                learning.dataOrNull!.items.isNotEmpty ||
                isClosed) {
              yield learning;
            } else {
              yield* _repository.watchProgress(
                size: 3,
                status: VocabularyStatus.reviewing,
                force: force,
              );
            }
          }
        },
        (value) => state.copyWith(progress: value),
      );

  Future<void> _load<T>(
    String key,
    VocabularyHomeSection<T> previous,
    Stream<Result<T>> Function() fetch,
    VocabularyHomeState Function(VocabularyHomeSection<T>) update,
  ) async {
    if (isClosed) return;
    final generation = (_generations[key] ?? 0) + 1;
    _generations[key] = generation;
    var current = previous;
    if (current.data == null) {
      current = VocabularyHomeSection<T>(loading: true);
      emit(update(current));
    }
    try {
      await for (final result in fetch()) {
        if (isClosed || _generations[key] != generation) return;
        final next = VocabularyHomeSection<T>(
          data: result.dataOrNull ?? current.data,
          failure: result.failureOrNull,
        );
        if (!identical(next.data, current.data) ||
            next.loading != current.loading ||
            next.failure != current.failure) {
          emit(update(next));
        }
        current = next;
      }
    } catch (error) {
      if (!isClosed && _generations[key] == generation) {
        emit(
          update(
            VocabularyHomeSection(
              data: current.data,
              failure: ExceptionMapper.toFailure(error),
            ),
          ),
        );
      }
    }
  }
}
