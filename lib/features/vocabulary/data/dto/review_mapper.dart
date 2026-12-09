import '../../domain/entities/review_session.dart';
import '../../domain/entities/vocabulary_models.dart';

// JsonNode is deliberately decoded here, never by exercise widgets.
abstract final class ReviewMapper {
  static Map<String, dynamic> object(Object? v) {
    if (v is! Map<String, dynamic>) {
      throw const FormatException('Invalid review object');
    }
    return v;
  }

  static int integer(Object? v, {int min = 0}) {
    if (v is! int || v < min) {
      throw const FormatException('Invalid review integer');
    }
    return v;
  }

  static String text(Object? v) {
    if (v is! String || v.trim().isEmpty) {
      throw const FormatException('Invalid review text');
    }
    return v;
  }

  static List<T> list<T>(Object? v, T Function(Object?) map) {
    if (v == null) return const [];
    if (v is! List) throw const FormatException('Invalid review list');
    return List.unmodifiable(v.map(map));
  }

  static bool boolean(Object? v) {
    if (v is! bool) throw const FormatException('Invalid review boolean');
    return v;
  }

  static String? optionalText(Object? v) =>
      v is String && v.trim().isNotEmpty ? v : null;
  static int? count(Object? v) => v is int && v >= 0 ? v : null;
  static DateTime? date(Object? v) => v is String ? DateTime.tryParse(v) : null;
  static double? number(Object? v) =>
      v is num && v.isFinite && v >= 0 ? v.toDouble() : null;
  static double? percent(Object? v) {
    final n = number(v);
    return n != null && n <= 100 ? n : null;
  }

  static VocabularyStatus status(Object? v) =>
      VocabularyStatus.values
          .where((s) => s.backendValue == v && v != null)
          .firstOrNull ??
      VocabularyStatus.unknown;
  static ReviewRating? rating(Object? v) =>
      ReviewRating.values.where((s) => s.backendValue == v).firstOrNull;
  static ReviewSessionStatus sessionStatus(Object? v) => switch (v) {
    'IN_PROGRESS' => ReviewSessionStatus.inProgress,
    'COMPLETED' => ReviewSessionStatus.completed,
    'EXPIRED' => ReviewSessionStatus.expired,
    _ => ReviewSessionStatus.unknown,
  };
  static ReviewExerciseGroup group(Object? v) => switch (v) {
    'RECOGNITION' => ReviewExerciseGroup.recognition,
    'RECALL' => ReviewExerciseGroup.recall,
    'PRODUCTION' => ReviewExerciseGroup.production,
    _ => ReviewExerciseGroup.unknown,
  };
  static ReviewExerciseType type(Object? v) =>
      const {
        'LISTEN_PICK_WORD': ReviewExerciseType.listenPickWord,
        'LISTEN_PICK_MEANING': ReviewExerciseType.listenPickMeaning,
        'IMAGE_PICK_WORD': ReviewExerciseType.imagePickWord,
        'PICK_IPA': ReviewExerciseType.pickIpa,
        'MATCH_PAIRS': ReviewExerciseType.matchPairs,
        'SCRAMBLE': ReviewExerciseType.scramble,
        'CLOZE_PICK': ReviewExerciseType.clozePick,
        'COLLOCATION_PICK': ReviewExerciseType.collocationPick,
        'DIALOGUE_FILL': ReviewExerciseType.dialogueFill,
        'PICK_CORRECT_USAGE': ReviewExerciseType.pickCorrectUsage,
        'TYPE_FROM_MEANING': ReviewExerciseType.typeFromMeaning,
        'DICTATION': ReviewExerciseType.dictation,
        'CLOZE_TYPE': ReviewExerciseType.clozeType,
      }[v] ??
      ReviewExerciseType.unknown;
  static ReviewHint hint(Object? v) {
    final j = object(v);
    return ReviewHint(
      firstLetter: optionalText(j['firstLetter']),
      wordLengths: list(j['wordLengths'], (v) => integer(v, min: 1)),
      removedKeys: list(j['removedKeys'], text),
    );
  }

  static ReviewQuestion question(Object? v, ReviewExerciseType type) {
    try {
      final j = object(v);
      final options = list(
        type == ReviewExerciseType.matchPairs ? j['meanings'] : j['options'],
        (v) {
          final o = object(v);
          return ReviewOption(text(o['key']), text(o['text']));
        },
      );
      final words = list(j['words'], (v) {
        final o = object(v);
        return ReviewMatchWord(
          integer(o['vocabularyId'], min: 1),
          text(o['word']),
        );
      });
      final letters = list(j['letters'], text);
      final lines = list(j['lines'], (v) {
        final o = object(v);
        return VocabularyDialogueLine(
          speaker: optionalText(o['speaker']),
          text: text(o['text']),
        );
      });
      final contentValid = switch (type) {
        ReviewExerciseType.typeFromMeaning ||
        ReviewExerciseType.scramble => optionalText(j['definitionVi']) != null,
        ReviewExerciseType.clozePick ||
        ReviewExerciseType.clozeType => optionalText(j['sentence']) != null,
        ReviewExerciseType.collocationPick => optionalText(j['phrase']) != null,
        ReviewExerciseType.pickIpa ||
        ReviewExerciseType.pickCorrectUsage => optionalText(j['word']) != null,
        ReviewExerciseType.dialogueFill => lines.isNotEmpty,
        ReviewExerciseType.matchPairs =>
          words.length >= 4 &&
              words.length <= 6 &&
              words.length == options.length &&
              words.map((w) => w.id).toSet().length == words.length &&
              options.every((o) => o.key.length <= 2),
        ReviewExerciseType.unknown => false,
        _ => true,
      };
      return ReviewQuestion(
        audioUrl: optionalText(j['audioUrl']),
        imageUrl: optionalText(j['imageUrl']),
        word: optionalText(j['word']),
        definitionVi: optionalText(j['definitionVi']),
        sentence: optionalText(j['sentence']),
        translationVi: optionalText(j['translationVi']),
        phrase: optionalText(j['phrase']),
        meaningVi: optionalText(j['meaningVi']),
        options: options,
        words: words,
        letters: letters,
        lines: lines,
        hint: j['hint'] == null ? null : hint(j['hint']),
        valid:
            contentValid &&
            (!type.choice || options.length >= 2) &&
            options.map((o) => o.key).toSet().length == options.length &&
            (type != ReviewExerciseType.scramble || letters.isNotEmpty),
      );
    } on FormatException {
      return const ReviewQuestion(valid: false);
    }
  }

  static ReviewExercise exercise(Object? v) {
    final j = object(v), t = type(j['exerciseType']);
    final p = integer(j['position'], min: 1);
    return ReviewExercise(
      position: p,
      type: t,
      group: group(j['exerciseGroup']),
      question: question(j['question'], t),
      hintAvailable: j['hintAvailable'] == true,
      hintProvided: j['hintProvided'] == true,
      vocabularyIds: list(j['vocabularyIds'], (v) => integer(v, min: 1)),
      result: j['result'] == null ? null : answer(j['result'], position: p),
    );
  }

  static ReviewSession session(Object? v) {
    final j = object(v), exercises = list(j['exercises'], exercise);
    if (exercises.map((e) => e.position).toSet().length != exercises.length) {
      throw const FormatException('Duplicate review position');
    }
    return ReviewSession(
      id: integer(j['id'], min: 1),
      mode: switch (j['mode']) {
        'REVIEW' => ReviewMode.review,
        'KNOWN_CHECK' => ReviewMode.knownCheck,
        _ => ReviewMode.unknown,
      },
      status: sessionStatus(j['status']),
      wordCount: integer(j['wordCount']),
      exerciseCount: integer(j['exerciseCount']),
      correctCount: integer(j['correctCount']),
      xpEarned: integer(j['xpEarned']),
      currentPosition: j['currentPosition'] == null
          ? null
          : integer(j['currentPosition'], min: 1),
      exercises: exercises,
      startedAt: date(j['startedAt']),
      expiresAt: date(j['expiresAt']),
      completedAt: date(j['completedAt']),
    );
  }

  static ReviewAnswerResult answer(Object? v, {int? position}) {
    final j = object(v);
    return ReviewAnswerResult(
      position: position ?? integer(j['position'], min: 1),
      correct: boolean(j['correct']),
      answer: optionalText(j['answer']),
      expectedAnswer: optionalText(j['expectedAnswer']),
      rating: rating(j['rating']),
      xpEarned: count(j['xpEarned']),
      sessionXp: count(j['sessionXp']),
      totalXp: count(j['totalXp']),
      currentStreak: count(j['currentStreak']),
      nextPosition: j['nextPosition'] == null
          ? null
          : integer(j['nextPosition'], min: 1),
      pairs: list(j['pairs'], (v) {
        final p = object(v);
        return ReviewPairResult(
          integer(p['vocabularyId'], min: 1),
          optionalText(p['answeredKey']),
          optionalText(p['expectedKey']),
          boolean(p['correct']),
        );
      }),
      wordResults: list(j['wordResults'], wordResult),
    );
  }

  static ReviewWordResult wordResult(Object? v) {
    final j = object(v);
    return ReviewWordResult(
      vocabularyId: integer(j['vocabularyId'], min: 1),
      word: text(j['word']),
      rating: rating(j['rating']),
      statusBefore: status(j['statusBefore']),
      statusAfter: status(j['statusAfter']),
      recallBeforePct: percent(j['recallBeforePct']),
      stabilityDays: number(j['stabilityDays']),
      nextReviewAt: date(j['nextReviewAt']),
      bonusXp: count(j['bonusXp']),
    );
  }

  static ReviewSummary summary(Object? v) {
    final j = object(v);
    return ReviewSummary(
      sessionId: integer(j['sessionId'], min: 1),
      status: sessionStatus(j['status']),
      wordCount: integer(j['wordCount']),
      exerciseCount: integer(j['exerciseCount']),
      answeredCount: integer(j['answeredCount']),
      correctCount: integer(j['correctCount']),
      xpEarned: integer(j['xpEarned']),
      rememberedWords: integer(j['rememberedWords']),
      forgottenWords: integer(j['forgottenWords']),
      unfinishedWords: integer(j['unfinishedWords']),
      levelUps: integer(j['levelUps']),
      levelDowns: integer(j['levelDowns']),
      words: list(j['words'], wordResult),
    );
  }

  static ReviewWordHistory history(Object? v) {
    final j = object(v);
    return ReviewWordHistory(
      vocabularyId: integer(j['vocabularyId'], min: 1),
      word: text(j['word']),
      status: status(j['status']),
      recallPct: percent(j['recallPct']),
      stabilityDays: number(j['stabilityDays']),
      nextReviewAt: date(j['nextReviewAt']),
      typedCorrectCount: count(j['typedCorrectCount']),
      usageCorrectCount: count(j['usageCorrectCount']),
      answers: list(j['answers'], (v) {
        final a = object(v);
        return ReviewHistoryEntry(
          answeredAt: date(a['answeredAt']),
          sessionId: integer(a['sessionId'], min: 1),
          type: type(a['exerciseType']),
          group: group(a['exerciseGroup']),
          correct: boolean(a['correct']),
          hinted: a['hinted'] == true,
          rating: rating(a['rating']),
        );
      }),
    );
  }
}
