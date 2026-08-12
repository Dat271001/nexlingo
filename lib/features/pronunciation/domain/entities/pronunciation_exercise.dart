import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';

final class PronunciationExercise {
  const PronunciationExercise({
    required this.id,
    required this.targetText,
    this.translation,
    this.difficulty,
    this.referenceAudioUrl,
  });

  final String id;
  final String targetText;
  final String? translation;
  final DifficultyLevel? difficulty;
  final String? referenceAudioUrl;
}
