import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_reads.dart';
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
  Stream<Result<VocabPage<T>>> readPage(int page, {bool force = false}) =>
      Stream.fromFuture(fetchPage(page));

  Future<void> refresh() => load(force: true);

  Future<void> load({bool force = false}) {
    _debounce?.cancel();
    return _fetch(reset: true, generation: ++_generation, force: force);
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

  Future<void> _fetch({
    required bool reset,
    required int generation,
    bool force = false,
  }) async {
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
    await for (final result in readPage(
      reset ? 0 : previous.page + 1,
      force: force,
    )) {
      if (isClosed || generation != _generation) return;
      final page = result.dataOrNull;
      final retainedPage = state.page > previous.page;
      emit(
        VocabularyPageState<T>(
          items: page == null
              ? state.items
              : List<T>.unmodifiable(
                  reset ? page.items : [...previous.items, ...page.items],
                ),
          page: page?.page ?? state.page,
          totalPages: page?.totalPages ?? state.totalPages,
          totalElements: page?.totalElements ?? state.totalElements,
          loading: reset,
          loadingMore: !reset,
          failure: reset || retainedPage ? result.failureOrNull : null,
          moreFailure: reset || retainedPage ? null : result.failureOrNull,
        ),
      );
    }
    if (isClosed || generation != _generation) return;
    emit(
      VocabularyPageState<T>(
        items: state.items,
        page: state.page,
        totalPages: state.totalPages,
        totalElements: state.totalElements,
        failure: state.failure,
        moreFailure: state.moreFailure,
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
  Stream<Result<VocabPage<VocabularyWord>>> readPage(
    int page, {
    bool force = false,
  }) => _repository.watchWords(
    page: page,
    size: 20,
    topicId: topicId,
    cefrLevel: _level,
    wordSearch: _query.isEmpty ? null : _query,
    force: force,
  );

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
  Stream<Result<VocabPage<VocabularyTopic>>> readPage(
    int page, {
    bool force = false,
  }) => _repository.watchTopics(
    page: page,
    size: 20,
    nameSearch: _query.isEmpty ? null : _query,
    force: force,
  );

  @override
  Future<Result<VocabPage<VocabularyTopic>>> fetchPage(int page) =>
      _repository.getTopics(
        page: page,
        size: 20,
        nameSearch: _query.isEmpty ? null : _query,
      );
}
