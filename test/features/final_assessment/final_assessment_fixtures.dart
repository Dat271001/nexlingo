import 'dart:async';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';

const finalTimeout = AppFailure(code: AppErrorCode.timeout, message: 'Timeout');
const finalReady = FinalEligibility(eligible: true, roadmapVersion: 3);
const finalActive = FinalEligibility(
  eligible: false,
  roadmapVersion: 3,
  activeSessionId: 91,
);

PlacementQuestion finalQuestion({int id = 1, bool complete = false}) =>
    PlacementQuestion(
      sessionId: 91,
      id: id,
      type: PlacementQuestionType.multipleChoice,
      rawType: 'MULTIPLE_CHOICE',
      cefrLevel: 'A2',
      skill: 'GRAMMAR',
      timeoutSeconds: null,
      content: const PlacementQuestionContent(
        prompt: 'Choose the correct answer.',
        passage: null,
        audioUrl: null,
        word: null,
        ipaTranscription: null,
        instruction: null,
        audioGuideUrl: null,
        explanation: null,
        raw: {},
      ),
      answers: const [PlacementAnswer(id: '0', label: 'A', value: 'Hello')],
      progress: const PlacementProgress(current: 1, total: 5),
      previousAnswerCorrect: null,
      previousExplanation: null,
      isCompleted: complete,
      result: null,
    );

FinalReport finalReport({
  String status = 'READY',
  int version = 3,
  int? next,
}) => FinalReport(
  id: 8,
  status: status,
  roadmapVersion: version,
  nextRoadmapVersion: next,
  cefrBefore: 'A1',
  cefrAfter: 'A2',
  strengths: const ['Reading comprehension'],
  weaknesses: const ['Listening to longer conversations'],
  feedback: status == 'READY'
      ? 'You can understand everyday expressions.'
      : null,
);

class FakeFinalRepository implements FinalAssessmentRepository {
  Result<FinalEligibility> access = const Result.success(finalReady);
  FinalReport currentReport = finalReport();
  List<FinalReport> history = [];
  Result<PlacementQuestion>? answerResult;
  PlacementQuestion currentQuestion = finalQuestion();
  Result<FinalAssessmentCompletion> completion = const Result.success(
    FinalAssessmentCompletion(assessmentId: 8),
  );
  Completer<Result<FinalEligibility>>? delayedAccess;
  Future<Result<RoadmapGenerationStatus>> Function()? generate;
  NextRoadmapOptions? lastOptions;
  int eligibilityCalls = 0,
      startCalls = 0,
      nextCalls = 0,
      completeCalls = 0,
      generationCalls = 0,
      reportCalls = 0;
  final List<PlacementAnswerSubmission> answers = [];
  final List<PlacementPronunciationSubmission> audioAnswers = [];
  @override
  Future<Result<FinalEligibility>> eligibility() async {
    eligibilityCalls++;
    return delayedAccess?.future ?? access;
  }

  @override
  Future<Result<PlacementQuestion>> start() async {
    startCalls++;
    return Result.success(currentQuestion);
  }

  @override
  Future<Result<PlacementQuestion>> nextQuestion(int sessionId) async {
    nextCalls++;
    return Result.success(currentQuestion);
  }

  @override
  Future<Result<PlacementQuestion>> submit(
    PlacementAnswerSubmission answer,
  ) async {
    answers.add(answer);
    return answerResult ?? Result.success(finalQuestion(id: 2));
  }

  @override
  Future<Result<PlacementQuestion>> submitAudio(
    PlacementPronunciationSubmission answer,
  ) async {
    audioAnswers.add(answer);
    return answerResult ?? Result.success(finalQuestion(id: 2));
  }

  @override
  Future<Result<FinalAssessmentCompletion>> complete(int sessionId) async {
    completeCalls++;
    return completion;
  }

  @override
  Future<Result<FinalReport>> report(int id) async {
    reportCalls++;
    return Result.success(currentReport);
  }

  @override
  Future<Result<List<FinalReport>>> reports() async => Result.success(history);
  @override
  Future<Result<RoadmapGenerationStatus>> generateRoadmap(
    int id, {
    NextRoadmapOptions? options,
  }) async {
    lastOptions = options;
    generationCalls++;
    return generate == null
        ? const Result.success(
            RoadmapGenerationStatus(
              kind: RoadmapGenerationKind.processing,
              retryAfterMs: 6000,
            ),
          )
        : generate!();
  }
}
