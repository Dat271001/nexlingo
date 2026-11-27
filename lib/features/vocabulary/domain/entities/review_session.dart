import 'vocabulary_models.dart';

enum ReviewExerciseType {
  listenPickWord,
  listenPickMeaning,
  imagePickWord,
  pickIpa,
  matchPairs,
  scramble,
  clozePick,
  collocationPick,
  dialogueFill,
  pickCorrectUsage,
  typeFromMeaning,
  dictation,
  clozeType,
  unknown;

  bool get typing =>
      this == typeFromMeaning || this == dictation || this == clozeType;
  bool get listening =>
      this == listenPickWord || this == listenPickMeaning || this == dictation;
  bool get choice =>
      !typing && this != matchPairs && this != scramble && this != unknown;
}

enum ReviewMode { review, knownCheck, unknown }

enum ReviewSessionStatus { inProgress, completed, expired, unknown }

enum ReviewExerciseGroup { recognition, recall, production, unknown }

enum ReviewProblem {
  noDue,
  missing,
  ended,
  position,
  hint,
  answer,
  alreadyKnown,
}

final class ReviewOption {
  const ReviewOption(this.key, this.text);
  final String key, text;
}

final class ReviewMatchWord {
  const ReviewMatchWord(this.id, this.word);
  final int id;
  final String word;
}

final class ReviewHint {
  const ReviewHint({
    this.firstLetter,
    this.wordLengths = const [],
    this.removedKeys = const [],
  });
  final String? firstLetter;
  final List<int> wordLengths;
  final List<String> removedKeys;
}

final class ReviewQuestion {
  const ReviewQuestion({
    this.audioUrl,
    this.imageUrl,
    this.word,
    this.definitionVi,
    this.sentence,
    this.translationVi,
    this.phrase,
    this.meaningVi,
    this.options = const [],
    this.words = const [],
    this.letters = const [],
    this.lines = const [],
    this.hint,
    this.valid = true,
  });
  final String? audioUrl,
      imageUrl,
      word,
      definitionVi,
      sentence,
      translationVi,
      phrase,
      meaningVi;
  final List<ReviewOption> options;
  final List<ReviewMatchWord> words;
  final List<String> letters;
  final List<VocabularyDialogueLine> lines;
  final ReviewHint? hint;
  final bool valid;
}

final class ReviewPair {
  const ReviewPair(this.vocabularyId, this.key);
  final int vocabularyId;
  final String key;
}

final class ReviewPairResult {
  const ReviewPairResult(
    this.vocabularyId,
    this.answeredKey,
    this.expectedKey,
    this.correct,
  );
  final int vocabularyId;
  final String? answeredKey, expectedKey;
  final bool correct;
}

final class ReviewWordResult {
  const ReviewWordResult({
    required this.vocabularyId,
    required this.word,
    this.rating,
    required this.statusBefore,
    required this.statusAfter,
    this.recallBeforePct,
    this.stabilityDays,
    this.nextReviewAt,
    this.bonusXp,
  });
  final int vocabularyId;
  final String word;
  final ReviewRating? rating;
  final VocabularyStatus statusBefore, statusAfter;
  final double? recallBeforePct, stabilityDays;
  final DateTime? nextReviewAt;
  final int? bonusXp;
}

final class ReviewAnswerResult {
  const ReviewAnswerResult({
    required this.position,
    required this.correct,
    this.answer,
    this.expectedAnswer,
    this.rating,
    this.xpEarned,
    this.sessionXp,
    this.nextPosition,
    this.totalXp,
    this.currentStreak,
    this.pairs = const [],
    this.wordResults = const [],
  });
  final int position;
  final bool correct;
  final String? answer, expectedAnswer;
  final ReviewRating? rating;
  final int? xpEarned, sessionXp, nextPosition, totalXp, currentStreak;
  final List<ReviewPairResult> pairs;
  final List<ReviewWordResult> wordResults;
}

final class ReviewExercise {
  const ReviewExercise({
    required this.position,
    required this.type,
    required this.group,
    required this.question,
    required this.hintAvailable,
    required this.hintProvided,
    this.vocabularyIds = const [],
    this.result,
  });
  final int position;
  final ReviewExerciseType type;
  final ReviewExerciseGroup group;
  final ReviewQuestion question;
  final bool hintAvailable, hintProvided;
  final List<int> vocabularyIds;
  final ReviewAnswerResult? result;
  bool get supported => type != ReviewExerciseType.unknown && question.valid;
}

final class ReviewSession {
  const ReviewSession({
    required this.id,
    required this.mode,
    required this.status,
    required this.wordCount,
    required this.exerciseCount,
    required this.correctCount,
    required this.xpEarned,
    required this.currentPosition,
    required this.exercises,
    this.startedAt,
    this.expiresAt,
    this.completedAt,
  });
  final int id, wordCount, exerciseCount, correctCount, xpEarned;
  final int? currentPosition;
  final ReviewMode mode;
  final ReviewSessionStatus status;
  final DateTime? startedAt, expiresAt, completedAt;
  final List<ReviewExercise> exercises;
  ReviewExercise? at(int? position) =>
      exercises.where((e) => e.position == position).firstOrNull;
}

final class ReviewSummary {
  const ReviewSummary({
    required this.sessionId,
    required this.status,
    required this.wordCount,
    required this.exerciseCount,
    required this.answeredCount,
    required this.correctCount,
    required this.xpEarned,
    required this.rememberedWords,
    required this.forgottenWords,
    required this.unfinishedWords,
    required this.levelUps,
    required this.levelDowns,
    required this.words,
  });
  final int sessionId,
      wordCount,
      exerciseCount,
      answeredCount,
      correctCount,
      xpEarned,
      rememberedWords,
      forgottenWords,
      unfinishedWords,
      levelUps,
      levelDowns;
  final ReviewSessionStatus status;
  final List<ReviewWordResult> words;
}

final class ReviewHistoryEntry {
  const ReviewHistoryEntry({
    this.answeredAt,
    required this.sessionId,
    required this.type,
    required this.group,
    required this.correct,
    required this.hinted,
    this.rating,
  });
  final DateTime? answeredAt;
  final int sessionId;
  final ReviewExerciseType type;
  final ReviewExerciseGroup group;
  final bool correct, hinted;
  final ReviewRating? rating;
}

final class ReviewWordHistory {
  const ReviewWordHistory({
    required this.vocabularyId,
    required this.word,
    required this.status,
    this.recallPct,
    this.stabilityDays,
    this.nextReviewAt,
    this.typedCorrectCount,
    this.usageCorrectCount,
    required this.answers,
  });
  final int vocabularyId;
  final String word;
  final VocabularyStatus status;
  final double? recallPct, stabilityDays;
  final DateTime? nextReviewAt;
  final int? typedCorrectCount, usageCorrectCount;
  final List<ReviewHistoryEntry> answers;
}

final class ReviewSubmission {
  const ReviewSubmission({
    this.answer,
    this.pairs = const [],
    required this.responseMs,
  });
  final String? answer;
  final List<ReviewPair> pairs;
  final int responseMs;
}
