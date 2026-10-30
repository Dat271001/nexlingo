import 'dart:async';

import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/skill_practice/data/skill_exercise_mapper.dart';
import 'package:nexlingo/features/skill_practice/domain/exercise_audio.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise_repository.dart';

Map<String, dynamic> exerciseJson({
  String skill = 'READING',
  int attemptId = 501,
}) => {
  'attemptId': attemptId,
  'attemptNo': 1,
  'exerciseId': 12,
  'startedAt': DateTime.now().toIso8601String(),
  'skill': skill,
  'cefrLevel': 'A2',
  'title': 'A weekend in Da Lat',
  'passage': 'Anna visits Da Lat with her family. They take the train.',
  if (skill == 'LISTENING') ...{
    'audioUrl': 'https://example.com/audio.mp3',
    'audioDurationSeconds': 40,
    'maxListens': 2,
  },
  'items': [
    {
      'id': 101,
      'position': 1,
      'itemType': 'MULTIPLE_CHOICE',
      'prompt': {'question': 'Where does Anna go?'},
      'options': [
        {'key': 'A', 'text': 'Da Lat'},
        {'key': 'B', 'text': 'Ha Noi'},
      ],
    },
    {
      'id': 102,
      'position': 2,
      'itemType': 'TRUE_FALSE_NG',
      'prompt': {'statement': 'Anna travels alone.'},
    },
    {
      'id': 103,
      'position': 3,
      'itemType': 'FILL_BLANK',
      'prompt': {'sentence': 'She ___ to Da Lat.', 'hint': 'go'},
    },
    {
      'id': 104,
      'position': 4,
      'itemType': 'ERROR_CORRECTION',
      'prompt': {'sentence': 'She go by train.'},
    },
    {
      'id': 105,
      'position': 5,
      'itemType': 'ORDERING',
      'prompt': {
        'tokens': ['go', 'I', 'where', 'you', 'go'],
      },
    },
    {
      'id': 106,
      'position': 6,
      'itemType': 'MATCHING',
      'prompt': {
        'left': [
          {'key': '1', 'text': 'train'},
          {'key': '2', 'text': 'station'},
        ],
        'right': [
          {'key': 'a', 'text': 'place'},
          {'key': 'c', 'text': 'transport'},
        ],
      },
    },
  ],
};
Map<String, dynamic> resultJson({int attemptId = 501}) => {
  ...exerciseJson(attemptId: attemptId),
  'score': 83,
  'correctCount': 5,
  'totalCount': 6,
  'durationSeconds': 212,
  'submittedAt': DateTime.now().toIso8601String(),
  'transcript': 'Server transcript',
  'items': [
    for (final i in exerciseJson()['items'] as List<Map<String, dynamic>>)
      {
        ...i,
        'answer': 'A',
        'expectedAnswer': 'B',
        'correct': false,
        'explanationVi': 'Server explanation only',
      },
  ],
};
Map<int, ExerciseAnswer> completeAnswers() => {
  101: ExerciseAnswer(text: 'B'),
  102: ExerciseAnswer(text: 'FALSE'),
  103: ExerciseAnswer(text: 'goes'),
  104: ExerciseAnswer(text: 'goes'),
  105: ExerciseAnswer(order: [1, 0, 2, 3, 4]),
  106: ExerciseAnswer(pairs: {'1': 'c', '2': 'a'}),
};
const networkFailure = AppFailure(
  code: AppErrorCode.timeout,
  message: 'Timeout',
);

class MemoryDraftStore implements ExerciseDraftStore {
  ExerciseDraft? draft;
  bool failWrite = false;
  int removes = 0;
  @override
  Future<Result<ExerciseDraft?>> read(int exerciseId) async =>
      Result.success(draft);
  @override
  Future<Result<void>> write(ExerciseDraft value) async {
    if (failWrite) return const Result.failure(networkFailure);
    draft = value;
    return const Result.success(null);
  }

  @override
  Future<Result<void>> remove(int exerciseId) async {
    draft = null;
    removes++;
    return const Result.success(null);
  }
}

class ExerciseFake implements SkillExerciseRepository {
  int currentId = 12, currentReads = 0;
  @override
  Future<Result<int>> currentExerciseId(int exerciseId) async {
    currentReads++;
    return Result.success(currentId);
  }

  ExerciseResult? firstResult;
  @override
  Future<Result<ExerciseResult?>> firstAssignmentResult(
    ExerciseAssignment assignment,
    int exerciseId,
  ) async => Result.success(firstResult);
  ExerciseAttempt attempt = SkillExerciseMapper.attempt(exerciseJson());
  ExerciseResult completed = SkillExerciseMapper.result(resultJson());
  final submissions = <ExerciseSubmission>[];
  final linkedAttempts = <int>[];
  int starts = 0, links = 0, resultReads = 0, catalogReads = 0;
  bool assignmentDone = false;
  AppFailure? submitFailure, linkFailure, startFailure;
  Completer<Result<ExerciseResult>>? submitCompleter;
  Completer<Result<ExerciseAttempt>>? startCompleter;
  @override
  Future<Result<ExerciseAttempt>> start(int exerciseId) async {
    starts++;
    return startCompleter?.future ??
        (startFailure == null
            ? Result.success(attempt)
            : Result.failure(startFailure!));
  }

  @override
  Future<Result<ExerciseResult>> submit(ExerciseSubmission submission) async {
    submissions.add(submission);
    return submitCompleter?.future ??
        (submitFailure == null
            ? Result.success(completed)
            : Result.failure(submitFailure!));
  }

  @override
  Future<Result<ExerciseResult>> result(int attemptId) async {
    resultReads++;
    return Result.success(completed);
  }

  @override
  Future<Result<bool>> assignmentSubmitted(
    ExerciseAssignment assignment,
  ) async => Result.success(assignmentDone);
  @override
  Future<Result<void>> linkAssignment(
    ExerciseAssignment assignment,
    int attemptId,
  ) async {
    links++;
    linkedAttempts.add(attemptId);
    if (linkFailure != null) return Result.failure(linkFailure!);
    assignmentDone = true;
    return const Result.success(null);
  }

  @override
  Future<Result<ExercisePage>> catalog(
    ExerciseSkill skill, {
    String? cefr,
    int? topicId,
    int? grammarPointId,
    int page = 0,
  }) async {
    catalogReads++;
    catalogFilters.add((cefr: cefr, grammarPointId: grammarPointId));
    return Result.success(
      ExercisePage(page, 2, [
        ExerciseSummary(
          id: 12 + page,
          skill: skill,
          title: attempt.title,
          cefr: 'A2',
          minutes: 6,
        ),
      ]),
    );
  }

  final catalogFilters = <({String? cefr, int? grammarPointId})>[];

  @override
  Future<Result<List<GrammarPoint>>> grammarPoints({String? cefr}) async =>
      const Result.success([GrammarPoint(1, 'Hiện tại đơn', 'Present simple')]);
  @override
  Future<Result<ExercisePage>> history(
    ExerciseSkill skill, {
    int page = 0,
  }) async => Result.success(
    ExercisePage(page, 1, [
      ExerciseSummary(
        id: 12,
        skill: skill,
        title: completed.title,
        cefr: 'A2',
        attemptId: 501,
        score: 83,
      ),
    ]),
  );
}

class FakeExerciseAudio implements ExerciseAudio {
  final events = StreamController<ExerciseAudioStatus>.broadcast(sync: true);
  int plays = 0, rewinds = 0, loads = 0;
  @override
  Stream<ExerciseAudioStatus> get states => events.stream;
  @override
  Stream<Duration> get positions => const Stream.empty();
  @override
  Future<void> load(String url) async {
    loads++;
  }

  @override
  void play() {
    plays++;
    events.add(ExerciseAudioStatus.playing);
  }

  @override
  Future<void> pause() async {
    events.add(ExerciseAudioStatus.paused);
  }

  @override
  Future<void> rewind() async {
    rewinds++;
  }

  @override
  Future<void> dispose() => events.close();
}
