import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_failure_details.dart';
import 'package:nexlingo/features/pronunciation/domain/mappers/pronunciation_attempt_detail_mapper.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';

@lazySingleton
final class PronunciationAttemptAnalysisCoordinator {
  const PronunciationAttemptAnalysisCoordinator({
    required PronunciationAttemptRepository repository,
    @ignoreParam this.pollInterval = const Duration(seconds: 1),
    @ignoreParam this.maxAttempts = 30,
  }) : _repository = repository;

  final PronunciationAttemptRepository _repository;
  final Duration pollInterval;
  final int maxAttempts;

  Stream<Result<AssessmentResult>> watch(AssessmentResult initial) {
    var isActive = true;
    Timer? pollTimer;
    Completer<void>? delayCompletion;
    late final StreamController<Result<AssessmentResult>> controller;

    Future<void> waitForNextPoll() {
      final completion = Completer<void>();
      delayCompletion = completion;
      pollTimer = Timer(pollInterval, completion.complete);
      return completion.future.whenComplete(() {
        if (identical(delayCompletion, completion)) {
          delayCompletion = null;
          pollTimer = null;
        }
      });
    }

    Future<void> poll() async {
      if (maxAttempts <= 0) {
        controller.add(
          const Result<AssessmentResult>.failure(
            AppFailure(
              code: AppErrorCode.timeout,
              message: 'Pronunciation attempt analysis timed out.',
            ),
          ),
        );
        await controller.close();
        return;
      }

      for (var attempts = 0; attempts < maxAttempts && isActive; attempts++) {
        final result = await _repository.getAttempt(initial.attemptId);
        if (!isActive) {
          return;
        }

        final detail = result.dataOrNull;
        if (detail == null) {
          controller.add(
            Result<AssessmentResult>.failure(result.failureOrNull!),
          );
          await controller.close();
          return;
        }
        if (detail.attemptId != initial.attemptId) {
          controller.add(
            const Result<AssessmentResult>.failure(
              AppFailure(
                code: AppErrorCode.validation,
                message: 'Attempt detail does not match the requested attempt.',
              ),
            ),
          );
          await controller.close();
          return;
        }

        switch (detail.status) {
          case PronunciationAttemptStatus.completed:
            final assessment = mapPronunciationAttemptDetailToAssessmentResult(
              detail,
            );
            if (assessment == null) {
              controller.add(
                const Result<AssessmentResult>.failure(
                  AppFailure(
                    code: AppErrorCode.parsing,
                    message: 'Completed assessment data is incomplete.',
                  ),
                ),
              );
              await controller.close();
              return;
            }
            controller.add(
              Result<AssessmentResult>.success(
                _preservePhonemeEvidence(initial, assessment),
              ),
            );
            await controller.close();
            return;
          case PronunciationAttemptStatus.failed:
            controller.add(
              Result<AssessmentResult>.failure(_failureFromDetail(detail)),
            );
            await controller.close();
            return;
          case PronunciationAttemptStatus.processing:
          case PronunciationAttemptStatus.unknown:
            if (attempts == maxAttempts - 1) {
              controller.add(
                const Result<AssessmentResult>.failure(
                  AppFailure(
                    code: AppErrorCode.timeout,
                    message: 'Pronunciation attempt analysis timed out.',
                  ),
                ),
              );
              await controller.close();
              return;
            }
            await waitForNextPoll();
        }
      }
    }

    controller = StreamController<Result<AssessmentResult>>(
      onListen: () => unawaited(poll()),
      onCancel: () {
        isActive = false;
        pollTimer?.cancel();
        if (delayCompletion case final completion?
            when !completion.isCompleted) {
          completion.complete();
        }
      },
    );
    return controller.stream;
  }
}

AppFailure _failureFromDetail(PronunciationAttemptDetail detail) {
  final details = PronunciationFailureDetails(
    code: detail.failureCode ?? 'ASSESSMENT_FAILED',
    message: detail.failureMessage ?? 'Pronunciation assessment failed.',
    retryable: detail.failureRetryable,
    attemptId: detail.attemptId,
  );
  return AppFailure(
    code: AppErrorCode.server,
    message: details.message,
    cause: details,
  );
}

AssessmentResult _preservePhonemeEvidence(
  AssessmentResult initial,
  AssessmentResult update,
) {
  final preserveInitialPhonemeEvidence =
      _hasRealPhonemeEvidence(initial.detailedFeedback) &&
      !_hasRealPhonemeEvidence(update.detailedFeedback);
  final practiceContext = update.practiceContext ?? initial.practiceContext;
  if (!preserveInitialPhonemeEvidence &&
      identical(practiceContext, update.practiceContext)) {
    return update;
  }

  return AssessmentResult(
    attemptId: update.attemptId,
    targetText: update.targetText,
    score: update.score,
    classification: update.classification,
    confidence: update.confidence,
    probabilities: update.probabilities,
    model: update.model,
    createdAt: update.createdAt,
    detailedFeedback: preserveInitialPhonemeEvidence
        ? initial.detailedFeedback
        : update.detailedFeedback,
    contentMatch: update.contentMatch,
    audioQuality: update.audioQuality,
    rawPronunciationScore: update.rawPronunciationScore,
    rawPronunciationClassification: update.rawPronunciationClassification,
    rawPronunciationConfidence: update.rawPronunciationConfidence,
    rawPronunciationProbabilities: update.rawPronunciationProbabilities,
    finalScore: update.finalScore,
    finalClassification: update.finalClassification,
    scoreValid: update.scoreValid,
    scoreStatus: update.scoreStatus,
    practiceContext: practiceContext,
  );
}

bool _hasRealPhonemeEvidence(PronunciationDetailedFeedback? feedback) {
  return feedback?.phonemeAssessment?.available == true &&
      feedback!.words.any((word) => word.phonemes.isNotEmpty);
}
