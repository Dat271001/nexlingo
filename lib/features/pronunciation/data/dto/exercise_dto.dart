import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';

part 'exercise_dto.g.dart';

@JsonSerializable()
final class ExerciseDto {
  const ExerciseDto({
    required this.id,
    required this.targetText,
    this.translation,
    this.difficulty,
    this.referenceAudioUrl,
  });

  factory ExerciseDto.fromJson(Map<String, dynamic> json) =>
      _$ExerciseDtoFromJson(json);

  final String id;
  final String targetText;
  final String? translation;
  final String? difficulty;
  final String? referenceAudioUrl;

  Map<String, dynamic> toJson() => _$ExerciseDtoToJson(this);

  PronunciationExercise toEntity() {
    return PronunciationExercise(
      id: id,
      targetText: targetText,
      translation: translation,
      difficulty: difficulty != null
          ? DifficultyLevel.fromString(difficulty!)
          : null,
      referenceAudioUrl: referenceAudioUrl,
    );
  }
}
