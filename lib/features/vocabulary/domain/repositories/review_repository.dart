import 'package:nexlingo/core/error/result.dart';
import '../entities/review_session.dart';

abstract interface class ReviewRepository {
  Future<Result<ReviewSession>> start({int? words, int? topicId});
  Future<Result<ReviewSession>> session(int id);
  Future<Result<ReviewHint>> hint(int id, int position);
  Future<Result<ReviewAnswerResult>> answer(
    int id,
    int position,
    ReviewSubmission submission,
  );
  Future<Result<ReviewSummary>> complete(int id);
  Future<Result<ReviewSession>> known(int vocabularyId);
  Future<Result<ReviewWordHistory>> history(int vocabularyId);
}

abstract interface class ReviewRecoveryStore {
  Future<int?> read();
  Future<void> write(int? sessionId);
}
