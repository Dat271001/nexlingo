import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';

enum PronunciationPracticeMode { sentence, dialogueTurn }

final class PronunciationPracticeTarget {
  const PronunciationPracticeTarget._({
    required this.mode,
    required this.id,
    required this.targetText,
    this.translation,
    this.difficulty,
    this.referenceAudioUrl,
    this.dialogueId,
    this.dialogueTitle,
    this.turnId,
    this.turnOrder,
    this.turnRole,
    this.totalTurnCount,
    this.speakerKey,
    this.speakerDisplayName,
  });

  factory PronunciationPracticeTarget.sentence(PronunciationExercise exercise) {
    return PronunciationPracticeTarget._(
      mode: PronunciationPracticeMode.sentence,
      id: exercise.id,
      targetText: exercise.targetText,
      translation: exercise.translation,
      difficulty: exercise.difficulty,
      referenceAudioUrl: exercise.referenceAudioUrl,
    );
  }

  factory PronunciationPracticeTarget.dialogueTurn({
    required PronunciationDialogueDetail dialogue,
    required PronunciationDialogueTurn turn,
  }) {
    final learnerTurns = dialogue.assessableTurns;
    final learnerIndex = learnerTurns.indexWhere((item) => item.id == turn.id);
    final learnerTurnOrder = learnerIndex >= 0
        ? learnerIndex + 1
        : turn.orderIndex;

    return PronunciationPracticeTarget._(
      mode: PronunciationPracticeMode.dialogueTurn,
      id: turn.id,
      targetText: turn.targetText,
      translation: turn.translation,
      dialogueId: dialogue.id,
      dialogueTitle: dialogue.title,
      turnId: turn.id,
      turnOrder: learnerTurnOrder,
      turnRole: turn.turnRole,
      totalTurnCount: dialogue.totalTurnCount,
      speakerKey: turn.speakerKey,
      speakerDisplayName: turn.speakerDisplayName,
    );
  }

  final PronunciationPracticeMode mode;
  final String id;
  final String targetText;
  final String? translation;
  final DifficultyLevel? difficulty;
  final String? referenceAudioUrl;
  final String? dialogueId;
  final String? dialogueTitle;
  final String? turnId;
  final int? turnOrder;
  final String? turnRole;
  final int? totalTurnCount;
  final String? speakerKey;
  final String? speakerDisplayName;

  bool get isDialogueTurn => mode == PronunciationPracticeMode.dialogueTurn;
}
