import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';

import '../speaking_fakes.dart';

void main() {
  late SpeakingFakeRepository repo;
  late SpeakingFakeJournal journal;
  late SpeakingSessionCubit cubit;
  const timeout = AppFailure(code: AppErrorCode.timeout, message: 'Timeout');

  Future<void> start() async {
    repo = SpeakingFakeRepository();
    journal = SpeakingFakeJournal();
    cubit = SpeakingSessionCubit(
      repository: repo,
      journal: journal,
      reconnectDelay: const Duration(milliseconds: 1),
      streamWaitTimeout: const Duration(seconds: 2),
      processingTimeout: const Duration(seconds: 6),
    );
    await cubit.initialize();
    await cubit.start(1);
  }

  Future<void> finish() async {
    await TestAsyncUtils.guard(() async {
      await TestWidgetsFlutterBinding.instance.runAsync(() async {
        await cubit.close();
        await repo.dispose();
      });
    });
  }

  Future<void> greet() async {
    await cubit.reconcile();
    expect(cubit.state.canRecord, true);
  }

  Future<void> end() async {
    repo.snapshot = testSession([
      testTurn(),
      testTurn(id: 102, index: 2, speaker: 'STUDENT'),
      testTurn(id: 103, index: 3),
    ]);
    await cubit.reconcile();
    await cubit.endSession();
    repo.snapshot = cubit.state.session!;
  }

  testWidgets(
    'failed report reads retry with a shared bounded budget, never POST',
    (tester) async {
      await start();
      repo.reportResult = const Result.failure(timeout);
      repo.streams.last.add(const Result.failure(timeout));
      await tester.pump();
      expect(cubit.state.phase, SpeakingPhase.recovering);
      for (var attempt = 0; attempt < 6; attempt++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(cubit.state.phase, SpeakingPhase.failure);
      expect(repo.reportIds, hasLength(6));
      final reads = repo.reportIds.length;
      await tester.pump(const Duration(minutes: 2));
      expect(repo.reportIds, hasLength(reads));
      expect(repo.starts, hasLength(1));
      expect(repo.uploads, isEmpty);
      expect(repo.texts, isEmpty);
      expect(repo.processingRetries, isEmpty);
      expect(repo.sessionRetries, isEmpty);
      await finish();
    },
  );

  testWidgets(
    'minimal done recovers after a failed read without completing session',
    (tester) async {
      await start();
      repo.reportResult = const Result.failure(timeout);
      repo.send(const SpeakingDoneEvent(42));
      await tester.pump();
      expect(cubit.state.phase, SpeakingPhase.recovering);
      repo.reportResult = null;
      await tester.pump(const Duration(milliseconds: 1));
      expect(cubit.state.phase, SpeakingPhase.ready);
      expect(cubit.state.session!.status, SpeakingSessionStatus.ongoing);
      expect(repo.starts, hasLength(1));
      expect(repo.reportIds, [42, 42]);
      await finish();
    },
  );

  testWidgets(
    'session-only error resolves the failure from the turn snapshot',
    (tester) async {
      await start();
      repo.snapshot = testSession([
        testTurn(status: 'FAILED', errorCode: 'SPEAKING_AUDIO_NO_SPEECH'),
      ]);
      repo.send(const SpeakingErrorEvent(42));
      await tester.pump();
      expect(cubit.state.phase, SpeakingPhase.failure);
      expect(
        (cubit.state.failure!.cause as SpeakingError).symbolicCode,
        'SPEAKING_AUDIO_NO_SPEECH',
      );
      expect(
        cubit.state.session!.turns.single.status,
        SpeakingTurnStatus.failed,
      );
      expect(repo.processingRetries, isEmpty);
      await finish();
    },
  );

  testWidgets(
    'completed target stops auto reads; explicit refresh discovers late TTS',
    (tester) async {
      await start();
      repo.snapshot = testSession([testTurn(audio: 'PENDING')]);
      repo.send(const SpeakingDoneEvent(42));
      await tester.pump();
      expect(cubit.state.canRecord, true);
      expect(cubit.state.session!.turns.single.transcriptText, 'Hello');
      final subscriptions = repo.streams.length;
      final automaticReads = repo.reportIds.length;
      repo.snapshot = testSession([testTurn(audio: 'READY')]);
      await tester.pump(const Duration(seconds: 30));
      expect(repo.reportIds, hasLength(automaticReads));
      await cubit.refreshReport();
      expect(cubit.state.audioReadyIds, contains(10));
      expect(repo.streams, hasLength(subscriptions));
      expect(repo.starts, hasLength(1));
      expect(repo.processingRetries, isEmpty);
      final reads = repo.reportIds.length;
      await tester.pump(const Duration(minutes: 1));
      expect(repo.reportIds, hasLength(reads));
      await finish();
    },
  );

  testWidgets('quiet SSE is bounded even with repeated pending snapshots', (
    tester,
  ) async {
    await start();
    final pending = testTurn(status: 'PENDING', text: '');
    repo.snapshot = testSession([pending]);
    for (var i = 0; i < 7; i++) {
      repo.send(SpeakingTurnEvent(pending));
      await tester.pump(const Duration(seconds: 1));
    }
    expect(repo.order.where((op) => op == 'report'), isNotEmpty);
    expect(cubit.state.phase, SpeakingPhase.waiting);
    expect(cubit.state.processingPaused, isTrue);
    expect(cubit.state.failure, isNull);
    expect(cubit.state.canRecord, false);
    expect(repo.streams.every((stream) => !stream.hasListener), true);
    final count = repo.order.length;
    await tester.pump(const Duration(minutes: 2));
    expect(repo.order, hasLength(count));
    expect(repo.starts, hasLength(1));
    expect(repo.uploads, isEmpty);
    // An explicit read can discover completion without replaying a mutation.
    repo.snapshot = testSession([testTurn()]);
    await cubit.retryMutation();
    expect(cubit.state.canRecord, true);
    await finish();
  });

  for (final kind in ['event', 'result', 'exception']) {
    testWidgets('$kind stream error clears waiting after canonical read', (
      tester,
    ) async {
      await start();
      await greet();
      await cubit.submitRecording('silent.wav');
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
      final acceptedKey = journal.entry!.inputKey;
      if (kind == 'event') {
        repo.send(
          const SpeakingErrorEvent(42, 102, 'SPEAKING_AUDIO_NO_SPEECH'),
        );
      } else if (kind == 'result') {
        repo.streams.last.add(const Result.failure(timeout));
      } else {
        repo.streams.last.addError(StateError('stream interrupted'));
      }
      await tester.pump();
      if (kind == 'event') expect(cubit.state.phase, SpeakingPhase.failure);
      expect(cubit.state.canRecord, false);
      expect(cubit.state.localMessage!.turnId, 102);
      expect(cubit.state.localMessage!.key, acceptedKey);
      expect(
        cubit.state.session!.turns.where((turn) => turn.id == 102),
        hasLength(1),
      );
      if (kind == 'event') {
        expect(
          (cubit.state.failure!.cause as SpeakingError).symbolicCode,
          'SPEAKING_AUDIO_NO_SPEECH',
        );
      }
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 7));
      expect(repo.uploads, hasLength(1));
      expect(journal.entry!.inputKey, acceptedKey);
      expect(journal.entry!.studentTurnId, 102);
      expect(repo.streams.every((s) => !s.hasListener), true);
      await finish();
    });
  }

  testWidgets('failed no-speech turn retains identity and specific feedback', (
    tester,
  ) async {
    await start();
    await greet();
    await cubit.submitRecording('silent.wav');
    final failed = testTurn(
      id: 102,
      index: 2,
      speaker: 'STUDENT',
      status: 'FAILED',
      text: '',
      audioAnalysisStatus: 'NO_SPEECH',
      errorCode: 'SPEAKING_AUDIO_NO_SPEECH',
    );
    repo.snapshot = testSession([testTurn(), failed]);
    repo.send(SpeakingTurnEvent(failed));
    expect(cubit.state.phase, SpeakingPhase.failure);
    await cubit.retryMutation();
    expect(cubit.state.session!.turns.last.hasNoSpeech, true);
    expect(
      (cubit.state.failure!.cause as SpeakingError).symbolicCode,
      'SPEAKING_AUDIO_NO_SPEECH',
    );
    expect(cubit.canRetryTurn(102), true);
    await cubit.submitRecording('must-not-create-another-turn.wav');
    expect(repo.uploads, hasLength(1));
    await finish();
  });

  testWidgets(
    'session EVALUATING event opens report despite a pending AI turn',
    (tester) async {
      await start();
      repo.snapshot = testSession([
        testTurn(status: 'PENDING'),
      ]).replace(status: SpeakingSessionStatus.evaluating);
      repo.send(
        const SpeakingSessionEvent(42, SpeakingSessionStatus.evaluating),
      );
      await tester.pump();
      expect(cubit.state.showsReport, true);
      expect(cubit.state.session!.taskCompletionScore, isNull);
      expect(cubit.state.canRecord, false);
      expect(repo.streams.single.hasListener, false);
      expect(repo.ends, isEmpty);
      await finish();
    },
  );

  testWidgets('report takes priority over unacknowledged upload, no replay', (
    tester,
  ) async {
    await start();
    await greet();
    repo.uploadResult = const Result.failure(timeout);
    await cubit.submitRecording('retained.wav');
    final path = journal.entry!.audioPath;
    expect(journal.entry!.unresolvedInput, true);
    repo.snapshot = repo.snapshot.replace(
      status: SpeakingSessionStatus.evaluating,
    );
    await cubit.reconcile();
    expect(cubit.state.showsReport, true);
    expect(cubit.state.pendingInput, false);
    expect(cubit.state.localMessage, isNull);
    await cubit.retryMutation();
    expect(repo.uploads, hasLength(1));
    expect(journal.entry!.audioPath, path);
    repo.snapshot = repo.snapshot.replace(
      status: SpeakingSessionStatus.completed,
    );
    await cubit.refreshReport();
    await cubit.finishSelection();
    expect(journal.entry, isNull);
    expect(journal.released, contains(path));
    expect(repo.uploads, hasLength(1));
    await finish();
  });

  testWidgets(
    'evaluating report polls and stops on completion with nullable scores',
    (tester) async {
      await start();
      await end();
      expect(cubit.state.phase, SpeakingPhase.report);
      expect(
        cubit.state.session!.turns.last.status,
        SpeakingTurnStatus.completed,
      );
      expect(cubit.state.failure, isNull);
      expect(cubit.state.showsReport, true);
      final reads = repo.order.length;
      await tester.pump(const Duration(seconds: 3));
      expect(repo.order, hasLength(reads + 1));
      await cubit.refreshReport();
      expect(cubit.state.failure, isNull);
      expect(repo.order, hasLength(reads + 2));
      await tester.pump(const Duration(seconds: 3));
      expect(repo.order, hasLength(reads + 3));
      repo.snapshot = repo.snapshot.replace(
        status: SpeakingSessionStatus.completed,
      );
      await cubit.refreshReport();
      expect(repo.order, hasLength(reads + 4));
      await tester.pump(const Duration(seconds: 9));
      expect(repo.order, hasLength(reads + 4));
      expect(cubit.state.session!.status, SpeakingSessionStatus.completed);
      expect(cubit.state.session!.xpEarned, isNull);
      expect(repo.ends, [42]);
      await finish();
    },
  );

  testWidgets('evaluating poll pauses in background and resumes one loop', (
    tester,
  ) async {
    await start();
    await end();
    await cubit.suspend();
    final reads = repo.order.length;
    await tester.pump(const Duration(seconds: 9));
    expect(repo.order, hasLength(reads));
    await cubit.foreground();
    expect(repo.order, hasLength(reads + 1));
    await tester.pump(const Duration(seconds: 3));
    expect(repo.order, hasLength(reads + 2));
    expect(cubit.state.showsReport, true);
    await finish();
  });

  testWidgets(
    'report GET error keeps result surface and refresh locks duplicates',
    (tester) async {
      await start();
      await end();
      repo.reportResult = const Result.failure(timeout);
      await cubit.refreshReport();
      expect(cubit.state.phase, SpeakingPhase.report);
      expect(cubit.state.failure, timeout);
      repo.reportPending = Completer();
      final refresh = cubit.refreshReport();
      await tester.pump();
      expect(cubit.state.reportRefreshing, true);
      final count = repo.order.length;
      await cubit.refreshReport();
      expect(repo.order, hasLength(count));
      repo.reportPending!.complete(
        Result.success(
          repo.snapshot.replace(status: SpeakingSessionStatus.completed),
        ),
      );
      await refresh;
      expect(cubit.state.reportRefreshing, false);
      expect(cubit.state.session!.status, SpeakingSessionStatus.completed);
      expect(repo.ends, [42]);
      await finish();
    },
  );

  testWidgets('200 End with ONGOING is unconfirmed, retry reads before End', (
    tester,
  ) async {
    await start();
    repo.endResult = Result.success(repo.snapshot);
    await end();
    expect(cubit.state.showsReport, true);
    expect(cubit.state.phase, SpeakingPhase.failure);
    expect(cubit.state.session!.status, SpeakingSessionStatus.ongoing);
    await cubit.refreshReport();
    expect(cubit.state.phase, SpeakingPhase.failure);
    expect(repo.ends, [42]);
    repo.snapshot = repo.snapshot.replace(
      status: SpeakingSessionStatus.evaluating,
    );
    await cubit.refreshReport();
    expect(cubit.state.phase, SpeakingPhase.report);
    expect(repo.ends, [42]);
    await finish();
  });

  testWidgets('only explicit End retry can resend an unconfirmed End', (
    tester,
  ) async {
    await start();
    repo.endResult = const Result.failure(timeout);
    await end();
    expect(cubit.state.showsReport, true);
    await cubit.refreshReport();
    expect(repo.ends, [42]);
    repo.endResult = Result.success(
      repo.snapshot.replace(status: SpeakingSessionStatus.evaluating),
    );
    await cubit.retryMutation();
    expect(repo.ends, [42, 42]);
    expect(cubit.state.session!.status, SpeakingSessionStatus.evaluating);
    await finish();
  });

  testWidgets('suspend/close cancel watchdogs and ignore stale stream events', (
    tester,
  ) async {
    await start();
    final old = repo.streams.last;
    await cubit.suspend();
    final count = repo.order.length;
    await tester.pump(const Duration(minutes: 1));
    old.add(
      const Result.success(
        SpeakingSessionEvent(42, SpeakingSessionStatus.completed),
      ),
    );
    expect(repo.order, hasLength(count));
    expect(cubit.state.showsReport, false);
    await cubit.foreground();
    expect(cubit.state.canRecord, true);
    await cubit.close();
    final afterClose = repo.order.length;
    await tester.pump(const Duration(minutes: 1));
    expect(repo.order, hasLength(afterClose));
    await finish();
  });
}
