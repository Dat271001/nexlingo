enum DetailedPronunciationStatus {
  correct,
  nearlyCorrect,
  wrong,
  unassessed;

  static DetailedPronunciationStatus fromApiString(String? value) {
    return switch (value?.toUpperCase()) {
      'CORRECT' => DetailedPronunciationStatus.correct,
      'NEARLY_CORRECT' => DetailedPronunciationStatus.nearlyCorrect,
      'WRONG' => DetailedPronunciationStatus.wrong,
      'UNASSESSED' => DetailedPronunciationStatus.unassessed,
      _ => DetailedPronunciationStatus.unassessed,
    };
  }

  String toApiString() {
    return switch (this) {
      DetailedPronunciationStatus.correct => 'CORRECT',
      DetailedPronunciationStatus.nearlyCorrect => 'NEARLY_CORRECT',
      DetailedPronunciationStatus.wrong => 'WRONG',
      DetailedPronunciationStatus.unassessed => 'UNASSESSED',
    };
  }
}

final class PronunciationDetailedFeedback {
  const PronunciationDetailedFeedback({
    this.available,
    this.version,
    this.statusThresholdVersion,
    this.error,
    this.alignment,
    this.words = const <PronunciationWordFeedback>[],
  });

  final bool? available;
  final String? version;
  final String? statusThresholdVersion;
  final PronunciationDetailedFeedbackError? error;
  final PronunciationAlignmentInfo? alignment;
  final List<PronunciationWordFeedback> words;

  bool get isRenderable => available != false && words.isNotEmpty;
}

final class PronunciationAlignmentInfo {
  const PronunciationAlignmentInfo({
    required this.status,
    this.confidence,
    this.modelName,
    this.modelVersion,
  });

  final String status;
  final double? confidence;
  final String? modelName;
  final String? modelVersion;
}

final class PronunciationWordFeedback {
  const PronunciationWordFeedback({
    required this.index,
    required this.text,
    this.startMs,
    this.endMs,
    this.score,
    this.status = DetailedPronunciationStatus.unassessed,
    this.alignmentConfidence,
    this.phonemes = const <PronunciationPhonemeFeedback>[],
    this.displaySegments = const <PronunciationDisplaySegment>[],
  });

  final int? index;
  final String text;
  final int? startMs;
  final int? endMs;
  final int? score;
  final DetailedPronunciationStatus status;
  final double? alignmentConfidence;
  final List<PronunciationPhonemeFeedback> phonemes;
  final List<PronunciationDisplaySegment> displaySegments;
}

final class PronunciationPhonemeFeedback {
  const PronunciationPhonemeFeedback({
    required this.index,
    required this.symbol,
    this.startMs,
    this.endMs,
    this.score,
    this.status = DetailedPronunciationStatus.unassessed,
    this.confidence,
  });

  final int? index;
  final String symbol;
  final int? startMs;
  final int? endMs;
  final int? score;
  final DetailedPronunciationStatus status;
  final double? confidence;
}

final class PronunciationDisplaySegment {
  const PronunciationDisplaySegment({
    required this.text,
    this.startChar,
    this.endChar,
    this.score,
    this.status = DetailedPronunciationStatus.unassessed,
    this.phonemeIndexes = const <int>[],
  });

  final String text;
  final int? startChar;
  final int? endChar;
  final int? score;
  final DetailedPronunciationStatus status;
  final List<int> phonemeIndexes;
}

final class PronunciationDetailedFeedbackError {
  const PronunciationDetailedFeedbackError({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;
}
