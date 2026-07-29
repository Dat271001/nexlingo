import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';

part 'pronunciation_dialogue_list_state.freezed.dart';

@freezed
sealed class PronunciationDialogueListState
    with _$PronunciationDialogueListState {
  const factory PronunciationDialogueListState.initial() =
      PronunciationDialogueListInitial;

  const factory PronunciationDialogueListState.loading() =
      PronunciationDialogueListLoading;

  const factory PronunciationDialogueListState.data({
    required PronunciationDialoguePage page,
    @Default(false) bool isRefreshing,
    @Default(false) bool isLoadingMore,
    String? selectedDifficulty,
  }) = PronunciationDialogueListData;

  const factory PronunciationDialogueListState.empty({
    String? selectedDifficulty,
  }) = PronunciationDialogueListEmpty;

  const factory PronunciationDialogueListState.failure(AppFailure failure) =
      PronunciationDialogueListFailure;
}
