import 'package:nexlingo/core/error/result.dart';
import 'skill_exercise.dart';

abstract interface class SkillExerciseRepository {
  Future<Result<ExercisePage>> catalog(
    ExerciseSkill skill, {
    String? cefr,
    int? topicId,
    int? grammarPointId,
    int page = 0,
  });
  Future<Result<List<GrammarPoint>>> grammarPoints({String? cefr});
  Future<Result<ExerciseAttempt>> start(int exerciseId);
  Future<Result<int>> currentExerciseId(int exerciseId);
  Future<Result<ExerciseResult>> submit(ExerciseSubmission submission);
  Future<Result<ExerciseResult>> result(int attemptId);
  Future<Result<ExercisePage>> history(ExerciseSkill skill, {int page = 0});
  Future<Result<bool>> assignmentSubmitted(ExerciseAssignment assignment);
  Future<Result<ExerciseResult?>> firstAssignmentResult(
    ExerciseAssignment assignment,
    int exerciseId,
  );
  Future<Result<void>> linkAssignment(
    ExerciseAssignment assignment,
    int attemptId,
  );
}

final class ExerciseDraft {
  ExerciseDraft({
    required this.attempt,
    Map<int, ExerciseAnswer> answers = const {},
    this.listenCount = 0,
    this.frozen,
    this.submitted = false,
    this.assignment,
  }) : answers = Map.unmodifiable(answers);
  final ExerciseAttempt attempt;
  final Map<int, ExerciseAnswer> answers;
  final int listenCount;
  final ExerciseSubmission? frozen;
  final bool submitted;
  final ExerciseAssignment? assignment;
}

abstract interface class ExerciseDraftStore {
  Future<Result<ExerciseDraft?>> read(int exerciseId);
  Future<Result<void>> write(ExerciseDraft draft);
  Future<Result<void>> remove(int exerciseId);
}
