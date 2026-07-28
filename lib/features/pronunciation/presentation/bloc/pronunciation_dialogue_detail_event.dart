import 'package:freezed_annotation/freezed_annotation.dart';

part 'pronunciation_dialogue_detail_event.freezed.dart';

@freezed
sealed class PronunciationDialogueDetailEvent
    with _$PronunciationDialogueDetailEvent {
  const factory PronunciationDialogueDetailEvent.started(String dialogueId) =
      PronunciationDialogueDetailStarted;

  const factory PronunciationDialogueDetailEvent.refreshed() =
      PronunciationDialogueDetailRefreshed;

  const factory PronunciationDialogueDetailEvent.turnSelected(String turnId) =
      PronunciationDialogueTurnSelected;
}
