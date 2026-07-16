import 'package:nexlingo/features/pronunciation/domain/entities/assessment_probabilities.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

enum ContentMatchStatus {
  matched,
  partialMatch,
  mismatched,
  unverifiable;

  static ContentMatchStatus fromApiString(String? value) {
    return switch (value?.toUpperCase()) {
      'MATCHED' => ContentMatchStatus.matched,
      'PARTIAL_MATCH' => ContentMatchStatus.partialMatch,
      'MISMATCHED' => ContentMatchStatus.mismatched,
      'UNVERIFIABLE' => ContentMatchStatus.unverifiable,
      _ => ContentMatchStatus.unverifiable,
    };
  }

  String toApiString() {
    return switch (this) {
      ContentMatchStatus.matched => 'MATCHED',
      ContentMatchStatus.partialMatch => 'PARTIAL_MATCH',
      ContentMatchStatus.mismatched => 'MISMATCHED',
      ContentMatchStatus.unverifiable => 'UNVERIFIABLE',
    };
  }
}

enum PronunciationScoreStatus {
  valid,
  limitedPartialContent,
  rejectedContentMismatch,
  unavailableContentUnverifiable;

  static PronunciationScoreStatus fromApiString(String? value) {
    return switch (value?.toUpperCase()) {
      'VALID' => PronunciationScoreStatus.valid,
      'LIMITED_PARTIAL_CONTENT' =>
        PronunciationScoreStatus.limitedPartialContent,
      'REJECTED_CONTENT_MISMATCH' =>
        PronunciationScoreStatus.rejectedContentMismatch,
      'UNAVAILABLE_CONTENT_UNVERIFIABLE' =>
        PronunciationScoreStatus.unavailableContentUnverifiable,
      _ => PronunciationScoreStatus.unavailableContentUnverifiable,
    };
  }

  String toApiString() {
    return switch (this) {
      PronunciationScoreStatus.valid => 'VALID',
      PronunciationScoreStatus.limitedPartialContent =>
        'LIMITED_PARTIAL_CONTENT',
      PronunciationScoreStatus.rejectedContentMismatch =>
        'REJECTED_CONTENT_MISMATCH',
      PronunciationScoreStatus.unavailableContentUnverifiable =>
        'UNAVAILABLE_CONTENT_UNVERIFIABLE',
    };
  }
}

final class PronunciationContentMatch {
  const PronunciationContentMatch({
    required this.version,
    required this.status,
    required this.recognizedText,
    required this.normalizedTargetText,
    required this.normalizedRecognizedText,
    required this.asrConfidence,
    required this.alignmentConfidence,
    required this.wordErrorRate,
    required this.characterErrorRate,
    required this.targetWordCoverage,
    required this.matchedWordRatio,
    required this.missingWordRatio,
    required this.substitutionRatio,
    required this.extraWordRatio,
    required this.speechCoverage,
    this.wordOperations = const <PronunciationWordOperation>[],
    this.missingWords = const <PronunciationMissingWord>[],
    this.substitutedWords = const <PronunciationSubstitutedWord>[],
    this.extraWords = const <PronunciationExtraWord>[],
  });

  final String version;
  final ContentMatchStatus status;
  final String recognizedText;
  final String normalizedTargetText;
  final String normalizedRecognizedText;
  final double asrConfidence;
  final double alignmentConfidence;
  final double wordErrorRate;
  final double characterErrorRate;
  final double targetWordCoverage;
  final double matchedWordRatio;
  final double missingWordRatio;
  final double substitutionRatio;
  final double extraWordRatio;
  final double speechCoverage;
  final List<PronunciationWordOperation> wordOperations;
  final List<PronunciationMissingWord> missingWords;
  final List<PronunciationSubstitutedWord> substitutedWords;
  final List<PronunciationExtraWord> extraWords;
}

final class PronunciationWordOperation {
  const PronunciationWordOperation({
    required this.kind,
    this.targetIndex,
    this.targetWord,
    this.recognizedIndex,
    this.recognizedWord,
  });

  final String kind;
  final int? targetIndex;
  final String? targetWord;
  final int? recognizedIndex;
  final String? recognizedWord;
}

final class PronunciationMissingWord {
  const PronunciationMissingWord({
    required this.targetIndex,
    required this.word,
  });

  final int targetIndex;
  final String word;
}

final class PronunciationSubstitutedWord {
  const PronunciationSubstitutedWord({
    required this.targetIndex,
    required this.targetWord,
    required this.recognizedIndex,
    required this.recognizedWord,
  });

  final int targetIndex;
  final String targetWord;
  final int recognizedIndex;
  final String recognizedWord;
}

final class PronunciationExtraWord {
  const PronunciationExtraWord({
    required this.recognizedIndex,
    required this.word,
  });

  final int recognizedIndex;
  final String word;
}

final class PronunciationScoreDiagnostics {
  const PronunciationScoreDiagnostics({
    this.rawScore,
    this.rawClassification,
    this.rawConfidence,
    this.rawProbabilities,
    this.finalScore,
    this.finalClassification,
    this.scoreValid,
    this.scoreStatus,
  });

  final int? rawScore;
  final PronunciationClassification? rawClassification;
  final double? rawConfidence;
  final AssessmentProbabilities? rawProbabilities;
  final int? finalScore;
  final PronunciationClassification? finalClassification;
  final bool? scoreValid;
  final PronunciationScoreStatus? scoreStatus;
}
