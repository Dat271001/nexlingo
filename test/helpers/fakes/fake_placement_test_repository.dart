import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';

final class FakePlacementTestRepository implements PlacementTestRepository {
  FakePlacementTestRepository({
    PlacementQuestion? startQuestion,
    PlacementQuestion? submitQuestion,
    PlacementResult? result,
    Result<PlacementQuestion>? startResult,
    Result<void>? skipResult,
    Result<PlacementQuestion>? submitResult,
    Result<PlacementQuestion>? pronunciationSubmitResult,
    Result<void>? completeResult,
    Result<PlacementResult>? resultResult,
  }) : _startQuestion = startQuestion ?? _placementQuestion(),
       _submitQuestion = submitQuestion ?? _placementQuestion(id: 2),
       _result = result ?? _placementResult(),
       _startResult = startResult,
       _skipResult = skipResult,
       _submitResult = submitResult,
       _pronunciationSubmitResult = pronunciationSubmitResult,
       _completeResult = completeResult,
       _resultResult = resultResult;

  final PlacementQuestion _startQuestion;
  final PlacementQuestion _submitQuestion;
  final PlacementResult _result;
  final Result<PlacementQuestion>? _startResult;
  final Result<void>? _skipResult;
  final Result<PlacementQuestion>? _submitResult;
  final Result<PlacementQuestion>? _pronunciationSubmitResult;
  final Result<void>? _completeResult;
  final Result<PlacementResult>? _resultResult;

  int startCallCount = 0;
  int skipCallCount = 0;
  int submitCallCount = 0;
  int pronunciationSubmitCallCount = 0;
  int completeCallCount = 0;
  int resultCallCount = 0;

  PlacementAnswerSubmission? lastAnswerSubmission;
  PlacementPronunciationSubmission? lastPronunciationSubmission;
  int? lastCompletedSessionId;

  @override
  Future<Result<void>> completePlacementTest(int sessionId) async {
    completeCallCount += 1;
    lastCompletedSessionId = sessionId;
    return _completeResult ?? const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementResult>> getPlacementResult() async {
    resultCallCount += 1;
    return _resultResult ?? Result<PlacementResult>.success(_result);
  }

  @override
  Future<Result<void>> skipPlacementTest() async {
    skipCallCount += 1;
    return _skipResult ?? const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementQuestion>> startPlacementTest() async {
    startCallCount += 1;
    return _startResult ?? Result<PlacementQuestion>.success(_startQuestion);
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  ) async {
    submitCallCount += 1;
    lastAnswerSubmission = submission;
    return _submitResult ?? Result<PlacementQuestion>.success(_submitQuestion);
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  ) async {
    pronunciationSubmitCallCount += 1;
    lastPronunciationSubmission = submission;
    return _pronunciationSubmitResult ??
        Result<PlacementQuestion>.success(_submitQuestion);
  }
}

PlacementQuestion _placementQuestion({int id = 1}) {
  return PlacementQuestion(
    sessionId: 1,
    id: id,
    type: PlacementQuestionType.multipleChoice,
    rawType: 'MULTIPLE_CHOICE',
    cefrLevel: 'A1',
    skill: 'GRAMMAR',
    timeoutSeconds: 30,
    content: const PlacementQuestionContent(
      prompt: 'Choose the correct answer.',
      passage: null,
      audioUrl: null,
      word: null,
      ipaTranscription: null,
      instruction: null,
      audioGuideUrl: null,
      explanation: null,
      raw: <String, dynamic>{},
    ),
    answers: const <PlacementAnswer>[
      PlacementAnswer(id: '0', label: 'A', value: 'A'),
    ],
    progress: const PlacementProgress(current: 1, total: 1),
    previousAnswerCorrect: null,
    previousCorrectAnswer: null,
    previousExplanation: null,
    isCompleted: false,
    result: null,
  );
}

PlacementResult _placementResult() {
  return const PlacementResult(
    cefrLevel: 'A2',
    totalQuestions: 1,
    correctAnswers: 1,
    vocabScore: 1,
    grammarScore: 1,
    readingScore: 0,
    listeningScore: 0,
    pronunciationScore: 0,
    radarChartData: <String, int>{},
    message: 'Done',
    cefrDescription: 'Elementary',
    strengths: <String>[],
    weaknesses: <String>[],
    roadmapGenerated: true,
    suggestedModules: <String>[],
    diagnosticTips: <String>[],
  );
}
