import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/services/dialogue_partner_speech_service.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_state.dart';

void main() {
  test('reveals first partner, then first learner only', () async {
    final bloc = _buildBloc(_sixTurnDialogue);
    addTearDown(bloc.close);

    bloc.add(const PronunciationDialogueSessionStarted('dialogue-1'));
    await _flush();

    expect(bloc.state.phase, DialogueSessionPhase.presentingPartner);
    expect(bloc.state.visibleTurnIds, <String>['turn-1']);
    expect(bloc.state.visibleTurns.map((turn) => turn.targetText), <String>[
      'Welcome to the interview.',
    ]);

    bloc.add(const PartnerSpeechCompleted('turn-1'));
    await _flush();

    expect(bloc.state.phase, DialogueSessionPhase.waitingForLearner);
    expect(bloc.state.activeLearnerTurnId, 'turn-2');
    expect(bloc.state.visibleTurnIds, <String>['turn-1', 'turn-2']);
    expect(
      bloc.state.visibleTurns.map((turn) => turn.targetText),
      isNot(contains('What do you do for work?')),
    );
    expect(
      bloc.state.visibleTurns.map((turn) => turn.targetText),
      isNot(contains('I build Flutter apps.')),
    );
  });

  test(
    'successful assessment creates completed learner summary and continues',
    () async {
      final bloc = _buildBloc(_sixTurnDialogue);
      addTearDown(bloc.close);

      bloc
        ..add(const PronunciationDialogueSessionStarted('dialogue-1'))
        ..add(const PartnerSpeechCompleted('turn-1'));
      await _flush();

      bloc.add(
        PronunciationDialogueSessionAssessmentSucceeded(
          _assessment(
            attemptId: 'attempt-1',
            targetText: 'Thank you for inviting me.',
            classification: PronunciationClassification.correct,
            score: 92,
          ),
        ),
      );
      await _flush();

      expect(bloc.state.phase, DialogueSessionPhase.quickFeedback);
      expect(bloc.state.attemptIdByLearnerTurn['turn-2'], 'attempt-1');
      expect(bloc.state.assessmentSummaryByLearnerTurn['turn-2']?.label, 'Tốt');

      bloc.add(const ContinueRequested());
      await _flush();

      expect(bloc.state.phase, DialogueSessionPhase.presentingPartner);
      expect(bloc.state.currentPartnerTurnId, 'turn-3');
      expect(bloc.state.visibleTurnIds, <String>['turn-1', 'turn-2', 'turn-3']);
      expect(bloc.state.visibleTurnIds, isNot(contains('turn-4')));

      bloc.add(const PartnerSpeechCompleted('turn-3'));
      await _flush();

      expect(bloc.state.phase, DialogueSessionPhase.waitingForLearner);
      expect(bloc.state.activeLearnerTurnId, 'turn-4');
      expect(bloc.state.visibleTurnIds, <String>[
        'turn-1',
        'turn-2',
        'turn-3',
        'turn-4',
      ]);
    },
  );

  test('unassessed result does not advance the active learner turn', () async {
    final bloc = _buildBloc(_sixTurnDialogue);
    addTearDown(bloc.close);

    bloc
      ..add(const PronunciationDialogueSessionStarted('dialogue-1'))
      ..add(const PartnerSpeechCompleted('turn-1'));
    await _flush();

    bloc.add(
      PronunciationDialogueSessionAssessmentSucceeded(
        _assessment(
          attemptId: 'attempt-unassessed',
          targetText: 'Thank you for inviting me.',
          classification: null,
          score: null,
          scoreValid: false,
        ),
      ),
    );
    await _flush();

    expect(bloc.state.phase, DialogueSessionPhase.waitingForLearner);
    expect(bloc.state.activeLearnerTurnId, 'turn-2');
    expect(bloc.state.attemptIdByLearnerTurn['turn-2'], 'attempt-unassessed');
    expect(
      bloc.state.assessmentSummaryByLearnerTurn['turn-2']?.label,
      'Cải thiện',
    );

    bloc.add(const ContinueRequested());
    await _flush();

    expect(bloc.state.activeLearnerTurnId, 'turn-2');
    expect(bloc.state.visibleTurnIds, <String>['turn-1', 'turn-2']);
  });

  test(
    'a duplicate completed attempt does not replace the next active learner turn',
    () async {
      final bloc = _buildBloc(_sixTurnDialogue);
      addTearDown(bloc.close);

      bloc
        ..add(const PronunciationDialogueSessionStarted('dialogue-1'))
        ..add(const PartnerSpeechCompleted('turn-1'));
      await _flush();

      final assessment = _assessment(
        attemptId: 'attempt-a',
        targetText: 'Thank you for inviting me.',
        classification: PronunciationClassification.correct,
        score: 92,
      );
      bloc.add(PronunciationDialogueSessionAssessmentSucceeded(assessment));
      await _flush();
      bloc.add(const ContinueRequested());
      await _flush();
      bloc.add(const PartnerSpeechCompleted('turn-3'));
      await _flush();

      expect(bloc.state.activeLearnerTurnId, 'turn-4');
      expect(bloc.state.phase, DialogueSessionPhase.waitingForLearner);

      bloc.add(PronunciationDialogueSessionAssessmentSucceeded(assessment));
      await _flush();

      expect(bloc.state.activeLearnerTurnId, 'turn-4');
      expect(bloc.state.phase, DialogueSessionPhase.waitingForLearner);
      expect(bloc.state.attemptIdByLearnerTurn['turn-2'], 'attempt-a');
      expect(bloc.state.attemptIdByLearnerTurn.containsKey('turn-4'), isFalse);
    },
  );

  test(
    'content mismatch with a sentence score stays on current learner turn',
    () async {
      final bloc = _buildBloc(_sixTurnDialogue);
      addTearDown(bloc.close);

      bloc
        ..add(const PronunciationDialogueSessionStarted('dialogue-1'))
        ..add(const PartnerSpeechCompleted('turn-1'));
      await _flush();

      bloc.add(
        PronunciationDialogueSessionAssessmentSucceeded(
          _assessment(
            attemptId: 'attempt-content-mismatch',
            targetText: 'Thank you for inviting me.',
            classification: PronunciationClassification.wrong,
            score: 20,
            scoreStatus: PronunciationScoreStatus.rejectedContentMismatch,
            contentMatch: const PronunciationContentMatch(
              version: 'content-match-gate-v1',
              status: ContentMatchStatus.mismatched,
              recognizedText: 'wrong words',
              normalizedTargetText: 'thank you for inviting me',
              normalizedRecognizedText: 'wrong words',
              asrConfidence: 0.4,
              alignmentConfidence: 0,
              wordErrorRate: 1,
              characterErrorRate: 1,
              targetWordCoverage: 0,
              matchedWordRatio: 0,
              missingWordRatio: 1,
              substitutionRatio: 1,
              extraWordRatio: 0,
              speechCoverage: 0.2,
            ),
          ),
        ),
      );
      await _flush();

      final summary = bloc.state.assessmentSummaryByLearnerTurn['turn-2'];

      expect(bloc.state.phase, DialogueSessionPhase.waitingForLearner);
      expect(bloc.state.activeLearnerTurnId, 'turn-2');
      expect(bloc.state.canContinue, isFalse);
      expect(summary?.label, 'Cải thiện');
      expect(summary?.advancesDialogue, isFalse);
      expect(
        bloc.state.attemptIdByLearnerTurn['turn-2'],
        'attempt-content-mismatch',
      );

      bloc.add(const ContinueRequested());
      await _flush();

      expect(bloc.state.activeLearnerTurnId, 'turn-2');
      expect(bloc.state.visibleTurnIds, <String>['turn-1', 'turn-2']);
    },
  );

  test(
    'resume reveals historical completed turns and first incomplete learner',
    () async {
      final bloc = _buildBloc(_resumeDialogue);
      addTearDown(bloc.close);

      bloc.add(const PronunciationDialogueSessionResumed('dialogue-1'));
      await _flush();

      expect(bloc.state.phase, DialogueSessionPhase.waitingForLearner);
      expect(bloc.state.activeLearnerTurnId, 'turn-4');
      expect(bloc.state.visibleTurnIds, <String>[
        'turn-1',
        'turn-2',
        'turn-3',
        'turn-4',
      ]);
      expect(bloc.state.visibleTurnIds, isNot(contains('turn-5')));
      expect(bloc.state.attemptIdByLearnerTurn['turn-2'], 'attempt-old');
    },
  );
}

PronunciationDialogueSessionBloc _buildBloc(
  PronunciationDialogueDetail detail,
) {
  return PronunciationDialogueSessionBloc(
    repository: _DialogueRepository(detail),
    speechService: const _FakeSpeechService(),
  );
}

Future<void> _flush() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

AssessmentResult _assessment({
  required String attemptId,
  required String targetText,
  required PronunciationClassification? classification,
  required int? score,
  bool? scoreValid,
  PronunciationScoreStatus? scoreStatus,
  PronunciationContentMatch? contentMatch,
}) {
  return AssessmentResult(
    attemptId: attemptId,
    targetText: targetText,
    score: score,
    classification: classification,
    confidence: classification == null ? null : 0.88,
    model: const AssessmentModel(
      name: 'phoneme-acoustic-logistic-safety-champion-v1',
      version: '1',
      dataFreezeVersion: 'demo',
      scoreMappingVersion: 'demo',
    ),
    createdAt: DateTime.utc(2026, 7, 29),
    scoreValid: scoreValid,
    scoreStatus: scoreStatus,
    contentMatch: contentMatch,
  );
}

const _sixTurnDialogue = PronunciationDialogueDetail(
  id: 'dialogue-1',
  slug: 'job-interview',
  title: 'Job interview',
  description: 'Practice a job interview.',
  scenarioContext: 'You are the candidate.',
  learnerRoleName: 'Candidate',
  partnerDisplayName: 'Interviewer',
  topic: 'CAREER',
  difficulty: 'BEGINNER',
  estimatedMinutes: 7,
  completedTurnCount: 0,
  totalTurnCount: 3,
  progressPercent: 0,
  isCompleted: false,
  conversationTurnCount: 6,
  assessableTurnCount: 3,
  turns: <PronunciationDialogueTurn>[
    PronunciationDialogueTurn(
      id: 'turn-1',
      orderIndex: 1,
      turnRole: 'PARTNER',
      isAssessable: false,
      speakerKey: 'partner',
      speakerDisplayName: 'Interviewer',
      targetText: 'Welcome to the interview.',
      attemptCount: 0,
      isCompleted: false,
      totalTurnCount: 3,
    ),
    PronunciationDialogueTurn(
      id: 'turn-2',
      orderIndex: 2,
      turnRole: 'LEARNER',
      speakerKey: 'learner',
      speakerDisplayName: 'Candidate',
      targetText: 'Thank you for inviting me.',
      translation: 'Cảm ơn anh chị đã mời tôi.',
      attemptCount: 0,
      isCompleted: false,
      totalTurnCount: 3,
    ),
    PronunciationDialogueTurn(
      id: 'turn-3',
      orderIndex: 3,
      turnRole: 'PARTNER',
      isAssessable: false,
      speakerKey: 'partner',
      speakerDisplayName: 'Interviewer',
      targetText: 'What do you do for work?',
      attemptCount: 0,
      isCompleted: false,
      totalTurnCount: 3,
    ),
    PronunciationDialogueTurn(
      id: 'turn-4',
      orderIndex: 4,
      turnRole: 'LEARNER',
      speakerKey: 'learner',
      speakerDisplayName: 'Candidate',
      targetText: 'I build Flutter apps.',
      attemptCount: 0,
      isCompleted: false,
      totalTurnCount: 3,
    ),
    PronunciationDialogueTurn(
      id: 'turn-5',
      orderIndex: 5,
      turnRole: 'PARTNER',
      isAssessable: false,
      speakerKey: 'partner',
      speakerDisplayName: 'Interviewer',
      targetText: 'Why do you want this job?',
      attemptCount: 0,
      isCompleted: false,
      totalTurnCount: 3,
    ),
    PronunciationDialogueTurn(
      id: 'turn-6',
      orderIndex: 6,
      turnRole: 'LEARNER',
      speakerKey: 'learner',
      speakerDisplayName: 'Candidate',
      targetText: 'It matches my skills and goals.',
      attemptCount: 0,
      isCompleted: false,
      totalTurnCount: 3,
    ),
  ],
);

const _resumeDialogue = PronunciationDialogueDetail(
  id: 'dialogue-1',
  slug: 'job-interview',
  title: 'Job interview',
  description: 'Practice a job interview.',
  topic: 'CAREER',
  difficulty: 'BEGINNER',
  estimatedMinutes: 7,
  completedTurnCount: 1,
  totalTurnCount: 3,
  progressPercent: 33,
  isCompleted: false,
  turns: <PronunciationDialogueTurn>[
    PronunciationDialogueTurn(
      id: 'turn-1',
      orderIndex: 1,
      turnRole: 'PARTNER',
      isAssessable: false,
      speakerKey: 'partner',
      speakerDisplayName: 'Interviewer',
      targetText: 'Welcome to the interview.',
      attemptCount: 0,
      isCompleted: false,
      totalTurnCount: 3,
    ),
    PronunciationDialogueTurn(
      id: 'turn-2',
      orderIndex: 2,
      turnRole: 'LEARNER',
      speakerKey: 'learner',
      speakerDisplayName: 'Candidate',
      targetText: 'Thank you for inviting me.',
      attemptCount: 1,
      isCompleted: true,
      bestScore: 92,
      bestClassification: 'CORRECT',
      bestAttemptId: 'attempt-old',
      totalTurnCount: 3,
    ),
    PronunciationDialogueTurn(
      id: 'turn-3',
      orderIndex: 3,
      turnRole: 'PARTNER',
      isAssessable: false,
      speakerKey: 'partner',
      speakerDisplayName: 'Interviewer',
      targetText: 'What do you do for work?',
      attemptCount: 0,
      isCompleted: false,
      totalTurnCount: 3,
    ),
    PronunciationDialogueTurn(
      id: 'turn-4',
      orderIndex: 4,
      turnRole: 'LEARNER',
      speakerKey: 'learner',
      speakerDisplayName: 'Candidate',
      targetText: 'I build Flutter apps.',
      attemptCount: 0,
      isCompleted: false,
      totalTurnCount: 3,
    ),
    PronunciationDialogueTurn(
      id: 'turn-5',
      orderIndex: 5,
      turnRole: 'PARTNER',
      isAssessable: false,
      speakerKey: 'partner',
      speakerDisplayName: 'Interviewer',
      targetText: 'Why do you want this job?',
      attemptCount: 0,
      isCompleted: false,
      totalTurnCount: 3,
    ),
  ],
);

final class _DialogueRepository implements PronunciationDialogueRepository {
  const _DialogueRepository(this.detail);

  final PronunciationDialogueDetail detail;

  @override
  Future<Result<PronunciationDialoguePage>> getDialogues(
    DialogueQuery query,
  ) async {
    return const Result<PronunciationDialoguePage>.success(
      PronunciationDialoguePage(
        items: <PronunciationDialogue>[],
        page: 1,
        pageSize: 20,
        total: 0,
      ),
    );
  }

  @override
  Future<Result<PronunciationDialogueDetail>> getDialogueDetail(
    String dialogueId,
  ) async {
    return Result<PronunciationDialogueDetail>.success(detail);
  }
}

final class _FakeSpeechService implements DialoguePartnerSpeechService {
  const _FakeSpeechService();

  @override
  bool get supportsSpeech => false;

  @override
  Future<void> speak({required String text, required String locale}) async {}

  @override
  Future<void> stop() async {}
}
