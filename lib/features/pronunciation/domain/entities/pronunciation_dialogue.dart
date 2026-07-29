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
    this.scenarioContext,
    this.learnerRoleName,
    this.partnerRoleName,
    this.partnerDisplayName,
    this.coverKey,
    this.objectives = const <String>[],
    this.usefulPhrases = const <String>[],
    int? conversationTurnCount,
    int? assessableTurnCount,
  }) : conversationTurnCount = conversationTurnCount ?? turnCount,
       assessableTurnCount = assessableTurnCount ?? turnCount;

  final String id;
  final String slug;
  final String title;
  final String description;
  final String? scenarioContext;
  final String? learnerRoleName;
  final String? partnerRoleName;
  final String? partnerDisplayName;
  final String? coverKey;
  final List<String> objectives;
  final List<String> usefulPhrases;
  final String topic;
  final String difficulty;
  final int estimatedMinutes;
  final int turnCount;
  final int conversationTurnCount;
  final int assessableTurnCount;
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
    this.turnRole = 'LEARNER',
    this.isAssessable = true,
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
  final String turnRole;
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
  final bool isAssessable;
  final bool isCompleted;
  final int totalTurnCount;

  bool get isPartnerTurn => turnRole == 'PARTNER';
  bool get isLearnerTurn => turnRole == 'LEARNER' && isAssessable;
}

final class PronunciationDialogueCompletionTurn {
  const PronunciationDialogueCompletionTurn({
    required this.turnId,
    required this.orderIndex,
    required this.targetText,
    this.bestScore,
    this.bestClassification,
  });

  final String turnId;
  final int orderIndex;
  final String targetText;
  final int? bestScore;
  final String? bestClassification;
}

final class PronunciationDialogueCompletionSummary {
  const PronunciationDialogueCompletionSummary({
    required this.isCompleted,
    required this.completedTurnCount,
    required this.totalTurnCount,
    required this.averageBestScore,
    required this.strongestTurns,
    required this.needsPracticeTurns,
  });

  const PronunciationDialogueCompletionSummary.empty()
    : isCompleted = false,
      completedTurnCount = 0,
      totalTurnCount = 0,
      averageBestScore = null,
      strongestTurns = const <PronunciationDialogueCompletionTurn>[],
      needsPracticeTurns = const <PronunciationDialogueCompletionTurn>[];

  final bool isCompleted;
  final int completedTurnCount;
  final int totalTurnCount;
  final double? averageBestScore;
  final List<PronunciationDialogueCompletionTurn> strongestTurns;
  final List<PronunciationDialogueCompletionTurn> needsPracticeTurns;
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
    this.scenarioContext,
    this.learnerRoleName,
    this.partnerRoleName,
    this.partnerDisplayName,
    this.coverKey,
    this.objectives = const <String>[],
    this.usefulPhrases = const <String>[],
    int? conversationTurnCount,
    int? assessableTurnCount,
    this.completionSummary =
        const PronunciationDialogueCompletionSummary.empty(),
    this.lastPracticedAt,
  }) : conversationTurnCount = conversationTurnCount ?? totalTurnCount,
       assessableTurnCount = assessableTurnCount ?? totalTurnCount;

  final String id;
  final String slug;
  final String title;
  final String description;
  final String? scenarioContext;
  final String? learnerRoleName;
  final String? partnerRoleName;
  final String? partnerDisplayName;
  final String? coverKey;
  final List<String> objectives;
  final List<String> usefulPhrases;
  final String topic;
  final String difficulty;
  final int estimatedMinutes;
  final int conversationTurnCount;
  final int assessableTurnCount;
  final int completedTurnCount;
  final int totalTurnCount;
  final double progressPercent;
  final bool isCompleted;
  final DateTime? lastPracticedAt;
  final List<PronunciationDialogueTurn> turns;
  final PronunciationDialogueCompletionSummary completionSummary;

  PronunciationDialogueTurn? turnById(String turnId) {
    for (final turn in turns) {
      if (turn.id == turnId) {
        return turn;
      }
    }
    return null;
  }

  List<PronunciationDialogueTurn> get assessableTurns =>
      turns.where((turn) => turn.isLearnerTurn).toList(growable: false);

  PronunciationDialogueTurn? get nextLearnerTurn {
    for (final turn in turns) {
      if (turn.isLearnerTurn && !turn.isCompleted) {
        return turn;
      }
    }
    return assessableTurns.isEmpty ? null : assessableTurns.first;
  }
}
