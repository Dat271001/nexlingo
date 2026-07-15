sealed class PronunciationHistoryEvent {
  const PronunciationHistoryEvent();
}

final class PronunciationHistoryRequested extends PronunciationHistoryEvent {
  const PronunciationHistoryRequested();
}

final class PronunciationHistoryRefreshed extends PronunciationHistoryEvent {
  const PronunciationHistoryRefreshed();
}

final class PronunciationHistoryNextPageRequested
    extends PronunciationHistoryEvent {
  const PronunciationHistoryNextPageRequested();
}
