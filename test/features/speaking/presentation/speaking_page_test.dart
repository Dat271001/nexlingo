import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/speaking/data/dto/speaking_dtos.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_feedback.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_journal.dart';
import 'package:nexlingo/features/speaking/domain/repositories/translation_service.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_page.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_report_page.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_chat_primitives.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_voice_composer.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../speaking_fakes.dart';
import 'speaking_audio_recorder_test.dart' show TestSpeakingPlayer;

class _Recorder extends Fake implements AudioRecordingRepository {
  final durations = StreamController<Duration>.broadcast(sync: true);
  final levels = StreamController<double>.broadcast(sync: true);
  int starts = 0;
  int cancels = 0;
  Completer<Result<void>>? cancellation;
  @override
  Stream<Duration> get recordingDuration => durations.stream;
  @override
  Stream<double> get amplitude => levels.stream;
  @override
  Future<Result<void>> startRecording() async {
    starts++;
    return const Result.success(null);
  }

  @override
  Future<Result<RecordedAudio>> stopRecording() async => Result.success(
    RecordedAudio(
      filePath: 'fixture.wav',
      duration: const Duration(seconds: 3),
      format: AudioFormat.standard(),
    ),
  );
  @override
  Future<Result<void>> cancelRecording() async {
    cancels++;
    return cancellation == null
        ? const Result.success(null)
        : await cancellation!.future;
  }

  @override
  Future<Result<void>> deleteRecording(String path) async =>
      const Result.success(null);
}

class _Permission extends Fake implements PermissionRepository {
  @override
  Future<Result<MicrophonePermissionStatus>>
  requestMicrophonePermission() async =>
      const Result.success(MicrophonePermissionStatus.granted);
}

class _SlowPlayer extends TestSpeakingPlayer {
  Completer<Result<void>>? stopping;
  @override
  Future<Result<void>> stop() async {
    stops++;
    return stopping == null
        ? const Result.success(null)
        : await stopping!.future;
  }
}

class _TwoScenarios extends SpeakingFakeRepository {
  @override
  Future<Result<SpeakingScenarioPage>> scenarios({int page = 0}) async =>
      const Result.success(
        SpeakingScenarioPage(
          items: [
            SpeakingScenario(id: 1, titleEn: 'Hotel check-in', cefrLevel: 'A2'),
            SpeakingScenario(id: 2, titleEn: 'Coffee shop', cefrLevel: 'A1'),
          ],
          page: 0,
          totalPages: 1,
        ),
      );
}

class _Translation extends Fake implements TranslationService {
  final requests = <String>[];
  @override
  Future<Result<String>> translateEnglishToVietnamese(String text) async {
    requests.add(text);
    return const Result.success('Xin chao');
  }

  @override
  Future<void> close() async {}
}

class _PagedScenarios extends SpeakingFakeRepository {
  final pages = <int>[];
  @override
  Future<Result<SpeakingScenarioPage>> scenarios({int page = 0}) async {
    pages.add(page);
    return Result.success(
      SpeakingScenarioPage(
        items: [SpeakingScenario(id: page + 1, titleEn: 'Scenario $page')],
        page: page,
        totalPages: 2,
      ),
    );
  }
}

void main() {
  testWidgets('Today Plan opens exact scenario from later page once', (
    tester,
  ) async {
    final repo = _PagedScenarios();
    await tester.pumpWidget(
      MaterialApp(
        theme: _testTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SpeakingPage(
          repository: repo,
          journal: SpeakingFakeJournal(),
          recorder: _Recorder(),
          player: TestSpeakingPlayer(),
          permissions: _Permission(),
          initialScenarioId: 2,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.pages, [0, 1]);
    expect(repo.starts.map((request) => request.$1), [2]);
    expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  for (final greetingReady in [false, true]) {
    testWidgets(
      'End before learner message returns to scenarios, greeting=$greetingReady',
      (tester) async {
        final repo = _TwoScenarios();
        final journal = SpeakingFakeJournal();
        final player = TestSpeakingPlayer();
        final recorder = _Recorder();
        await tester.pumpWidget(
          MaterialApp(
            theme: _testTheme(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SpeakingPage(
              repository: repo,
              journal: journal,
              recorder: recorder,
              player: player,
              permissions: _Permission(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('speakingScenario-1')));
        await tester.pumpAndSettle();
        if (greetingReady) {
          repo.send(SpeakingTurnEvent(testTurn(), textFinal: true));
          await tester.pumpAndSettle();
        }
        final reportsBefore = repo.reportIds.length;
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        repo.endPending = Completer();
        await tester.tap(find.byKey(const Key('speakingConfirmEnd')));
        await tester.pumpAndSettle();
        expect(repo.ends, [42]);
        expect(find.byKey(const Key('speakingReportSkeleton')), findsNothing);
        expect(
          find.byKey(const Key('speakingEvaluationPending')),
          findsNothing,
        );
        expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
        repo.endPending!.complete(
          Result.success(
            repo.snapshot.replace(status: SpeakingSessionStatus.evaluating),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingTimeline')), findsNothing);
        expect(find.byKey(const Key('speakingScenario-1')), findsOneWidget);
        expect(find.byKey(const Key('speakingScenario-2')), findsOneWidget);
        expect(find.byKey(const Key('speakingResume')), findsNothing);
        expect(
          find.byKey(const Key('speakingEvaluationPending')),
          findsNothing,
        );
        expect(repo.reportIds, hasLength(reportsBefore));
        expect(journal.entry, isNull);
        await tester.tap(
          find.byKey(Key('speakingScenario-${greetingReady ? 1 : 2}')),
        );
        await tester.pumpAndSettle();
        expect(repo.starts, hasLength(2));
        expect(repo.starts.last.$1, greetingReady ? 1 : 2);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await repo.dispose();
          await player.states.close();
          await recorder.durations.close();
          await recorder.levels.close();
        });
      },
    );
  }

  for (final hasActiveSession in [false, true]) {
    testWidgets(
      'active lookup stays silent until resolved (active: $hasActiveSession)',
      (tester) async {
        final repo = SpeakingFakeRepository()..activePending = Completer();
        final player = TestSpeakingPlayer();
        final recorder = _Recorder();
        await tester.pumpWidget(
          MaterialApp(
            theme: _testTheme(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SpeakingPage(
              repository: repo,
              journal: SpeakingFakeJournal(),
              recorder: recorder,
              player: player,
              permissions: _Permission(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(repo.activeCalls, 1);
        expect(find.byKey(const Key('speakingScenario-1')), findsOneWidget);
        expect(find.byType(NexLingoSkeleton), findsNothing);
        expect(find.byKey(const Key('speakingResume')), findsNothing);

        repo.activePending!.complete(
          Result.success(
            hasActiveSession
                ? [
                    testSession([testTurn()]),
                  ]
                : [],
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('speakingResume')),
          hasActiveSession ? findsOneWidget : findsNothing,
        );
        expect(find.byType(NexLingoSkeleton), findsNothing);
        expect(repo.starts, isEmpty);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await repo.dispose();
          await player.states.close();
          await recorder.durations.close();
          await recorder.levels.close();
        });
      },
    );
  }
  testWidgets(
    'active EVALUATING session opens a visible report with pull refresh',
    (tester) async {
      final repo = SpeakingFakeRepository();
      repo.snapshot = SpeakingReportDto.fromJson({
        'sessionId': 3,
        'status': 'EVALUATING',
        'hintUsedCount': 5,
        'taskCompletionScore': null,
        'fluencyScore': null,
        'intonationScore': null,
        'xpEarned': null,
        'evaluation': null,
        'turns': <Object>[],
      }).toDomain();
      repo.activeCandidates = [
        SpeakingStartDto.fromJson({
          'id': 3,
          'scenarioId': 4,
          'greetingTurnId': null,
          'status': 'EVALUATING',
          'turns': <Object>[],
        }).toDomain(),
      ];
      final player = TestSpeakingPlayer();
      final recorder = _Recorder();
      final router = GoRouter(
        initialLocation: AppRoutes.speaking,
        routes: [
          GoRoute(
            path: AppRoutes.speaking,
            builder: (_, _) => SpeakingPage(
              repository: repo,
              journal: SpeakingFakeJournal(),
              recorder: recorder,
              player: player,
              permissions: _Permission(),
            ),
            routes: [
              GoRoute(
                path: 'reports/:id',
                builder: (_, state) => SpeakingReportPage(
                  repository: repo,
                  sessionId: int.parse(state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: _testTheme(),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();
      repo.reportPending = Completer();
      await tester.tap(find.byKey(const Key('speakingOpenReport-3')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final l = AppLocalizations.of(
        tester.element(find.byType(SpeakingReportPage)),
      );
      expect(find.byKey(const Key('speakingReportSkeleton')), findsOneWidget);
      expect(find.byKey(const Key('speakingTimeline')), findsNothing);
      expect(find.text(l.speakingReport), findsOneWidget);
      expect(find.text(l.speakingCheckStatus), findsNothing);
      expect(repo.order.where((op) => op == 'report'), hasLength(1));
      repo.reportPending!.complete(Result.success(repo.snapshot));
      await tester.pumpAndSettle();
      repo.reportPending = null;
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.byKey(const Key('speakingFluencyScore')), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      expect(repo.order.where((op) => op == 'report'), hasLength(1));
      // Only a completed backend evaluation replaces the pending view.
      repo.snapshot = SpeakingReportDto.fromJson({
        'sessionId': 3,
        'status': 'COMPLETED',
        'fluencyScore': 72,
        'taskCompletionScore': 80,
        'turns': <Object>[],
        'evaluation': {
          'general_feedback': {'overall_feedback': 'Clear speech.'},
        },
      }).toDomain();
      repo.reportPending = Completer();
      await tester.drag(
        find.byKey(const Key('speakingEvaluationPending')),
        const Offset(0, 500),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(repo.order.where((op) => op == 'report'), hasLength(2));
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      repo.reportPending!.complete(Result.success(repo.snapshot));
      await tester.pumpAndSettle();
      repo.reportPending = null;
      expect(find.text('80/100'), findsOneWidget);
      expect(find.text('72'), findsOneWidget);
      expect(find.text('Clear speech.'), findsOneWidget);
      expect(find.text(l.speakingDone), findsNothing);
      expect(repo.order.where((op) => op == 'report'), hasLength(2));
      expect(repo.ends, isEmpty);
      for (final systemBack in [false, true]) {
        if (systemBack) {
          await tester.tap(find.byKey(const Key('speakingOpenReport-3')));
          await tester.pumpAndSettle();
          await tester.binding.handlePopRoute();
        } else {
          await tester.tap(find.byType(BackButton));
        }
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingReportContent')), findsNothing);
        expect(find.byKey(const Key('speakingKeepPracticing')), findsNothing);
        expect(find.byKey(const Key('speakingConfirmLeave')), findsNothing);
        expect(find.byKey(const Key('speakingConfirmEnd')), findsNothing);
        expect(find.byKey(const Key('speakingOpenReport-3')), findsOneWidget);
        expect(repo.ends, isEmpty);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await repo.dispose();
        await player.states.close();
        await recorder.durations.close();
        await recorder.levels.close();
      });
    },
  );

  for (final (width, scale) in [(390.0, 1.0), (320.0, 1.6)]) {
    testWidgets(
      'Messenger actions, autoplay and hint message at $width/$scale',
      (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = SpeakingFakeRepository();
        final student = testTurn(
          id: 102,
          index: 2,
          speaker: 'STUDENT',
          text: 'I would like a room, please.',
        );
        final answer = testTurn(
          id: 103,
          index: 3,
          status: 'PENDING',
          audio: 'PENDING',
          text: 'Of course. How many nights would you like to stay?',
        );
        repo.snapshot = testSession([
          testTurn(text: 'Welcome! How can I help you?'),
          student,
          answer,
        ]);
        repo.activeCandidates = [repo.snapshot];
        final player = TestSpeakingPlayer();
        final recorder = _Recorder();
        final translation = _Translation();
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: _testTheme(),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: true,
                ),
                child: child!,
              ),
              home: SpeakingPage(
                repository: repo,
                journal: SpeakingFakeJournal(),
                recorder: recorder,
                player: player,
                permissions: _Permission(),
                createTranslationService: () => translation,
                studentName: 'Test Learner',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('speakingResume')));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 1));
        repo.send(SpeakingTurnEvent(answer, textFinal: true));
        await tester.pumpAndSettle();
        expect(repo.prepared, isEmpty);
        expect(find.byKey(const Key('speakingAudio-102')), findsNothing);
        expect(find.byKey(const Key('speakingAudio-103')), findsNothing);
        repo.send(const SpeakingAudioEvent(103, '/audio/103'));
        await tester.pumpAndSettle();
        expect(repo.prepared, [103]);
        expect(player.played, hasLength(1));
        repo.send(const SpeakingAudioEvent(103, '/audio/103'));
        await tester.pumpAndSettle();
        expect(repo.prepared, [103]);

        final text = find.byKey(const Key('speakingText-103'));
        final session = tester.element(text).read<SpeakingSessionCubit>();
        repo.snapshot = repo.snapshot.replace(
          turns: [
            repo.snapshot.turns.first,
            student,
            testTurn(id: 103, index: 3, text: answer.transcriptText),
          ],
        );
        await session.reconcile();
        await tester.pumpAndSettle();
        final bubble = find
            .ancestor(of: text, matching: find.byType(Material))
            .first;
        final translate = find.byKey(const Key('speakingTranslate-103'));
        final audio = find.byKey(const Key('speakingAudio-103'));
        await tester.ensureVisible(translate);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(translate).left,
          greaterThan(tester.getRect(bubble).right),
        );
        expect(
          (tester.widget<Text>(text).textSpan! as TextSpan).children!.first,
          isA<WidgetSpan>(),
        );
        expect(
          tester.getRect(audio).top,
          lessThan(tester.getRect(text).top + 8),
        );
        await tester.tap(translate);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('speakingTranslation-103')),
          findsOneWidget,
        );
        expect(translation.requests, [answer.transcriptText]);
        expect(repo.prepared, [103]);
        await _capture(tester, key, '${width.toInt()}-$scale-messenger');
        await tester.ensureVisible(translate);
        await tester.pumpAndSettle();
        await tester.tap(translate);
        await tester.pumpAndSettle();

        final hints = find.byKey(const Key('speakingHints'));
        final hintMessage = find.byKey(const Key('speakingHintMessage'));
        final composer = find.byType(SpeakingVoiceComposer);
        final composerRect = tester.getRect(composer);
        final originalTurns = session.state.session!.turns;
        repo.hintsPending = Completer();
        await tester.tap(hints);
        await tester.pumpAndSettle();
        expect(hintMessage, findsOneWidget);
        expect(
          tester.widget<SpeakingMessageShell>(hintMessage).student,
          isTrue,
        );
        expect(
          (tester.widget<SpeakingMessageShell>(hintMessage).avatar
                  as SpeakingAvatar)
              .ai,
          isFalse,
        );
        expect(repo.hintRequests, hasLength(1));
        expect(tester.getRect(composer), composerRect);
        // Tapping again also hides a pending hint without a second request.
        await tester.tap(hints);
        await tester.pumpAndSettle();
        expect(hintMessage, findsNothing);
        repo.hintsPending!.complete(
          const Result.success(['Two nights, please.']),
        );
        await tester.pumpAndSettle();
        expect(hintMessage, findsNothing);
        await tester.tap(hints);
        await tester.pumpAndSettle();
        expect(find.text('Two nights, please.'), findsOneWidget);
        expect(
          find.descendant(of: composer, matching: hintMessage),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('speakingTimeline')),
            matching: hintMessage,
          ),
          findsOneWidget,
        );
        expect(tester.getRect(composer), composerRect);
        expect(repo.hintRequests, hasLength(1));
        await _capture(tester, key, '${width.toInt()}-$scale-messenger-hints');
        expect(session.state.session!.turns, orderedEquals(originalTurns));
        expect(session.state.localMessage, isNull);
        expect(repo.texts, isEmpty);
        expect(repo.uploads, isEmpty);
        await tester.tap(hints);
        await tester.pumpAndSettle();
        expect(hintMessage, findsNothing);
        await tester.tap(hints);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('speakingMic')));
        await tester.pumpAndSettle();
        expect(hintMessage, findsNothing);
        expect(hints, findsNothing);
        expect(
          tester.widget<SpeakingVoiceComposer>(composer).hintsVisible,
          isFalse,
        );
        final l10n = AppLocalizations.of(tester.element(composer));
        await tester.tap(find.byTooltip(l10n.speakingCancel));
        await tester.pumpAndSettle();
        expect(tester.widget<IconButton>(hints).isSelected, isFalse);
        expect(hintMessage, findsNothing);
        expect(session.state.session!.turns, orderedEquals(originalTurns));
        expect(repo.texts, isEmpty);
        expect(repo.uploads, isEmpty);
        expect(repo.prepared, [103]);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(() async {
          await repo.dispose();
          await player.states.close();
          await recorder.durations.close();
          await recorder.levels.close();
        });
      },
    );
  }
  for (final action in ['cancel', 'resume', 'switch', 'card', 'empty']) {
    testWidgets('different scenario gives immediate sheet: $action', (
      tester,
    ) async {
      tester.view.physicalSize = Size(action == 'empty' ? 320 : 390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = _TwoScenarios();
      if (action == 'switch') {
        repo.snapshot = testSession([
          testTurn(),
          testTurn(id: 12, index: 2, speaker: 'STUDENT'),
          testTurn(id: 13, index: 3),
        ]);
      }
      repo.activeCandidates = [repo.snapshot];
      final journal = SpeakingFakeJournal();
      if (action == 'resume' || action == 'card') {
        journal.entry = const SpeakingJournalEntry(
          scenarioId: 2,
          startKey: 'uncertain-start',
        );
        repo.recoverResult = const Result.success(
          SpeakingSession(
            id: 99,
            scenarioId: 2,
            status: SpeakingSessionStatus.ongoing,
            turns: [],
          ),
        );
        repo.reportResults[99] = repo.recoverResult!;
      }
      final player = TestSpeakingPlayer();
      final recorder = _Recorder();
      final translation = _Translation();
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            theme: _testTheme(),
            locale: const Locale('vi'),
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: TextScaler.linear(action == 'empty' ? 1.6 : 1),
              ),
              child: child!,
            ),
            home: SpeakingPage(
              repository: repo,
              journal: journal,
              recorder: recorder,
              player: player,
              permissions: _Permission(),
              createTranslationService: () => translation,
              studentName: 'Test Learner',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingResume')), findsOneWidget);
      if (action != 'switch') {
        expect(find.text('Chưa có lượt trả lời'), findsOneWidget);
        expect(find.text('0 lượt'), findsNothing);
      } else {
        expect(find.text('1 lượt trả lời'), findsOneWidget);
      }
      if (action != 'card') {
        await tester.tap(find.byKey(const Key('speakingScenario-2')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingConflictResume')), findsOneWidget);
      }
      expect(repo.starts, isEmpty);
      expect(repo.ends, isEmpty);
      await _capture(tester, key, 'conflict-$action');
      if (action == 'cancel' || action == 'empty') {
        expect(
          tester
              .widget<OutlinedButton>(
                find.byKey(const Key('speakingEndAndStart')),
              )
              .onPressed,
          isNotNull,
        );
        await tester.ensureVisible(
          find.byKey(const Key('speakingConflictCancel')),
        );
        await tester.tap(find.byKey(const Key('speakingConflictCancel')));
        await tester.pumpAndSettle();
        expect(repo.order, isEmpty);
        expect(journal.writes, isEmpty);
      } else if (action == 'resume' || action == 'card') {
        final resumeKey = action == 'card'
            ? 'speakingResume'
            : 'speakingConflictResume';
        final duplicateTap = tester
            .widget<FilledButton>(find.byKey(Key(resumeKey)))
            .onPressed!;
        await tester.tap(find.byKey(Key(resumeKey)));
        // A queued tap cannot pop the underlying page or start another read.
        duplicateTap();
        await tester.pumpAndSettle();
        expect(repo.starts, isEmpty);
        expect(repo.ends, isEmpty);
        expect(repo.recoverKeys, ['uncertain-start']);
        expect(repo.reportIds.where((id) => id == 42), [42]);
        expect(repo.reportIds.last, 42);
        expect(journal.entry!.sessionId, 42);
        expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        final mic = tester.getCenter(find.byKey(const Key('speakingMic')));
        final controls = tester.getCenter(
          find.byKey(const Key('speakingVoiceControls')),
        );
        expect(mic.dx, closeTo(controls.dx, 1));
        expect(translation.requests, isEmpty);
        await tester.tap(find.byKey(const Key('speakingTranslate-10')));
        await tester.pumpAndSettle();
        expect(find.text('Xin chao'), findsOneWidget);
        expect(translation.requests, ['Hello']);
        await tester.tap(find.byKey(const Key('speakingTranslate-10')));
        await tester.pumpAndSettle();
        expect(find.text('Xin chao'), findsNothing);
        expect(translation.requests, hasLength(1));
        await tester.tap(find.byKey(const Key('speakingMic')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingHints')), findsNothing);
        expect(find.byKey(const Key('speakingWaveform')), findsOneWidget);
      } else {
        repo.endPending = Completer();
        await tester.tap(find.byKey(const Key('speakingEndAndStart')));
        await tester.pump();
        expect(repo.starts, isEmpty);
        expect(
          tester
              .widget<OutlinedButton>(
                find.byKey(const Key('speakingEndAndStart')),
              )
              .onPressed,
          isNull,
        );
        await tester.tap(find.byKey(const Key('speakingEndAndStart')));
        await tester.pump();
        expect(repo.ends, [42]);
        repo.endPending!.complete(
          Result.success(
            repo.snapshot.replace(status: SpeakingSessionStatus.evaluating),
          ),
        );
        await tester.pumpAndSettle();
        expect(repo.starts.single.$1, 2);
        expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await repo.dispose();
        await player.states.close();
        await recorder.durations.close();
        await recorder.levels.close();
      });
    });
  }
  for (final phase in ['idle', 'waiting', 'uploading', 'recording']) {
    testWidgets(
      'Back returns from $phase to the correct level without waiting',
      (tester) async {
        final repo = SpeakingFakeRepository();
        final player = _SlowPlayer();
        final recorder = _Recorder();
        final journal = SpeakingFakeJournal();
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(body: Text('Caller')),
            ),
            GoRoute(
              path: '/speaking',
              builder: (_, _) => SpeakingPage(
                repository: repo,
                journal: journal,
                recorder: recorder,
                player: player,
                permissions: _Permission(),
              ),
            ),
          ],
        );
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
          ),
        );
        unawaited(router.push<void>('/speaking'));
        await tester.pumpAndSettle();
        final session = tester
            .element(find.byType(BackButton))
            .read<SpeakingSessionCubit>();
        if (phase != 'idle') {
          await session.start(1);
          await tester.pumpAndSettle();
        }
        if (phase == 'uploading' || phase == 'recording') {
          await session.reconcile();
          await tester.pumpAndSettle();
          expect(session.state.canRecord, true);
        }
        if (phase == 'uploading') {
          repo.uploadPending = Completer();
          unawaited(
            session.submitRecording(
              'recording.wav',
              duration: const Duration(seconds: 3),
            ),
          );
          await tester.pumpAndSettle();
          expect(repo.uploads, hasLength(1));
        } else if (phase == 'recording') {
          await tester.tap(find.byKey(const Key('speakingMic')));
          await tester.pumpAndSettle();
          expect(recorder.starts, 1);
        }
        repo.streamCancellation = Completer();
        player.stopping = Completer();
        recorder.cancellation = Completer();
        if (phase == 'waiting' || phase == 'recording') {
          await tester.binding.handlePopRoute();
        } else {
          await tester.tap(find.byType(BackButton));
        }
        await tester.pumpAndSettle();
        if (phase != 'idle') {
          expect(find.byKey(const Key('speakingMenu')), findsNothing);
          expect(
            find.byKey(const Key('speakingKeepPracticing')),
            findsOneWidget,
          );
          expect(
            tester
                .widget<TextButton>(find.byKey(const Key('speakingConfirmEnd')))
                .onPressed,
            phase == 'waiting' ? isNotNull : isNull,
          );
          expect(find.byKey(const Key('speakingConfirmLeave')), findsOneWidget);
          await tester.tap(find.byKey(const Key('speakingConfirmLeave')));
          await tester.pump();
          // Only the ordinary Material transition, not any teardown future.
          await tester.pumpAndSettle();
          expect(find.byType(SpeakingPage), findsOneWidget);
          expect(find.text('Caller'), findsNothing);
          expect(find.byKey(const Key('speakingTimeline')), findsNothing);
          expect(find.byKey(const Key('speakingResume')), findsOneWidget);
          expect(journal.entry?.sessionId, 42);
          expect(session.isClosed, true);
        }
        expect(repo.ends, isEmpty);
        expect(player.stopping!.isCompleted, false);
        expect(session.isClosed, true);
        if (phase == 'recording') expect(recorder.cancels, 1);
        final last = session.state;
        if (repo.streams.isNotEmpty) repo.send(SpeakingTurnEvent(testTurn()));
        repo.uploadPending?.complete(
          const Result.success(
            SpeakingInputAccepted(
              turnId: 102,
              status: SpeakingTurnStatus.pending,
              transcript: '',
            ),
          ),
        );
        player.stopping!.complete(const Result.success(null));
        recorder.cancellation!.complete(const Result.success(null));
        repo.streamCancellation!.complete();
        recorder.durations.add(const Duration(seconds: 9));
        await session.close();
        await tester.pumpAndSettle();
        expect(identical(session.state, last), true);
        if (phase != 'idle') {
          expect(find.byKey(const Key('speakingTimeline')), findsNothing);
          expect(find.byKey(const Key('speakingResume')), findsOneWidget);
          // Late results cannot reopen chat; picker Back returns to the caller.
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('speakingConfirmLeave')), findsNothing);
        }
        expect(find.text('Caller'), findsOneWidget);
        expect(find.byType(SpeakingPage), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        router.dispose();
        await tester.runAsync(() async {
          await repo.dispose();
          await player.states.close();
          await recorder.durations.close();
          await recorder.levels.close();
        });
      },
    );
  }
  setUpAll(() async {
    if (!const bool.fromEnvironment('SPEAKING_CAPTURE')) return;
    final config =
        jsonDecode(File('.dart_tool/package_config.json').readAsStringSync())
            as Map<String, dynamic>;
    final packages = (config['packages'] as List).cast<Map<String, dynamic>>();
    final root = Uri.parse(
      packages.firstWhere((p) => p['name'] == 'flutter')['rootUri'] as String,
    );
    final fonts = root
        .replace(path: '${root.path}/')
        .resolve('../../bin/cache/artifacts/material_fonts/');
    final roboto = FontLoader('Roboto');
    for (final name in [
      'roboto-regular.ttf',
      'roboto-medium.ttf',
      'roboto-bold.ttf',
    ]) {
      roboto.addFont(
        File.fromUri(
          fonts.resolve(name),
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await roboto.load();
    await (FontLoader('MaterialIcons')..addFont(
          File.fromUri(
            fonts.resolve('materialicons-regular.otf'),
          ).readAsBytes().then(ByteData.sublistView),
        ))
        .load();
  });
  for (final (width, scale) in [(390.0, 1.0), (320.0, 1.6)]) {
    testWidgets('Resume loading stays inside button at $width/$scale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = SpeakingFakeRepository();
      repo.activeCandidates = [repo.snapshot];
      final journal = SpeakingFakeJournal()
        ..entry = const SpeakingJournalEntry(
          scenarioId: 1,
          startKey: 'existing-session-key',
          sessionId: 42,
          greetingTurnId: 10,
        );
      final player = TestSpeakingPlayer();
      final recorder = _Recorder();
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: _testTheme(),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(scale),
                disableAnimations: true,
              ),
              child: child!,
            ),
            home: SpeakingPage(
              repository: repo,
              journal: journal,
              recorder: recorder,
              player: player,
              permissions: _Permission(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(SpeakingPage)),
      );
      final resume = find.byKey(const Key('speakingResume'));
      final originalRect = tester.getRect(resume);
      repo.reportPending = Completer();
      await tester.tap(resume);
      await tester.pump();
      await tester.pump();
      expect(tester.getRect(resume), originalRect);
      expect(tester.widget<FilledButton>(resume).onPressed, isNull);
      expect(
        find.descendant(
          of: resume,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(l10n.speakingStarting), findsNothing);
      await tester.tap(resume);
      await tester.pump();
      expect(repo.order.where((e) => e == 'report'), hasLength(1));
      // Finish the button's Material state transition; the spinner keeps ticking.
      await tester.pump(kThemeChangeDuration);
      await _capture(tester, key, '${width.toInt()}-$scale-resume-loading');
      repo.reportPending!.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(resume).onPressed, isNotNull);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(const Key('speakingTimeline')), findsNothing);
      repo.reportPending = Completer();
      await tester.tap(resume);
      await tester.pump();
      repo.reportPending!.complete(Result.success(repo.snapshot));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
      expect(repo.starts, isEmpty);
      expect(repo.order.where((e) => e == 'report'), hasLength(2));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('speakingKeepPracticing')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('speakingConfirmLeave')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('speakingConfirmLeave')));
      await tester.pumpAndSettle();
      expect(resume, findsOneWidget);
      expect(find.text(l10n.speakingTitle), findsOneWidget);
      expect(repo.ends, isEmpty);
      expect(journal.entry?.sessionId, 42);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(repo.order.where((e) => e == 'report'), hasLength(2));
      expect(resume, findsOneWidget);
      await _capture(tester, key, '${width.toInt()}-$scale-returned-picker');
      await tester.tap(resume);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
      expect(repo.order.where((e) => e == 'report'), hasLength(3));
      expect(repo.starts, isEmpty);
      await tester.tap(find.byKey(const Key('speakingMic')));
      await tester.pumpAndSettle();
      expect(recorder.starts, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await repo.dispose();
        await player.states.close();
        await recorder.durations.close();
        await recorder.levels.close();
      });
    });
  }
  for (final (width, height, scale) in [
    (320.0, 568.0, 1.0),
    (320.0, 568.0, 1.6),
    (360.0, 780.0, 1.0),
    (390.0, 844.0, 1.0),
    (430.0, 932.0, 1.0),
    (1024.0, 768.0, 1.0),
  ]) {
    testWidgets('Speaking first turn renders at $width/$scale without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = SpeakingFakeRepository();
      final journal = SpeakingFakeJournal();
      final player = _SlowPlayer();
      final recorder = _Recorder();
      final key = GlobalKey();
      final focus = LearningFocusController();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: _testTheme(),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(scale),
                disableAnimations: true,
              ),
              child: child!,
            ),
            home: LearningFocusScope(
              controller: focus,
              child: SpeakingPage(
                repository: repo,
                journal: journal,
                recorder: recorder,
                player: player,
                permissions: _Permission(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(focus.focused, isFalse);
      await _capture(tester, key, '${width.toInt()}-$scale-setup');
      await tester.tap(find.byKey(const Key('speakingScenario-1')));
      await tester.pumpAndSettle();
      expect(focus.focused, isTrue);
      final greeting = testTurn(
        text:
            'Welcome to the hotel. How can I help you with your reservation today?',
      );
      final session = tester
          .element(find.byKey(const Key('speakingMic')))
          .read<SpeakingSessionCubit>();
      repo.snapshot = testSession([
        testTurn(status: 'FAILED', text: greeting.transcriptText),
      ]);
      await session.reconcile();
      await tester.pumpAndSettle();
      final retryButton = find.byKey(const Key('speakingRetryProcessing'));
      await tester.ensureVisible(retryButton);
      await tester.pumpAndSettle();
      expect(retryButton.hitTestable(), findsOneWidget);
      expect(session.canRetryGreeting, true);
      expect(session.state.canRecord, false);
      await _capture(tester, key, '${width.toInt()}-$scale-greeting-failed');
      repo.retryPending = Completer();
      repo.reportPending = Completer();
      await tester.tap(retryButton);
      await tester.pumpAndSettle();
      expect(session.state.phase, SpeakingPhase.retrying);
      expect(find.byType(NexLingoMascot), findsNothing);
      expect(tester.widget<TextButton>(retryButton).onPressed, isNull);
      await tester.tap(retryButton);
      tester.element(find.byType(SpeakingPage)).markNeedsBuild();
      await tester.pump();
      expect(repo.processingRetries, [(42, 10)]);
      expect(repo.starts, hasLength(1));
      expect(repo.uploads, isEmpty);
      expect(recorder.starts, 0);
      expect(session.state.canRecord, false);
      expect(find.text(greeting.transcriptText), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '${width.toInt()}-$scale-greeting-retrying');
      repo.retryPending!.complete(const Result.success(null));
      await tester.pumpAndSettle();
      expect(session.state.phase, SpeakingPhase.recovering);
      expect(session.state.canRecord, false);
      repo.snapshot = testSession([greeting]);
      await tester.runAsync(() async {
        repo.reportPending!.complete(Result.success(repo.snapshot));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      repo.reportPending = null;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(repo.starts, hasLength(1));
      expect(repo.processingRetries, [(42, 10)]);
      expect(
        session.state.canRecord,
        isTrue,
        reason: '${session.state.phase}: ${repo.order}',
      );
      await _capture(tester, key, '${width.toInt()}-$scale-greeting');
      await tester.ensureVisible(find.byKey(const Key('speakingMic')));
      await tester.tap(find.byKey(const Key('speakingMic')));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        recorder.durations.add(const Duration(seconds: 3));
        recorder.levels.add(.6);
      });
      await tester.pump();
      expect(find.text('0:03'), findsOneWidget);
      expect(recorder.starts, 1);
      expect(find.byType(NexLingoMascot), findsNothing);
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '${width.toInt()}-$scale-recording');
      await tester.ensureVisible(find.byKey(const Key('speakingMic')));
      await tester.tap(find.byKey(const Key('speakingMic')));
      await tester.pumpAndSettle();
      expect(repo.uploads, hasLength(1));
      final student = testTurn(
        id: 102,
        index: 2,
        speaker: 'STUDENT',
        text: 'I would like a room for two nights.',
      );
      final answer = testTurn(
        id: 505,
        index: 3,
        status: 'PENDING',
        text: List.filled(
          8,
          'Certainly. We have a quiet room available for your stay.',
        ).join(' '),
      );
      repo.send(SpeakingTurnEvent(student));
      repo.send(SpeakingTurnEvent(answer, textFinal: true));
      await tester.pumpAndSettle();
      expect(find.byType(NexLingoMascot), findsNothing);
      expect(find.text(answer.transcriptText), findsOneWidget);
      expect(find.byKey(const Key('speakingTyping')), findsNothing);
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '${width.toInt()}-$scale-streaming');
      repo.snapshot = testSession([
        greeting,
        student,
        testTurn(
          id: 505,
          index: 3,
          text: answer.transcriptText,
          audio: 'FAILED',
        ),
      ]);
      await session.reconcile();
      await tester.pumpAndSettle();
      expect(find.text(answer.transcriptText), findsOneWidget);
      expect(session.state.canRecord, true);
      expect(session.state.failure, isNull);
      final audioUnavailable = AppLocalizations.of(
        tester.element(find.byType(SpeakingPage)),
      ).speakingAudioUnavailable;
      expect(find.text(audioUnavailable), findsOneWidget);
      await _capture(tester, key, '${width.toInt()}-$scale-audio-failed');
      for (final text in ['', 'The final AI text is still available.']) {
        repo.snapshot = testSession([
          greeting,
          student,
          testTurn(id: 505, index: 3, status: 'FAILED', text: text),
        ]);
        await session.reconcile();
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(SpeakingPage)),
        );
        await tester.scrollUntilVisible(
          find.text(l10n.speakingTurnFailed),
          150,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        expect(find.text(l10n.speakingWaiting), findsNothing);
        expect(find.text(l10n.speakingAudioPending), findsNothing);
        expect(find.text(l10n.speakingTurnFailed), findsOneWidget);
        if (text.isNotEmpty) expect(find.text(text), findsOneWidget);
        final check = find.text(l10n.speakingCheckStatus).last;
        await tester.ensureVisible(check);
        await tester.tap(check);
        await tester.pumpAndSettle();
        expect(repo.starts, hasLength(1));
        expect(repo.uploads, hasLength(1));
        expect(session.state.canRecord, false);
        expect(tester.takeException(), isNull);
        await _capture(
          tester,
          key,
          '${width.toInt()}-$scale-failed-${text.isEmpty ? 'empty' : 'text'}',
        );
      }
      repo.snapshot = testSession([
        greeting,
        testTurn(
          id: 102,
          index: 2,
          speaker: 'STUDENT',
          status: 'FAILED',
          text: '',
          errorCode: 'SPEAKING_AUDIO_NO_SPEECH',
          audioAnalysisStatus: 'NO_SPEECH',
        ),
        testTurn(id: 505, index: 3, status: 'PENDING', text: ''),
      ]);
      await session.reconcile();
      await tester.pumpAndSettle();
      expect(find.byType(SpeakingTypingDots), findsNothing);
      expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
      expect(session.state.canRecord, false);
      await _capture(tester, key, '${width.toInt()}-$scale-no-speech');
      repo.snapshot = testSession([
        greeting,
        student,
        testTurn(id: 505, index: 3),
        for (var i = 0; i < 18; i++)
          testTurn(
            id: 800 + i,
            index: 4 + i,
            speaker: i.isEven ? 'STUDENT' : 'AI',
            text: List.filled(
              i % 3 + 1,
              'A longer conversation response with several details about the reservation.',
            ).join(' '),
          ),
      ]);
      await session.reconcile();
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(SpeakingPage)),
      );
      final conversation = tester
          .widget<ListView>(find.byType(ListView).first)
          .controller!;
      // A narrow viewport may have left the reader above the newest turn.
      if (find.text(l10n.speakingNewResponse).evaluate().isNotEmpty) {
        await tester.tap(find.text(l10n.speakingNewResponse));
        await tester.pumpAndSettle();
      }
      conversation.jumpTo(0);
      await session.reconcile();
      await tester.pumpAndSettle();
      expect(find.text(l10n.speakingNewResponse), findsNothing);
      expect(conversation.offset, 0);
      repo.snapshot = repo.snapshot.replace(
        turns: [
          ...repo.snapshot.turns,
          testTurn(id: 900, index: 22, text: 'Your reservation is confirmed.'),
        ],
      );
      await session.reconcile();
      await tester.pumpAndSettle();
      expect(conversation.offset, 0);
      await tester.tap(find.text(l10n.speakingNewResponse));
      await tester.pumpAndSettle();
      expect(conversation.position.extentAfter, lessThan(1));
      expect(find.text(l10n.speakingNewResponse), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(repo.texts, isEmpty);
      await tester.ensureVisible(find.byTooltip(l10n.speakingHints));
      await tester.tap(find.byTooltip(l10n.speakingHints));
      await tester.pumpAndSettle();
      expect(repo.hintRequests, hasLength(1));
      expect(find.text('A room, please.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '${width.toInt()}-$scale-hints');
      await tester.tap(find.byTooltip(l10n.speakingHints));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingMenu')), findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(repo.ends, isEmpty);
      expect(find.byKey(const Key('speakingConfirmLeave')), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const Key('speakingKeepPracticing')),
      );
      await tester.tap(find.byKey(const Key('speakingKeepPracticing')));
      await tester.pumpAndSettle();
      expect(repo.ends, isEmpty);
      expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      final confirmEnd = find.byKey(const Key('speakingConfirmEnd'));
      await tester.ensureVisible(confirmEnd);
      await tester.pumpAndSettle();
      expect(confirmEnd.hitTestable(), findsOneWidget);
      expect(tester.widget<TextButton>(confirmEnd).onPressed, isNotNull);
      await _capture(tester, key, '${width.toInt()}-$scale-end-confirm');
      player.stopping = Completer();
      final endAction = tester.widget<TextButton>(confirmEnd).onPressed!;
      endAction();
      endAction();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(repo.ends, [42]);
      expect(find.text(l10n.speakingEvaluationTitle), findsOneWidget);
      expect(find.text(l10n.speakingReport), findsOneWidget);
      expect(
        find.byKey(const Key('speakingEvaluationPending')),
        findsOneWidget,
      );
      await _capture(tester, key, '${width.toInt()}-$scale-report-pending');
      expect(find.byKey(const Key('speakingTimeline')), findsNothing);
      player.stopping!.complete(const Result.success(null));
      player.stopping = null;
      repo.snapshot = repo.snapshot.replace(
        status: SpeakingSessionStatus.evaluating,
      );
      final reportReads = repo.order.where((op) => op == 'report').length;
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(repo.order.where((op) => op == 'report'), hasLength(reportReads));
      expect(session.state.failure, isNull);
      expect(find.byKey(const Key('speakingFluencyScore')), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await _capture(tester, key, '${width.toInt()}-$scale-report-idle');
      repo.reportResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.networkUnavailable,
          message: 'Network unavailable',
        ),
      );
      await tester.drag(
        find.byKey(const Key('speakingEvaluationPending')),
        const Offset(0, 500),
      );
      await tester.pumpAndSettle();
      expect(session.state.phase, SpeakingPhase.report);
      expect(session.state.failure!.code, AppErrorCode.networkUnavailable);
      expect(find.text(l10n.speakingReport), findsOneWidget);
      expect(
        repo.order.where((op) => op == 'report'),
        hasLength(reportReads + 1),
      );
      expect(find.byKey(const Key('speakingTimeline')), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(repo.ends, [42]);
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '${width.toInt()}-$scale-report-offline');
      repo.reportResult = null;
      repo.snapshot = repo.snapshot.replace(
        status: SpeakingSessionStatus.evaluationFailed,
      );
      await session.reconcile();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('speakingEvaluationRetry')),
        200,
        scrollable: find.descendant(
          of: find.byKey(const Key('speakingEvaluationPending')),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.byKey(const Key('speakingEvaluationRetry')), findsOneWidget);
      await _capture(tester, key, '${width.toInt()}-$scale-report-failed');
      repo.snapshot = SpeakingReportDto.fromJson({
        'sessionId': 42,
        'status': 'COMPLETED',
        'taskCompletionScore': 100,
        'xpEarned': 28,
        'fluencyScore': null,
        'intonationScore': null,
        'turns': <Object>[],
        'evaluation': {
          'criteria': [
            {
              'goal': 'Ask for a room and breakfast for two nights.',
              'achieved': true,
              'explanation': 'Your request included the key details.',
              'evidence': 'Please include breakfast.',
            },
          ],
          'general_feedback': {
            'strengths': 'Clear and specific request.',
            'weaknesses': 'Include a polite greeting.',
            'overall_feedback': 'The task is complete.',
          },
        },
      }).toDomain();
      await session.reconcile();
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('speakingFluencyScore')),
          matching: find.text(l10n.speakingNotAssessed),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '${width.toInt()}-$scale-report-completed');
      expect(find.text(l10n.speakingDone), findsNothing);
      expect(find.byKey(const Key('speakingEvaluationLeave')), findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(journal.entry, isNull);
      expect(focus.focused, isFalse);
      expect(repo.starts, hasLength(1));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      AppNotification.dismissCurrent();
      await tester.runAsync(() async {
        await repo.dispose();
        await player.states.close();
        await recorder.durations.close();
        await recorder.levels.close();
      });
    });
  }
}

ThemeData _testTheme() {
  final theme = const bool.fromEnvironment('SPEAKING_DARK')
      ? AppTheme.dark()
      : AppTheme.light();
  if (!const bool.fromEnvironment('SPEAKING_CAPTURE')) return theme;
  // Use Android fonts instead of test-only Ahem placeholders for raw styles.
  return theme.copyWith(
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: theme.outlinedButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(
          theme.textTheme.labelLarge?.copyWith(fontFamily: 'Roboto'),
        ),
      ),
    ),
    listTileTheme: theme.listTileTheme.copyWith(
      titleTextStyle: theme.listTileTheme.titleTextStyle?.copyWith(
        fontFamily: 'Roboto',
      ),
      subtitleTextStyle: theme.listTileTheme.subtitleTextStyle?.copyWith(
        fontFamily: 'Roboto',
      ),
    ),
    appBarTheme: theme.appBarTheme.copyWith(
      titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
        fontFamily: 'Roboto',
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: theme.filledButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(
          theme.textTheme.labelLarge?.copyWith(fontFamily: 'Roboto'),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: theme.textButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(
          theme.textTheme.labelLarge?.copyWith(fontFamily: 'Roboto'),
        ),
      ),
    ),
  );
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (!const bool.fromEnvironment('SPEAKING_CAPTURE')) return;
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    const folder = String.fromEnvironment(
      'SPEAKING_CAPTURE_FOLDER',
      defaultValue: 'rendered',
    );
    final directory = await Directory(
      'artifacts/ui-review/speaking-2026-09-13/$folder',
    ).create(recursive: true);
    await File(
      '${directory.path}/$name.png',
    ).writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}
