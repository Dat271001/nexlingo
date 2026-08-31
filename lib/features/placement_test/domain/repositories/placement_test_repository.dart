import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';

abstract interface class PlacementTestRepository {
  Future<Result<PlacementQuestion>> startPlacementTest();

  Future<Result<void>> skipPlacementTest();

  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  );

  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  );

  Future<Result<void>> completePlacementTest(int sessionId);

  Future<Result<PlacementResult>> getPlacementResult();
}
