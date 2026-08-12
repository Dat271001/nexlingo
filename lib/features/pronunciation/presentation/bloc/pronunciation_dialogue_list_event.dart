import 'package:freezed_annotation/freezed_annotation.dart';

part 'pronunciation_dialogue_list_event.freezed.dart';

@freezed
sealed class PronunciationDialogueListEvent
    with _$PronunciationDialogueListEvent {
  const factory PronunciationDialogueListEvent.started() =
      PronunciationDialogueListStarted;

  const factory PronunciationDialogueListEvent.refreshed() =
      PronunciationDialogueListRefreshed;

  const factory PronunciationDialogueListEvent.loadMoreRequested() =
      PronunciationDialogueListLoadMoreRequested;

  const factory PronunciationDialogueListEvent.difficultyChanged(
    String? difficulty,
  ) = PronunciationDialogueDifficultyChanged;
}
