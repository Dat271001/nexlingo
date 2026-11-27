import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_repository.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_audio_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_report_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_error_feedback.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';

import '../speaking_fakes.dart';
import 'speaking_audio_recorder_test.dart' show TestSpeakingPlayer;

AppFailure audioFailure(int status, int code) => AppFailure(
  code: AppErrorCode.server,
  message: 'Audio response',
  cause: SpeakingError(httpStatus: status, code: code),
);

class _AudioRepository extends SpeakingFakeRepository
    implements SpeakingRequestScope {
  final responses = <Result<SpeakingMedia>>[];
  Completer<Result<SpeakingMedia>>? downloading;
  int cancellations = 0;
  @override
  SpeakingRepository createScope() => this;
  @override
  void cancelRequests() => cancellations++;
  @override
  Future<Result<SpeakingMedia>> prepareAudio(int sessionId, int turnId) async {
    prepared.add(turnId);
    if (downloading != null) return downloading!.future;
    return responses.isEmpty
        ? Result.success(SpeakingMedia('response-$turnId.mp3'))
        : responses.removeAt(0);
  }
}

class _ThrowingPlayer extends TestSpeakingPlayer {
  @override
  Future<Result<void>> playFromFile(String path) => throw StateError('native');
}

class _FailedStopPlayer extends TestSpeakingPlayer {
  @override
  Future<Result<void>> stop() async => Result.failure(audioFailure(500, 0));
}

void main() {
  testWidgets('slow successful report is accepted beyond the skeleton budget', (
    tester,
  ) async {
    final response = Completer<Result<SpeakingSession>>();
    final repo = SpeakingFakeRepository()..reportPending = response;
    final cubit = SpeakingReportCubit(repo, 42);
    final request = cubit.refresh();
    await tester.pump(const Duration(seconds: 4));
    expect(cubit.state.failure, isNull);
    expect(repo.reportIds, [42]);
    response.complete(
      Result.success(
        SpeakingSession(
          id: 42,
          status: SpeakingSessionStatus.completed,
          turns: [testTurn(id: 102, index: 2, speaker: 'STUDENT')],
          taskCompletionScore: 80,
        ),
      ),
    );
    await tester.pump();
    await request;
    expect(cubit.state.phase, SpeakingReportPhase.ready);
    expect(cubit.state.session!.taskCompletionScore, 80);
    expect(cubit.state.failure, isNull);
    await cubit.close();
  });

  test('dismissed shared banner does not repeat until the issue is reset', () {
    final banner = SpeakingBannerController();
    banner.show(issue: 'stream', message: 'Connection interrupted');
    expect(AppNotification.listenable.value, isNotNull);
    AppNotification.dismissCurrent();
    banner.show(issue: 'stream', message: 'Connection interrupted');
    expect(AppNotification.listenable.value, isNull);
    banner.dismiss();
    banner.show(issue: 'stream', message: 'Connection interrupted');
    expect(AppNotification.listenable.value, isNotNull);
    banner.dismiss();
  });

  for (final terminalStatus in ['SKIPPED', 'FAILED']) {
    testWidgets(
      'pending End continues when accepted input becomes $terminalStatus',
      (tester) async {
        final repo = SpeakingFakeRepository();
        final cubit = SpeakingSessionCubit(
          repository: repo,
          journal: SpeakingFakeJournal(),
        );
        await cubit.initialize();
        await cubit.start(1);
        final prior = [
          testTurn(),
          testTurn(id: 100, index: 2, speaker: 'STUDENT', text: 'Yes'),
          testTurn(id: 101, index: 3),
        ];
        repo.snapshot = testSession(prior);
        await cubit.reconcile();
        await cubit.submitRecording('next.wav');
        repo.snapshot = testSession([
          ...prior,
          testTurn(
            id: 102,
            index: 4,
            speaker: 'STUDENT',
            status: 'PENDING',
            text: '',
          ),
        ]);
        await cubit.endSession();
        expect(cubit.state.pendingEnd, isTrue);
        expect(repo.ends, isEmpty);
        final terminal = testTurn(
          id: 102,
          index: 4,
          speaker: 'STUDENT',
          status: terminalStatus,
          text: '',
        );
        repo.snapshot = testSession([...prior, terminal]);
        repo.send(SpeakingTurnEvent(terminal));
        await tester.pump();
        expect(repo.ends, [42]);
        expect(cubit.state.session!.status, SpeakingSessionStatus.evaluating);
        await tester.runAsync(() async {
          await cubit.close();
          await repo.dispose();
        });
      },
    );
  }

  testWidgets('heartbeats keep a healthy stream alive beyond 90 seconds', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository();
    final cubit = SpeakingSessionCubit(
      repository: repo,
      journal: SpeakingFakeJournal(),
    );
    await cubit.initialize();
    await cubit.start(1);
    final pending = testTurn(status: 'PENDING', text: '');
    repo.snapshot = testSession([pending]);
    repo.send(SpeakingTurnEvent(pending));
    final states = <SpeakingSessionState>[];
    final sub = cubit.stream.listen(states.add);
    for (var i = 0; i < 7; i++) {
      await tester.pump(const Duration(seconds: 15));
      repo.send(const SpeakingHeartbeatEvent());
    }
    expect(repo.reportIds, isEmpty);
    expect(repo.streams, hasLength(1));
    expect(states, isEmpty);
    expect(cubit.state.failure, isNull);
    repo.send(SpeakingTurnEvent(testTurn()));
    await tester.pump();
    expect(cubit.state.canRecord, isTrue);
    expect(repo.reportIds, isEmpty);
    await tester.runAsync(() async {
      await sub.cancel();
      await cubit.close();
      await repo.dispose();
    });
  });

  testWidgets('pending End pauses without POST and explicit check ends once', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository();
    final journal = SpeakingFakeJournal();
    final cubit = SpeakingSessionCubit(
      repository: repo,
      journal: journal,
      processingTimeout: const Duration(seconds: 4),
    );
    await cubit.initialize();
    await cubit.start(1);
    await cubit.reconcile();
    await cubit.submitRecording(
      'yes.wav',
      duration: const Duration(milliseconds: 200),
    );
    expect(repo.uploads, hasLength(1));
    repo.snapshot = testSession([
      testTurn(),
      testTurn(
        id: 102,
        index: 2,
        speaker: 'STUDENT',
        status: 'PENDING',
        text: '',
      ),
      testTurn(id: 103, index: 3, status: 'PENDING', text: ''),
    ]);
    await cubit.endSession();
    expect(journal.entry!.pendingEnd, isTrue);
    expect(repo.ends, isEmpty);
    await tester.pump(const Duration(seconds: 4));
    expect(cubit.state.processingPaused, isTrue);
    expect(cubit.state.failure, isNull);
    final requests = repo.order.length;
    await tester.pump(const Duration(minutes: 3));
    expect(repo.order, hasLength(requests));
    expect(repo.ends, isEmpty);
    repo.snapshot = testSession([
      testTurn(),
      testTurn(id: 102, index: 2, speaker: 'STUDENT', text: 'Yes'),
      testTurn(id: 103, index: 3),
    ]);
    await cubit.refreshReport();
    expect(repo.ends, [42]);
    expect(cubit.state.session!.status, SpeakingSessionStatus.evaluating);
    expect(cubit.state.processingPaused, isFalse);
    await tester.runAsync(() async {
      await cubit.close();
      await repo.dispose();
    });
  });

  test('any backend ongoing candidate can be explicitly selected', () async {
    final older = const SpeakingSession(
      id: 9,
      scenarioId: 2,
      status: SpeakingSessionStatus.ongoing,
      turns: [],
    );
    final repo = SpeakingFakeRepository()
      ..activeCandidates = [
        testSession([testTurn()]),
        older,
      ]
      ..reportResults[9] = Result.success(older);
    final cubit = SpeakingSessionCubit(
      repository: repo,
      journal: SpeakingFakeJournal(),
    );
    await cubit.initialize();
    expect(cubit.state.session, isNull);
    await cubit.resumeSpeakingSession(9);
    expect(cubit.state.session!.id, 9);
    expect(repo.reportIds, [9]);
    expect(repo.starts, isEmpty);
    expect(repo.ends, isEmpty);
    await cubit.close();
    await repo.dispose();
  });

  test('unchanged and stale snapshots reuse the current list', () {
    final current = [testTurn()];
    expect(upsertSpeakingTurns(current, [testTurn()]), same(current));
    expect(
      upsertSpeakingTurns(current, [
        testTurn(status: 'PENDING'),
      ], fromStream: true),
      same(current),
    );
    final changed = upsertSpeakingTurns(current, [testTurn(text: 'Updated')]);
    expect(changed.single.transcriptText, 'Updated');
    expect(current.single.transcriptText, 'Hello');
  });

  test('failed native stop cannot confirm silence to the recorder', () async {
    final player = _FailedStopPlayer();
    final cubit = SpeakingAudioCubit(
      repository: _AudioRepository(),
      journal: SpeakingFakeJournal(),
      player: player,
    );
    expect(await cubit.quiet(), isFalse);
    expect(cubit.state.phase, SpeakingPlaybackPhase.failure);
    await cubit.close();
    await player.states.close();
  });

  test('native interruption and error do not leave playback active', () async {
    final player = TestSpeakingPlayer();
    final cubit = SpeakingAudioCubit(
      repository: _AudioRepository(),
      journal: SpeakingFakeJournal(),
      player: player,
    );
    await cubit.play(42, 10);
    player.states.add(PlaybackState.paused);
    expect(cubit.state.phase, SpeakingPlaybackPhase.idle);
    await cubit.play(42, 10);
    player.states.add(PlaybackState.error);
    expect(cubit.state.phase, SpeakingPlaybackPhase.failure);
    player.states.add(PlaybackState.completed);
    expect(cubit.state.phase, SpeakingPlaybackPhase.failure);
    await cubit.close();
    await player.states.close();
  });

  test(
    'live report deadline cancels transport and ignores its late result',
    () async {
      final repo = _AudioRepository()..startPending = Completer();
      repo.startPending!.complete(Result.success(repo.snapshot));
      final cubit = SpeakingSessionCubit(
        repository: repo,
        journal: SpeakingFakeJournal(),
        recoveryReadTimeout: const Duration(milliseconds: 1),
        reconnectDelay: const Duration(days: 1),
      );
      await cubit.initialize();
      await cubit.start(1);
      expect(cubit.state.canRecord, isTrue);
      repo.reportPending = Completer();
      final cancellations = repo.cancellations;
      await cubit.reconcile();
      expect(repo.cancellations, cancellations + 1);
      expect(cubit.state.session!.turns.single.transcriptText, 'Hello');
      await cubit.close();
      final closed = cubit.state;
      repo.reportPending!.complete(
        Result.success(testSession([testTurn(text: 'Late')])),
      );
      await Future<void>.value();
      expect(cubit.state, same(closed));
      await repo.dispose();
    },
  );

  test('duplicate SSE history does not emit or reset ready controls', () async {
    final repo = SpeakingFakeRepository();
    final cubit = SpeakingSessionCubit(
      repository: repo,
      journal: SpeakingFakeJournal(),
    );
    await cubit.initialize();
    final reads = repo.activeCalls;
    await cubit.start(1);
    expect(repo.activeCalls, reads + 1);
    expect(repo.starts, hasLength(1));
    final greeting = testTurn(audio: 'PENDING');
    repo.send(SpeakingTurnEvent(greeting, textFinal: true));
    await Future<void>.value();
    expect(cubit.state.canRecord, isTrue);
    final states = <SpeakingSessionState>[];
    final subscription = cubit.stream.listen(states.add);
    for (var i = 0; i < 20; i++) {
      repo.send(SpeakingTurnEvent(testTurn(audio: 'PENDING'), textFinal: true));
      repo.send(const SpeakingSessionEvent(42, SpeakingSessionStatus.ongoing));
      repo.send(SpeakingTurnEvent(testTurn(status: 'PENDING', text: 'Older')));
    }
    await Future<void>.value();
    expect(states, isEmpty);
    expect(cubit.state.canRecord, isTrue);
    expect(cubit.state.session!.turns.single.transcriptText, 'Hello');
    expect(repo.reportIds, isEmpty);
    expect(repo.streams, hasLength(1));
    await subscription.cancel();
    await cubit.close();
    await repo.dispose();
  });

  testWidgets('pending audio retries reads only and eventually plays', (
    tester,
  ) async {
    final repo = _AudioRepository()
      ..responses.add(Result.failure(audioFailure(409, 8106)));
    final player = TestSpeakingPlayer();
    final cubit = SpeakingAudioCubit(
      repository: repo,
      journal: SpeakingFakeJournal(),
      player: player,
    );
    final playing = cubit.play(42, 10);
    await tester.pump();
    expect(cubit.state.phase, SpeakingPlaybackPhase.loading);
    expect(cubit.state.failure, isNull);
    await cubit.play(42, 10);
    expect(repo.prepared, [10]);
    await tester.pump(const Duration(milliseconds: 500));
    await playing;
    expect(repo.prepared, [10, 10]);
    expect(player.played, ['response-10.mp3']);
    expect(cubit.state.phase, SpeakingPlaybackPhase.playing);
    expect(repo.processingRetries, isEmpty);
    await cubit.close();
    await player.states.close();
  });

  testWidgets('pending budget stops spinner without reporting an error', (
    tester,
  ) async {
    final repo = _AudioRepository()
      ..responses.addAll(
        List.generate(3, (_) => Result.failure(audioFailure(409, 8106))),
      );
    final player = TestSpeakingPlayer();
    final cubit = SpeakingAudioCubit(
      repository: repo,
      journal: SpeakingFakeJournal(),
      player: player,
    );
    final playing = cubit.play(42, 10);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));
    await playing;
    expect(cubit.state.phase, SpeakingPlaybackPhase.pending);
    expect(cubit.state.failure, isNull);
    await tester.pump(const Duration(minutes: 1));
    expect(repo.prepared, [10, 10, 10]);
    expect(player.played, isEmpty);
    await cubit.play(42, 10);
    expect(player.played, ['response-10.mp3']);
    await cubit.close();
    await player.states.close();
  });

  testWidgets(
    'quiet cancels pending retry and ignores previous player events',
    (tester) async {
      final repo = _AudioRepository()
        ..responses.add(Result.failure(audioFailure(409, 8106)));
      final player = TestSpeakingPlayer();
      final cubit = SpeakingAudioCubit(
        repository: repo,
        journal: SpeakingFakeJournal(),
        player: player,
      );
      final playing = cubit.play(42, 10);
      await tester.pump();
      player.states.add(PlaybackState.playing);
      player.states.add(PlaybackState.completed);
      expect(cubit.state.phase, SpeakingPlaybackPhase.loading);
      await cubit.quiet();
      await playing;
      await tester.pump(const Duration(seconds: 10));
      expect(repo.prepared, [10]);
      expect(player.played, isEmpty);
      expect(cubit.state.phase, SpeakingPlaybackPhase.idle);
      await cubit.close();
      await player.states.close();
    },
  );

  testWidgets('download timeout cancels transport and releases late media', (
    tester,
  ) async {
    final repo = _AudioRepository()..downloading = Completer();
    final player = TestSpeakingPlayer();
    final cubit = SpeakingAudioCubit(
      repository: repo,
      journal: SpeakingFakeJournal(),
      player: player,
      requestTimeout: const Duration(seconds: 2),
    );
    final playing = cubit.play(42, 10);
    await tester.pump();
    final cancellations = repo.cancellations;
    await tester.pump(const Duration(seconds: 2));
    await playing;
    expect(cubit.state.phase, SpeakingPlaybackPhase.failure);
    expect(cubit.state.failure!.code, AppErrorCode.timeout);
    expect(repo.cancellations, greaterThan(cancellations));
    repo.downloading!.complete(const Result.success(SpeakingMedia('late.mp3')));
    await tester.pump();
    expect(repo.released, ['late.mp3']);
    expect(player.played, isEmpty);
    await cubit.close();
    await player.states.close();
  });

  for (final code in [8107, 8108, 8103]) {
    test(
      'audio $code does not retry GET or regenerate speech automatically',
      () async {
        final repo = _AudioRepository()
          ..responses.add(
            Result.failure(audioFailure(code == 8107 ? 409 : 404, code)),
          );
        final player = TestSpeakingPlayer();
        final cubit = SpeakingAudioCubit(
          repository: repo,
          journal: SpeakingFakeJournal(),
          player: player,
        );
        await cubit.play(42, 10);
        expect(cubit.state.phase, SpeakingPlaybackPhase.failure);
        expect(repo.prepared, [10]);
        expect(repo.processingRetries, isEmpty);
        expect(player.played, isEmpty);
        await cubit.close();
        await player.states.close();
      },
    );
  }

  test('native playback exception becomes a recoverable state', () async {
    final player = _ThrowingPlayer();
    final cubit = SpeakingAudioCubit(
      repository: _AudioRepository(),
      journal: SpeakingFakeJournal(),
      player: player,
    );
    final failure = cubit.stream.firstWhere(
      (state) => state.phase == SpeakingPlaybackPhase.failure,
    );
    await cubit.play(42, 10);
    await failure;
    expect(cubit.state.phase, SpeakingPlaybackPhase.failure);
    expect(cubit.state.failure, isNotNull);
    await cubit.close();
    await player.states.close();
  });

  testWidgets('error messages preserve backend meaning and terminal actions', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (value) {
            context = value;
            return const Scaffold();
          },
        ),
      ),
    );
    final l10n = AppLocalizations.of(context);
    expect(
      speakingFailureMessage(context, audioFailure(409, 8106)),
      l10n.speakingAudioPending,
    );
    expect(
      speakingFailureMessage(context, audioFailure(404, 8108)),
      l10n.speakingAudioUnavailable,
    );
    expect(
      speakingFailureMessage(context, audioFailure(401, 0)),
      l10n.sessionExpired,
    );
    expect(speakingFailureCanRetry(audioFailure(401, 0)), isFalse);
    expect(speakingFailureCanRetry(audioFailure(429, 6001)), isFalse);
    expect(speakingFailureCanRetry(audioFailure(409, 8107)), isTrue);
  });
}
