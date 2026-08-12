import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/services/dialogue_partner_speech_service.dart';
import 'package:nexlingo/features/pronunciation/domain/services/pronunciation_attempt_analysis_coordinator.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_dialogue_detail_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/assessment_result_card.dart';

import 'pronunciation_bloc_test_fixtures.dart';
import 'pronunciation_widget_test_app.dart';

void main() {
  tearDown(() async {
    if (getIt.isRegistered<PronunciationDialogueSessionBloc>()) {
      await getIt.unregister<PronunciationDialogueSessionBloc>();
    }
    if (getIt.isRegistered<PronunciationPracticeBloc>()) {
      await getIt.unregister<PronunciationPracticeBloc>();
    }
    if (getIt.isRegistered<PronunciationAttemptAnalysisCoordinator>()) {
      await getIt.unregister<PronunciationAttemptAnalysisCoordinator>();
    }
  });

  testWidgets(
    'renders only reached turns and keeps future turns absent from tree',
    (tester) async {
      final speech = _ControllableSpeechService();
      _registerDialogueSession(_sixTurnDialogue, speech);
      final router = _dialogueRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(PronunciationWidgetTestApp(router: router));
      await tester.pumpAndSettle();
      expect(find.text('Mẫu câu nên dùng'), findsOneWidget);

      await tester.tap(find.text('Bắt đầu'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to the interview.'), findsOneWidget);
      expect(find.text('Thank you for inviting me.'), findsNothing);
      expect(find.text('What do you do for work?'), findsNothing);
      expect(find.text('I build Flutter apps.'), findsNothing);

      speech.complete();
      await tester.pumpAndSettle();

      expect(find.text('Welcome to the interview.'), findsOneWidget);
      expect(find.text('Thank you for inviting me.'), findsNothing);
      expect(find.text('Bấm để nói'), findsOneWidget);
      expect(find.text('Gợi ý'), findsNothing);
      expect(find.text('What do you do for work?'), findsNothing);
      expect(find.text('I build Flutter apps.'), findsNothing);

      expect(find.text('Thank you for inviting me.'), findsNothing);
      expect(find.text('What do you do for work?'), findsNothing);
      expect(find.text('I build Flutter apps.'), findsNothing);
    },
  );

  testWidgets(
    'successful assessment renders completed bubble and opens detail',
    (tester) async {
      final speech = _ControllableSpeechService();
      _registerDialogueSession(_sixTurnDialogue, speech);
      final router = _dialogueRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(PronunciationWidgetTestApp(router: router));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bắt đầu'));
      await tester.pumpAndSettle();
      speech.complete();
      await tester.pumpAndSettle();

      final sessionBloc = tester
          .element(find.byKey(const Key('dialogueSessionTimeline')))
          .read<PronunciationDialogueSessionBloc>();
      sessionBloc.add(
        PronunciationDialogueSessionAssessmentSucceeded(
          _assessment(
            attemptId: 'attempt-1',
            targetText: 'Thank you for inviting me.',
            classification: PronunciationClassification.correct,
            score: 92,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('learner-response-attempt-1')),
        findsOneWidget,
      );
      expect(find.textContaining('Tốt'), findsWidgets);

      await tester.tap(find.text('Tốt').last);
      await tester.pumpAndSettle();

      expect(find.byType(AssessmentResultCard), findsOneWidget);
    },
  );

  testWidgets('unassessed response does not reveal future partner turn', (
    tester,
  ) async {
    final speech = _ControllableSpeechService();
    _registerDialogueSession(_sixTurnDialogue, speech);
    final router = _dialogueRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(PronunciationWidgetTestApp(router: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bắt đầu'));
    await tester.pumpAndSettle();
    speech.complete();
    await tester.pumpAndSettle();

    final sessionBloc = tester
        .element(find.byKey(const Key('dialogueSessionTimeline')))
        .read<PronunciationDialogueSessionBloc>();
    sessionBloc.add(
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
    await tester.pumpAndSettle();

    expect(find.textContaining('Cải thiện'), findsWidgets);
    expect(find.textContaining('understood'), findsWidgets);
    expect(find.text('Tiếp tục hội thoại'), findsNothing);
    expect(find.text('What do you do for work?'), findsNothing);
  });

  testWidgets(
    'completed phonemes update the submitted bubble without changing the next learner turn',
    (tester) async {
      final speech = _ControllableSpeechService();
      final attemptRepository = _ControlledAttemptRepository();
      _registerDialogueSession(
        _sixTurnDialogue,
        speech,
        analysisCoordinator: PronunciationAttemptAnalysisCoordinator(
          repository: attemptRepository,
          pollInterval: Duration.zero,
        ),
      );
      final router = _dialogueRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(PronunciationWidgetTestApp(router: router));
      await tester.pumpAndSettle();
      await tester.tap(find.text('\u0042\u1eaf\u0074 \u0111\u1ea7\u0075'));
      await tester.pumpAndSettle();
      speech.complete();
      await tester.pumpAndSettle();

      final sessionBloc = tester
          .element(find.byKey(const Key('dialogueSessionTimeline')))
          .read<PronunciationDialogueSessionBloc>();
      sessionBloc.add(
        PronunciationDialogueSessionAssessmentSucceeded(
          _assessment(
            attemptId: 'attempt-a',
            targetText: 'Thank you for inviting me.',
            classification: PronunciationClassification.correct,
            score: 92,
          ),
        ),
      );
      await tester.pump();
      expect(attemptRepository.requestStarted.isCompleted, isTrue);

      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
      speech.complete();
      await tester.pumpAndSettle();

      expect(sessionBloc.state.activeLearnerTurnId, 'turn-4');
      expect(
        find.byKey(const ValueKey<String>('learner-response-attempt-a')),
        findsOneWidget,
      );

      attemptRepository.complete(_completedAttemptDetail());
      await tester.pumpAndSettle();

      expect(sessionBloc.state.activeLearnerTurnId, 'turn-4');
      expect(sessionBloc.state.phase, DialogueSessionPhase.waitingForLearner);
      await tester.drag(
        find.byKey(const Key('dialogueSessionTimeline')),
        const Offset(0, 500),
      );
      await tester.pumpAndSettle();
      final responseBubble = find.byKey(
        const ValueKey<String>('learner-response-attempt-a'),
      );
      await tester.ensureVisible(responseBubble);
      await tester.tap(
        find.descendant(
          of: responseBubble,
          matching: find.byType(GestureDetector),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AssessmentResultCard), findsOneWidget);
      final updatedWord = find.text('Thank', findRichText: true).last;
      await tester.ensureVisible(updatedWord);
      await tester.tap(updatedWord);
      await tester.pumpAndSettle();
      expect(find.textContaining('TH:'), findsOneWidget);
    },
  );

  for (final scenario in <({String name, AssessmentResult assessment})>[
    (
      name: 'content mismatch',
      assessment: _assessment(
        attemptId: 'attempt-mismatch',
        targetText: 'Thank you for inviting me.',
        classification: null,
        score: null,
        scoreValid: false,
        scoreStatus: PronunciationScoreStatus.rejectedContentMismatch,
      ),
    ),
    (
      name: 'silence',
      assessment: _assessment(
        attemptId: 'attempt-silence',
        targetText: 'Thank you for inviting me.',
        classification: null,
        score: null,
        scoreValid: false,
        audioQuality: const PronunciationAudioQuality(
          version: 'audio-quality-v1',
          status: AudioQualityStatus.silence,
          durationMs: 2000,
          sampleRate: 16000,
          sampleCount: 32000,
          peakAmplitude: 0,
          rmsEnergy: 0,
          nonSilentFrameRatio: 0,
          detectedSpeechRatio: 0,
          speechDetected: false,
        ),
      ),
    ),
    (
      name: 'existing real phonemes',
      assessment: _assessment(
        attemptId: 'attempt-detailed',
        targetText: 'Thank you for inviting me.',
        classification: null,
        score: null,
        scoreValid: false,
        detailedFeedback: const PronunciationDetailedFeedback(
          available: true,
          phonemeAssessment: PronunciationPhonemeAssessment(available: true),
          words: <PronunciationWordFeedback>[
            PronunciationWordFeedback(
              index: 0,
              text: 'Thank',
              phonemes: <PronunciationPhonemeFeedback>[
                PronunciationPhonemeFeedback(index: 0, symbol: 'TH'),
              ],
            ),
          ],
        ),
      ),
    ),
  ]) {
    testWidgets('${scenario.name} makes zero detail requests', (tester) async {
      final speech = _ControllableSpeechService();
      final attemptRepository = _CountingAttemptRepository();
      _registerDialogueSession(
        _sixTurnDialogue,
        speech,
        analysisCoordinator: PronunciationAttemptAnalysisCoordinator(
          repository: attemptRepository,
          pollInterval: Duration.zero,
          maxAttempts: 1,
        ),
      );
      final router = _dialogueRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(PronunciationWidgetTestApp(router: router));
      await tester.pumpAndSettle();
      await tester.tap(find.text('\u0042\u1eaf\u0074 \u0111\u1ea7\u0075'));
      await tester.pumpAndSettle();
      speech.complete();
      await tester.pumpAndSettle();

      final sessionBloc = tester
          .element(find.byKey(const Key('dialogueSessionTimeline')))
          .read<PronunciationDialogueSessionBloc>();
      sessionBloc.add(
        PronunciationDialogueSessionAssessmentSucceeded(scenario.assessment),
      );
      await tester.pumpAndSettle();

      expect(attemptRepository.requestCount, 0);
    });
  }

  testWidgets('renders completed dialogue summary and weak-turn action', (
    tester,
  ) async {
    final speech = _ControllableSpeechService();
    _registerDialogueSession(_completedDetail, speech);
    final router = _dialogueRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(PronunciationWidgetTestApp(router: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bắt đầu'));
    await tester.pumpAndSettle();

    expect(find.text('84.0'), findsOneWidget);
    expect(find.byIcon(Icons.trending_up_rounded), findsOneWidget);
    expect(find.byIcon(Icons.tips_and_updates_rounded), findsWidgets);
    expect(find.textContaining('1. Good morning'), findsOneWidget);
    expect(
      find.textContaining('2. Would you like anything else'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.flag_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.flag_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Practice turn-2'), findsOneWidget);
  });
}

void _registerDialogueSession(
  PronunciationDialogueDetail detail,
  DialoguePartnerSpeechService speech, {
  PronunciationAttemptAnalysisCoordinator? analysisCoordinator,
}) {
  final repository = _DialogueRepository(detail);
  getIt.registerFactory<PronunciationDialogueSessionBloc>(
    () => PronunciationDialogueSessionBloc(
      repository: repository,
      speechService: speech,
    ),
  );
  getIt.registerFactory<PronunciationPracticeBloc>(
    () => PronunciationPracticeBloc(
      exerciseRepository: const StubExerciseRepository(),
      recordingRepository: const StubRecordingRepository(),
      playbackRepository: const StubPlaybackRepository(),
      assessmentRepository: StubAssessmentRepository(
        Future<Result<AssessmentResult>>.value(
          Result<AssessmentResult>.success(
            _assessment(
              attemptId: 'attempt-1',
              targetText: 'Thank you for inviting me.',
              classification: PronunciationClassification.correct,
              score: 92,
            ),
          ),
        ),
      ),
      attemptRepository: const StubAttemptRepository(),
      dialogueRepository: repository,
      permissionRepository: const StubPermissionRepository(),
      clientIdStore: const StubClientIdStore(),
      idempotencyKeyFactory: () => 'idempotency-key',
      requestIdFactory: () => 'request-id',
    ),
  );
  getIt.registerSingleton<PronunciationAttemptAnalysisCoordinator>(
    analysisCoordinator ??
        const PronunciationAttemptAnalysisCoordinator(
          repository: StubAttemptRepository(),
          maxAttempts: 0,
        ),
  );
}

GoRouter _dialogueRouter() {
  return GoRouter(
    initialLocation: '/dialogues/dialogue-1',
    routes: <RouteBase>[
      GoRoute(
        path: '/dialogues/:dialogueId',
        builder: (_, state) => PronunciationDialogueDetailScreen(
          dialogueId: state.pathParameters['dialogueId']!,
        ),
      ),
      GoRoute(
        path:
            '/practice/pronunciation/dialogues/:dialogueId/turns/:turnId/practice',
        builder: (_, state) =>
            Scaffold(body: Text('Practice ${state.pathParameters['turnId']}')),
      ),
      GoRoute(
        path: '/practice/pronunciation/dialogues',
        builder: (_, _) => const Scaffold(body: Text('Dialogue list')),
      ),
      GoRoute(
        path: '/practice/pronunciation/attempts/:attemptId',
        builder: (_, state) => Scaffold(
          body: Text('Attempt ${state.pathParameters['attemptId']}'),
        ),
      ),
    ],
  );
}

AssessmentResult _assessment({
  required String attemptId,
  required String targetText,
  required PronunciationClassification? classification,
  required int? score,
  bool? scoreValid,
  PronunciationScoreStatus? scoreStatus,
  PronunciationAudioQuality? audioQuality,
  PronunciationDetailedFeedback? detailedFeedback,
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
    audioQuality: audioQuality,
    detailedFeedback: detailedFeedback,
  );
}

PronunciationAttemptDetail _completedAttemptDetail() {
  return PronunciationAttemptDetail(
    attemptId: 'attempt-a',
    targetText: 'Thank you for inviting me.',
    status: PronunciationAttemptStatus.completed,
    score: 92,
    classification: PronunciationClassification.correct,
    confidence: 0.88,
    model: const AssessmentModel(
      name: 'phoneme-acoustic-logistic-safety-champion-v1',
      version: '1',
      dataFreezeVersion: 'demo',
      scoreMappingVersion: 'demo',
    ),
    createdAt: DateTime.utc(2026, 7, 29),
    detailedFeedback: const PronunciationDetailedFeedback(
      available: true,
      phonemeAssessment: PronunciationPhonemeAssessment(available: true),
      words: <PronunciationWordFeedback>[
        PronunciationWordFeedback(
          index: 0,
          text: 'Thank',
          phonemes: <PronunciationPhonemeFeedback>[
            PronunciationPhonemeFeedback(index: 0, symbol: 'TH'),
          ],
        ),
      ],
    ),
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

const _completedDetail = PronunciationDialogueDetail(
  id: 'dialogue-1',
  slug: 'at-the-coffee-shop',
  title: 'At the coffee shop',
  description: 'Practice ordering coffee.',
  topic: 'DAILY_LIFE',
  difficulty: 'BEGINNER',
  estimatedMinutes: 5,
  completedTurnCount: 2,
  totalTurnCount: 2,
  progressPercent: 100,
  isCompleted: true,
  completionSummary: PronunciationDialogueCompletionSummary(
    isCompleted: true,
    completedTurnCount: 2,
    totalTurnCount: 2,
    averageBestScore: 84,
    strongestTurns: <PronunciationDialogueCompletionTurn>[
      PronunciationDialogueCompletionTurn(
        turnId: 'turn-1',
        orderIndex: 1,
        targetText: 'Good morning. Can I have a coffee?',
        bestScore: 92,
        bestClassification: 'CORRECT',
      ),
    ],
    needsPracticeTurns: <PronunciationDialogueCompletionTurn>[
      PronunciationDialogueCompletionTurn(
        turnId: 'turn-2',
        orderIndex: 2,
        targetText: 'Would you like anything else?',
        bestScore: 76,
        bestClassification: 'NEARLY_CORRECT',
      ),
    ],
  ),
  turns: <PronunciationDialogueTurn>[
    PronunciationDialogueTurn(
      id: 'turn-1',
      orderIndex: 1,
      speakerKey: 'A',
      speakerDisplayName: 'Customer',
      targetText: 'Good morning. Can I have a coffee?',
      attemptCount: 1,
      bestScore: 92,
      bestClassification: 'CORRECT',
      bestAttemptId: 'attempt-1',
      isCompleted: true,
      totalTurnCount: 2,
    ),
    PronunciationDialogueTurn(
      id: 'turn-2',
      orderIndex: 2,
      speakerKey: 'B',
      speakerDisplayName: 'Barista',
      targetText: 'Would you like anything else?',
      attemptCount: 1,
      bestScore: 76,
      bestClassification: 'NEARLY_CORRECT',
      bestAttemptId: 'attempt-2',
      isCompleted: true,
      totalTurnCount: 2,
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

final class _ControllableSpeechService implements DialoguePartnerSpeechService {
  Completer<void>? _activeSpeech;

  @override
  bool get supportsSpeech => true;

  @override
  Future<void> speak({required String text, required String locale}) {
    final completer = Completer<void>();
    _activeSpeech = completer;
    return completer.future;
  }

  void complete() {
    final completer = _activeSpeech;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  @override
  Future<void> stop() async {
    complete();
  }
}

final class _ControlledAttemptRepository
    implements PronunciationAttemptRepository {
  final Completer<void> requestStarted = Completer<void>();
  final Completer<Result<PronunciationAttemptDetail>> _response =
      Completer<Result<PronunciationAttemptDetail>>();

  @override
  Future<Result<PronunciationAttemptDetail>> getAttempt(String attemptId) {
    if (!requestStarted.isCompleted) {
      requestStarted.complete();
    }
    return _response.future;
  }

  void complete(PronunciationAttemptDetail detail) {
    _response.complete(Result<PronunciationAttemptDetail>.success(detail));
  }

  @override
  Future<Result<PronunciationAttemptPage>> listAttempts(
    PronunciationAttemptQuery query,
  ) {
    throw UnimplementedError();
  }
}

final class _CountingAttemptRepository
    implements PronunciationAttemptRepository {
  int requestCount = 0;

  @override
  Future<Result<PronunciationAttemptDetail>> getAttempt(
    String attemptId,
  ) async {
    requestCount++;
    return Result<PronunciationAttemptDetail>.success(
      PronunciationAttemptDetail(
        attemptId: attemptId,
        targetText: 'Thank you for inviting me.',
        status: PronunciationAttemptStatus.processing,
        createdAt: DateTime.utc(2026, 7, 29),
      ),
    );
  }

  @override
  Future<Result<PronunciationAttemptPage>> listAttempts(
    PronunciationAttemptQuery query,
  ) {
    throw UnimplementedError();
  }
}
