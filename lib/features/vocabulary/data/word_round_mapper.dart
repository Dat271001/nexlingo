import '../domain/entities/vocabulary_models.dart';
import '../domain/entities/word_round.dart';
import 'dto/vocabulary_word_metadata.dart';

// Dedicated to the new contract: response pages are ONE-based, unlike the
// legacy catalog. Keep server wall-clock dates unchanged for VN display.
abstract final class WordRoundMapper {
  static Map<String, dynamic> object(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Expected object');
    }
    return value;
  }

  static List<dynamic> list(Object? value) {
    if (value is! List) throw const FormatException('Expected list');
    return value;
  }

  static int integer(Object? v, {int min = 0}) {
    if (v is! int || v < min) throw const FormatException('Invalid integer');
    return v;
  }

  static String text(Object? v) {
    if (v is! String || v.trim().isEmpty) {
      throw const FormatException('Missing text');
    }
    return v;
  }

  static String? optionalText(Object? v) => v == null ? null : text(v);
  static bool boolean(Object? v) {
    if (v is! bool) throw const FormatException('Missing boolean');
    return v;
  }

  static DateTime? date(Object? v) =>
      v == null ? null : DateTime.parse(text(v));
  static int? score(Object? v) {
    if (v == null) return null;
    final n = integer(v);
    if (n > 100) throw const FormatException('Invalid score');
    return n;
  }

  static VocabularyStatus? learning(Object? v) => v == null
      ? null
      : VocabularyStatus.values.where((s) => s.backendValue == v).firstOrNull ??
            VocabularyStatus.unknown;
  static RoundTopic topic(Object? value) {
    final j = object(value);
    final done = integer(j['done']), total = integer(j['total']);
    if (done > total) throw const FormatException('Invalid progress');
    return RoundTopic(
      id: integer(j['topicId'], min: 1),
      nameEn: text(j['nameEn']),
      nameVi: text(j['nameVi']),
      done: done,
      total: total,
      mastered: j['mastered'] == null ? null : integer(j['mastered']),
      replayNeeded: j['replayNeeded'] == null
          ? null
          : integer(j['replayNeeded']),
    );
  }

  static RoundWordList words(Object? value) {
    final j = object(value);
    final a = j['assignment'] == null ? null : object(j['assignment']);
    return RoundWordList(
      topic: topic(j['topic']),
      nextVocabularyId: j['nextVocabularyId'] == null
          ? null
          : integer(j['nextVocabularyId'], min: 1),
      assignment: a == null
          ? null
          : RoundAssignment(
              id: integer(a['assignmentId'], min: 1),
              title: text(a['title']),
              available: boolean(a['available']),
              canSubmit: boolean(a['canSubmit']),
              assignedAt: date(a['assignedAt']),
              deadlineAt: date(a['deadlineAt']),
              submissionStatus: optionalText(a['submissionStatus']),
            ),
      activeAssignments: list(j['activeAssignments']).map((v) {
        final a = object(v);
        return ActiveWordAssignment(
          id: integer(a['assignmentId'], min: 1),
          courseId: integer(a['courseId'], min: 1),
          title: text(a['title']),
          done: integer(a['done']),
          total: integer(a['total']),
        );
      }).toList(),
      words: list(j['words']).map((v) {
        final w = object(v);
        final status = switch (w['status']) {
          'NOT_STARTED' => WordPlayStatus.notStarted,
          'IN_PROGRESS' => WordPlayStatus.inProgress,
          'REPLAY_NEEDED' => WordPlayStatus.replayNeeded,
          'COMPLETED' => WordPlayStatus.completed,
          _ => throw const FormatException('Unknown word status'),
        };
        return PlayableWord(
          id: integer(w['vocabularyId'], min: 1),
          word: text(w['word']),
          partsOfSpeech: parseVocabularyPartsOfSpeech(
            readVocabularyPartsOfSpeech(w, 'partsOfSpeech'),
          ),
          attribution: parseVocabularyAttribution(w['attribution']),
          status: status,
          imageUrl: optionalText(w['imageUrl']),
          lastScore: score(w['lastScore']),
          lastCompletedAt: date(w['lastCompletedAt']),
          learningStatus: learning(w['learningStatus']),
        );
      }).toList(),
    );
  }

  static RoundQuestion question(Object? value, {bool answered = false}) {
    final j = object(value), p = object(j['prompt']);
    final type = MiniGameType.values
        .where((v) => v.backendValue == j['gameType'])
        .firstOrNull;
    if (type == null) throw const FormatException('Unknown game');
    final position = integer(j['position'], min: 1);
    const order = [
      MiniGameType.matchingFlash,
      MiniGameType.listenChoose,
      MiniGameType.wordScramble,
      MiniGameType.fillContext,
    ];
    if (position > 4 || order[position - 1] != type) {
      throw const FormatException('Invalid question order');
    }
    final options = j['options'] == null
        ? <RoundOption>[]
        : list(j['options']).map((v) {
            final o = object(v);
            return RoundOption(text(o['key']), text(o['text']));
          }).toList();
    if (type == MiniGameType.matchingFlash ||
        type == MiniGameType.listenChoose) {
      if (options.length != 4 ||
          options.map((o) => o.key).toSet().length != 4) {
        throw const FormatException('Invalid options');
      }
    }
    final RoundPrompt prompt;
    switch (type) {
      case MiniGameType.matchingFlash:
        prompt = MeaningPrompt(
          text(p['word']),
          ipa: optionalText(p['ipaTranscription']),
          imageUrl: optionalText(p['imageUrl']),
        );
      case MiniGameType.listenChoose:
        prompt = ListeningPrompt(text(p['audioUrl']));
      case MiniGameType.wordScramble:
        final letters = list(p['letters']).map(text).toList();
        final lengths = list(
          p['wordLengths'],
        ).map((n) => integer(n, min: 1)).toList();
        if (lengths.isEmpty ||
            lengths.fold(0, (a, b) => a + b) != letters.length) {
          throw const FormatException('Invalid scramble groups');
        }
        prompt = ScramblePrompt(text(p['definitionVi']), letters, lengths);
      case MiniGameType.fillContext:
        prompt = ContextPrompt(
          text(p['sentence']),
          translation: optionalText(p['translationVi']),
        );
    }
    return RoundQuestion(
      id: integer(j['questionId'], min: 1),
      position: position,
      type: type,
      prompt: prompt,
      options: options,
      answer: answered ? text(j['answer']) : null,
      correct: answered ? boolean(j['correct']) : null,
      correctAnswer: answered ? text(j['correctAnswer']) : null,
      xpEarned: answered && j['xpEarned'] != null
          ? integer(j['xpEarned'])
          : null,
    );
  }

  static WordRound round(Object? value) {
    final j = object(value);
    if (j['status'] != 'IN_PROGRESS' && j['status'] != 'COMPLETED') {
      throw const FormatException('Unknown round status');
    }
    return WordRound(
      id: integer(j['roundId'], min: 1),
      vocabularyId: integer(j['vocabularyId'], min: 1),
      topicId: integer(j['topicId'], min: 1),
      word: text(j['word']),
      completed: j['status'] == 'COMPLETED',
      correctCount: integer(j['correctCount']),
      xpEarned: integer(j['xpEarned']),
      durationSeconds: integer(j['durationSeconds']),
      score: score(j['score']),
      startedAt: date(j['startedAt']),
      completedAt: date(j['completedAt']),
      answered: j['answered'] == null
          ? const []
          : list(
              j['answered'],
            ).map((v) => question(v, answered: true)).toList(),
      currentQuestion: j['currentQuestion'] == null
          ? null
          : question(j['currentQuestion']),
      topic: j['topic'] == null ? null : topic(j['topic']),
      learningStatus: learning(j['learningStatus']),
      nextReviewAt: date(j['nextReviewAt']),
    );
  }

  static RoundAnswer answer(Object? value) {
    final j = object(value);
    return RoundAnswer(
      answered: question(j['answered'], answered: true),
      speedBonus: boolean(j['speedBonus']),
      totalXp: integer(j['totalXp']),
      currentStreak: integer(j['currentStreak']),
      nextQuestion: j['nextQuestion'] == null
          ? null
          : question(j['nextQuestion']),
    );
  }

  static VocabPage<WordRound> history(Object? value) {
    final j = object(value), page = integer(j['currentPage']);
    final pages = integer(j['totalPages']), total = integer(j['totalElements']);
    integer(j['pageSize'], min: 1);
    if ((pages == 0 && (total != 0 || page != 0)) ||
        (pages > 0 && page >= pages)) {
      throw const FormatException('Invalid round pagination');
    }
    return VocabPage(
      items: List.unmodifiable(list(j['content']).map(round)),
      page: page,
      totalPages: pages,
      totalElements: total,
    );
  }

  static RoundTopicHistory topicHistory(Object? value) {
    final j = object(value);
    final average = j['averageScore'];
    if (average != null &&
        (average is! num ||
            !average.isFinite ||
            average < 0 ||
            average > 100)) {
      throw const FormatException('Invalid average');
    }
    return RoundTopicHistory(
      topic: topic(j['topic']),
      totalXp: integer(j['totalXp']),
      averageScore: (average as num?)?.toDouble(),
      frequentlyWrongWords: list(j['frequentlyWrongWords']).map((v) {
        final w = object(v);
        return WrongRoundWord(
          integer(w['vocabularyId'], min: 1),
          text(w['word']),
          integer(w['wrongAnswers']),
        );
      }).toList(),
      recentRounds: list(j['recentRounds']).map(round).toList(),
    );
  }
}
