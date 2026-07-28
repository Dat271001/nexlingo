import 'package:dio/dio.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

final class AssessmentSubmissionCommand {
  const AssessmentSubmissionCommand({
    required this.targetText,
    required this.audio,
    required this.idempotencyKey,
    required this.clientId,
    required this.requestId,
    this.exerciseId,
    this.cancelToken,
    this.onProgress,
  });

  final String targetText;
  final RecordedAudio audio;
  final String idempotencyKey;
  final String clientId;
  final String requestId;
  final String? exerciseId;
  final CancelToken? cancelToken;
  final void Function(double progress)? onProgress;
}

final class DialogueTurnAssessmentSubmissionCommand {
  const DialogueTurnAssessmentSubmissionCommand({
    required this.dialogueId,
    required this.turnId,
    required this.audio,
    required this.idempotencyKey,
    required this.clientId,
    required this.requestId,
    this.cancelToken,
    this.onProgress,
  });

  final String dialogueId;
  final String turnId;
  final RecordedAudio audio;
  final String idempotencyKey;
  final String clientId;
  final String requestId;
  final CancelToken? cancelToken;
  final void Function(double progress)? onProgress;
}

abstract interface class PronunciationAssessmentRepository {
  Future<Result<AssessmentResult>> assessPronunciation(
    AssessmentSubmissionCommand command,
  );

  Future<Result<AssessmentResult>> assessDialogueTurn(
    DialogueTurnAssessmentSubmissionCommand command,
  );
}
