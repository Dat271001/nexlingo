import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';

final class VocabularyDetailState {
  const VocabularyDetailState({this.word, this.loading = false, this.failure});
  final VocabularyWord? word;
  final bool loading;
  final AppFailure? failure;
}

final class VocabularyDetailCubit extends Cubit<VocabularyDetailState> {
  VocabularyDetailCubit({
    required VocabularyRepository repository,
    required this.wordId,
  }) : _repository = repository,
       super(const VocabularyDetailState());

  final VocabularyRepository _repository;
  final int wordId;
  int _generation = 0;

  Future<void> load() async {
    if (isClosed) return;
    final generation = ++_generation;
    emit(VocabularyDetailState(word: state.word, loading: true));
    final result = await _repository.getWord(wordId);
    if (isClosed || generation != _generation) return;
    emit(
      VocabularyDetailState(
        word: result.dataOrNull ?? state.word,
        failure: result.failureOrNull,
      ),
    );
  }
}
