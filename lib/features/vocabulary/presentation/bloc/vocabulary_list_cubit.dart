import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';

final class VocabularyPageState<T> {
  const VocabularyPageState({
    this.items = const [],
    this.page = -1,
    this.totalPages = 0,
    this.totalElements,
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.moreFailure,
  });

  final List<T> items;
  final int page;
  final int totalPages;
  final int? totalElements;
  final bool loading;
  final bool loadingMore;
  final AppFailure? failure;
  final AppFailure? moreFailure;
  bool get hasMore => page >= 0 && page + 1 < totalPages;
}

/// Shared page mechanics only; each route owns its query and repository call.
abstract class VocabularyPagedCubit<T> extends Cubit<VocabularyPageState<T>> {
  VocabularyPagedCubit() : super(VocabularyPageState<T>());

  int _generation = 0;
  Timer? _debounce;

  Future<Result<VocabPage<T>>> fetchPage(int page);

  Future<void> load() {
    _debounce?.cancel();
    return _fetch(reset: true, generation: ++_generation);
  }

  Future<void> resetQuery() {
    _debounce?.cancel();
    final generation = ++_generation;
    if (isClosed) return Future.value();
    emit(VocabularyPageState<T>(loading: true));
    return _fetch(reset: true, generation: generation);
  }

  void debounceQuery() {
    _debounce?.cancel();
    final generation = ++_generation;
    if (isClosed) return;
    // Invalidate immediately, including the 350ms before the next request.
    emit(VocabularyPageState<T>(loading: true));
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!isClosed) unawaited(_fetch(reset: true, generation: generation));
    });
  }

  Future<void> loadMore() {
    if (isClosed || state.loading || state.loadingMore || !state.hasMore) {
      return Future.value();
    }
    return _fetch(reset: false, generation: _generation);
  }

  Future<void> _fetch({required bool reset, required int generation}) async {
    if (isClosed) return;
    final previous = state;
    emit(
      VocabularyPageState<T>(
        items: previous.items,
        page: previous.page,
        totalPages: previous.totalPages,
        totalElements: previous.totalElements,
        loading: reset,
        loadingMore: !reset,
      ),
    );
    final result = await fetchPage(reset ? 0 : previous.page + 1);
    if (isClosed || generation != _generation) return;
    final page = result.dataOrNull;
    emit(
      VocabularyPageState<T>(
        items: page == null
            ? previous.items
            : List<T>.unmodifiable(
                reset ? page.items : [...previous.items, ...page.items],
              ),
        page: page?.page ?? previous.page,
        totalPages: page?.totalPages ?? previous.totalPages,
        totalElements: page?.totalElements ?? previous.totalElements,
        failure: reset ? result.failureOrNull : null,
        moreFailure: reset ? null : result.failureOrNull,
      ),
    );
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _generation++;
    return super.close();
  }
}

final class VocabularyListCubit extends VocabularyPagedCubit<VocabularyWord> {
  VocabularyListCubit({required VocabularyRepository repository, this.topicId})
    : _repository = repository;

  final VocabularyRepository _repository;
  final int? topicId;
  String _query = '';
  CefrLevel? _level;
  String get query => _query;
  CefrLevel? get level => _level;

  void search(String value) {
    if (isClosed || value.trim() == _query) return;
    _query = value.trim();
    debounceQuery();
  }

  Future<void> selectLevel(CefrLevel? value) {
    if (isClosed || _level == value) return Future.value();
    _level = value;
    return resetQuery();
  }

  @override
  Future<Result<VocabPage<VocabularyWord>>> fetchPage(int page) =>
      _repository.getWords(
        page: page,
        size: 20,
        topicId: topicId,
        cefrLevel: _level,
        wordSearch: _query.isEmpty ? null : _query,
      );
}

final class VocabularyTopicsCubit
    extends VocabularyPagedCubit<VocabularyTopic> {
  VocabularyTopicsCubit({required VocabularyRepository repository})
    : _repository = repository;

  final VocabularyRepository _repository;
  String _query = '';
  String get query => _query;

  void search(String value) {
    if (isClosed || value.trim() == _query) return;
    _query = value.trim();
    debounceQuery();
  }

  @override
  Future<Result<VocabPage<VocabularyTopic>>> fetchPage(int page) =>
      _repository.getTopics(
        page: page,
        size: 20,
        nameSearch: _query.isEmpty ? null : _query,
      );
}
