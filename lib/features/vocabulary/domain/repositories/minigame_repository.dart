import 'package:nexlingo/core/error/result.dart';

import '../entities/vocabulary_models.dart';
import '../entities/word_assignment.dart';
import '../entities/word_round.dart';

abstract interface class MinigameRepository {
  Future<Result<RoundWordList>> words(int topicId);
  Future<Result<WordRound>> start(int vocabularyId);
  Future<Result<WordRound>> round(int roundId);
  Future<Result<RoundAnswer>> answer(FrozenRoundAnswer answer);
  Future<Result<WordRound>> complete(int roundId);
  Future<Result<VocabPage<WordRound>>> history({
    int? topicId,
    int? vocabularyId,
    int page = 0,
    int size = 20,
  });
  Future<Result<RoundTopicHistory>> topicHistory(int topicId);
  Future<Result<VocabPage<WordAssignment>>> assignments({
    String status = 'ALL',
    int page = 0,
    int size = 20,
  });
  Future<Result<RoundWordList>> assignmentWords(int courseId, int assignmentId);
  Future<Result<VocabPage<WordAssignment>>> courseAssignments(
    int courseId, {
    int page = 0,
  });
  Future<Result<WordSubmission>> submitAssignment(
    int courseId,
    int assignmentId, [
    int? resultRefId,
  ]);
  Future<Result<WordSubmission>> submission(int courseId, int assignmentId);
}
