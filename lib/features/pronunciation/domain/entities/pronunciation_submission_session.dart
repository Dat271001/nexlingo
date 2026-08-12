import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

enum SubmissionFailureDisposition {
  none,
  ambiguousRetrySameKey,
  terminalRetryNewKey,
  requestInProgress,
}

final class PronunciationSubmissionSession {
  const PronunciationSubmissionSession({
    required this.recordedAudio,
    required this.idempotencyKey,
    this.attemptId,
    this.failureDisposition = SubmissionFailureDisposition.none,
  });

  final RecordedAudio recordedAudio;
  final String idempotencyKey;
  final String? attemptId;
  final SubmissionFailureDisposition failureDisposition;

  PronunciationSubmissionSession withAttemptId(String attemptId) {
    return PronunciationSubmissionSession(
      recordedAudio: recordedAudio,
      idempotencyKey: idempotencyKey,
      attemptId: attemptId,
      failureDisposition: failureDisposition,
    );
  }

  PronunciationSubmissionSession withFailureDisposition(
    SubmissionFailureDisposition disposition,
  ) {
    return PronunciationSubmissionSession(
      recordedAudio: recordedAudio,
      idempotencyKey: idempotencyKey,
      attemptId: attemptId,
      failureDisposition: disposition,
    );
  }
}
