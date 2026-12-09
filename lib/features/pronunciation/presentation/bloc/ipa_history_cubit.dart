import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum IpaHistoryStatus { initial, loading, ready, failure, invalidRoute }

final class IpaHistoryWordFilterOption {
  const IpaHistoryWordFilterOption({
    required this.exampleWordId,
    required this.label,
  });

  final int exampleWordId;
  final String label;
}

final class IpaHistoryState {
  const IpaHistoryState({
    required this.status,
    required this.phonemeId,
    this.exampleWordId,
    this.items = const <IpaPracticeHistoryItem>[],
    this.currentPage = 0,
    this.pageSize = defaultPageSize,
    this.totalPages = 0,
    this.totalElements = 0,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.failure,
    this.loadMoreFailure,
    this.wordOptions = const <IpaHistoryWordFilterOption>[],
  });

  const IpaHistoryState.initial()
    : status = IpaHistoryStatus.initial,
      phonemeId = null,
      exampleWordId = null,
      items = const <IpaPracticeHistoryItem>[],
      currentPage = 0,
      pageSize = defaultPageSize,
      totalPages = 0,
      totalElements = 0,
      isLoadingMore = false,
      isRefreshing = false,
      failure = null,
      loadMoreFailure = null,
      wordOptions = const <IpaHistoryWordFilterOption>[];

  static const int defaultPageSize = 20;

  final IpaHistoryStatus status;
  final int? phonemeId;
  final int? exampleWordId;
  final List<IpaPracticeHistoryItem> items;
  final int currentPage;
  final int pageSize;
  final int totalPages;
  final int totalElements;
  final bool isLoadingMore;
  final bool isRefreshing;
  final AppFailure? failure;
  final AppFailure? loadMoreFailure;
  final List<IpaHistoryWordFilterOption> wordOptions;

  bool get hasMore => currentPage + 1 < totalPages;

  IpaHistoryState copyWith({
    IpaHistoryStatus? status,
    int? phonemeId,
    int? exampleWordId,
    List<IpaPracticeHistoryItem>? items,
    int? currentPage,
    int? pageSize,
    int? totalPages,
    int? totalElements,
    bool? isLoadingMore,
    bool? isRefreshing,
    AppFailure? failure,
    AppFailure? loadMoreFailure,
    List<IpaHistoryWordFilterOption>? wordOptions,
    bool clearExampleWordId = false,
    bool clearFailure = false,
    bool clearLoadMoreFailure = false,
  }) {
    return IpaHistoryState(
      status: status ?? this.status,
      phonemeId: phonemeId ?? this.phonemeId,
      exampleWordId: clearExampleWordId
          ? null
          : exampleWordId ?? this.exampleWordId,
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      totalPages: totalPages ?? this.totalPages,
      totalElements: totalElements ?? this.totalElements,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      failure: clearFailure ? null : failure ?? this.failure,
      loadMoreFailure: clearLoadMoreFailure
          ? null
          : loadMoreFailure ?? this.loadMoreFailure,
      wordOptions: wordOptions ?? this.wordOptions,
    );
  }
}

final class IpaHistoryCubit extends Cubit<IpaHistoryState> {
  IpaHistoryCubit({required PronunciationLearningRepository repository})
    : _repository = repository,
      super(const IpaHistoryState.initial());

  final PronunciationLearningRepository _repository;
  int _loadGeneration = 0;
  int? _lastValidPhonemeId;
  bool _isLoadingMoreInFlight = false;
  final Map<int, Map<int, String>> _knownWordsByPhoneme =
      <int, Map<int, String>>{};

  Future<void> load(
    int phonemeId, {
    int? exampleWordId,
    int size = IpaHistoryState.defaultPageSize,
  }) async {
    if (phonemeId <= 0) {
      _lastValidPhonemeId = null;
      _isLoadingMoreInFlight = false;
      _loadGeneration += 1;
      emit(
        const IpaHistoryState(
          status: IpaHistoryStatus.invalidRoute,
          phonemeId: null,
        ),
      );
      return;
    }

    final normalizedWordId = exampleWordId != null && exampleWordId > 0
        ? exampleWordId
        : null;
    final normalizedSize = size.clamp(1, 50);
    _lastValidPhonemeId = phonemeId;
    _isLoadingMoreInFlight = false;
    final generation = ++_loadGeneration;

    emit(
      IpaHistoryState(
        status: IpaHistoryStatus.loading,
        phonemeId: phonemeId,
        exampleWordId: normalizedWordId,
        pageSize: normalizedSize,
        wordOptions: _wordOptionsFor(phonemeId, normalizedWordId),
      ),
    );

    final result = await _repository.getPhonemeHistoryPage(
      phonemeId,
      page: 0,
      size: normalizedSize,
      exampleWordId: normalizedWordId,
    );
    if (isClosed || generation != _loadGeneration) {
      return;
    }

    final page = result.dataOrNull;
    if (page == null) {
      emit(
        IpaHistoryState(
          status: IpaHistoryStatus.failure,
          phonemeId: phonemeId,
          exampleWordId: normalizedWordId,
          pageSize: normalizedSize,
          failure: result.failureOrNull,
          wordOptions: _wordOptionsFor(phonemeId, normalizedWordId),
        ),
      );
      return;
    }

    final deduped = _dedupe(const <IpaPracticeHistoryItem>[], page.items);
    _recordWords(phonemeId, deduped);
    emit(
      IpaHistoryState(
        status: IpaHistoryStatus.ready,
        phonemeId: phonemeId,
        exampleWordId: normalizedWordId,
        items: deduped,
        currentPage: page.currentPage,
        pageSize: page.pageSize,
        totalPages: page.totalPages,
        totalElements: page.totalElements,
        wordOptions: _wordOptionsFor(phonemeId, normalizedWordId),
      ),
    );
  }

  Future<void> loadMore() async {
    if (state.loadMoreFailure != null) {
      return;
    }
    await _fetchNextPage();
  }

  Future<void> retryLoadMore() async {
    await _fetchNextPage();
  }

  Future<void> _fetchNextPage() async {
    final phonemeId = state.phonemeId;
    if (phonemeId == null ||
        phonemeId <= 0 ||
        state.status != IpaHistoryStatus.ready ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.isRefreshing ||
        _isLoadingMoreInFlight) {
      return;
    }

    _isLoadingMoreInFlight = true;
    final generation = _loadGeneration;
    final nextPage = state.currentPage + 1;
    final targetWordId = state.exampleWordId;
    final pageSize = state.pageSize;

    emit(state.copyWith(isLoadingMore: true, clearLoadMoreFailure: true));

    try {
      final result = await _repository.getPhonemeHistoryPage(
        phonemeId,
        page: nextPage,
        size: pageSize,
        exampleWordId: targetWordId,
      );
      if (isClosed || generation != _loadGeneration) {
        return;
      }

      final page = result.dataOrNull;
      if (page == null) {
        emit(
          state.copyWith(
            isLoadingMore: false,
            loadMoreFailure: result.failureOrNull,
          ),
        );
        return;
      }

      final merged = _dedupe(state.items, page.items);
      _recordWords(phonemeId, page.items);
      emit(
        state.copyWith(
          items: merged,
          currentPage: page.currentPage,
          pageSize: page.pageSize,
          totalPages: page.totalPages,
          totalElements: page.totalElements,
          isLoadingMore: false,
          clearLoadMoreFailure: true,
          wordOptions: _wordOptionsFor(phonemeId, targetWordId),
        ),
      );
    } finally {
      if (generation == _loadGeneration) {
        _isLoadingMoreInFlight = false;
      }
    }
  }

  Future<void> refresh() async {
    final phonemeId = _lastValidPhonemeId ?? state.phonemeId;
    if (phonemeId == null || phonemeId <= 0) {
      return;
    }

    _isLoadingMoreInFlight = false;
    final generation = ++_loadGeneration;
    final targetWordId = state.exampleWordId;
    final pageSize = state.pageSize;
    final keepVisibleItems =
        state.status == IpaHistoryStatus.ready && state.items.isNotEmpty;

    if (keepVisibleItems) {
      emit(
        state.copyWith(
          isRefreshing: true,
          isLoadingMore: false,
          clearFailure: true,
          clearLoadMoreFailure: true,
        ),
      );
    } else {
      emit(
        IpaHistoryState(
          status: IpaHistoryStatus.loading,
          phonemeId: phonemeId,
          exampleWordId: targetWordId,
          pageSize: pageSize,
          wordOptions: _wordOptionsFor(phonemeId, targetWordId),
        ),
      );
    }

    final result = await _repository.getPhonemeHistoryPage(
      phonemeId,
      page: 0,
      size: pageSize,
      exampleWordId: targetWordId,
      forceRefresh: true,
    );
    if (isClosed || generation != _loadGeneration) {
      return;
    }

    final page = result.dataOrNull;
    if (page == null) {
      if (keepVisibleItems) {
        emit(
          state.copyWith(isRefreshing: false, failure: result.failureOrNull),
        );
      } else {
        emit(
          IpaHistoryState(
            status: IpaHistoryStatus.failure,
            phonemeId: phonemeId,
            exampleWordId: targetWordId,
            pageSize: pageSize,
            failure: result.failureOrNull,
            wordOptions: _wordOptionsFor(phonemeId, targetWordId),
          ),
        );
      }
      return;
    }

    final deduped = _dedupe(const <IpaPracticeHistoryItem>[], page.items);
    _recordWords(phonemeId, deduped);
    emit(
      IpaHistoryState(
        status: IpaHistoryStatus.ready,
        phonemeId: phonemeId,
        exampleWordId: targetWordId,
        items: deduped,
        currentPage: page.currentPage,
        pageSize: page.pageSize,
        totalPages: page.totalPages,
        totalElements: page.totalElements,
        wordOptions: _wordOptionsFor(phonemeId, targetWordId),
      ),
    );
  }

  Future<void> setExampleWordFilter(int? exampleWordId) async {
    final phonemeId = _lastValidPhonemeId ?? state.phonemeId;
    if (phonemeId == null || phonemeId <= 0) {
      return;
    }
    final normalized = exampleWordId != null && exampleWordId > 0
        ? exampleWordId
        : null;
    if (normalized == state.exampleWordId &&
        state.status == IpaHistoryStatus.ready) {
      return;
    }
    await load(phonemeId, exampleWordId: normalized, size: state.pageSize);
  }

  Future<void> retry() async {
    final phonemeId = _lastValidPhonemeId ?? state.phonemeId;
    if (phonemeId == null || phonemeId <= 0) {
      return;
    }
    await load(
      phonemeId,
      exampleWordId: state.exampleWordId,
      size: state.pageSize,
    );
  }

  List<IpaPracticeHistoryItem> _dedupe(
    List<IpaPracticeHistoryItem> existing,
    List<IpaPracticeHistoryItem> incoming,
  ) {
    final seenIds = <int>{};
    final result = <IpaPracticeHistoryItem>[];
    for (final item in existing) {
      if (seenIds.add(item.id)) {
        result.add(item);
      }
    }
    for (final item in incoming) {
      if (seenIds.add(item.id)) {
        result.add(item);
      }
    }
    return List<IpaPracticeHistoryItem>.unmodifiable(result);
  }

  void _recordWords(int phonemeId, List<IpaPracticeHistoryItem> items) {
    final map = _knownWordsByPhoneme.putIfAbsent(
      phonemeId,
      () => <int, String>{},
    );
    for (final item in items) {
      final wordId = item.exampleWordId;
      final word = item.word?.trim();
      if (wordId != null && wordId > 0 && word != null && word.isNotEmpty) {
        map[wordId] = word;
      }
    }
  }

  List<IpaHistoryWordFilterOption> _wordOptionsFor(
    int phonemeId,
    int? activeWordId,
  ) {
    final known = _knownWordsByPhoneme[phonemeId];
    if ((known == null || known.isEmpty) && activeWordId == null) {
      return const <IpaHistoryWordFilterOption>[];
    }
    final options = <IpaHistoryWordFilterOption>[
      if (known != null)
        for (final entry in known.entries)
          IpaHistoryWordFilterOption(
            exampleWordId: entry.key,
            label: entry.value,
          ),
    ];
    if (activeWordId != null &&
        !options.any((option) => option.exampleWordId == activeWordId)) {
      options.add(
        IpaHistoryWordFilterOption(
          exampleWordId: activeWordId,
          label: '#$activeWordId',
        ),
      );
    }
    return List<IpaHistoryWordFilterOption>.unmodifiable(options);
  }
}
