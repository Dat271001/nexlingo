import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment_session.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'final_assessment_fixtures.dart';

void main() {
  late FakeFinalRepository repo;
  late FinalAssessmentSession session;
  setUp(() {
    repo = FakeFinalRepository();
    session = FinalAssessmentSession(
      repo,
      isCurrentAccount: () => true,
      allowNewSession: true,
    );
  });
  const answer = PlacementAnswerSubmission(
    submissionId: 'same-uuid',
    sessionId: 91,
    questionId: 1,
    answer: 'A',
    timeSpentMs: 100,
  );
  test('active session resumes with GET and never starts', () async {
    repo.access = const Result.success(finalActive);
    expect((await session.startPlacementTest()).dataOrNull!.id, 1);
    expect(repo.startCalls, 0);
    expect(repo.nextCalls, 1);
  });
  test('explicit start checks eligibility first', () async {
    await session.startPlacementTest();
    expect(repo.eligibilityCalls, 1);
    expect(repo.startCalls, 1);
  });
  test('direct session entry never creates a new test', () async {
    session = FinalAssessmentSession(repo, isCurrentAccount: () => true);
    expect((await session.startPlacementTest()).isFailure, isTrue);
    expect(repo.startCalls, 0);
    repo.access = const Result.success(finalActive);
    expect((await session.startPlacementTest()).isSuccess, isTrue);
    expect(repo.nextCalls, 1);
  });
  test(
    'uncertain text response reconciles already accepted question',
    () async {
      repo.answerResult = const Result.failure(finalTimeout);
      await session.submitPlacementAnswer(answer);
      repo.currentQuestion = finalQuestion(id: 2);
      final result = await session.submitPlacementAnswer(answer);
      expect(result.dataOrNull!.id, 2);
      expect(repo.answers.length, 1);
      expect(repo.nextCalls, 1);
    },
  );
  test(
    'retry freezes exact UUID payload and duration despite local edits',
    () async {
      repo.answerResult = const Result.failure(finalTimeout);
      await session.submitPlacementAnswer(answer);
      await session.submitPlacementAnswer(
        const PlacementAnswerSubmission(
          submissionId: 'different',
          sessionId: 91,
          questionId: 1,
          answer: 'B',
          timeSpentMs: 999,
        ),
      );
      expect(repo.answers.length, 2);
      expect(identical(repo.answers.first, repo.answers.last), isTrue);
      expect(repo.nextCalls, 1);
    },
  );
  test(
    'uncertain last answer adopts backend completion without replay',
    () async {
      repo.answerResult = const Result.failure(finalTimeout);
      await session.submitPlacementAnswer(answer);
      repo.currentQuestion = finalQuestion(complete: true);
      expect(
        (await session.submitPlacementAnswer(answer)).dataOrNull!.isCompleted,
        isTrue,
      );
      expect(repo.answers.length, 1);
    },
  );
  test('audio retry keeps original recording and UUID', () async {
    const audio = RecordedAudio(
      filePath: 'audio.wav',
      duration: Duration(seconds: 1),
      format: AudioFormat(
        mimeType: 'audio/wav',
        sampleRate: 16000,
        channels: 1,
        bitDepth: 16,
      ),
    );
    const submission = PlacementPronunciationSubmission(
      submissionId: 'audio-uuid',
      sessionId: 91,
      questionId: 1,
      audio: audio,
    );
    repo.answerResult = const Result.failure(finalTimeout);
    await session.submitPlacementPronunciationAnswer(submission);
    await session.submitPlacementPronunciationAnswer(submission);
    expect(repo.nextCalls, 1);
    expect(repo.audioAnswers.length, 2);
    expect(identical(repo.audioAnswers.first, repo.audioAnswers.last), isTrue);
  });
  test('disposed account cannot send requests', () async {
    session = FinalAssessmentSession(repo, isCurrentAccount: () => false);
    expect((await session.startPlacementTest()).isFailure, isTrue);
    expect((await session.submitPlacementAnswer(answer)).isFailure, isTrue);
    expect(repo.eligibilityCalls, 0);
    expect(repo.answers, isEmpty);
  });
}
