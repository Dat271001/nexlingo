import 'dart:async';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/data/dto/review_mapper.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/review_session.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/review_repository.dart';

const reviewTypes = [
  'LISTEN_PICK_WORD',
  'LISTEN_PICK_MEANING',
  'IMAGE_PICK_WORD',
  'PICK_IPA',
  'MATCH_PAIRS',
  'SCRAMBLE',
  'CLOZE_PICK',
  'COLLOCATION_PICK',
  'DIALOGUE_FILL',
  'PICK_CORRECT_USAGE',
  'TYPE_FROM_MEANING',
  'DICTATION',
  'CLOZE_TYPE',
];
Map<String, dynamic> reviewExerciseJson(
  String type, {
  int position = 1,
  bool answered = false,
}) => {
  'position': position,
  'exerciseType': type,
  'exerciseGroup': 'PRODUCTION',
  'hintAvailable': true,
  'hintProvided': false,
  'vocabularyIds': [5],
  'question': switch (type) {
    'MATCH_PAIRS' => {
      'words': [
        for (var i = 1; i <= 4; i++) {'vocabularyId': i, 'word': 'Word $i'},
      ],
      'meanings': [
        for (final key in ['A', 'B', 'C', 'D'])
          {'key': key, 'text': 'Meaning $key'},
      ],
    },
    'SCRAMBLE' => {
      'definitionVi': 'A repeated-letter word',
      'letters': ['l', 'e', 't', 't', 'e', 'r'],
    },
    'TYPE_FROM_MEANING' => {'definitionVi': 'A crop season'},
    'DICTATION' => {'audioUrl': 'https://example.test/audio.mp3'},
    'CLOZE_TYPE' => {
      'sentence': 'The ____ begins.',
      'translationVi': 'Mùa gặt bắt đầu.',
    },
    _ => {
      if (type.startsWith('LISTEN'))
        'audioUrl': 'https://example.test/audio.mp3',
      if (type == 'IMAGE_PICK_WORD') 'imageUrl': null,
      if (type == 'PICK_IPA' || type == 'PICK_CORRECT_USAGE') 'word': 'harvest',
      if (type == 'CLOZE_PICK') 'sentence': 'The ____ begins.',
      if (type == 'COLLOCATION_PICK') 'phrase': 'a good ____',
      if (type == 'DIALOGUE_FILL')
        'lines': [
          {'speaker': 'A', 'text': 'When is the ____?'},
        ],
      'options': [
        {'key': 'A', 'text': 'harvest'},
        {'key': 'B', 'text': 'garden'},
      ],
    },
  },
  'result': answered
      ? {
          'answer': 'harvest',
          'correct': true,
          'expectedAnswer': 'harvest',
          'rating': 'GOOD',
          'xpEarned': 4,
        }
      : null,
};
Map<String, dynamic> reviewSessionJson({
  String type = 'TYPE_FROM_MEANING',
  int position = 1,
  String status = 'IN_PROGRESS',
  List<Map<String, dynamic>>? exercises,
}) => {
  'id': 41,
  'mode': 'REVIEW',
  'status': status,
  'wordCount': 1,
  'exerciseCount': exercises?.length ?? 1,
  'correctCount': 0,
  'xpEarned': 0,
  'startedAt': '2026-11-25T09:00:00',
  'expiresAt': '2026-11-25T11:00:00',
  'currentPosition': position,
  'exercises': exercises ?? [reviewExerciseJson(type, position: position)],
};
Map<String, dynamic> reviewAnswerJson({int position = 1, int? nextPosition}) =>
    {
      'position': position,
      'correct': true,
      'expectedAnswer': 'harvest',
      'rating': 'GOOD',
      'xpEarned': 4,
      'sessionXp': 4,
      'nextPosition': nextPosition,
      'totalXp': 150,
      'currentStreak': 2,
    };
Map<String, dynamic> reviewSummaryJson({String status = 'COMPLETED'}) => {
  'sessionId': 41,
  'status': status,
  'wordCount': 1,
  'exerciseCount': 1,
  'answeredCount': 1,
  'correctCount': 1,
  'xpEarned': 4,
  'rememberedWords': 1,
  'forgottenWords': 0,
  'unfinishedWords': 0,
  'levelUps': 0,
  'levelDowns': 0,
  'words': <Object?>[],
};
Map<String, dynamic> reviewHistoryJson() => {
  'vocabularyId': 5,
  'word': 'harvest',
  'status': 'PROFICIENT',
  'recallPct': 82,
  'stabilityDays': 91.5,
  'nextReviewAt': '2026-12-01T09:00:00',
  'typedCorrectCount': 2,
  'usageCorrectCount': 2,
  'answers': [
    {
      'answeredAt': '2026-11-25T09:00:00',
      'sessionId': 41,
      'exerciseType': 'DICTATION',
      'exerciseGroup': 'PRODUCTION',
      'correct': true,
      'hinted': false,
      'rating': 'FAIR',
    },
  ],
};

class ReviewFakeRepository implements ReviewRepository {
  ReviewSession value = ReviewMapper.session(reviewSessionJson());
  ReviewAnswerResult grade = ReviewMapper.answer(reviewAnswerJson());
  AppFailure? startFailure,
      answerFailure,
      hintFailure,
      completeFailure,
      readFailure,
      knownFailure;
  Completer<Result<ReviewSession>>? startPending;
  Completer<Result<ReviewAnswerResult>>? answerPending;
  Completer<Result<ReviewHint>>? hintPending;
  Completer<Result<ReviewSummary>>? completePending;
  final submissions = <(int, int, ReviewSubmission)>[];
  int? requestedTopic;
  int starts = 0,
      reads = 0,
      hints = 0,
      completes = 0,
      knowns = 0,
      histories = 0;
  @override
  Future<Result<ReviewSession>> start({int? words, int? topicId}) async {
    starts++;
    requestedTopic = topicId;
    return startPending?.future ??
        (startFailure == null
            ? Result.success(value)
            : Result.failure(startFailure!));
  }

  @override
  Future<Result<ReviewSession>> session(int id) async {
    reads++;
    return readFailure == null
        ? Result.success(value)
        : Result.failure(readFailure!);
  }

  @override
  Future<Result<ReviewHint>> hint(int id, int position) async {
    hints++;
    if (hintPending != null) return hintPending!.future;
    return hintFailure == null
        ? const Result.success(
            ReviewHint(firstLetter: 'h', wordLengths: [7], removedKeys: ['B']),
          )
        : Result.failure(hintFailure!);
  }

  @override
  Future<Result<ReviewAnswerResult>> answer(
    int id,
    int position,
    ReviewSubmission s,
  ) async {
    submissions.add((id, position, s));
    return answerPending?.future ??
        (answerFailure == null
            ? Result.success(grade)
            : Result.failure(answerFailure!));
  }

  @override
  Future<Result<ReviewSummary>> complete(int id) async {
    completes++;
    if (completePending != null) return completePending!.future;
    return completeFailure == null
        ? Result.success(
            ReviewMapper.summary(
              reviewSummaryJson(
                status: value.status == ReviewSessionStatus.expired
                    ? 'EXPIRED'
                    : 'COMPLETED',
              ),
            ),
          )
        : Result.failure(completeFailure!);
  }

  @override
  Future<Result<ReviewSession>> known(int id) async {
    knowns++;
    if (knownFailure != null) return Result.failure(knownFailure!);
    return Result.success(
      ReviewMapper.session({...reviewSessionJson(), 'mode': 'KNOWN_CHECK'}),
    );
  }

  @override
  Future<Result<ReviewWordHistory>> history(int id) async {
    histories++;
    return Result.success(ReviewMapper.history(reviewHistoryJson()));
  }
}

class MemoryReviewStore implements ReviewRecoveryStore {
  int? id;
  @override
  Future<int?> read() async => id;
  @override
  Future<void> write(int? sessionId) async {
    id = sessionId;
  }
}

class ReviewClock extends Stopwatch {
  int ms = 0;
  @override
  int get elapsedMilliseconds => ms;
  @override
  void reset() {
    ms = 0;
  }
}
