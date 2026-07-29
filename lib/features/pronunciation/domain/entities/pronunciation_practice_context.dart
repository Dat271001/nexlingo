final class PronunciationPracticeContext {
  const PronunciationPracticeContext({
    required this.mode,
    this.dialogueId,
    this.dialogueTitle,
    this.turnId,
    this.turnOrder,
    this.turnRole,
    this.speakerKey,
    this.speakerDisplayName,
    this.completedTurnCount,
    this.totalTurnCount,
    this.progressPercent,
    this.isDialogueCompleted,
    this.nextTurnId,
    this.nextConversationTurnId,
    this.nextLearnerTurnId,
  });

  final String mode;
  final String? dialogueId;
  final String? dialogueTitle;
  final String? turnId;
  final int? turnOrder;
  final String? turnRole;
  final String? speakerKey;
  final String? speakerDisplayName;
  final int? completedTurnCount;
  final int? totalTurnCount;
  final double? progressPercent;
  final bool? isDialogueCompleted;
  final String? nextTurnId;
  final String? nextConversationTurnId;
  final String? nextLearnerTurnId;

  bool get isDialogueTurn => mode == 'DIALOGUE_TURN';
}

final class PronunciationAttemptDialogueContext {
  const PronunciationAttemptDialogueContext({
    required this.id,
    required this.title,
  });

  final String id;
  final String title;
}

final class PronunciationAttemptDialogueTurnContext {
  const PronunciationAttemptDialogueTurnContext({
    required this.id,
    required this.orderIndex,
    required this.speakerDisplayName,
  });

  final String id;
  final int orderIndex;
  final String speakerDisplayName;
}
