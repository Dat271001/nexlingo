import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum IpaLibraryStatus { initial, loading, ready, failure }

final class IpaLibraryState {
  const IpaLibraryState({
    required this.status,
    required this.selectedType,
    required this.commonErrorsOnly,
    required this.phonemes,
    this.failure,
  });

  const IpaLibraryState.initial()
    : status = IpaLibraryStatus.initial,
      selectedType = null,
      commonErrorsOnly = false,
      phonemes = const <IpaPhoneme>[],
      failure = null;

  final IpaLibraryStatus status;
  final IpaPhonemeTypeValue? selectedType;
  final bool commonErrorsOnly;
  final List<IpaPhoneme> phonemes;
  final AppFailure? failure;
}

final class IpaLibraryCubit extends Cubit<IpaLibraryState> {
  IpaLibraryCubit({required PronunciationLearningRepository repository})
    : _repository = repository,
      super(const IpaLibraryState.initial());

  final PronunciationLearningRepository _repository;
  int _requestGeneration = 0;

  Future<void> load() {
    return _fetch(
      selectedType: state.selectedType,
      commonErrorsOnly: state.commonErrorsOnly,
    );
  }

  Future<void> selectType(IpaPhonemeTypeValue? type) {
    return _fetch(
      selectedType: type?.backendValue == null ? null : type,
      commonErrorsOnly: state.commonErrorsOnly,
    );
  }

  Future<void> toggleCommonErrorsOnly() {
    return _fetch(
      selectedType: state.selectedType,
      commonErrorsOnly: !state.commonErrorsOnly,
    );
  }

  Future<void> retry() => load();

  Future<void> _fetch({
    required IpaPhonemeTypeValue? selectedType,
    required bool commonErrorsOnly,
  }) async {
    final requestGeneration = ++_requestGeneration;
    emit(
      IpaLibraryState(
        status: IpaLibraryStatus.loading,
        selectedType: selectedType,
        commonErrorsOnly: commonErrorsOnly,
        phonemes: state.phonemes,
      ),
    );

    final result = await _repository.getPhonemes(
      type: selectedType,
      isCommonError: commonErrorsOnly ? true : null,
    );
    if (isClosed || requestGeneration != _requestGeneration) {
      return;
    }
    emit(
      result.fold(
        onSuccess: (phonemes) => IpaLibraryState(
          status: IpaLibraryStatus.ready,
          selectedType: selectedType,
          commonErrorsOnly: commonErrorsOnly,
          phonemes: phonemes,
        ),
        onFailure: (failure) => IpaLibraryState(
          status: IpaLibraryStatus.failure,
          selectedType: selectedType,
          commonErrorsOnly: commonErrorsOnly,
          phonemes: state.phonemes,
          failure: failure,
        ),
      ),
    );
  }
}
