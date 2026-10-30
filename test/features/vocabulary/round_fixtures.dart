import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/data/word_round_mapper.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_round.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';

Map<String, dynamic> questionJson(int position, {bool answered = false}) => {
  'questionId': 160 + position,
  'position': position,
  'gameType': [
    'MATCHING_FLASH',
    'LISTEN_CHOOSE',
    'WORD_SCRAMBLE',
    'FILL_CONTEXT',
  ][position - 1],
  'prompt': switch (position) {
    1 => {'word': 'Commute', 'ipaTranscription': '/kəˈmjuːt/'},
    2 => {'audioUrl': 'https://example.com/commute.mp3'},
    3 => {
      'definitionVi': 'Đi lại',
      'letters': ['m', 'o', 't', 'c', 'u', 'm', 'e'],
      'wordLengths': [7],
    },
    _ => {
      'sentence': 'I ____ to work by bus.',
      'translationVi': 'Tôi đi làm bằng xe buýt.',
    },
  },
  if (position <= 2)
    'options': [
      for (final key in ['A', 'B', 'C', 'D'])
        {'key': key, 'text': 'Option $key'},
    ],
  if (answered) ...{
    'answer': position <= 2 ? 'B' : 'commute',
    'correct': true,
    'correctAnswer': position <= 2 ? 'B' : 'commute',
    'xpEarned': 15,
  },
};
Map<String, dynamic> roundJson({int position = 1, bool completed = false}) => {
  'roundId': 41,
  'vocabularyId': 3,
  'topicId': 1,
  'word': 'Commute',
  'status': completed ? 'COMPLETED' : 'IN_PROGRESS',
  'correctCount': completed ? 4 : position - 1,
  'xpEarned': completed ? 60 : (position - 1) * 15,
  'durationSeconds': 38,
  'startedAt': '2026-10-15T10:02:11.402000',
  if (completed) ...{
    'score': 100,
    'completedAt': '2026-10-15T10:02:49.877000',
    'learningStatus': 'REVIEWING',
    'nextReviewAt': '2026-10-16T10:02:49.877000',
  },
  'answered': [
    for (var i = 1; i < (completed ? 5 : position); i++)
      questionJson(i, answered: true),
  ],
  if (!completed && position <= 4) 'currentQuestion': questionJson(position),
};
Map<String, dynamic> topicJson() => {
  'topicId': 1,
  'nameEn': 'Daily life',
  'nameVi': 'Cuộc sống',
  'done': 0,
  'total': 2,
  'mastered': 0,
};
Map<String, dynamic> wordsJson() => {
  'topic': topicJson(),
  'nextVocabularyId': 3,
  'activeAssignments': <Object?>[],
  'words': [
    {'vocabularyId': 3, 'word': 'Commute', 'status': 'IN_PROGRESS'},
    {'vocabularyId': 4, 'word': 'Breakfast', 'status': 'NOT_STARTED'},
  ],
};

class RoundFake implements MinigameRepository {
  @override
  Future<Result<VocabPage<WordAssignment>>> courseAssignments(
    int courseId, {
    int page = 0,
  }) => assignments(page: page);
  int starts = 0, reads = 0, completes = 0, wordReads = 0;
  final attempts = <FrozenRoundAnswer>[];
  Future<Result<WordRound>> Function()? onStart, onRead, onComplete;
  Future<Result<RoundAnswer>> Function(FrozenRoundAnswer)? onAnswer;
  @override
  Future<Result<WordRound>> start(int vocabularyId) async {
    starts++;
    return onStart != null
        ? onStart!()
        : Result.success(WordRoundMapper.round(roundJson()));
  }

  @override
  Future<Result<WordRound>> round(int roundId) async {
    reads++;
    return onRead != null
        ? onRead!()
        : Result.success(WordRoundMapper.round(roundJson()));
  }

  @override
  Future<Result<WordRound>> complete(int roundId) async {
    completes++;
    return onComplete != null
        ? onComplete!()
        : Result.success(WordRoundMapper.round(roundJson(completed: true)));
  }

  @override
  Future<Result<RoundAnswer>> answer(FrozenRoundAnswer answer) async {
    attempts.add(answer);
    if (onAnswer != null) return onAnswer!(answer);
    final p = answer.questionId - 160;
    return Result.success(
      WordRoundMapper.answer({
        'answered': questionJson(p, answered: true),
        'speedBonus': true,
        'totalXp': 1300 + p * 15,
        'currentStreak': 6,
        if (p < 4) 'nextQuestion': questionJson(p + 1),
      }),
    );
  }

  @override
  Future<Result<RoundWordList>> words(int topicId) async {
    wordReads++;
    return Result.success(WordRoundMapper.words(wordsJson()));
  }

  @override
  Future<Result<VocabPage<WordRound>>> history({
    int? topicId,
    int? vocabularyId,
    int page = 0,
    int size = 20,
  }) async => Result.success(
    VocabPage(
      items: [WordRoundMapper.round(roundJson(completed: true))],
      page: 0,
      totalPages: 1,
      totalElements: 1,
    ),
  );
  @override
  Future<Result<RoundTopicHistory>> topicHistory(int topicId) async =>
      Result.success(
        RoundTopicHistory(
          topic: WordRoundMapper.topic(topicJson()),
          totalXp: 60,
          averageScore: 100,
          frequentlyWrongWords: [],
          recentRounds: [],
        ),
      );
  @override
  Future<Result<VocabPage<WordAssignment>>> assignments({
    String status = 'ALL',
    int page = 0,
    int size = 20,
  }) async => const Result.success(
    VocabPage(
      items: [
        WordAssignment(
          id: 6,
          courseId: 3,
          title: 'Vocabulary assignment',
          moduleType: 'VOCABULARY',
          refId: 1,
        ),
      ],
      page: 0,
      totalPages: 1,
      totalElements: 1,
    ),
  );
  @override
  Future<Result<RoundWordList>> assignmentWords(
    int courseId,
    int assignmentId,
  ) => words(1);
  @override
  Future<Result<WordSubmission>> submitAssignment(
    int courseId,
    int assignmentId, [
    int? resultRefId,
  ]) async => Result.success(
    WordSubmission(id: 7, assignmentId: assignmentId, status: 'SUBMITTED'),
  );
  @override
  Future<Result<WordSubmission>> submission(int courseId, int assignmentId) =>
      submitAssignment(courseId, assignmentId, 41);
}
