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
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_journal.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';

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

void main() {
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
      final player = TestSpeakingPlayer();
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
      await tester.tap(find.text('Nhan phong khach san'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('speakingStart')),
        150,
      );
      await tester.pumpAndSettle();
      await _capture(tester, key, '${width.toInt()}-$scale-setup');
      await tester.tap(find.byKey(const Key('speakingStart')));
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
      await tester.runAsync(session.reconcile);
      await tester.pumpAndSettle();
      final retryButton = find.byKey(const Key('speakingRetryProcessing'));
      await tester.ensureVisible(retryButton);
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
      await tester.runAsync(session.reconcile);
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
        await tester.runAsync(session.reconcile);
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
      await tester.runAsync(session.reconcile);
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(SpeakingPage)),
      );
      final conversation = tester
          .widget<ListView>(find.byType(ListView).first)
          .controller!;
      conversation.jumpTo(0);
      await tester.runAsync(session.reconcile);
      await tester.pumpAndSettle();
      expect(find.text(l10n.speakingNewResponse), findsNothing);
      expect(conversation.offset, 0);
      repo.snapshot = repo.snapshot.replace(
        turns: [
          ...repo.snapshot.turns,
          testTurn(id: 900, index: 22, text: 'Your reservation is confirmed.'),
        ],
      );
      await tester.runAsync(session.reconcile);
      await tester.pumpAndSettle();
      expect(conversation.offset, 0);
      await tester.tap(find.text(l10n.speakingNewResponse));
      await tester.pumpAndSettle();
      expect(conversation.position.extentAfter, lessThan(1));
      expect(find.text(l10n.speakingNewResponse), findsNothing);
      await tester.ensureVisible(find.byTooltip(l10n.speakingTextInput));
      await tester.tap(find.byTooltip(l10n.speakingTextInput));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 230);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'Please include breakfast.',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('speakingTextSend')));
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '${width.toInt()}-$scale-text-keyboard');
      repo.nextInput = 601;
      await tester.tap(find.byKey(const Key('speakingTextSend')));
      await tester.pumpAndSettle();
      tester.view.resetViewInsets();
      expect(repo.texts.single.$3, 'Please include breakfast.');
      final textTurn = testTurn(
        id: 601,
        index: 4,
        speaker: 'STUDENT',
        text: 'Please include breakfast.',
      );
      final textReply = testTurn(id: 700, index: 5);
      repo.snapshot = testSession([
        greeting,
        student,
        testTurn(id: 505, index: 3),
        textTurn,
        textReply,
      ]);
      await tester.runAsync(session.reconcile);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.speakingMic));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip(l10n.speakingHints));
      await tester.tap(find.byTooltip(l10n.speakingHints));
      await tester.pumpAndSettle();
      expect(repo.hintRequests, hasLength(1));
      expect(find.text('A room, please.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '${width.toInt()}-$scale-hints');
      await tester.tap(find.byTooltip(l10n.speakingHints));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.speakingEnd));
      await tester.pumpAndSettle();
      expect(repo.ends, isEmpty);
      final confirmEnd = find.widgetWithText(FilledButton, l10n.speakingEnd);
      await tester.ensureVisible(confirmEnd);
      await tester.pumpAndSettle();
      expect(confirmEnd.hitTestable(), findsOneWidget);
      await _capture(tester, key, '${width.toInt()}-$scale-end-confirm');
      await tester.tap(confirmEnd);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(repo.ends, [42]);
      expect(find.text(l10n.speakingEvaluating), findsOneWidget);
      await _capture(tester, key, '${width.toInt()}-$scale-report-pending');
      repo.snapshot = repo.snapshot.replace(
        status: SpeakingSessionStatus.evaluationFailed,
      );
      await tester.runAsync(session.reconcile);
      await tester.pumpAndSettle();
      expect(find.text(l10n.speakingRetrySession), findsOneWidget);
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
      await tester.runAsync(session.reconcile);
      await tester.pumpAndSettle();
      expect(
        find.text('${l10n.speakingFluencyScore}: ${l10n.speakingNotAssessed}'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, key, '${width.toInt()}-$scale-report-completed');
      await tester.scrollUntilVisible(find.text(l10n.speakingDone), 150);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(l10n.speakingDone));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.speakingDone));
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
