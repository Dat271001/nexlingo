import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';

part 'pronunciation_dialogue_detail_state.freezed.dart';

@freezed
sealed class PronunciationDialogueDetailState
    with _$PronunciationDialogueDetailState {
  const factory PronunciationDialogueDetailState.initial() =
      PronunciationDialogueDetailInitial;

  const factory PronunciationDialogueDetailState.loading() =
      PronunciationDialogueDetailLoading;

  const factory PronunciationDialogueDetailState.data({
    required PronunciationDialogueDetail detail,
    String? selectedTurnId,
  }) = PronunciationDialogueDetailData;

  const factory PronunciationDialogueDetailState.failure(AppFailure failure) =
      PronunciationDialogueDetailFailure;
}
