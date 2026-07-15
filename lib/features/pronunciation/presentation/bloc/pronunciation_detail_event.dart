sealed class PronunciationDetailEvent {
  const PronunciationDetailEvent();
}

final class PronunciationDetailRequested extends PronunciationDetailEvent {
  const PronunciationDetailRequested(this.attemptId);

  final String attemptId;
}
