import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_reads.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_list_cubit.dart';

final class VocabularyProgressCubit
    extends VocabularyPagedCubit<VocabularyProgress> {
  VocabularyProgressCubit({
    required VocabularyRepository repository,
    VocabularyStatus? initialStatus,
    bool initialDueOnly = false,
  }) : _repository = repository,
       _status = initialStatus == VocabularyStatus.unknown
           ? null
           : initialStatus,
       _dueOnly = initialDueOnly;

  final VocabularyRepository _repository;
  VocabularyStatus? _status;
  bool _dueOnly;
  VocabularyStatus? get selectedStatus => _status;
  bool get dueOnly => _dueOnly;

  Future<void> selectStatus(VocabularyStatus? value) {
    if (isClosed || value == VocabularyStatus.unknown || value == _status) {
      return Future.value();
    }
    _status = value;
    return resetQuery();
  }

  Future<void> setDueOnly(bool value) {
    if (isClosed || value == _dueOnly) return Future.value();
    _dueOnly = value;
    return resetQuery();
  }

  @override
  Stream<Result<VocabPage<VocabularyProgress>>> readPage(
    int page, {
    bool force = false,
  }) => _repository.watchProgress(
    page: page,
    size: 20,
    status: _status,
    dueOnly: _dueOnly,
    force: force,
  );

  @override
  Future<Result<VocabPage<VocabularyProgress>>> fetchPage(int page) =>
      _repository.getProgress(
        page: page,
        size: 20,
        status: _status,
        dueOnly: _dueOnly,
      );
}

final class VocabularyGameHistoryCubit
    extends VocabularyPagedCubit<MiniGameHistoryItem> {
  VocabularyGameHistoryCubit({required VocabularyRepository repository})
    : _repository = repository;

  final VocabularyRepository _repository;

  @override
  Stream<Result<VocabPage<MiniGameHistoryItem>>> readPage(
    int page, {
    bool force = false,
  }) => _repository.watchGameHistory(page: page, size: 20, force: force);

  @override
  Future<Result<VocabPage<MiniGameHistoryItem>>> fetchPage(int page) =>
      _repository.getGameHistory(page: page, size: 20);
}
