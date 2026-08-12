import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';

part 'exercise_dto.freezed.dart';
part 'exercise_dto.g.dart';

@freezed
abstract class ExerciseDto with _$ExerciseDto {
  const factory ExerciseDto({
    required String id,
    required String targetText,
    String? translation,
    String? difficulty,
    String? referenceAudioUrl,
  }) = _ExerciseDto;

  const ExerciseDto._();

  factory ExerciseDto.fromJson(Map<String, dynamic> json) =>
      _$ExerciseDtoFromJson(json);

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
