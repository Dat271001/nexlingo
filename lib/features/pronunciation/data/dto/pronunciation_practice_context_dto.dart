import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_practice_context.dart';

part 'pronunciation_practice_context_dto.freezed.dart';
part 'pronunciation_practice_context_dto.g.dart';

@freezed
abstract class PracticeContextDto with _$PracticeContextDto {
  const factory PracticeContextDto({
    required String mode,
    String? dialogueId,
    String? dialogueTitle,
    String? turnId,
    int? turnOrder,
    String? turnRole,
    String? speakerKey,
    String? speakerDisplayName,
    int? completedTurnCount,
    int? totalTurnCount,
    double? progressPercent,
    bool? isDialogueCompleted,
    String? nextTurnId,
    String? nextConversationTurnId,
    String? nextLearnerTurnId,
  }) = _PracticeContextDto;

  const PracticeContextDto._();

  factory PracticeContextDto.fromJson(Map<String, dynamic> json) =>
      _$PracticeContextDtoFromJson(json);

  PronunciationPracticeContext toEntity() {
    return PronunciationPracticeContext(
      mode: mode,
      dialogueId: dialogueId,
      dialogueTitle: dialogueTitle,
      turnId: turnId,
      turnOrder: turnOrder,
      turnRole: turnRole,
      speakerKey: speakerKey,
      speakerDisplayName: speakerDisplayName,
      completedTurnCount: completedTurnCount,
      totalTurnCount: totalTurnCount,
      progressPercent: progressPercent,
      isDialogueCompleted: isDialogueCompleted,
      nextTurnId: nextTurnId,
      nextConversationTurnId: nextConversationTurnId,
      nextLearnerTurnId: nextLearnerTurnId,
    );
  }
}

@freezed
abstract class DialogueContextDto with _$DialogueContextDto {
  const factory DialogueContextDto({
    required String id,
    required String title,
  }) = _DialogueContextDto;

  const DialogueContextDto._();

  factory DialogueContextDto.fromJson(Map<String, dynamic> json) =>
      _$DialogueContextDtoFromJson(json);

  PronunciationAttemptDialogueContext toEntity() {
    return PronunciationAttemptDialogueContext(id: id, title: title);
  }
}

@freezed
abstract class DialogueTurnContextDto with _$DialogueTurnContextDto {
  const factory DialogueTurnContextDto({
    required String id,
    required int orderIndex,
    required String speakerDisplayName,
  }) = _DialogueTurnContextDto;

  const DialogueTurnContextDto._();

  factory DialogueTurnContextDto.fromJson(Map<String, dynamic> json) =>
      _$DialogueTurnContextDtoFromJson(json);

  PronunciationAttemptDialogueTurnContext toEntity() {
    return PronunciationAttemptDialogueTurnContext(
      id: id,
      orderIndex: orderIndex,
      speakerDisplayName: speakerDisplayName,
    );
  }
}
