sealed class PronunciationPracticeEvent {
  const PronunciationPracticeEvent();
}

final class LoadExercise extends PronunciationPracticeEvent {
  const LoadExercise(this.exerciseId);

  final String exerciseId;
}

final class RequestMicrophonePermission extends PronunciationPracticeEvent {
  const RequestMicrophonePermission();
}

final class PlayReferenceAudio extends PronunciationPracticeEvent {
  const PlayReferenceAudio();
}

final class StopAudio extends PronunciationPracticeEvent {
  const StopAudio();
}

final class StartRecording extends PronunciationPracticeEvent {
  const StartRecording();
}

final class StopRecording extends PronunciationPracticeEvent {
  const StopRecording();
}

final class PlayRecording extends PronunciationPracticeEvent {
  const PlayRecording();
}

final class DiscardRecording extends PronunciationPracticeEvent {
  const DiscardRecording();
}

final class SubmitAssessment extends PronunciationPracticeEvent {
  const SubmitAssessment();
}

final class RetryUpload extends PronunciationPracticeEvent {
  const RetryUpload();
}

final class RetryExercise extends PronunciationPracticeEvent {
  const RetryExercise();
}

final class NavigateToNextExercise extends PronunciationPracticeEvent {
  const NavigateToNextExercise();
}

final class OpenAppSettings extends PronunciationPracticeEvent {
  const OpenAppSettings();
}

// Internal events for stream updates
final class _UpdateRecordingDuration extends PronunciationPracticeEvent {
  const _UpdateRecordingDuration(this.duration);

  final Duration duration;
}

final class _UpdateAmplitude extends PronunciationPracticeEvent {
  const _UpdateAmplitude(this.amplitude);

  final double amplitude;
}

final class _UpdateUploadProgress extends PronunciationPracticeEvent {
  const _UpdateUploadProgress(this.progress);

  final double progress;
}
