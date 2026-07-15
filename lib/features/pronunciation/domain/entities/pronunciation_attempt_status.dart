enum PronunciationAttemptStatus {
  completed,
  failed,
  processing,
  unknown;

  static PronunciationAttemptStatus fromApiString(String value) {
    return switch (value.toUpperCase()) {
      'COMPLETED' => PronunciationAttemptStatus.completed,
      'FAILED' => PronunciationAttemptStatus.failed,
      'PROCESSING' => PronunciationAttemptStatus.processing,
      _ => PronunciationAttemptStatus.unknown,
    };
  }

  String get labelKey {
    return switch (this) {
      PronunciationAttemptStatus.completed => 'statusCompleted',
      PronunciationAttemptStatus.failed => 'statusFailed',
      PronunciationAttemptStatus.processing => 'statusProcessing',
      PronunciationAttemptStatus.unknown => 'statusUnknown',
    };
  }
}
