import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_submission_session.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

void main() {
  final audio = RecordedAudio(
    filePath: 'recording.wav',
    duration: const Duration(seconds: 2),
    format: AudioFormat.standard(),
  );

  test('keeps idempotency key for same preserved recording', () {
    final session = PronunciationSubmissionSession(
      recordedAudio: audio,
      idempotencyKey: 'key-1',
    );

    final retry = session.withFailureDisposition(
      SubmissionFailureDisposition.ambiguousRetrySameKey,
    );

    expect(retry.idempotencyKey, 'key-1');
    expect(retry.recordedAudio.filePath, 'recording.wav');
  });

  test('stores request in progress attempt ID', () {
    final session =
        PronunciationSubmissionSession(
              recordedAudio: audio,
              idempotencyKey: 'key-1',
            )
            .withAttemptId('attempt-1')
            .withFailureDisposition(
              SubmissionFailureDisposition.requestInProgress,
            );

    expect(session.attemptId, 'attempt-1');
    expect(
      session.failureDisposition,
      SubmissionFailureDisposition.requestInProgress,
    );
  });
}
