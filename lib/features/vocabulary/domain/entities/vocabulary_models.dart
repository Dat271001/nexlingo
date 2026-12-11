enum VocabularyStatus {
  newWord('NEW'),
  learning('LEARNING'),
  reviewing('REVIEWING'),
  mastered('MASTERED'),
  proficient('PROFICIENT'),
  unknown(null);

  const VocabularyStatus(this.backendValue);

  final String? backendValue;
}

enum CefrLevel {
  a1('A1'),
  a2('A2'),
  b1('B1'),
  b2('B2'),
  c1('C1'),
  c2('C2');

  const CefrLevel(this.backendValue);

  final String backendValue;
}

enum ReviewRating {
  again('AGAIN'),
  hard('HARD'),
  fair('FAIR'),
  good('GOOD'),
  easy('EASY');

  const ReviewRating(this.backendValue);

  final String backendValue;
}

enum MiniGameType {
  listenChoose('LISTEN_CHOOSE'),
  wordScramble('WORD_SCRAMBLE'),
  fillContext('FILL_CONTEXT'),
  matchingFlash('MATCHING_FLASH');

  const MiniGameType(this.backendValue);

  final String backendValue;
}

final class VocabPage<T> {
  const VocabPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalElements,
  });

  final List<T> items;
  final int page;
  final int totalPages;
  final int totalElements;

  bool get hasMore => page + 1 < totalPages;
}

final class VocabularyTopic {
  const VocabularyTopic({
    required this.id,
    required this.nameEn,
    required this.nameVi,
    this.iconUrl,
    this.vocabularyCount,
    this.masteredCount,
  });

  final int id;
  final String nameEn;
  final String nameVi;
  final String? iconUrl;
  final int? vocabularyCount;
  final int? masteredCount;
}

final class VocabularyWord {
  const VocabularyWord({
    required this.id,
    required this.word,
    this.topicId,
    this.topicNameEn,
    this.topicNameVi,
    this.partsOfSpeech = const [],
    this.attribution = const {},
    this.ipaTranscription,
    this.cefrLevel,
    this.definitionVi,
    this.imageUrl,
    this.audioUsUrl,
    this.audioUkUrl,
    this.nuanceNote,
    this.progress,
    this.exampleSentences = const [],
    this.collocations = const [],
    this.dialogue = const [],
  });

  final int id;
  final String word;
  final int? topicId;
  final String? topicNameEn;
  final String? topicNameVi;
  final List<String> partsOfSpeech;
  final Map<String, String> attribution;
  final String? ipaTranscription;
  final String? cefrLevel;
  final String? definitionVi;
  final String? imageUrl;
  final String? audioUsUrl;
  final String? audioUkUrl;
  final String? nuanceNote;
  final VocabularyUserProgress? progress;
  final List<VocabularyExample> exampleSentences;
  final List<VocabularyCollocation> collocations;
  final List<VocabularyDialogueLine> dialogue;
}

final class VocabularyExample {
  const VocabularyExample({required this.sentence, this.translationVi});

  final String sentence;
  final String? translationVi;
}

final class VocabularyCollocation {
  const VocabularyCollocation({required this.phrase, this.meaningVi});

  final String phrase;
  final String? meaningVi;
}

final class VocabularyDialogueLine {
  const VocabularyDialogueLine({
    this.speaker,
    required this.text,
    this.translationVi,
  });

  final String? speaker;
  final String text;
  final String? translationVi;
}

final class VocabularyUserProgress {
  const VocabularyUserProgress({
    required this.status,
    this.lastReviewedAt,
    this.nextReviewAt,
  });

  final VocabularyStatus status;
  final DateTime? lastReviewedAt;
  final DateTime? nextReviewAt;
}

final class VocabularySummary {
  const VocabularySummary({
    this.total,
    this.newCount,
    this.learningCount,
    this.reviewingCount,
    this.masteredCount,
    this.proficientCount,
    this.dueTodayCount,
  });

  final int? total;
  final int? newCount;
  final int? learningCount;
  final int? reviewingCount;
  final int? masteredCount;
  final int? proficientCount;
  int? get masteredOnlyCount {
    final mastered = masteredCount, proficient = proficientCount;
    return mastered != null &&
            proficient != null &&
            proficient >= 0 &&
            mastered >= proficient
        ? mastered - proficient
        : null;
  }

  final int? dueTodayCount;
}

final class VocabularyProgress {
  const VocabularyProgress({
    required this.id,
    required this.vocabularyId,
    required this.word,
    required this.status,
    this.nextReviewAt,
    this.lastPracticedAt,
    this.correctCount,
    this.incorrectCount,
  });

  final int id;
  final int vocabularyId;
  final String word;
  final VocabularyStatus status;
  final DateTime? nextReviewAt;
  final DateTime? lastPracticedAt;
  final int? correctCount;
  final int? incorrectCount;
}

final class VocabularyStats {
  const VocabularyStats({this.totalXp, this.currentStreak, this.longestStreak});

  final int? totalXp;
  final int? currentStreak;
  final int? longestStreak;
}

final class VocabularyDuePage {
  const VocabularyDuePage({
    required this.items,
    required this.dueCount,
    required this.page,
    required this.totalPages,
    required this.totalElements,
  });

  final List<VocabularyWord> items;
  final int dueCount;
  final int page;
  final int totalPages;
  final int totalElements;

  bool get hasMore => page + 1 < totalPages;
}

final class ReviewReceipt {
  const ReviewReceipt({
    required this.vocabularyId,
    this.previousStatus,
    this.newStatus,
    this.nextReviewAt,
    this.intervalDays,
    this.xpEarned,
    this.totalXp,
    this.currentStreak,
  });

  final int vocabularyId;
  final VocabularyStatus? previousStatus;
  final VocabularyStatus? newStatus;
  final DateTime? nextReviewAt;
  final int? intervalDays;
  final int? xpEarned;
  final int? totalXp;
  final int? currentStreak;
}

final class MiniGameReceipt {
  const MiniGameReceipt({
    this.xpEarned,
    this.totalXp,
    this.currentStreak,
    this.newVocabularyStatus,
    this.levelUp,
    this.resultId,
  });

  final int? xpEarned;
  final int? totalXp;
  final int? currentStreak;
  final VocabularyStatus? newVocabularyStatus;
  final bool? levelUp;
  final int? resultId;
}

final class MiniGameHistoryItem {
  const MiniGameHistoryItem({
    required this.id,
    this.gameType,
    this.topicId,
    this.topicName,
    this.score,
    this.xpEarned,
    this.durationSeconds,
    this.playedAt,
  });

  final int id;
  final MiniGameType? gameType;
  final int? topicId;
  final String? topicName;
  final int? score;
  final int? xpEarned;
  final int? durationSeconds;
  final DateTime? playedAt;
}
