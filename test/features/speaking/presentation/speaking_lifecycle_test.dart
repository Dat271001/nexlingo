import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_journal.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';

import '../speaking_fakes.dart';

void main() {
  late SpeakingFakeRepository repo;
  late SpeakingFakeJournal journal;
  late SpeakingSessionCubit cubit;

  setUp(() {
    repo = SpeakingFakeRepository();
    journal = SpeakingFakeJournal();
    cubit = SpeakingSessionCubit(repository: repo, journal: journal);
  });
  tearDown(() async {
    await cubit.close();
    await repo.dispose();
  });

  Future<void> ready() async {
    await cubit.initialize();
    await cubit.start(1);
    await cubit.reconcile();
  }

  Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 20));

  test('accepted pending turn defers End and executes it once', () async {
    await ready();
    await cubit.submitRecording(
      'valid.wav',
      duration: const Duration(seconds: 2),
    );
    repo.snapshot = testSession([
      testTurn(),
      testTurn(id: 102, index: 2, speaker: 'STUDENT'),
      testTurn(id: 103, index: 3, status: 'PENDING'),
    ]);
    await cubit.reconcile();
    await cubit.endSession();
    expect(repo.ends, isEmpty);
    expect(journal.entry!.pendingEnd, true);
    expect(cubit.state.showsReport, false);
    expect(cubit.state.canRecord, false);
    repo.snapshot = testSession([
      testTurn(),
      testTurn(id: 102, index: 2, speaker: 'STUDENT'),
      testTurn(id: 103, index: 3),
    ]);
    repo.send(const SpeakingDoneEvent(42, 103));
    await tick();
    expect(repo.ends, [42]);
    expect(cubit.state.session!.status, SpeakingSessionStatus.evaluating);
    expect(journal.reports.single.sessionId, 42);
    await cubit.endSession();
    expect(repo.ends, [42]);
  });

  test(
    'unresolved upload disables End and keeps one local pending bubble',
    () async {
      await ready();
      repo.uploadPending = Completer();
      final sending = cubit.submitText('Hello');
      await tick();
      expect(cubit.canEnd, false);
      expect(cubit.state.localMessage!.text, 'Hello');
      expect(cubit.state.localMessage!.turnId, isNull);
      expect(cubit.state.session!.studentTurnCount, 0);
      await cubit.endSession();
      expect(repo.ends, isEmpty);
      repo.uploadPending!.complete(
        const Result.success(
          SpeakingInputAccepted(
            turnId: 102,
            status: SpeakingTurnStatus.pending,
            transcript: 'Hello',
          ),
        ),
      );
      await sending;
      expect(cubit.state.localMessage!.turnId, 102);
    },
  );

  test('deferred switch locks Start until active check completes', () async {
    repo.snapshot = testSession([
      testTurn(),
      testTurn(id: 102, index: 2, speaker: 'STUDENT'),
      testTurn(id: 103, index: 3, status: 'PENDING'),
    ]);
    repo.activeCandidates = [repo.snapshot];
    await cubit.initialize();
    expect(
      await cubit.endAndStartNew(2, 42),
      true,
      reason: '${cubit.state.phase}: ${cubit.state.failure}',
    );
    expect(journal.entry!.pendingEnd, true);
    expect(repo.starts, isEmpty);

    repo.snapshot = testSession([
      testTurn(),
      testTurn(id: 102, index: 2, speaker: 'STUDENT'),
      testTurn(id: 103, index: 3),
    ]);
    repo.activePending = Completer();
    repo.send(const SpeakingDoneEvent(42, 103));
    await tick();
    expect(repo.ends, [42]);
    expect(cubit.state.switching, true);
    await cubit.start(99);
    expect(repo.starts, isEmpty);

    repo.activePending!.complete(const Result.success([]));
    await tick();
    expect(repo.starts.single.$1, 2);
    expect(cubit.state.switching, false);
    expect(journal.entry!.pendingEnd, false);
  });

  test('evaluation retry 404 clears matching stale session', () async {
    repo.snapshot = testSession(
      [],
    ).replace(status: SpeakingSessionStatus.evaluationFailed);
    repo.activeCandidates = [repo.snapshot];
    await cubit.initialize();
    await cubit.resumeSpeakingSession(42);
    repo.activeCandidates = [];
    repo.retryResult = const Result.failure(
      AppFailure(
        code: AppErrorCode.server,
        message: 'Missing',
        cause: SpeakingError(httpStatus: 404),
      ),
    );

    await cubit.retryProcessing();
    expect(repo.sessionRetries, [42]);
    expect(cubit.state.session, isNull);
    expect(journal.entry, isNull);
    expect(journal.reports, isEmpty);
    expect(repo.activeCalls, 3);
    expect(repo.starts, isEmpty);
  });

  test(
    'short audio never reaches upload or creates a student bubble',
    () async {
      await ready();
      await cubit.submitRecording(
        'short.wav',
        duration: const Duration(milliseconds: 100),
      );
      expect(repo.uploads, isEmpty);
      expect(cubit.state.localMessage, isNull);
      expect(cubit.state.canRecord, true);
    },
  );

  test(
    'audio event attaches to existing text-final ID without duplicates',
    () async {
      await cubit.initialize();
      await cubit.start(1);
      final turn = testTurn(text: 'Hello', audio: 'PENDING');
      repo.send(SpeakingTurnEvent(turn, textFinal: true));
      repo.send(SpeakingTurnEvent(turn, textFinal: true));
      expect(cubit.state.session!.turns, hasLength(1));
      expect(cubit.state.session!.turns.single.transcriptText, 'Hello');
      repo.send(const SpeakingAudioEvent(10, 'https://example.test/audio.mp3'));
      expect(
        cubit.state.session!.turns.single.audioStatus,
        SpeakingAudioStatus.ready,
      );
      expect(
        cubit.state.session!.turns.single.audioUrl,
        'https://example.test/audio.mp3',
      );
      expect(repo.ends, isEmpty);
    },
  );

  test(
    'report references survive restart but never fabricate active history',
    () async {
      journal.reports = const [
        SpeakingReportReference(9, 2, SpeakingSessionStatus.evaluating),
      ];
      await cubit.initialize();
      await cubit.start(1);
      expect(repo.starts, hasLength(1));
      expect(journal.reports.single.sessionId, 9);
      expect(cubit.state.session!.id, 42);
      await cubit.close();
      cubit = SpeakingSessionCubit(repository: repo, journal: journal);
      await cubit.initialize();
      expect(
        cubit.state.activeSessions.any((s) => s.id == 9 && s.hasReport),
        false,
      );
      expect(journal.reports.single.sessionId, 9);
      expect(cubit.state.resumeCandidate!.sessionId, 42);
    },
  );

  test(
    'missing report clears only matching reference and refreshes active',
    () async {
      journal.reports = const [
        SpeakingReportReference(9, 2, SpeakingSessionStatus.evaluating),
        SpeakingReportReference(8, 3, SpeakingSessionStatus.evaluationFailed),
      ];
      repo.activeCandidates = [
        const SpeakingSession(
          id: 9,
          scenarioId: 2,
          status: SpeakingSessionStatus.evaluating,
          turns: [],
        ),
      ];
      await cubit.initialize();
      repo.reportPending = Completer();
      final opening = cubit.resumeSpeakingSession(9);
      await tick();
      repo.activeCandidates = [];
      repo.reportPending!.complete(
        const Result.failure(
          AppFailure(
            code: AppErrorCode.server,
            message: 'Missing',
            cause: SpeakingError(httpStatus: 404),
          ),
        ),
      );
      await opening;
      expect(cubit.state.session, isNull);
      expect(journal.reports.map((r) => r.sessionId), [8]);
      expect(repo.starts, isEmpty);
      expect(repo.activeCalls, 3);
    },
  );

  test(
    'confirmed empty completion clears resume state without a report',
    () async {
      await ready();
      repo.endResult = Result.success(
        repo.snapshot.replace(status: SpeakingSessionStatus.completed),
      );
      await cubit.endSession();
      expect(repo.ends, [42]);
      expect(cubit.state.session, isNull);
      expect(cubit.state.resumeCandidate, isNull);
      expect(journal.entry, isNull);
      expect(journal.reports, isEmpty);
    },
  );

  test(
    'acknowledged zero-turn End exits without inventing an evaluation status',
    () async {
      await ready();
      repo.endResult = Result.success(
        repo.snapshot.replace(status: SpeakingSessionStatus.unknown),
      );
      await cubit.endSession();
      expect(repo.ends, [42]);
      expect(journal.entry, isNull);
      expect(cubit.state.failure, isNull);
      expect(cubit.state.session, isNull);
      expect(journal.reports, isEmpty);
    },
  );

  for (final greeting in ['absent', 'pending', 'completed', 'failed']) {
    test(
      'End with $greeting greeting only calls End and returns to picker',
      () async {
        await cubit.initialize();
        await cubit.start(1);
        if (greeting != 'absent') {
          repo.send(
            SpeakingTurnEvent(
              testTurn(
                status: greeting.toUpperCase(),
                text: greeting == 'completed' ? 'Hello' : '',
              ),
            ),
          );
          await tick();
        }
        final reportsBefore = repo.reportIds.length;
        final activeBefore = repo.activeCalls;
        final states = <SpeakingSessionState>[];
        final sub = cubit.stream.listen(states.add);
        repo.endPending = Completer();
        final end = cubit.endSession();
        await tick();
        await cubit.endSession();
        expect(repo.ends, [42]);
        expect(cubit.state.phase, SpeakingPhase.ending);
        if (greeting == 'failed') {
          expect(cubit.state.failure, isNotNull);
          expect(
            states
                .where((s) => s.phase == SpeakingPhase.ending)
                .every((s) => s.failure != null),
            isTrue,
          );
        }
        expect(cubit.state.showsReport, false);
        expect(cubit.state.canRecord, false);
        repo.endPending!.complete(
          Result.success(
            repo.snapshot.replace(status: SpeakingSessionStatus.evaluating),
          ),
        );
        await end;
        await tick();
        expect(cubit.state.phase, SpeakingPhase.initial);
        expect(cubit.state.session, isNull);
        expect(cubit.state.resumeCandidate, isNull);
        expect(journal.entry, isNull);
        expect(journal.reports, isEmpty);
        expect(repo.reportIds, hasLength(reportsBefore));
        expect(repo.activeCalls, activeBefore);
        expect(states.any((state) => state.showsReport), false);
        expect(repo.streams.every((stream) => !stream.hasListener), true);
        repo.send(SpeakingTurnEvent(testTurn()));
        await tick();
        expect(cubit.state.session, isNull);
        await cubit.start(greeting == 'completed' ? 1 : 2);
        expect(repo.starts, hasLength(2));
        expect(repo.reportIds, hasLength(reportsBefore));
        await sub.cancel();
      },
    );
  }

  test(
    'zero-turn End timeout stays recoverable without report or automatic replay',
    () async {
      await ready();
      final reportsBefore = repo.reportIds.length;
      repo.endResult = const Result.failure(
        AppFailure(code: AppErrorCode.timeout, message: 'timeout'),
      );
      await cubit.endSession();
      expect(cubit.state.showsReport, false);
      expect(cubit.state.failure, isNotNull);
      expect(journal.entry!.endRequested, true);
      await cubit.suspend();
      await cubit.foreground();
      expect(repo.reportIds, hasLength(reportsBefore));
      expect(repo.ends, [42]);
      repo.endResult = Result.success(
        repo.snapshot.replace(status: SpeakingSessionStatus.completed),
      );
      await cubit.retryMutation();
      expect(repo.ends, [42, 42]);
      expect(repo.reportIds, hasLength(reportsBefore));
      expect(cubit.state.session, isNull);
    },
  );

  test(
    'accepted learner input not yet in snapshot still uses normal End flow',
    () async {
      await ready();
      await cubit.submitText('Hello');
      final reportsBefore = repo.reportIds.length;
      await cubit.endSession();
      expect(repo.reportIds, hasLength(reportsBefore + 1));
      expect(repo.ends, isEmpty);
      expect(journal.entry!.pendingEnd, true);
    },
  );

  test(
    'suspending before empty End sends no request or false success',
    () async {
      await ready();
      final reportsBefore = repo.reportIds.length;
      final ending = cubit.endSession();
      await cubit.suspend();
      await ending;
      expect(repo.ends, isEmpty);
      expect(cubit.state.session!.id, 42);
      expect(cubit.state.failure, isNotNull);
      expect(cubit.state.showsReport, false);
      expect(journal.entry!.sessionId, 42);
      await cubit.foreground();
      expect(repo.reportIds, hasLength(reportsBefore));
      await cubit.endSession();
      expect(repo.ends, [42]);
      expect(cubit.state.session, isNull);
    },
  );

  test('foreground during empty End does not queue another read', () async {
    await ready();
    final reportsBefore = repo.reportIds.length;
    final activeBefore = repo.activeCalls;
    repo.endPending = Completer();
    final ending = cubit.endSession();
    await tick();
    await cubit.suspend();
    await cubit.foreground();
    repo.endPending!.complete(
      Result.success(
        repo.snapshot.replace(status: SpeakingSessionStatus.evaluating),
      ),
    );
    await ending;
    await tick();
    expect(repo.ends, [42]);
    expect(repo.reportIds, hasLength(reportsBefore));
    expect(repo.activeCalls, activeBefore);
    expect(cubit.state.session, isNull);
    expect(journal.entry, isNull);
  });

  test('learner turn returned by End retains normal report flow', () async {
    await ready();
    repo.endResult = Result.success(
      testSession([
        testTurn(),
        testTurn(id: 102, index: 2, speaker: 'STUDENT'),
      ]).replace(status: SpeakingSessionStatus.evaluating),
    );
    await cubit.endSession();
    expect(repo.ends, [42]);
    expect(cubit.state.session!.id, 42);
    expect(cubit.state.showsReport, true);
    expect(journal.reports.single.sessionId, 42);
  });

  test('empty End rejects a different session identity', () async {
    await ready();
    repo.endResult = const Result.success(
      SpeakingSession(
        id: 99,
        status: SpeakingSessionStatus.completed,
        turns: [],
      ),
    );
    final reportsBefore = repo.reportIds.length;
    await cubit.endSession();
    expect(cubit.state.failure, isNotNull);
    expect(cubit.state.session!.id, 42);
    expect(journal.entry!.sessionId, 42);
    expect(repo.reportIds, hasLength(reportsBefore));
    expect(cubit.state.showsReport, false);
  });
}
