import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';

part 'pronunciation_dialogue_dto.freezed.dart';
part 'pronunciation_dialogue_dto.g.dart';

@freezed
abstract class DialogueListResponseDto with _$DialogueListResponseDto {
  const factory DialogueListResponseDto({
    @Default(<DialogueListItemDto>[]) List<DialogueListItemDto> items,
    required int page,
    required int pageSize,
    required int total,
  }) = _DialogueListResponseDto;

  const DialogueListResponseDto._();

  factory DialogueListResponseDto.fromJson(Map<String, dynamic> json) =>
      _$DialogueListResponseDtoFromJson(json);

  PronunciationDialoguePage toEntity() {
    return PronunciationDialoguePage(
      items: items.map((item) => item.toEntity()).toList(),
      page: page,
      pageSize: pageSize,
      total: total,
    );
  }
}

@freezed
abstract class DialogueListItemDto with _$DialogueListItemDto {
  const factory DialogueListItemDto({
    required String id,
    required String slug,
    required String title,
    required String description,
    String? scenarioContext,
    String? learnerRoleName,
    String? partnerRoleName,
    String? partnerDisplayName,
    String? coverKey,
    @Default(<String>[]) List<String> objectives,
    @Default(<String>[]) List<String> usefulPhrases,
    required String topic,
    required String difficulty,
    required int estimatedMinutes,
    required int turnCount,
    int? conversationTurnCount,
    int? assessableTurnCount,
    required int completedTurnCount,
    required double progressPercent,
    required bool isCompleted,
    String? lastPracticedAt,
  }) = _DialogueListItemDto;

  const DialogueListItemDto._();

  factory DialogueListItemDto.fromJson(Map<String, dynamic> json) =>
      _$DialogueListItemDtoFromJson(json);

  PronunciationDialogue toEntity() {
    return PronunciationDialogue(
      id: id,
      slug: slug,
      title: title,
      description: description,
      scenarioContext: scenarioContext,
      learnerRoleName: learnerRoleName,
      partnerRoleName: partnerRoleName,
      partnerDisplayName: partnerDisplayName,
      coverKey: coverKey,
      objectives: objectives,
      usefulPhrases: usefulPhrases,
      topic: topic,
      difficulty: difficulty,
      estimatedMinutes: estimatedMinutes,
      turnCount: turnCount,
      conversationTurnCount: conversationTurnCount,
      assessableTurnCount: assessableTurnCount,
      completedTurnCount: completedTurnCount,
      progressPercent: progressPercent,
      isCompleted: isCompleted,
      lastPracticedAt: lastPracticedAt == null
          ? null
          : DateTime.parse(lastPracticedAt!),
    );
  }
}

@freezed
abstract class DialogueDetailResponseDto with _$DialogueDetailResponseDto {
  const factory DialogueDetailResponseDto({
    required String id,
    required String slug,
    required String title,
    required String description,
    String? scenarioContext,
    String? learnerRoleName,
    String? partnerRoleName,
    String? partnerDisplayName,
    String? coverKey,
    @Default(<String>[]) List<String> objectives,
    @Default(<String>[]) List<String> usefulPhrases,
    required String topic,
    required String difficulty,
    required int estimatedMinutes,
    int? conversationTurnCount,
    int? assessableTurnCount,
    required int completedTurnCount,
    required int totalTurnCount,
    required double progressPercent,
    required bool isCompleted,
    String? lastPracticedAt,
    DialogueCompletionSummaryDto? completionSummary,
    @Default(<DialogueTurnDto>[]) List<DialogueTurnDto> turns,
  }) = _DialogueDetailResponseDto;

  const DialogueDetailResponseDto._();

  factory DialogueDetailResponseDto.fromJson(Map<String, dynamic> json) =>
      _$DialogueDetailResponseDtoFromJson(json);

  PronunciationDialogueDetail toEntity() {
    return PronunciationDialogueDetail(
      id: id,
      slug: slug,
      title: title,
      description: description,
      scenarioContext: scenarioContext,
      learnerRoleName: learnerRoleName,
      partnerRoleName: partnerRoleName,
      partnerDisplayName: partnerDisplayName,
      coverKey: coverKey,
      objectives: objectives,
      usefulPhrases: usefulPhrases,
      topic: topic,
      difficulty: difficulty,
      estimatedMinutes: estimatedMinutes,
      conversationTurnCount: conversationTurnCount,
      assessableTurnCount: assessableTurnCount,
      completedTurnCount: completedTurnCount,
      totalTurnCount: totalTurnCount,
      progressPercent: progressPercent,
      isCompleted: isCompleted,
      lastPracticedAt: lastPracticedAt == null
          ? null
          : DateTime.parse(lastPracticedAt!),
      completionSummary:
          completionSummary?.toEntity() ??
          PronunciationDialogueCompletionSummary(
            isCompleted: isCompleted,
            completedTurnCount: completedTurnCount,
            totalTurnCount: totalTurnCount,
            averageBestScore: null,
            strongestTurns: const <PronunciationDialogueCompletionTurn>[],
            needsPracticeTurns: const <PronunciationDialogueCompletionTurn>[],
          ),
      turns: turns.map((turn) => turn.toEntity()).toList(),
    );
  }
}

@freezed
abstract class DialogueCompletionSummaryDto
    with _$DialogueCompletionSummaryDto {
  const factory DialogueCompletionSummaryDto({
    required bool isCompleted,
    required int completedTurnCount,
    required int totalTurnCount,
    double? averageBestScore,
    @Default(<DialogueCompletionTurnDto>[])
    List<DialogueCompletionTurnDto> strongestTurns,
    @Default(<DialogueCompletionTurnDto>[])
    List<DialogueCompletionTurnDto> needsPracticeTurns,
  }) = _DialogueCompletionSummaryDto;

  const DialogueCompletionSummaryDto._();

  factory DialogueCompletionSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$DialogueCompletionSummaryDtoFromJson(json);

  PronunciationDialogueCompletionSummary toEntity() {
    return PronunciationDialogueCompletionSummary(
      isCompleted: isCompleted,
      completedTurnCount: completedTurnCount,
      totalTurnCount: totalTurnCount,
      averageBestScore: averageBestScore,
      strongestTurns: strongestTurns.map((turn) => turn.toEntity()).toList(),
      needsPracticeTurns: needsPracticeTurns
          .map((turn) => turn.toEntity())
          .toList(),
    );
  }
}

@freezed
abstract class DialogueCompletionTurnDto with _$DialogueCompletionTurnDto {
  const factory DialogueCompletionTurnDto({
    required String turnId,
    required int orderIndex,
    required String targetText,
    int? bestScore,
    String? bestClassification,
  }) = _DialogueCompletionTurnDto;

  const DialogueCompletionTurnDto._();

  factory DialogueCompletionTurnDto.fromJson(Map<String, dynamic> json) =>
      _$DialogueCompletionTurnDtoFromJson(json);

  PronunciationDialogueCompletionTurn toEntity() {
    return PronunciationDialogueCompletionTurn(
      turnId: turnId,
      orderIndex: orderIndex,
      targetText: targetText,
      bestScore: bestScore,
      bestClassification: bestClassification,
    );
  }
}

@freezed
abstract class DialogueTurnDto with _$DialogueTurnDto {
  const factory DialogueTurnDto({
    required String id,
    required int orderIndex,
    @Default('LEARNER') String turnRole,
    required String speakerKey,
    required String speakerDisplayName,
    required String targetText,
    required int attemptCount,
    @Default(true) bool isAssessable,
    required bool isCompleted,
    required int totalTurnCount,
    String? translation,
    String? optionalHint,
    int? bestScore,
    String? bestClassification,
    String? bestAttemptId,
    String? lastAttemptId,
    String? lastPracticedAt,
  }) = _DialogueTurnDto;

  const DialogueTurnDto._();

  factory DialogueTurnDto.fromJson(Map<String, dynamic> json) =>
      _$DialogueTurnDtoFromJson(json);

  PronunciationDialogueTurn toEntity() {
    return PronunciationDialogueTurn(
      id: id,
      orderIndex: orderIndex,
      turnRole: turnRole,
      speakerKey: speakerKey,
      speakerDisplayName: speakerDisplayName,
      targetText: targetText,
      translation: translation,
      optionalHint: optionalHint,
      attemptCount: attemptCount,
      bestScore: bestScore,
      bestClassification: bestClassification,
      bestAttemptId: bestAttemptId,
      lastAttemptId: lastAttemptId,
      lastPracticedAt: lastPracticedAt == null
          ? null
          : DateTime.parse(lastPracticedAt!),
      isAssessable: isAssessable,
      isCompleted: isCompleted,
      totalTurnCount: totalTurnCount,
    );
  }
}
