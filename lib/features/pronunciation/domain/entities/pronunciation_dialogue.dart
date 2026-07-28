final class PronunciationDialogue {
  const PronunciationDialogue({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.topic,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.turnCount,
    required this.completedTurnCount,
    required this.progressPercent,
    required this.isCompleted,
    this.lastPracticedAt,
  });

  final String id;
  final String slug;
  final String title;
  final String description;
  final String topic;
  final String difficulty;
  final int estimatedMinutes;
  final int turnCount;
  final int completedTurnCount;
  final double progressPercent;
  final bool isCompleted;
  final DateTime? lastPracticedAt;
}

final class PronunciationDialoguePage {
  const PronunciationDialoguePage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<PronunciationDialogue> items;
  final int page;
  final int pageSize;
  final int total;
}

final class PronunciationDialogueTurn {
  const PronunciationDialogueTurn({
    required this.id,
    required this.orderIndex,
    required this.speakerKey,
    required this.speakerDisplayName,
    required this.targetText,
    required this.attemptCount,
    required this.isCompleted,
    required this.totalTurnCount,
    this.translation,
    this.optionalHint,
    this.bestScore,
    this.bestClassification,
    this.bestAttemptId,
    this.lastAttemptId,
    this.lastPracticedAt,
  });

  final String id;
  final int orderIndex;
  final String speakerKey;
  final String speakerDisplayName;
  final String targetText;
  final String? translation;
  final String? optionalHint;
  final int attemptCount;
  final int? bestScore;
  final String? bestClassification;
  final String? bestAttemptId;
  final String? lastAttemptId;
  final DateTime? lastPracticedAt;
  final bool isCompleted;
  final int totalTurnCount;
}

final class PronunciationDialogueDetail {
  const PronunciationDialogueDetail({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.topic,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.completedTurnCount,
    required this.totalTurnCount,
    required this.progressPercent,
    required this.isCompleted,
    required this.turns,
    this.lastPracticedAt,
  });

  final String id;
  final String slug;
  final String title;
  final String description;
  final String topic;
  final String difficulty;
  final int estimatedMinutes;
  final int completedTurnCount;
  final int totalTurnCount;
  final double progressPercent;
  final bool isCompleted;
  final DateTime? lastPracticedAt;
  final List<PronunciationDialogueTurn> turns;

  PronunciationDialogueTurn? turnById(String turnId) {
    for (final turn in turns) {
      if (turn.id == turnId) {
        return turn;
      }
    }
    return null;
  }
}
