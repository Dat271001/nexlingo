import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';

abstract interface class PronunciationExerciseRepository {
  Future<Result<List<PronunciationExercise>>> getExercises();
  Future<Result<PronunciationExercise>> getExerciseById(String id);
}
