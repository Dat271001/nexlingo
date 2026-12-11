import 'vocabulary_models.dart';

enum WordPlayStatus { notStarted, inProgress, replayNeeded, completed }

final class RoundTopic {
  const RoundTopic({
    required this.id,
    required this.nameEn,
    required this.nameVi,
    required this.done,
    required this.total,
    this.mastered,
    this.replayNeeded,
  });
  final int id, done, total;
  final int? mastered, replayNeeded;
  final String nameEn, nameVi;
}

final class PlayableWord {
  const PlayableWord({
    required this.id,
    required this.word,
    required this.status,
    this.imageUrl,
    this.lastScore,
    this.lastCompletedAt,
    this.learningStatus,
    this.partsOfSpeech = const [],
    this.attribution = const {},
  });
  final int id;
  final String word;
  final WordPlayStatus status;
  final String? imageUrl;
  final int? lastScore;
  final DateTime? lastCompletedAt;
  final VocabularyStatus? learningStatus;
  final List<String> partsOfSpeech;
  final Map<String, String> attribution;
}

final class RoundAssignment {
  const RoundAssignment({
    required this.id,
    required this.title,
    required this.available,
    required this.canSubmit,
    this.assignedAt,
    this.deadlineAt,
    this.submissionStatus,
  });
  final int id;
  final String title;
  final bool available, canSubmit;
  final DateTime? assignedAt, deadlineAt;
  final String? submissionStatus;
}

final class ActiveWordAssignment {
  const ActiveWordAssignment({
    required this.id,
    required this.courseId,
    required this.title,
    required this.done,
    required this.total,
  });
  final int id, courseId, done, total;
  final String title;
}

final class RoundWordList {
  RoundWordList({
    required this.topic,
    required List<PlayableWord> words,
    List<ActiveWordAssignment> activeAssignments = const [],
    this.nextVocabularyId,
    this.assignment,
  }) : words = List.unmodifiable(words),
       activeAssignments = List.unmodifiable(activeAssignments);
  final RoundTopic topic;
  final List<PlayableWord> words;
  final List<ActiveWordAssignment> activeAssignments;
  final int? nextVocabularyId;
  final RoundAssignment? assignment;
}

final class RoundOption {
  const RoundOption(this.key, this.text);
  final String key, text;
}

sealed class RoundPrompt {
  const RoundPrompt();
}

final class MeaningPrompt extends RoundPrompt {
  const MeaningPrompt(this.word, {this.ipa, this.imageUrl});
  final String word;
  final String? ipa, imageUrl;
}

final class ListeningPrompt extends RoundPrompt {
  const ListeningPrompt(this.audioUrl);
  final String audioUrl;
}

final class ScramblePrompt extends RoundPrompt {
  ScramblePrompt(this.definition, List<String> letters, List<int> wordLengths)
    : letters = List.unmodifiable(letters),
      wordLengths = List.unmodifiable(wordLengths);
  final String definition;
  final List<String> letters;
  final List<int> wordLengths;

  String compose(List<int> indices) {
    if (indices.length != letters.length ||
        indices.toSet().length != indices.length ||
        indices.any((i) => i < 0 || i >= letters.length)) {
      throw ArgumentError('Incomplete tile selection');
    }
    var offset = 0;
    return wordLengths
        .map((length) {
          final word = indices
              .skip(offset)
              .take(length)
              .map((i) => letters[i])
              .join();
          offset += length;
          return word;
        })
        .join(' ');
  }
}

final class ContextPrompt extends RoundPrompt {
  const ContextPrompt(this.sentence, {this.translation});
  final String sentence;
  final String? translation;
}

final class RoundQuestion {
  RoundQuestion({
    required this.id,
    required this.position,
    required this.type,
    required this.prompt,
    List<RoundOption> options = const [],
    this.answer,
    this.correct,
    this.correctAnswer,
    this.xpEarned,
  }) : options = List.unmodifiable(options);
  final int id, position;
  final MiniGameType type;
  final RoundPrompt prompt;
  final List<RoundOption> options;
  final String? answer, correctAnswer;
  final bool? correct;
  final int? xpEarned;
  String? get correctAnswerText =>
      options.where((o) => o.key == correctAnswer).firstOrNull?.text ??
      correctAnswer;
}

final class WordRound {
  WordRound({
    required this.id,
    required this.vocabularyId,
    required this.topicId,
    required this.word,
    required this.completed,
    required this.correctCount,
    required this.xpEarned,
    required this.durationSeconds,
    this.score,
    this.startedAt,
    this.completedAt,
    this.currentQuestion,
    List<RoundQuestion> answered = const [],
    this.topic,
    this.learningStatus,
    this.nextReviewAt,
  }) : answered = List.unmodifiable(answered);
  final int id, vocabularyId, topicId, correctCount, xpEarned, durationSeconds;
  final String word;
  final bool completed;
  final int? score;
  final DateTime? startedAt, completedAt, nextReviewAt;
  final RoundQuestion? currentQuestion;
  final List<RoundQuestion> answered;
  final RoundTopic? topic;
  final VocabularyStatus? learningStatus;
}

final class RoundAnswer {
  const RoundAnswer({
    required this.answered,
    required this.speedBonus,
    required this.totalXp,
    required this.currentStreak,
    this.nextQuestion,
  });
  final RoundQuestion answered;
  final RoundQuestion? nextQuestion;
  final bool speedBonus;
  final int totalXp, currentStreak;
}

final class FrozenRoundAnswer {
  const FrozenRoundAnswer({
    required this.roundId,
    required this.questionId,
    required this.answer,
    required this.attemptId,
  });
  final int roundId, questionId;
  final String answer, attemptId;
}

final class WrongRoundWord {
  const WrongRoundWord(this.id, this.word, this.wrongAnswers);
  final int id, wrongAnswers;
  final String word;
}

final class RoundTopicHistory {
  RoundTopicHistory({
    required this.topic,
    required this.totalXp,
    this.averageScore,
    required List<WrongRoundWord> frequentlyWrongWords,
    required List<WordRound> recentRounds,
  }) : frequentlyWrongWords = List.unmodifiable(frequentlyWrongWords),
       recentRounds = List.unmodifiable(recentRounds);
  final RoundTopic topic;
  final int totalXp;
  final double? averageScore;
  final List<WrongRoundWord> frequentlyWrongWords;
  final List<WordRound> recentRounds;
}

/// Backend business metadata; never expose a Dio exception to presentation.
final class RoundFailureDetails {
  const RoundFailureDetails(this.code, {this.missingVocabularyIds = const []});
  final int code;
  final List<int> missingVocabularyIds;
}
