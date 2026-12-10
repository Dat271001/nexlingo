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
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/speaking/data/dto/speaking_dtos.dart';
import 'package:nexlingo/features/speaking/domain/entities/custom_scenario.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_feedback.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_report_summary.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_journal.dart';
import 'package:nexlingo/features/speaking/domain/repositories/translation_service.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_history_page.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_page.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_report_page.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_chat_primitives.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_session_cards.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_voice_composer.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_banner.dart';

import 'package:nexlingo/shared/notifications/app_notification_host.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../custom_scenario_fakes.dart';
import '../speaking_fakes.dart';
import 'speaking_audio_recorder_test.dart' show TestSpeakingPlayer;

Finder _messageText(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (widget.data ??
              widget.textSpan?.toPlainText(includePlaceholders: false)) ==
          text,
  description: 'message text "$text" (excluding inline audio control)',
);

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
  Future<Result<SpeakingScenarioPage>> scenarios({
    int page = 0,
    String? title,
  }) async => const Result.success(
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
  Completer<Result<String>>? pending;
  @override
  Future<Result<String>> translateEnglishToVietnamese(String text) async {
    requests.add(text);
    return pending?.future ?? const Result.success('Xin chao');
  }

  @override
  Future<void> close() async {}
}

class _PagedScenarios extends SpeakingFakeRepository {
  final pages = <int>[];
  @override
  Future<Result<SpeakingScenarioPage>> scenarios({
    int page = 0,
    String? title,
  }) async {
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

Future<void> _confirmDetail(WidgetTester tester) async {
  await tester.pumpAndSettle();
  final start = find.byKey(const Key('speakingDetailStart'));
  expect(start.hitTestable(), findsOneWidget);
  await tester.tap(start);
}

Future<void> _openDetail(WidgetTester tester, Finder card) async {
  await tester.ensureVisible(card);
  await tester.tap(card);
  await tester.pumpAndSettle();
  if (find.byType(SpeakingConflictSheet).evaluate().isNotEmpty) return;
  await _confirmDetail(tester);
}

void main() {
  tearDown(AppNotification.removeCurrent);

  Future<void> entry(
    WidgetTester tester,
    SpeakingFakeRepository repo, {
    int? scenarioId,
    CustomScenarioFakeRepository? custom,
    SpeakingFakeJournal? journal,
    Future<Result<void>> Function(int)? onAssignmentCompleted,
  }) async {
    final player = TestSpeakingPlayer();
    final recorder = _Recorder();
    await tester.pumpWidget(
      MaterialApp(
        theme: _testTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => AppNotificationHost(child: child!),
        home: SpeakingPage(
          repository: repo,
          journal: journal ?? SpeakingFakeJournal(),
          recorder: recorder,
          player: player,
          permissions: _Permission(),
          initialScenarioId: scenarioId,
          customRepository: custom,
          initialMine: custom != null,
          onAssignmentCompleted: onAssignmentCompleted,
        ),
      ),
    );
    await tester.pumpAndSettle();
    addTearDown(() async {
      AppNotification.removeCurrent();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await repo.dispose();
      await player.states.close();
      await recorder.durations.close();
      await recorder.levels.close();
    });
  }

  testWidgets('no-speech feedback is a banner, not a conversation row', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository();
    repo.activeCandidates = [repo.snapshot];
    await entry(tester, repo, scenarioId: 1);
    await tester.tap(find.byKey(const Key('speakingConflictResume')));
    await tester.pumpAndSettle();
    final cubit = tester
        .element(find.byKey(const Key('speakingTimeline')))
        .read<SpeakingSessionCubit>();
    await cubit.submitRecording('silence.wav');
    repo.send(
      SpeakingTurnEvent(
        testTurn(
          id: 102,
          index: 2,
          speaker: 'STUDENT',
          status: 'SKIPPED',
          text: '',
          errorCode: 'SPEAKING_AUDIO_NO_SPEECH',
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(SpeakingPage)));
    expect(cubit.state.canRecord, isTrue);
    expect(find.byType(AppNotificationBanner), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppNotificationBanner),
        matching: find.text(l10n.speakingSilence),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('speakingTimeline')),
        matching: find.text(l10n.speakingSilence),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('speakingMic')));
    await tester.pumpAndSettle();
    expect(find.byType(AppNotificationBanner), findsNothing);
  });

  for (final sameScenario in [true, false]) {
    testWidgets(
      'resumed session submits only the selected assignment scenario: $sameScenario',
      (tester) async {
        final repo = SpeakingFakeRepository()
          ..snapshot = testSession([
            testTurn(),
            testTurn(
              id: 102,
              index: 2,
              speaker: 'STUDENT',
              text: 'A room, please.',
            ),
            testTurn(id: 103, index: 3, text: 'Certainly.'),
          ]);
        repo.snapshot = repo.snapshot.replace(scenarioId: sameScenario ? 1 : 2);
        repo.activeCandidates = [repo.snapshot];
        final submitted = <int>[];
        await entry(
          tester,
          repo,
          scenarioId: 1,
          onAssignmentCompleted: (id) async {
            submitted.add(id);
            return const Result.success(null);
          },
        );
        final l = AppLocalizations.of(
          tester.element(find.byType(SpeakingConflictSheet)),
        );
        expect(
          find.text(l.speakingAssignmentResumeNotice),
          sameScenario ? findsNothing : findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('speakingConflictResume')));
        await tester.pumpAndSettle();
        final session = tester
            .element(find.byKey(const Key('speakingTimeline')))
            .read<SpeakingSessionCubit>();
        repo.reportResult = Result.success(
          SpeakingReportDto.fromJson({
            'sessionId': 42,
            'status': 'COMPLETED',
            'taskCompletionScore': 80,
            'turns': <Object>[],
          }).toDomain(),
        );
        await session.endSession();
        await tester.pumpAndSettle();
        expect(session.state.phase, SpeakingPhase.report);
        expect(submitted, sameScenario ? [42] : isEmpty);
      },
    );
  }

  for (final sameScenario in [true, false]) {
    testWidgets(
      'direct scenario checks and explicitly resumes existing session: $sameScenario',
      (tester) async {
        final repo = SpeakingFakeRepository();
        repo.snapshot = repo.snapshot.replace(scenarioId: sameScenario ? 1 : 2);
        repo.activeCandidates = [repo.snapshot];
        await entry(tester, repo, scenarioId: 1);
        expect(repo.activeCalls, greaterThanOrEqualTo(2));
        expect(find.byType(SpeakingConflictSheet), findsOneWidget);
        expect(repo.starts, isEmpty);
        expect(repo.ends, isEmpty);
        expect(repo.reportIds, isEmpty);
        await tester.tap(find.byKey(const Key('speakingConflictResume')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
        expect(repo.reportIds, contains(42));
        expect(repo.starts, isEmpty);
        expect(repo.ends, isEmpty);
      },
    );
  }

  testWidgets('scenario preflight failure blocks start and next tap retries', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository();
    await entry(tester, repo);
    repo.activeResult = const Result.failure(
      AppFailure(code: AppErrorCode.networkUnavailable, message: 'offline'),
    );
    await tester.tap(find.byKey(const Key('speakingScenario-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('speakingScenarioDetail')), findsNothing);
    expect(repo.starts, isEmpty);
    expect(find.byType(AppNotificationBanner), findsOneWidget);
    AppNotification.removeCurrent();
    repo.activeResult = null;
    await tester.tap(find.byKey(const Key('speakingScenario-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('speakingScenarioDetail')), findsOneWidget);
    expect(repo.starts, isEmpty);
  });

  testWidgets(
    'owned preview cannot replay an uncertain Start from another scenario',
    (tester) async {
      final repo = SpeakingFakeRepository()
        ..recoverResult = const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'offline'),
        );
      final journal = SpeakingFakeJournal()
        ..entry = const SpeakingJournalEntry(
          scenarioId: 1,
          startKey: 'uncertain-other-scenario',
        );
      await entry(
        tester,
        repo,
        custom: CustomScenarioFakeRepository(),
        journal: journal,
      );
      final card = find.byKey(const Key('customScenario-131'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('customScenarioPractice')));
      await tester.pumpAndSettle();
      expect(repo.starts, isEmpty);
      expect(repo.recoverKeys, everyElement('uncertain-other-scenario'));
      expect(find.byKey(const Key('customScenarioDetail')), findsOneWidget);
      expect(journal.entry!.scenarioId, 1);
    },
  );

  testWidgets(
    'owned detail prepares in place without another owner or metadata GET',
    (tester) async {
      final repo = SpeakingFakeRepository();
      final custom = CustomScenarioFakeRepository();
      await entry(tester, repo, custom: custom);
      final card = find.byKey(const Key('customScenario-131'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(custom.detailRequests, [131]);
      expect(find.byKey(const Key('customScenarioDetail')), findsOneWidget);
      repo.startPending = Completer();
      final button = find.byKey(const Key('customScenarioPractice'));
      await tester.tap(button);
      await tester.pump();
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      expect(find.byKey(const Key('customScenarioDetail')), findsOneWidget);
      expect(find.byKey(const Key('speakingScenarioDetail')), findsNothing);
      expect(repo.starts, hasLength(1));
      repo.startPending!.complete(
        Result.success(repo.snapshot.replace(scenarioId: 131)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
      expect(find.byType(SpeakingPage, skipOffstage: false), findsOneWidget);
      expect(custom.detailRequests, [131]);
      expect(repo.starts.single.$1, 131);
      expect(repo.reportIds, isEmpty);
    },
  );

  testWidgets(
    'Continue stays on detail, locks taps, retries and reveals the same session',
    (tester) async {
      final repo = SpeakingFakeRepository();
      await entry(tester, repo);
      await tester.tap(find.byKey(const Key('speakingScenario-1')));
      await tester.pumpAndSettle();
      repo.activePending = Completer();
      final button = find.byKey(const Key('speakingDetailStart'));
      final press = tester.widget<FilledButton>(button).onPressed!;
      press();
      press();
      await tester.pump();
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      expect(find.byKey(const Key('speakingScenarioDetail')), findsOneWidget);
      expect(find.byKey(const Key('speakingScenario-1')), findsNothing);
      expect(repo.starts, isEmpty);
      repo.activePending!.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'offline'),
        ),
      );
      repo.activePending = null;
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingScenarioDetail')), findsOneWidget);
      expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
      AppNotification.removeCurrent();

      repo.startPending = Completer();
      await tester.tap(button);
      await tester.pump();
      expect(repo.starts, hasLength(1));
      expect(find.byKey(const Key('speakingScenarioDetail')), findsOneWidget);
      repo.startPending!.complete(Result.success(repo.snapshot));
      // Every transition frame is preview or chat, never a visible discovery frame.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(
          find.byKey(const Key('speakingScenario-1')).hitTestable(),
          findsNothing,
        );
      }
      expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
      expect(_messageText('Hello'), findsOneWidget);
      expect(repo.starts, hasLength(1));
      expect(repo.reportIds, isEmpty);
    },
  );

  testWidgets(
    'duplicate taps share preflight and session appearing during preview prompts',
    (tester) async {
      final repo = SpeakingFakeRepository();
      await entry(tester, repo);
      repo.activePending = Completer();
      final card = find.byKey(const Key('speakingScenario-1'));
      final tap = tester.widget<InkWell>(card).onTap!;
      final reads = repo.activeCalls;
      tap();
      tap();
      await tester.pump();
      expect(repo.activeCalls, reads + 1);
      expect(repo.starts, isEmpty);
      repo.activePending!.complete(const Result.success([]));
      repo.activePending = null;
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingScenarioDetail')), findsOneWidget);
      repo.activeCandidates = [repo.snapshot];
      await _confirmDetail(tester);
      await tester.pumpAndSettle();
      expect(find.byType(SpeakingConflictSheet), findsOneWidget);
      expect(repo.starts, isEmpty);
      await tester.tap(find.byKey(const Key('speakingConflictCancel')));
      await tester.pumpAndSettle();
      expect(repo.ends, isEmpty);
      expect(find.byKey(const Key('speakingTimeline')), findsNothing);
    },
  );

  for (final ongoing in [false, true]) {
    testWidgets(
      'scenario detail gates Start/Continue and Back writes nothing: $ongoing',
      (tester) async {
        tester.view.physicalSize = const Size(320, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = SpeakingFakeRepository();
        if (ongoing) repo.activeCandidates = [repo.snapshot];
        final capture = GlobalKey();
        final player = TestSpeakingPlayer();
        final recorder = _Recorder();
        await tester.pumpWidget(
          MaterialApp(
            theme: _testTheme(),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.6),
                disableAnimations: true,
              ),
              child: RepaintBoundary(key: capture, child: child!),
            ),
            home: SpeakingPage(
              repository: repo,
              journal: SpeakingFakeJournal(),
              recorder: recorder,
              player: player,
              permissions: _Permission(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final card = find.byKey(
          Key(ongoing ? 'speakingResume' : 'speakingScenario-1'),
        );
        expect(find.byType(SpeakingScenarioCard), findsOneWidget);
        final title = tester.widget<Text>(find.text('Hotel check-in'));
        expect(title.maxLines, 1);
        expect(title.overflow, TextOverflow.ellipsis);
        expect(
          find.byKey(const Key('speakingOngoing-1')),
          ongoing ? findsOneWidget : findsNothing,
        );
        final activeReads = repo.activeCalls;
        await _capture(tester, capture, 'detail-card-$ongoing');
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingScenarioDetail')), findsOneWidget);
        expect(find.text('You are checking into a hotel.'), findsOneWidget);
        expect(find.text('Ask for a room for two nights.'), findsOneWidget);
        expect(repo.starts, isEmpty);
        expect(repo.reportIds, isEmpty);
        expect(repo.activeCalls, activeReads + (ongoing ? 0 : 1));
        await _capture(tester, capture, 'scenario-detail-$ongoing');
        final action = find.byKey(const Key('speakingDetailStart'));
        final actionRect = tester.getRect(action);
        expect(action.hitTestable(), findsOneWidget);
        expect(actionRect.bottom, lessThanOrEqualTo(700));
        final detail = find.byKey(const Key('speakingScenarioDetail'));
        expect(tester.getRect(detail).bottom, lessThan(actionRect.top));
        await tester.drag(detail, const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(tester.getRect(action), actionRect);
        expect(action.hitTestable(), findsOneWidget);
        expect(repo.starts, isEmpty);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(card, findsOneWidget);
        expect(repo.starts, isEmpty);
        expect(repo.reportIds, isEmpty);
        await _openDetail(tester, card);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
        if (ongoing) {
          expect(repo.starts, isEmpty);
          expect(repo.reportIds, [42]);
        } else {
          expect(repo.starts.map((s) => s.$1), [1]);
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
  }
  Future<SpeakingSessionCubit> openChat(
    WidgetTester tester,
    SpeakingFakeRepository repo, {
    TranslationService? translation,
    bool disableAnimations = true,
    bool notifications = true,
    GlobalKey? capture,
    Future<Result<void>> Function(int resultRefId)? onAssignmentCompleted,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final player = TestSpeakingPlayer();
    final recorder = _Recorder();
    repo.activeCandidates = [repo.snapshot];
    await tester.pumpWidget(
      MaterialApp(
        theme: _testTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: disableAnimations),
          child: RepaintBoundary(
            key: capture,
            child: notifications ? AppNotificationHost(child: child!) : child!,
          ),
        ),
        home: SpeakingPage(
          repository: repo,
          journal: SpeakingFakeJournal(),
          recorder: recorder,
          player: player,
          permissions: _Permission(),
          onAssignmentCompleted: onAssignmentCompleted,
          createTranslationService: translation == null
              ? null
              : () => translation,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _openDetail(tester, find.byKey(const Key('speakingResume')));
    await tester.pumpAndSettle();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await repo.dispose();
      await player.states.close();
      await recorder.durations.close();
      await recorder.levels.close();
    });
    return tester
        .element(find.byKey(const Key('speakingTimeline')))
        .read<SpeakingSessionCubit>();
  }

  testWidgets(
    'completed text keeps audio retry available after SSE TTS delay',
    (tester) async {
      final repo = SpeakingFakeRepository()
        ..snapshot = testSession([testTurn(audio: 'PENDING')]);
      final session = await openChat(tester, repo);
      expect(session.state.canRecord, isTrue);
      expect(repo.prepared, isEmpty);
      expect(find.byKey(const Key('speakingAudio-10')), findsOneWidget);
      await tester.tap(find.byKey(const Key('speakingAudio-10')));
      await tester.pumpAndSettle();
      expect(repo.prepared, [10]);
      expect(repo.processingRetries, isEmpty);
      expect(session.state.canRecord, isTrue);
    },
  );

  testWidgets('missing transcripts never become fabricated chat utterances', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository()
      ..snapshot = testSession([
        testTurn(),
        testTurn(id: 102, index: 2, speaker: 'STUDENT', text: ''),
        testTurn(id: 103, index: 3, text: ''),
      ]);
    await openChat(tester, repo);
    final l10n = AppLocalizations.of(tester.element(find.byType(SpeakingPage)));
    expect(find.text(l10n.speakingResponseUnavailable), findsNothing);
    expect(find.text(l10n.speakingTranscriptUnavailable), findsNothing);
    expect(find.byType(SpeakingTypingDots), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('student dots resolve to real late transcript without mic lock', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository();
    final capture = GlobalKey();
    final session = await openChat(tester, repo, capture: capture);
    await session.submitRecording('sample.wav');
    final student = testTurn(
      id: 102,
      index: 2,
      speaker: 'STUDENT',
      status: 'PENDING',
      text: '',
    );
    repo.send(SpeakingTurnEvent(student));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('speakingPendingTranscript')), findsOneWidget);
    expect(find.byIcon(Icons.graphic_eq_rounded), findsNothing);
    await _capture(tester, capture, 'student-transcript-pending');

    repo.send(SpeakingTurnEvent(testTurn(id: 103, index: 3), textFinal: true));
    await tester.pumpAndSettle();
    expect(session.state.canRecord, isTrue);
    expect(find.byType(SpeakingTypingDots), findsNothing);
    expect(
      find.byKey(const Key('speakingTranscriptUnavailable-102')),
      findsNothing,
    );
    await _capture(tester, capture, 'student-transcript-unavailable');

    repo.send(SpeakingTurnEvent(student.withTranscript('A coffee, please.')));
    await tester.pumpAndSettle();
    expect(_messageText('A coffee, please.'), findsOneWidget);
    expect(
      find.byKey(const Key('speakingTranscriptUnavailable-102')),
      findsNothing,
    );
    expect(session.state.canRecord, isTrue);
    expect(tester.takeException(), isNull);
    await _capture(tester, capture, 'student-transcript-received');
  });

  testWidgets('completed speaking assignment submits its session ID once', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository()
      ..snapshot = testSession([
        testTurn(),
        testTurn(id: 102, index: 2, speaker: 'STUDENT', text: 'I need a room.'),
        testTurn(id: 103, index: 3, text: 'Certainly.'),
      ]);
    final completedReport = SpeakingReportDto.fromJson({
      'sessionId': 42,
      'status': 'COMPLETED',
      'taskCompletionScore': 80,
      'turns': <Object>[],
    }).toDomain();
    final resultIds = <int>[];
    repo.activeCandidates = [repo.snapshot];
    await entry(
      tester,
      repo,
      scenarioId: repo.snapshot.scenarioId,
      onAssignmentCompleted: (resultRefId) async {
        resultIds.add(resultRefId);
        return const Result.success(null);
      },
    );
    await tester.tap(find.byKey(const Key('speakingConflictResume')));
    await tester.pumpAndSettle();
    final session = tester
        .element(find.byKey(const Key('speakingTimeline')))
        .read<SpeakingSessionCubit>();
    repo.reportResult = Result.success(completedReport);

    await session.endSession();
    await tester.pumpAndSettle();

    expect(session.state.phase, SpeakingPhase.report);
    expect(resultIds, [42]);
  });

  testWidgets('failed resume retains guarded recovery after banner dismissal', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository()
      ..snapshot = testSession([
        testTurn(status: 'FAILED', text: 'Retained conversation'),
      ]);
    final capture = GlobalKey();
    final session = await openChat(
      tester,
      repo,
      notifications: true,
      capture: capture,
    );
    expect(find.byType(AppNotificationBanner), findsOneWidget);
    expect(find.byKey(const Key('appNotificationActionButton')), findsNothing);
    expect(find.byKey(const Key('speakingRecover')), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byKey(const Key('speakingMic'))).onPressed,
      isNull,
    );
    expect(find.byKey(const Key('speakingHints')), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.byKey(const Key('speakingSystemNotice')), findsNothing);
    expect(_messageText('Retained conversation'), findsOneWidget);
    expect(repo.starts, isEmpty);
    expect(repo.processingRetries, isEmpty);
    await _capture(tester, capture, 'resume-error-banner');
    await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
    await tester.pumpAndSettle();
    expect(AppNotification.listenable.value, isNull);
    expect(find.byType(AppNotificationBanner), findsNothing);
    expect(find.byKey(const Key('speakingRecover')), findsOneWidget);
    repo.snapshot = testSession([testTurn(text: 'Recovered conversation')]);
    await session.reconcile();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('speakingMic')), findsOneWidget);
    expect(repo.starts, isEmpty);
    expect(repo.processingRetries, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'voice-only composer records, sends once and locks during upload',
    (tester) async {
      final repo = SpeakingFakeRepository();
      final session = await openChat(tester, repo);
      final mic = find.byKey(const Key('speakingMic'));
      final l = AppLocalizations.of(tester.element(mic));
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const Key('speakingSend')), findsNothing);
      expect(find.text(l.speakingChooseAnother), findsNothing);
      expect(find.byKey(const Key('speakingHints')), findsOneWidget);
      await tester.tap(mic);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingWaveform')), findsOneWidget);
      repo.uploadPending = Completer();
      await tester.tap(mic);
      await tester.pumpAndSettle();
      expect(repo.uploads, hasLength(1));
      expect(tester.widget<IconButton>(mic).onPressed, isNull);
      expect(
        find.descendant(
          of: mic,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await tester.tap(mic);
      expect(repo.uploads, hasLength(1));
      repo.uploadPending!.complete(
        const Result.success(
          SpeakingInputAccepted(
            turnId: 102,
            status: SpeakingTurnStatus.pending,
            transcript: '',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(session.state.pendingInput, true);
      expect(find.byType(TextField), findsNothing);
      expect(repo.texts, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  for (final conflict in [false, true]) {
    testWidgets(
      'custom scenario reuses real Start and active conflict=$conflict',
      (tester) async {
        final repo = SpeakingFakeRepository();
        if (conflict) repo.activeCandidates = [repo.snapshot];
        if (!conflict) {
          repo.snapshot = repo.snapshot.replace(
            scenarioId: 131,
            studentTurnLimit: 7,
          );
        }
        final custom = CustomScenarioFakeRepository()
          ..detailResult = const Result.success(
            CustomScenario(
              id: 131,
              draft: ScenarioDraft(
                title: 'Custom dinner',
                situation: 'Dinner at a restaurant',
                aiRole: 'Waiter',
                goals: ['Order a meal'],
              ),
            ),
          );
        final player = TestSpeakingPlayer();
        final recorder = _Recorder();
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              theme: _testTheme(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SpeakingPage(
                repository: repo,
                journal: SpeakingFakeJournal(),
                recorder: recorder,
                player: player,
                permissions: _Permission(),
                customRepository: custom,
                customScenario: true,
                initialScenarioId: 131,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (conflict) {
          expect(repo.starts, isEmpty);
          expect(find.byKey(const Key('speakingEndAndStart')), findsOneWidget);
          expect(
            find.byKey(const Key('speakingConflictCancel')),
            findsOneWidget,
          );
        } else {
          expect(repo.starts, isEmpty);
          expect(
            find.byKey(const Key('speakingScenarioDetail')),
            findsOneWidget,
          );
          await _confirmDetail(tester);
          await tester.pumpAndSettle();
          expect(repo.starts.single.$1, 131);
          expect(
            repo.starts.single.$2,
            matches(RegExp(r'^[A-Za-z0-9_-]{8,100}$')),
          );
          expect(find.text('Custom dinner'), findsOneWidget);
          final session = tester
              .element(find.byKey(const Key('speakingTimeline')))
              .read<SpeakingSessionCubit>();
          await session.reconcile();
          await tester.pumpAndSettle();
          expect(session.state.session!.studentTurnLimit, 7);
          expect(find.byKey(const Key('speakingHints')), findsNothing);
          expect(find.byKey(const Key('speakingTextInput')), findsNothing);
        }
        expect(repo.hintRequests, isEmpty);
        expect(custom.saves, isEmpty);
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

  for (final reducedMotion in [true, false]) {
    testWidgets('chat translations are hidden: reducedMotion=$reducedMotion', (
      tester,
    ) async {
      final repo = SpeakingFakeRepository()
        ..snapshot = testSession([
          for (var i = 0; i < 8; i++)
            testTurn(
              id: 10 + i,
              index: i + 1,
              text: 'This is a complete response in a longer conversation.',
            ),
        ]);
      final translation = _Translation();
      await openChat(
        tester,
        repo,
        translation: translation,
        disableAnimations: reducedMotion,
      );
      final timeline = find.byKey(const Key('speakingTimeline'));
      final scroll = tester.widget<ListView>(timeline).controller!;
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
      final button = find.byKey(const Key('speakingTranslate-17'));
      expect(button, findsNothing);
      expect(find.byKey(const Key('speakingTranslation-17')), findsNothing);
      expect(translation.requests, isEmpty);
      expect(find.byKey(const Key('speakingText-17')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('ready audio snapshot plays before AI completion or report', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository()
      ..snapshot = testSession([
        testTurn(status: 'PENDING', text: 'Hello', audio: 'PENDING'),
      ]);
    await openChat(tester, repo);
    // Resuming a pending snapshot schedules the read-only SSE connection.
    await tester.pump(const Duration(seconds: 1));
    final reads = repo.reportIds.length;
    expect(repo.prepared, isEmpty);
    repo.send(
      SpeakingTurnEvent(
        testTurn(status: 'PENDING', text: 'Hello', audio: 'READY'),
        textFinal: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.prepared, [10]);
    expect(repo.reportIds.length, reads);
    repo.send(const SpeakingAudioEvent(10, '/audio/10'));
    await tester.pumpAndSettle();
    expect(repo.prepared, [10]);
  });

  testWidgets(
    'pending student keeps its list element and becomes one backend transcript',
    (tester) async {
      final repo = SpeakingFakeRepository();
      final session = await openChat(tester, repo);
      repo.uploadPending = Completer();
      final sending = session.submitRecording('sample.wav');
      await tester.pumpAndSettle();
      final messageKey = session.state.localMessage!.key;
      final message = find.byKey(ValueKey('speakingMessage-42:$messageKey'));
      final element = tester.element(message);
      expect(session.state.session!.studentTurnCount, 0);
      expect(find.byKey(const Key('speakingTyping')), findsNothing);
      repo.uploadPending!.complete(
        const Result.success(
          SpeakingInputAccepted(
            turnId: 102,
            status: SpeakingTurnStatus.pending,
            transcript: '',
          ),
        ),
      );
      await sending;
      await tester.pumpAndSettle();
      expect(tester.element(message), same(element));
      expect(find.byKey(const Key('speakingTyping')), findsNothing);
      expect(
        find.byKey(const Key('speakingPendingTranscript')),
        findsOneWidget,
      );
      repo.send(
        SpeakingTurnEvent(
          testTurn(
            id: 102,
            index: 2,
            speaker: 'STUDENT',
            status: 'PENDING',
            text: '',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.element(message), same(element));
      expect(message, findsOneWidget);
      repo.send(
        SpeakingTurnEvent(
          testTurn(id: 103, index: 3, status: 'PENDING', text: ''),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingTyping-103')), findsNothing);
      expect(find.byType(SpeakingTypingDots), findsOneWidget);
      expect(
        find.byKey(const Key('speakingPendingTranscript')),
        findsOneWidget,
      );
      final turn = testTurn(
        id: 102,
        index: 2,
        speaker: 'STUDENT',
        text: 'Backend transcript',
      );
      repo.send(SpeakingTurnEvent(turn));
      await tester.pumpAndSettle();
      expect(tester.element(message), same(element));
      expect(find.text('Backend transcript'), findsOneWidget);
      expect(find.byKey(const Key('speakingTyping-103')), findsOneWidget);
      expect(session.state.localMessage, isNull);
      expect(session.state.session!.studentTurnCount, 1);
      repo.send(SpeakingTurnEvent(turn));
      await tester.pumpAndSettle();
      expect(find.text('Backend transcript'), findsOneWidget);
      expect(repo.uploads, hasLength(1));
    },
  );

  testWidgets(
    'silent recovery precedes shared terminal banner without changing turns',
    (tester) async {
      final repo = SpeakingFakeRepository();
      final session = await openChat(tester, repo);
      const offline = AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'private transport detail',
      );
      repo.reportResult = const Result.failure(offline);
      await session.reconcile();
      await tester.pumpAndSettle();
      expect(find.byType(AppNotificationBanner), findsNothing);
      expect(find.text('private transport detail'), findsNothing);
      await session.reconcile();
      await tester.pumpAndSettle();
      expect(find.byType(AppNotificationBanner), findsNothing);
      expect(find.byKey(const Key('speakingSystemNotice')), findsNothing);
      repo.reportResult = null;
      await session.reconcile();
      await tester.pumpAndSettle();
      expect(AppNotification.listenable.value, isNull);
      repo.snapshot = testSession([
        testTurn(status: 'FAILED', text: 'Real response'),
      ]);
      await session.reconcile();
      await session.reconcile();
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(SpeakingPage)));
      expect(find.byKey(const Key('speakingSystemNotice')), findsNothing);
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('speakingMic')))
            .onPressed,
        isNull,
      );
      expect(find.byType(AppNotificationBanner), findsOneWidget);
      expect(find.text(l.speakingSystemLabel), findsNothing);
      expect(find.text(l.speakingCheckStatus), findsNothing);
      expect(find.text(l.speakingRetryProcessing), findsNothing);
      expect(_messageText('Real response'), findsOneWidget);
      expect(session.state.session!.turns, hasLength(1));
      expect(repo.processingRetries, isEmpty);
      repo.snapshot = testSession([testTurn(text: 'Recovered response')]);
      await session.foreground();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingSystemNotice')), findsNothing);
      expect(_messageText('Recovered response'), findsOneWidget);
    },
  );

  testWidgets(
    'new messages and local submissions do not pull the reader from history',
    (tester) async {
      final repo = SpeakingFakeRepository()
        ..snapshot = testSession([
          for (var i = 0; i < 24; i++)
            testTurn(
              id: 10 + i,
              index: i + 1,
              speaker: i.isEven ? 'STUDENT' : 'AI',
              text:
                  'Conversation message $i with details about the hotel reservation.',
            ),
        ]);
      final session = await openChat(tester, repo);
      final timeline = find.byKey(const Key('speakingTimeline'));
      await tester.drag(timeline, const Offset(0, 500));
      await tester.pumpAndSettle();
      final controller = tester.widget<ListView>(timeline).controller!;
      expect(controller.position.extentAfter, greaterThan(100));
      final offset = controller.offset;
      repo.uploadPending = Completer();
      final sending = session.submitText('A new learner message');
      await tester.pumpAndSettle();
      expect(controller.offset, closeTo(offset, 1));
      repo.uploadPending!.complete(
        const Result.success(
          SpeakingInputAccepted(
            turnId: 102,
            status: SpeakingTurnStatus.pending,
            transcript: '',
          ),
        ),
      );
      await sending;
      repo.send(
        SpeakingTurnEvent(
          testTurn(
            id: 102,
            index: 25,
            speaker: 'STUDENT',
            text: 'A new learner message',
          ),
        ),
      );
      repo.send(
        SpeakingTurnEvent(
          testTurn(
            id: 103,
            index: 26,
            status: 'PENDING',
            text: 'Real partial text',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(controller.offset, closeTo(offset, 1));
      expect(find.byKey(const Key('speakingTyping-103')), findsNothing);
      expect(find.byKey(const Key('speakingTranslate-103')), findsNothing);
      final l = AppLocalizations.of(tester.element(find.byType(SpeakingPage)));
      await tester.tap(find.byTooltip(l.speakingNewResponse));
      await tester.pumpAndSettle();
      expect(controller.position.extentAfter, lessThan(1));
      expect(_messageText('Real partial text'), findsOneWidget);
    },
  );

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
    expect(repo.starts, isEmpty);
    expect(find.byKey(const Key('speakingScenarioDetail')), findsOneWidget);
    await _confirmDetail(tester);
    await tester.pumpAndSettle();
    expect(repo.starts.map((request) => request.$1), [2]);
    expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  for (final spoken in [false, true]) {
    testWidgets(
      'End from system error does not flash cleared chat: spoken=$spoken',
      (tester) async {
        final repo = SpeakingFakeRepository()
          ..snapshot = testSession([
            testTurn(status: spoken ? 'COMPLETED' : 'FAILED', text: ''),
            if (spoken) ...[
              testTurn(id: 102, index: 2, speaker: 'STUDENT'),
              testTurn(id: 103, index: 3, status: 'FAILED', text: ''),
            ],
          ]);
        final session = await openChat(tester, repo);
        expect(find.byKey(const Key('speakingSystemNotice')), findsNothing);
        expect(
          tester
              .widget<IconButton>(find.byKey(const Key('speakingMic')))
              .onPressed,
          isNull,
        );
        expect(find.byType(AppNotificationBanner), findsOneWidget);
        final reads = repo.reportIds.length;
        await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        repo.endPending = Completer();
        if (spoken) repo.reportPending = Completer();
        await tester.tap(find.byKey(const Key('speakingConfirmEnd')));
        await tester.pumpAndSettle();
        if (spoken) {
          expect(session.state.showsReport, isTrue);
          expect(find.byKey(const Key('speakingTimeline')), findsNothing);
          expect(
            find.byKey(const Key('speakingEvaluationPending')),
            findsOneWidget,
          );
          repo.reportPending!.complete(Result.success(repo.snapshot));
          await tester.pumpAndSettle();
        } else {
          expect(session.state.showsReport, isFalse);
          expect(find.byKey(const Key('speakingSystemNotice')), findsNothing);
          expect(
            tester
                .widget<IconButton>(find.byKey(const Key('speakingMic')))
                .onPressed,
            isNull,
          );
          expect(find.byType(AppNotificationBanner), findsNothing);
          expect(repo.reportIds.length, reads);
        }
        expect(repo.ends, [42]);
        repo.endPending!.complete(
          Result.success(
            repo.snapshot.replace(status: SpeakingSessionStatus.evaluating),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingTimeline')), findsNothing);
        if (!spoken) {
          expect(find.byKey(const Key('speakingScenario-1')), findsOneWidget);
          expect(repo.reportIds.length, reads);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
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
        await _openDetail(tester, find.byKey(const Key('speakingScenario-1')));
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
        await _openDetail(
          tester,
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
    'evaluating report opens from history and supports pull refresh',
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
      repo.historyPages[0] = const Result.success(
        SpeakingReportPageResult(
          items: [
            SpeakingReportSummary(
              sessionId: 3,
              status: SpeakingSessionStatus.evaluating,
            ),
          ],
          page: 0,
          pageSize: 20,
          totalPages: 1,
          totalElements: 1,
        ),
      );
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
                path: 'history',
                builder: (_, _) => SpeakingHistoryPage(repository: repo),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => SpeakingReportPage(
                      repository: repo,
                      sessionId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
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
      expect(find.byKey(const Key('speakingSession-3')), findsNothing);
      await tester.tap(find.byKey(const Key('speakingHistoryAction')));
      await tester.pumpAndSettle();
      final historyEntry = find.byKey(const Key('speakingHistory-3'));
      repo.reportPending = Completer();
      await tester.tap(historyEntry);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final l = AppLocalizations.of(
        tester.element(find.byType(SpeakingReportPage)),
      );
      expect(
        find.byKey(const Key('speakingEvaluationPending')),
        findsOneWidget,
      );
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
      expect(find.byKey(const Key('nexlingoRefreshDots')), findsOneWidget);
      repo.reportPending!.complete(Result.success(repo.snapshot));
      await tester.pumpAndSettle();
      repo.reportPending = null;
      expect(find.text('80/100'), findsOneWidget);
      expect(find.text('72'), findsNothing);
      expect(find.byKey(const Key('speakingFluencyScore')), findsNothing);
      expect(find.byKey(const Key('speakingIntonationScore')), findsNothing);
      expect(find.text('Clear speech.'), findsOneWidget);
      expect(find.text(l.speakingDone), findsNothing);
      expect(repo.order.where((op) => op == 'report'), hasLength(2));
      expect(repo.ends, isEmpty);
      for (final systemBack in [false, true]) {
        if (systemBack) {
          await tester.tap(historyEntry);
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
        expect(historyEntry, findsOneWidget);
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

  for (final (width, scale) in [(390.0, 1.0), (320.0, 1.6), (720.0, 1.0)]) {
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
          testTurn(
            text:
                'Hello and welcome! I am David, the HR Manager here. '
                'Thank you for meeting with me today. To begin our interview, '
                'could you please introduce yourself and tell me about your '
                'educational background in software development?',
          ),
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
        await _openDetail(tester, find.byKey(const Key('speakingResume')));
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
        final audioButton = tester.widget<IconButton>(audio);
        expect((audioButton.icon as Icon).icon, Icons.volume_up_rounded);
        expect(audioButton.style!.side!.resolve({}), BorderSide.none);
        expect(audioButton.style!.alignment, Alignment.centerLeft);
        expect(audioButton.style!.padding!.resolve({}), EdgeInsets.zero);
        expect(translate, findsNothing);
        expect(
          audioButton.style!.backgroundColor!.resolve({}),
          Colors.transparent,
        );
        expect(
          audioButton.style!.overlayColor!.resolve({}),
          Colors.transparent,
        );
        await tester.ensureVisible(text);
        await tester.pumpAndSettle();
        final span = tester.widget<Text>(text).textSpan! as TextSpan;
        expect(
          span.toPlainText(includePlaceholders: false),
          answer.transcriptText,
        );
        expect(span.children!.first, isA<WidgetSpan>());
        expect(find.descendant(of: text, matching: audio), findsOneWidget);
        expect(tester.getRect(audio).left, tester.getRect(text).left);
        expect(tester.getSize(audio), const Size(28, 48));
        final audioIcon = find.descendant(
          of: audio,
          matching: find.byIcon(Icons.volume_up_rounded),
        );
        expect(
          tester.getRect(audio).right - tester.getRect(audioIcon).right,
          closeTo(8 * scale, .01),
        );
        expect(
          tester.getRect(audio).top - tester.getRect(text).top,
          lessThan(5),
        );
        expect(
          tester.getSize(bubble).width,
          lessThanOrEqualTo(
            tester.getSize(find.byKey(const Key('speakingTimeline'))).width *
                .76,
          ),
        );
        expect(find.byKey(const Key('speakingTranslation-103')), findsNothing);
        expect(translation.requests, isEmpty);
        expect(repo.prepared, [103]);
        await _capture(tester, key, '${width.toInt()}-$scale-messenger');

        final hints = find.byKey(const Key('speakingHints'));
        final hintMessage = find.byKey(const Key('speakingHintMessage'));
        final composer = find.byType(SpeakingVoiceComposer);
        final composerRect = tester.getRect(composer);
        final originalTurns = session.state.session!.turns;
        expect(repo.hintRequests, isEmpty);
        repo.hintsPending = Completer();
        await tester.tap(hints);
        await tester.pumpAndSettle();
        expect(hintMessage, findsNothing);
        expect(
          find.descendant(
            of: hints,
            matching: find.byType(CircularProgressIndicator),
          ),
          findsOneWidget,
        );
        expect(repo.hintRequests, hasLength(1));
        expect(tester.getRect(composer), composerRect);
        // Tapping again also hides a pending hint without a second request.
        await tester.tap(hints);
        await tester.pumpAndSettle();
        expect(hintMessage, findsNothing);
        repo.hintsPending!.complete(
          const Result.success([
            'Two nights, please.',
            'I would like a quiet room with a view of the city.',
            'Could you tell me what time breakfast is served?',
          ]),
        );
        await tester.pumpAndSettle();
        expect(hintMessage, findsNothing);
        await tester.tap(hints);
        await tester.pumpAndSettle();
        expect(find.text('Two nights, please.'), findsOneWidget);
        final hintShell = tester.widget<SpeakingMessageShell>(hintMessage);
        expect(hintShell.student, isTrue);
        expect(hintShell.outlined, isTrue);
        expect((hintShell.avatar as SpeakingAvatar).ai, isFalse);
        expect(
          find.descendant(of: hintMessage, matching: find.byType(Icon)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: hintMessage,
            matching: find.byType(SpeakingTypingDots),
          ),
          findsNothing,
        );
        final hintMaterial = tester.widget<Material>(
          find
              .ancestor(
                of: find.text('Two nights, please.'),
                matching: find.byType(Material),
              )
              .first,
        );
        final hintAppColors = Theme.of(
          tester.element(hintMessage),
        ).extension<AppColorScheme>()!;
        expect(hintMaterial.color, hintAppColors.primarySubtle);
        expect(
          (hintMaterial.shape! as RoundedRectangleBorder).side.color,
          hintAppColors.selectedBorder.withValues(alpha: .6),
        );
        for (final shell in find.byType(SpeakingMessageShell).evaluate()) {
          final material = find
              .descendant(
                of: find.byWidget(shell.widget),
                matching: find.byType(Material),
              )
              .first;
          final bounds = tester.getRect(material);
          expect(
            bounds.width + 44,
            lessThanOrEqualTo((width - 32) * .78 + .01),
          );
          expect(bounds.width, lessThanOrEqualTo(480));
          expect(bounds.left, greaterThanOrEqualTo(16));
          expect(bounds.right, lessThanOrEqualTo(width - 16));
        }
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
        await tester.tap(find.byKey(const Key('speakingTask')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingTaskSheet')), findsOneWidget);
        expect(find.byKey(const Key('speakingTaskGoal')), findsOneWidget);
        expect(find.text('You are checking into a hotel.'), findsOneWidget);
        expect(find.text('Ask for a room for two nights.'), findsOneWidget);
        await tester.ensureVisible(find.byKey(const Key('speakingTaskGoal')));
        await tester.pumpAndSettle();
        await _capture(tester, key, '${width.toInt()}-$scale-task-sheet');
        await tester.tap(find.byKey(const Key('speakingTaskClose')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingTaskSheet')), findsNothing);
        expect(hintMessage, findsOneWidget);
        expect(tester.getRect(composer), composerRect);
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
        expect(find.text(l10n.speakingRecordingTapStop), findsNothing);
        final micSize = tester.getSize(find.byKey(const Key('speakingMic')));
        expect(micSize, const Size(96, 56));
        expect(find.byTooltip(l10n.speakingStop), findsOneWidget);
        await _capture(tester, key, '${width.toInt()}-$scale-recording');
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
  for (final action in ['cancel', 'switch', 'card', 'empty']) {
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
      if (action == 'card') {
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
      final resumeRect = tester.getRect(
        find.byKey(const Key('speakingResume')),
      );
      final cardRect = tester.getRect(find.byType(SpeakingSessionCard));
      expect(resumeRect.width, closeTo(cardRect.width, 1));
      expect(resumeRect.height, greaterThanOrEqualTo(48));
      expect(find.byKey(const Key('speakingOngoing-1')), findsOneWidget);
      final title = tester.widget<Text>(find.text('Hotel check-in').first);
      expect(title.maxLines, 1);
      expect(title.overflow, TextOverflow.ellipsis);
      if (action != 'card') {
        await _openDetail(tester, find.byKey(const Key('speakingScenario-2')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingConflictResume')), findsOneWidget);
        final sheet = find.byType(SpeakingConflictSheet);
        expect(
          find.descendant(
            of: sheet,
            matching: find.byWidgetPredicate(
              (widget) => widget is ButtonStyleButton,
            ),
          ),
          findsNWidgets(3),
        );
        expect(
          tester.getTopLeft(find.byKey(const Key('speakingConflictCancel'))).dy,
          tester.getTopLeft(find.byKey(const Key('speakingEndAndStart'))).dy,
        );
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
      } else if (action == 'card') {
        const resumeKey = 'speakingResume';
        final duplicateTap = tester
            .widget<InkWell>(find.byKey(const Key(resumeKey)))
            .onTap!;
        await tester.tap(find.byKey(const Key(resumeKey)));
        // A queued tap cannot pop the underlying page or start another read.
        duplicateTap();
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingScenarioDetail')), findsOneWidget);
        expect(repo.reportIds, [99]);
        await _confirmDetail(tester);
        await tester.pumpAndSettle();
        expect(repo.starts, isEmpty);
        expect(repo.ends, isEmpty);
        expect(repo.recoverKeys, ['uncertain-start']);
        expect(repo.reportIds.where((id) => id == 42), [42]);
        expect(repo.reportIds.last, 42);
        expect(journal.entry!.sessionId, 42);
        expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
        expect(find.byKey(const Key('speakingTextInput')), findsNothing);
        final mic = tester.getCenter(find.byKey(const Key('speakingMic')));
        final controls = tester.getCenter(
          find.byKey(const Key('speakingVoiceControls')),
        );
        expect(mic.dx, closeTo(controls.dx, 1));
        expect(translation.requests, isEmpty);
        expect(find.byKey(const Key('speakingTranslate-10')), findsNothing);
        expect(find.text('Xin chao'), findsNothing);
        expect(translation.requests, isEmpty);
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
        final repo = SpeakingFakeRepository()
          ..endResult = Result.success(
            testSession([]).replace(status: SpeakingSessionStatus.cancelled),
          );
        final untouched = phase == 'waiting' || phase == 'recording';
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
          expect(find.byKey(const Key('speakingKeepPracticing')), findsNothing);
          expect(
            tester
                .widget<FilledButton>(
                  find.byKey(const Key('speakingConfirmEnd')),
                )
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
          expect(
            find.byKey(const Key('speakingResume')),
            untouched ? findsNothing : findsOneWidget,
          );
          expect(journal.entry?.sessionId, untouched ? isNull : 42);
          expect(session.isClosed, true);
        }
        expect(repo.ends, untouched ? [42] : isEmpty);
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
          expect(
            find.byKey(const Key('speakingResume')),
            untouched ? findsNothing : findsOneWidget,
          );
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
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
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
            fonts.resolve('MaterialIcons-Regular.otf'),
          ).readAsBytes().then(ByteData.sublistView),
        ))
        .load();
  });
  for (final (width, scale) in [(390.0, 1.0), (320.0, 1.6)]) {
    testWidgets(
      'Resume stays on detail and retries the same session at $width/$scale',
      (tester) async {
        tester.view.physicalSize = Size(width, 780);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = SpeakingFakeRepository()
          ..snapshot = testSession([
            testTurn(),
            testTurn(id: 11, index: 2, speaker: 'STUDENT'),
            testTurn(id: 12, index: 3),
          ]);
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
        repo.reportPending = Completer();
        await _openDetail(tester, resume);
        await tester.pump();
        await tester.pump();
        expect(
          find.descendant(
            of: find.byKey(const Key('speakingDetailStart')),
            matching: find.text(l10n.speakingRestoring),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('speakingScenarioDetail')), findsOneWidget);
        expect(find.byKey(const Key('speakingTimeline')), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text(l10n.speakingStarting), findsNothing);
        final session = tester
            .element(
              find.byKey(const Key('speakingTimeline'), skipOffstage: false),
            )
            .read<SpeakingSessionCubit>();
        await session.resumeSpeakingSession(42);
        await tester.pump();
        expect(repo.order.where((e) => e == 'report'), hasLength(1));
        // Finish the button's Material state transition; the spinner keeps ticking.
        await tester.pump(kThemeChangeDuration);
        await _capture(tester, key, '${width.toInt()}-$scale-resume-loading');
        repo.reportPending!.complete(
          const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'Offline',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const Key('speakingDetailStart')),
              )
              .onPressed,
          isNotNull,
        );
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byKey(const Key('speakingTimeline')), findsNothing);
        expect(find.byKey(const Key('speakingScenarioDetail')), findsOneWidget);
        expect(session.state.session?.id, 42);
        expect(session.state.failure, isNotNull);
        repo.reportPending = Completer();
        await tester.tap(find.byKey(const Key('speakingDetailStart')));
        await tester.pump();
        repo.reportPending!.complete(Result.success(repo.snapshot));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
        expect(repo.starts, isEmpty);
        expect(repo.order.where((e) => e == 'report'), hasLength(2));
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingKeepPracticing')), findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('speakingConfirmLeave')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('speakingConfirmLeave')));
        await tester.pumpAndSettle();
        expect(resume, findsOneWidget);
        expect(find.text(l10n.scenarioDiscovery), findsOneWidget);
        expect(repo.ends, isEmpty);
        expect(journal.entry?.sessionId, 42);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(repo.order.where((e) => e == 'report'), hasLength(2));
        expect(resume, findsOneWidget);
        await _capture(tester, key, '${width.toInt()}-$scale-returned-picker');
        await _openDetail(tester, resume);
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
      },
    );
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
              child: AppNotificationHost(child: child!),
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
      await _openDetail(tester, find.byKey(const Key('speakingScenario-1')));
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
      final systemNotice = find.byKey(const Key('speakingSystemNotice'));
      final systemLabel = find.text(
        AppLocalizations.of(
          tester.element(find.byType(SpeakingPage)),
        ).speakingSystemLabel,
      );
      expect(systemNotice, findsNothing);
      expect(systemLabel, findsNothing);
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('speakingMic')))
            .onPressed,
        isNull,
      );
      expect(find.byType(AppNotificationBanner), findsOneWidget);
      expect(find.byKey(const Key('speakingRetryProcessing')), findsNothing);
      expect(session.canRetryGreeting, true);
      expect(session.state.canRecord, false);
      await _capture(tester, key, '${width.toInt()}-$scale-greeting-failed');
      repo.reportPending = Completer();
      final recovery = session.foreground();
      await tester.pumpAndSettle();
      expect(session.state.phase, SpeakingPhase.recovering);
      expect(find.byType(NexLingoMascot), findsNothing);
      tester.element(find.byType(SpeakingPage)).markNeedsBuild();
      await tester.pump();
      expect(repo.processingRetries, isEmpty);
      expect(repo.starts, hasLength(1));
      expect(repo.uploads, isEmpty);
      expect(recorder.starts, 0);
      expect(session.state.canRecord, false);
      expect(_messageText(greeting.transcriptText), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '${width.toInt()}-$scale-greeting-retrying');
      repo.snapshot = testSession([greeting]);
      repo.reportPending!.complete(Result.success(repo.snapshot));
      await recovery;
      repo.reportPending = null;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(repo.starts, hasLength(1));
      expect(repo.processingRetries, isEmpty);
      expect(systemNotice, findsNothing);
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
      expect(_messageText(answer.transcriptText), findsOneWidget);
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
      expect(_messageText(answer.transcriptText), findsOneWidget);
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
        expect(find.byKey(const Key('speakingSystemNotice')), findsNothing);
        expect(
          tester
              .widget<IconButton>(find.byKey(const Key('speakingMic')))
              .onPressed,
          isNull,
        );
        expect(find.byType(AppNotificationBanner), findsOneWidget);
        expect(find.text(l10n.speakingWaiting), findsNothing);
        expect(find.text(l10n.speakingAudioPending), findsNothing);
        expect(find.text(l10n.speakingSystemLabel), findsNothing);
        expect(find.text(l10n.speakingTurnFailed), findsNothing);
        if (text.isNotEmpty) {
          expect(session.state.session!.turns.last.transcriptText, text);
          await tester.scrollUntilVisible(
            _messageText(text),
            -150,
            scrollable: find
                .descendant(
                  of: find.byKey(const Key('speakingTimeline')),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          expect(_messageText(text), findsOneWidget);
        }
        expect(find.text(l10n.speakingCheckStatus), findsNothing);
        expect(repo.processingRetries, isEmpty);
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
      if (find.byTooltip(l10n.speakingNewResponse).evaluate().isNotEmpty) {
        await tester.tap(find.byTooltip(l10n.speakingNewResponse));
        await tester.pumpAndSettle();
      }
      // Exercise user scrolling; a large jump through unmeasured, variable-height
      // slivers can correct its offset during layout instead of landing at zero.
      for (var swipe = 0; swipe < 100 && conversation.offset > 0; swipe++) {
        await tester.drag(
          find.byKey(const Key('speakingTimeline')),
          Offset(0, conversation.position.viewportDimension),
        );
        await tester.pumpAndSettle();
      }
      expect(conversation.offset, 0);
      await session.reconcile();
      await tester.pumpAndSettle();
      expect(find.byTooltip(l10n.speakingNewResponse), findsNothing);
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
      await tester.tap(find.byTooltip(l10n.speakingNewResponse));
      await tester.pumpAndSettle();
      expect(conversation.position.extentAfter, lessThan(1));
      expect(find.byTooltip(l10n.speakingNewResponse), findsNothing);
      expect(find.byKey(const Key('speakingTextInput')), findsNothing);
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
      expect(find.byKey(const Key('speakingKeepPracticing')), findsNothing);
      expect(find.text(l10n.speakingStay), findsNothing);
      final leaveRect = tester.getRect(
        find.byKey(const Key('speakingConfirmLeave')),
      );
      final endRect = tester.getRect(
        find.byKey(const Key('speakingConfirmEnd')),
      );
      expect(leaveRect.top, endRect.top);
      expect(leaveRect.right, lessThan(endRect.left));
      expect(leaveRect.width, closeTo(endRect.width, 1));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(repo.ends, isEmpty);
      expect(find.byKey(const Key('speakingTimeline')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      final confirmEnd = find.byKey(const Key('speakingConfirmEnd'));
      await tester.ensureVisible(confirmEnd);
      await tester.pumpAndSettle();
      expect(confirmEnd.hitTestable(), findsOneWidget);
      expect(tester.widget<FilledButton>(confirmEnd).onPressed, isNotNull);
      final endStyle = tester.widget<FilledButton>(confirmEnd).style!;
      expect(
        endStyle.foregroundColor!.resolve({}),
        isNot(endStyle.backgroundColor!.resolve({})),
      );
      await _capture(tester, key, '${width.toInt()}-$scale-end-confirm');
      player.stopping = Completer();
      final endAction = tester.widget<FilledButton>(confirmEnd).onPressed!;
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
      var reportReads = repo.order.where((op) => op == 'report').length;
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(repo.order.where((op) => op == 'report'), hasLength(reportReads));
      expect(session.state.failure, isNull);
      expect(find.byKey(const Key('speakingFluencyScore')), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await _capture(tester, key, '${width.toInt()}-$scale-report-idle');
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      await tester.pump(const Duration(seconds: 20));
      expect(session.state.reportPollingPaused, true);
      expect(find.text(l10n.speakingReportDelayedTitle), findsNothing);
      expect(find.text(l10n.speakingEvaluationTitle), findsOneWidget);
      expect(
        repo.order.where((op) => op == 'report'),
        hasLength(reportReads + 1),
      );
      reportReads++;
      await _capture(tester, key, '${width.toInt()}-$scale-report-delayed');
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
      expect(find.byKey(const Key('speakingFluencyScore')), findsNothing);
      expect(find.byKey(const Key('speakingIntonationScore')), findsNothing);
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
    chipTheme: theme.chipTheme.copyWith(
      labelStyle: theme.chipTheme.labelStyle?.copyWith(fontFamily: 'Roboto'),
      secondaryLabelStyle: theme.chipTheme.secondaryLabelStyle?.copyWith(
        fontFamily: 'Roboto',
      ),
    ),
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
