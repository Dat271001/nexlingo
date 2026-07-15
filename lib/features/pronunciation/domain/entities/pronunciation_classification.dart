enum PronunciationClassification {
  wrong,
  nearlyCorrect,
  correct;

  static PronunciationClassification fromString(String value) {
    final normalized = value.toUpperCase().replaceAll('_', '');
    return switch (normalized) {
      'WRONG' => PronunciationClassification.wrong,
      'NEARLYCORRECT' => PronunciationClassification.nearlyCorrect,
      'CORRECT' => PronunciationClassification.correct,
      _ => throw ArgumentError('Unknown classification: $value'),
    };
  }

  String toApiString() {
    return switch (this) {
      PronunciationClassification.wrong => 'WRONG',
      PronunciationClassification.nearlyCorrect => 'NEARLY_CORRECT',
      PronunciationClassification.correct => 'CORRECT',
    };
  }
}
