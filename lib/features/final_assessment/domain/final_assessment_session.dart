import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';

/// Route-owned adapter: shares question controls, never calls onboarding APIs.
final class FinalAssessmentSession implements PlacementTestRepository {
  FinalAssessmentSession(
    this.repository, {
    required this.isCurrentAccount,
    this.allowNewSession = false,
  });
  final FinalAssessmentRepository repository;
  final bool Function() isCurrentAccount;
  final bool allowNewSession;
  int? roadmapVersion;
  bool resumedCompleted = false;
  PlacementAnswerSubmission? _textAttempt;
  PlacementPronunciationSubmission? _audioAttempt;
  bool _uncertain = false;
  int? _sessionId;
  static const _unavailable = AppFailure(
    code: AppErrorCode.validation,
    message: 'Assessment is unavailable',
    cause: FinalAssessmentFailure.notEligible,
  );

  @override
  Future<Result<PlacementQuestion>> startPlacementTest() async {
    if (!isCurrentAccount()) return const Result.failure(_unavailable);
    final eligibility = await repository.eligibility();
    if (!isCurrentAccount()) return const Result.failure(_unavailable);
    if (eligibility.failureOrNull case final failure?) {
      return Result.failure(failure);
    }
    final access = eligibility.dataOrNull!;
    if (roadmapVersion != null && roadmapVersion != access.roadmapVersion) {
      return const Result.failure(_unavailable);
    }
    roadmapVersion = access.roadmapVersion;
    final active = access.activeSessionId;
    final Result<PlacementQuestion> result;
    if (active != null) {
      result = await repository.nextQuestion(active);
    } else if (allowNewSession &&
        _sessionId == null &&
        access.eligible &&
        access.roadmapVersion != null) {
      result = await repository.start();
    } else {
      return const Result.failure(_unavailable);
    }
    if (result.dataOrNull case final question?) {
      resumedCompleted = question.isCompleted;
      _sessionId = question.sessionId;
      _textAttempt = null;
      _audioAttempt = null;
      _uncertain = false;
    }
    return result;
  }

  Future<Result<PlacementQuestion>> _submit({
    required int sessionId,
    required int questionId,
    required Future<Result<PlacementQuestion>> Function() send,
  }) async {
    if (!isCurrentAccount()) return const Result.failure(_unavailable);
    if (_uncertain) {
      final current = await repository.nextQuestion(sessionId);
      if (!isCurrentAccount()) return const Result.failure(_unavailable);
      if (current.isFailure) return current;
      final question = current.dataOrNull!;
      if (question.sessionId != sessionId) {
        return const Result.failure(_unavailable);
      }
      if (question.isCompleted || question.id != questionId) {
        _clear();
        return current;
      }
    }
    final result = await send();
    if (result.isSuccess) {
      _clear();
    } else if (result.failureOrNull?.cause == OnboardingFailure.invalidAudio ||
        result.failureOrNull?.cause == OnboardingFailure.invalidPayload) {
      _clear();
    } else {
      // Freeze the original payload even if the user edits their local selection.
      _uncertain = true;
    }
    return result;
  }

  void _clear() {
    _uncertain = false;
    _textAttempt = null;
    _audioAttempt = null;
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  ) {
    final answer = _textAttempt ??= submission;
    return _submit(
      sessionId: answer.sessionId,
      questionId: answer.questionId,
      send: () => repository.submit(answer),
    );
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  ) {
    final answer = _audioAttempt ??= submission;
    return _submit(
      sessionId: answer.sessionId,
      questionId: answer.questionId,
      send: () => repository.submitAudio(answer),
    );
  }

  @override
  Future<Result<void>> skipPlacementTest() async =>
      const Result.failure(_unavailable);
  @override
  Future<Result<void>> completePlacementTest(int sessionId) async =>
      const Result.failure(_unavailable);
  @override
  Future<Result<PlacementResult>> getPlacementResult() async =>
      const Result.failure(_unavailable);
}
