import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/speaking/data/dto/speaking_dtos.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import '../speaking_fixtures.dart';

void main() {
  test(
    'history maps backend status without inventing scores or completion',
    () {
      for (final (raw, expected) in [
        ('COMPLETED', SpeakingSessionStatus.completed),
        ('EVALUATING', SpeakingSessionStatus.evaluating),
        ('EVALUATION_FAILED', SpeakingSessionStatus.evaluationFailed),
        ('FUTURE_STATUS', SpeakingSessionStatus.unknown),
        (null, SpeakingSessionStatus.unknown),
      ]) {
        final report = SpeakingReportSummaryDto.fromJson({
          'sessionId': 42,
          'status': ?raw,
          'taskCompletionScore': null,
          'fluencyScore': null,
          'intonationScore': null,
          'xpEarned': null,
        }).toDomain();
        expect(report.status, expected);
        expect(report.taskCompletionScore, isNull);
        expect(report.fluencyScore, isNull);
        expect(report.intonationScore, isNull);
        expect(report.xpEarned, isNull);
      }
    },
  );

  test(
    'start keeps server hint count, never defaults unknown count to zero',
    () {
      final json = {
        'id': 2,
        'status': 'ONGOING',
        'greetingTurnId': 2,
        'scenarioId': 12,
      };
      expect(SpeakingStartDto.fromJson(json).toDomain().hintUsedCount, isNull);
      expect(
        SpeakingStartDto.fromJson({
          ...json,
          'hintUsedCount': 3,
        }).toDomain().replace().hintUsedCount,
        3,
      );
    },
  );
  test('empty completion requires explicit turns and no evaluated report', () {
    final base = <String, dynamic>{'sessionId': 42, 'status': 'COMPLETED'};
    expect(
      SpeakingReportDto.fromJson(base).toDomain().endedWithoutStudentTurns,
      false,
    );
    expect(
      SpeakingReportDto.fromJson({
        ...base,
        'turns': <Object>[],
      }).toDomain().endedWithoutStudentTurns,
      true,
    );
    expect(
      SpeakingReportDto.fromJson({
        ...base,
        'turns': [speakingTurnJson(speaker: 'FUTURE')],
      }).toDomain().endedWithoutStudentTurns,
      false,
    );
    final evaluatedZero = SpeakingReportDto.fromJson({
      ...base,
      'turns': <Object>[],
      'taskCompletionScore': 0,
    }).toDomain();
    expect(evaluatedZero.hasGeneratedReport, true);
    expect(evaluatedZero.endedWithoutStudentTurns, false);
  });
  test(
    'active candidate retains backend timestamp and counts only students',
    () {
      final active = SpeakingStartDto.fromJson({
        'id': 42,
        'scenarioId': 1,
        'status': 'ONGOING',
        'startedAt': '2026-10-01T14:00:00',
        'turns': [speakingTurnJson(speaker: 'AI')],
      }).toDomain();
      final candidate = SpeakingResumeCandidate(active);
      expect(candidate.startedAt, '2026-10-01T14:00:00');
      expect(candidate.studentTurnCount, 0);
      expect(candidate.canEvaluateAndEndSession, true);
      expect(active.replace().startedAt, candidate.startedAt);
    },
  );
  test('start, report and input use their own identity field', () {
    expect(
      SpeakingStartDto.fromJson({'id': 42, 'status': 'ONGOING'}).toDomain().id,
      42,
    );
    expect(
      SpeakingReportDto.fromJson({
        'sessionId': 42,
        'status': 'EVALUATING',
      }).toDomain().status,
      SpeakingSessionStatus.evaluating,
    );
    expect(
      SpeakingInputDto.fromJson({
        'turnId': 102,
        'status': 'PENDING',
        'transcript': '',
      }).toDomain().status,
      SpeakingTurnStatus.pending,
    );
    expect(
      () => SpeakingReportDto.fromJson({'id': 42}).toDomain(),
      throwsFormatException,
    );
  });
  test('future enum, null metrics, offset-free time and legacy object', () {
    final turn = SpeakingTurnDto.fromJson({
      ...speakingTurnJson(),
      'status': 'FUTURE',
      'audioMetrics': 'legacy provider text',
    }).toDomain();
    expect(turn.status, SpeakingTurnStatus.unknown);
    expect(turn.audioMetrics, isNull);
    expect(turn.unsupportedContent, true);
    expect(turn.createdAt, '2026-09-13T10:00:01');
    final report = SpeakingReportDto.fromJson({
      'sessionId': 42,
      'evaluation': null,
    }).toDomain();
    expect(report.fluencyScore, isNull);
    expect(report.evaluation, isNull);
  });
  test('fractional identities are rejected instead of silently truncated', () {
    expect(
      () => SpeakingTurnDto.fromJson({...speakingTurnJson(), 'id': 1.5}),
      throwsA(anything),
    );
  });
  test(
    'snapshot upsert replaces shorter text, preserves one bubble and sorts',
    () {
      final long = SpeakingTurnDto.fromJson(
        speakingTurnJson(text: 'A long answer'),
      ).toDomain();
      final short = SpeakingTurnDto.fromJson(
        speakingTurnJson(text: 'A'),
      ).toDomain();
      final student = SpeakingTurnDto.fromJson(
        speakingTurnJson(id: 502, index: 2, speaker: 'STUDENT'),
      ).toDomain();
      final turns = upsertSpeakingTurns([long], [short, short, student]);
      expect(turns.map((t) => t.id), [502, 103]);
      expect(turns.last.transcriptText, 'A');
    },
  );
  test(
    'typed evaluation preserves missing metrics and criterion null turn',
    () {
      final report = SpeakingReportDto.fromJson({
        'sessionId': 42,
        'status': 'COMPLETED',
        'evaluation': {
          'criteria': [
            {'goal_index': 0, 'achieved': false, 'turn_id': null},
          ],
          'general_feedback': {'overall_feedback': 'Keep practicing'},
          'task_completion_score': 0,
          'fluency': {'scoreStatus': 'RUBRIC_NOT_CALIBRATED'},
        },
      }).toDomain();
      expect(report.evaluation!.criteria!.single.turnId, isNull);
      expect(report.evaluation!.fluency!.wpm, isNull);
      expect(
        report.evaluation!.generalFeedback!.overallFeedback,
        'Keep practicing',
      );
    },
  );
}
