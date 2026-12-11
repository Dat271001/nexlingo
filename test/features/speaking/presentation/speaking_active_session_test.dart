import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_journal.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_repository.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import '../speaking_fakes.dart';

const _timeout = AppFailure(code: AppErrorCode.timeout, message: 'Timeout');
const _missingSession = Result<SpeakingSession>.failure(
  AppFailure(
    code: AppErrorCode.server,
    message: 'Missing',
    cause: SpeakingError(httpStatus: 404),
  ),
);
Future<void> _tick() => Future<void>.delayed(const Duration(milliseconds: 5));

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

  test(
    'untouched cancellation frees the next scenario without a conflict',
    () async {
      await cubit.initialize();
      await cubit.start(1);
      repo.endResult = Result.success(
        testSession([]).replace(status: SpeakingSessionStatus.cancelled),
      );
      await cubit.endSession();
      expect(cubit.state.session, isNull);
      expect(cubit.state.resumeCandidate, isNull);
      expect(journal.entry, isNull);
      await cubit.start(2);
      expect(repo.starts.map((entry) => entry.$1), [1, 2]);
    },
  );

  test(
    'suspended and disposed owners cannot start a new conversation',
    () async {
      await cubit.initialize();
      await cubit.suspend();
      await cubit.start(1);
      await cubit.close();
      await cubit.start(2);
      expect(repo.starts, isEmpty);
    },
  );

  test('untouched exit ignores a late report refresh', () async {
    await cubit.initialize();
    await cubit.start(1);
    repo.reportPending = Completer();
    final refresh = cubit.reconcile();
    await _tick();
    expect(cubit.canEnd, false);
    expect(cubit.canDiscardUntouchedSession, true);
    repo.endResult = Result.success(
      testSession([]).replace(status: SpeakingSessionStatus.cancelled),
    );
    await cubit.endSession(discardUntouched: true);
    expect(cubit.state.session, isNull);
    repo.reportPending!.complete(Result.success(testSession([testTurn()])));
    await refresh;
    expect(cubit.state.session, isNull);
    expect(journal.entry, isNull);
    expect(repo.ends, [42]);
  });

  test('backend End immediately removes the ongoing candidate', () async {
    repo.snapshot = testSession([
      testTurn(),
      testTurn(id: 11, index: 2, speaker: 'STUDENT'),
      testTurn(id: 12, index: 3),
    ]);
    repo.activeCandidates = [repo.snapshot];
    await cubit.initialize();
    await cubit.resumeSpeakingSession(42);
    expect(cubit.state.resumeCandidate?.sessionId, 42);
    expect(cubit.canDiscardUntouchedSession, false);
    final reads = repo.activeCalls;
    await cubit.endSession();
    expect(cubit.state.session?.status, SpeakingSessionStatus.evaluating);
    expect(cubit.state.resumeCandidate, isNull);
    expect(
      cubit.state.activeSessions.single.status,
      SpeakingSessionStatus.evaluating,
    );
    expect(repo.activeCalls, reads);
  });

  test(
    'active refresh replaces ongoing with backend evaluation states',
    () async {
      repo.activeCandidates = [repo.snapshot];
      await cubit.initialize();
      expect(cubit.state.resumeCandidate?.sessionId, 42);
      repo.activeCandidates = [
        repo.snapshot.replace(status: SpeakingSessionStatus.evaluating),
        const SpeakingSession(
          id: 99,
          scenarioId: 2,
          status: SpeakingSessionStatus.evaluationFailed,
          turns: [],
        ),
      ];
      await cubit.loadActive();
      expect(cubit.state.resumeCandidate, isNull);
      expect(cubit.state.activeSessions.map((s) => s.id), [42, 99]);
      expect(repo.starts, isEmpty);
      expect(repo.ends, isEmpty);
    },
  );

  test(
    'foreground after interrupted selection cannot resume old local ID',
    () async {
      repo.activeCandidates = [
        repo.snapshot,
        const SpeakingSession(
          id: 99,
          scenarioId: 2,
          status: SpeakingSessionStatus.ongoing,
          turns: [],
        ),
      ];
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 2,
        startKey: 'old',
        sessionId: 99,
      );
      await cubit.initialize();
      repo.activePending = Completer();
      final selecting = cubit.resumeSpeakingSession(42);
      await _tick();
      await cubit.suspend();
      repo.activePending!.complete(Result.success(repo.activeCandidates));
      await selecting;
      repo.activePending = null;
      await cubit.foreground();
      expect(cubit.state.session, isNull);
      expect(cubit.state.phase, SpeakingPhase.initial);
      expect(repo.reportIds, isEmpty);
      await cubit.resumeSpeakingSession(42);
      expect(repo.reportIds, [42]);
      expect(cubit.state.session!.id, 42);
      expect(repo.starts, isEmpty);
    },
  );

  test(
    'report selection storage failure cannot retry into old journal ID',
    () async {
      repo.snapshot = repo.snapshot.replace(
        status: SpeakingSessionStatus.evaluating,
      );
      repo.activeCandidates = [
        repo.snapshot,
        const SpeakingSession(
          id: 99,
          scenarioId: 2,
          status: SpeakingSessionStatus.ongoing,
          turns: [],
        ),
      ];
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 2,
        startKey: 'old',
        sessionId: 99,
      );
      await cubit.initialize();
      journal.writeResult = const Result.failure(_timeout);
      await cubit.resumeSpeakingSession(42);
      expect(cubit.state.session, isNull);
      expect(repo.reportIds, isEmpty);
      expect(journal.entry!.sessionId, 99);
      journal.writeResult = null;
      await cubit.retrySelection();
      expect(cubit.state.session!.id, 42);
      expect(repo.reportIds, [42]);
      expect(repo.starts, isEmpty);
      expect(repo.ends, isEmpty);
    },
  );

  test(
    'new Start releases retained input for backend-confirmed ended session',
    () async {
      repo.activeCandidates = [
        repo.snapshot.replace(status: SpeakingSessionStatus.evaluating),
      ];
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'old',
        sessionId: 42,
      ).input('old-input', 'retained.wav', 1);
      await cubit.initialize();
      expect(cubit.state.requiresRecovery, false);
      await cubit.start(2);
      expect(repo.starts.single.$1, 2);
      expect(journal.released, ['retained.wav']);
      expect(repo.uploads, isEmpty);
    },
  );

  test(
    'matching ID uses backend metadata without losing pending input identity',
    () async {
      repo.activeCandidates = [repo.snapshot];
      repo.snapshot = SpeakingSession(
        id: 42,
        status: SpeakingSessionStatus.ongoing,
        turns: repo.snapshot.turns,
      );
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 2,
        startKey: 'old',
        sessionId: 42,
        greetingTurnId: 88,
      ).input('original', 'retained.wav', 1);
      await cubit.initialize();
      await cubit.resumeSpeakingSession(42);
      expect(journal.entry!.scenarioId, 1);
      expect(journal.entry!.greetingTurnId, 10);
      expect(journal.entry!.inputKey, 'original');
      expect(journal.released, isEmpty);
    },
  );

  test('wrong report ID cannot restore another conversation', () async {
    repo.activeCandidates = [repo.snapshot];
    repo.reportResult = const Result.success(
      SpeakingSession(
        id: 99,
        scenarioId: 2,
        status: SpeakingSessionStatus.ongoing,
        turns: [],
      ),
    );
    await cubit.initialize();
    await cubit.resumeSpeakingSession(42);
    expect(cubit.state.session?.id, 42);
    expect(cubit.state.session?.turns, repo.activeCandidates.single.turns);
    expect(cubit.state.failure, isNotNull);
    expect(repo.reportIds, [42]);
    expect(repo.starts, isEmpty);
  });

  test(
    'zero learner replies allow explicit End but backend conflict retains session',
    () async {
      repo.activeCandidates = [
        repo.snapshot.replace(startedAt: '2026-10-01T14:00:00'),
      ];
      await cubit.initialize();
      final candidate = cubit.state.resumeCandidate!;
      expect(candidate.studentTurnCount, 0);
      expect(candidate.startedAt, '2026-10-01T14:00:00');
      expect(candidate.canEvaluateAndEndSession, true);
      repo.endResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'No contribution',
          cause: SpeakingError(httpStatus: 409),
        ),
      );
      expect(await cubit.endAndStartNew(2, 42), false);
      await cubit.resumeSpeakingSession(candidate.sessionId);
      expect(cubit.state.canRecord, true);
      expect(cubit.canEnd, true);
      await cubit.endSession();
      expect(repo.ends, [42, 42]);
      expect(cubit.state.session!.status, SpeakingSessionStatus.ongoing);
      expect(repo.starts, isEmpty);
    },
  );

  test('duplicate Continue reads once and never starts', () async {
    repo.activeCandidates = [repo.snapshot];
    await cubit.initialize();
    repo.reportPending = Completer();
    final first = cubit.resumeSpeakingSession(42);
    await _tick();
    await cubit.resumeSpeakingSession(42);
    expect(repo.reportIds, [42]);
    repo.reportPending!.complete(Result.success(repo.snapshot));
    await first;
    await cubit.resumeSpeakingSession(42);
    expect(repo.reportIds, [42]);
    expect(repo.starts, isEmpty);
  });

  test(
    'matching uncertain input keeps its key; never replays on Continue',
    () async {
      repo.activeCandidates = [repo.snapshot];
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'start',
        sessionId: 42,
      ).input('original', 'retained.wav', 1);
      await cubit.initialize();
      await cubit.resumeSpeakingSession(42);
      expect(cubit.state.session!.id, 42);
      expect(cubit.state.pendingInput, true);
      expect(journal.entry!.inputKey, 'original');
      expect(repo.uploads, isEmpty);
      expect(journal.released, isEmpty);
    },
  );

  test(
    'stale pending local input cannot block a different backend session',
    () async {
      repo.activeCandidates = [repo.snapshot];
      repo.reportResults[99] = _missingSession;
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 2,
        startKey: 'old',
        sessionId: 99,
      ).input('old-input', 'stale.wav', 1);
      await cubit.initialize();
      await cubit.resumeSpeakingSession(42);
      expect(repo.reportIds, [99, 42]);
      expect(journal.entry!.sessionId, 42);
      expect(journal.released, ['stale.wav']);
      expect(repo.uploads, isEmpty);
      expect(cubit.state.canRecord, true);
    },
  );

  test(
    'recover resolves original key through active without opening a local session',
    () async {
      repo.activeCandidates = [repo.snapshot];
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'uncertain',
      );
      await cubit.initialize();
      repo.activeCandidates = [repo.snapshot];
      await cubit.recoverPrevious();
      expect(repo.recoverKeys, ['uncertain']);
      expect(repo.activeCalls, 2);
      expect(cubit.state.session, isNull);
      expect(cubit.state.resumeCandidate!.sessionId, 42);
      expect(cubit.state.requiresRecovery, false);
      await cubit.resumeSpeakingSession(42);
      expect(repo.reportIds, [42]);
      expect(repo.starts, isEmpty);
    },
  );

  test('recover/active disagreement never opens recovered local ID', () async {
    journal.entry = const SpeakingJournalEntry(
      scenarioId: 1,
      startKey: 'uncertain',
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
    repo.activeCandidates = [repo.snapshot];
    await cubit.initialize();
    await cubit.recoverPrevious();
    expect(cubit.state.resumeCandidate!.sessionId, 42);
    expect(cubit.state.session, isNull);
    await cubit.resumeSpeakingSession(42);
    expect(repo.reportIds, contains(99));
    expect(repo.reportIds.last, 42);
    expect(repo.starts, isEmpty);
  });

  test(
    'displayed ID never becomes another active ID during reconciliation',
    () async {
      repo.activeCandidates = [repo.snapshot];
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'uncertain',
      );
      await cubit.initialize();
      final displayed = cubit.state.resumeCandidate!;
      repo.activeCandidates = [
        const SpeakingSession(
          id: 99,
          scenarioId: 2,
          status: SpeakingSessionStatus.ongoing,
          turns: [],
        ),
      ];
      await cubit.resumeSpeakingSession(displayed.sessionId);
      expect(cubit.state.session, isNull);
      expect(cubit.state.resumeCandidate!.sessionId, 99);
      expect(cubit.state.failure, isNotNull);
      expect(repo.reportIds, [42]);
      expect(repo.starts, isEmpty);
    },
  );

  test(
    'explicit Continue resolves unconfirmed End only after ongoing report',
    () async {
      repo.activeCandidates = [repo.snapshot];
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'old',
        sessionId: 42,
        endRequested: true,
      );
      await cubit.initialize();
      await cubit.resumeSpeakingSession(42);
      expect(journal.entry!.endRequested, false);
      expect(cubit.state.showsReport, false);
      expect(cubit.state.canRecord, true);
      expect(repo.ends, isEmpty);
    },
  );

  for (final status in [
    SpeakingSessionStatus.evaluating,
    SpeakingSessionStatus.evaluationFailed,
    SpeakingSessionStatus.completed,
  ]) {
    test('$status is report-only, not a Continue candidate', () async {
      repo.snapshot = testSession([
        testTurn(),
        testTurn(id: 11, index: 2, speaker: 'STUDENT'),
      ]).replace(status: status);
      repo.activeCandidates = [repo.snapshot];
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'ended',
        sessionId: 42,
        endRequested: true,
      );
      await cubit.initialize();
      expect(cubit.state.resumeCandidate, isNull);
      expect(cubit.state.requiresRecovery, false);
      await cubit.resumeSpeakingSession(42);
      expect(cubit.state.showsReport, true);
      expect(cubit.state.canRecord, false);
      expect(repo.starts, isEmpty);
    });
  }

  test(
    'both End surfaces preserve zero-turn session after backend conflict',
    () async {
      repo.activeCandidates = [
        testSession([testTurn(speaker: 'STUDENT')]),
      ];
      repo.endResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'No contribution',
          cause: SpeakingError(httpStatus: 409),
        ),
      );
      await cubit.initialize();
      expect(await cubit.endAndStartNew(2, 42), false);
      expect(repo.ends, [42]);
      repo.snapshot = repo.activeCandidates.first;
      await cubit.resumeSpeakingSession(42);
      expect(cubit.canEnd, true);
      repo.snapshot = testSession([testTurn()]);
      await cubit.endSession();
      expect(repo.ends, [42, 42]);
      expect(repo.starts, isEmpty);
    },
  );

  test(
    'backend missing or terminal session overrides ordinary local journal',
    () async {
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'old',
        sessionId: 42,
      );
      repo.snapshot = repo.snapshot.replace(
        status: SpeakingSessionStatus.completed,
      );
      repo.activeCandidates = [repo.snapshot];
      await cubit.initialize();
      expect(cubit.state.resumeCandidate, isNull);
      expect(journal.entry, isNull);
      expect(repo.starts, isEmpty);
    },
  );

  test('report 404 clears stale input, never invents Continue', () async {
    repo.reportResults[42] = _missingSession;
    journal.entry = const SpeakingJournalEntry(
      scenarioId: 1,
      startKey: 'old',
      sessionId: 42,
    ).input('same-input', 'retained.wav', 1);
    await cubit.initialize();
    expect(cubit.state.resumeCandidate, isNull);
    expect(cubit.state.requiresRecovery, false);
    expect(repo.starts, isEmpty);
    expect(journal.entry, isNull);
    expect(journal.released, ['retained.wav']);
  });

  test(
    'only first backend ONGOING is normal Continue; result sessions are separate',
    () async {
      repo.activeCandidates = [
        repo.snapshot.replace(status: SpeakingSessionStatus.evaluating),
        const SpeakingSession(
          id: 99,
          scenarioId: 2,
          status: SpeakingSessionStatus.ongoing,
          turns: [],
        ),
        repo.snapshot,
        repo.snapshot.replace(status: SpeakingSessionStatus.evaluationFailed),
      ];
      await cubit.initialize();
      expect(cubit.state.resumeCandidate!.sessionId, 99);
      await cubit.start(3);
      expect(repo.starts, isEmpty);
    },
  );

  test(
    'resume backend-only ID reads report without Start or UUID allocation',
    () async {
      await cubit.close();
      cubit = SpeakingSessionCubit(
        repository: repo,
        journal: journal,
        newKey: () => throw StateError('No UUID on resume'),
      );
      repo.activeCandidates = [repo.snapshot];
      await cubit.initialize();
      await cubit.resumeSpeakingSession(repo.snapshot.id);
      expect(cubit.state.session!.id, 42);
      expect(cubit.state.canRecord, true);
      expect(repo.order, ['report']);
      expect(repo.starts, isEmpty);
    },
  );

  test(
    'backend-only resume targets latest response, not old greeting',
    () async {
      repo.snapshot = testSession([
        testTurn(),
        testTurn(id: 12, index: 2, speaker: 'STUDENT'),
        testTurn(id: 13, index: 3),
      ]);
      repo.activeCandidates = [repo.snapshot];
      await cubit.initialize();
      await cubit.resumeSpeakingSession(repo.snapshot.id);
      expect(cubit.targetAi!.id, 13);
    },
  );

  test(
    'end then start is locked and uses one UUID for new logical Start',
    () async {
      repo.snapshot = testSession([
        testTurn(speaker: 'STUDENT'),
        testTurn(id: 11, index: 2),
      ]);
      repo.activeCandidates = [repo.snapshot];
      await cubit.initialize();
      repo.endPending = Completer();
      final switching = cubit.endAndStartNew(2, 42);
      await _tick();
      expect(cubit.state.switching, true);
      expect(await cubit.endAndStartNew(2, 42), false);
      expect(repo.ends, [42]);
      expect(repo.starts, isEmpty);
      repo.endPending!.complete(
        Result.success(
          repo.snapshot.replace(status: SpeakingSessionStatus.evaluating),
        ),
      );
      expect(await switching, true);
      expect(repo.starts.single.$1, 2);
      expect(
        repo.starts.single.$2,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
      expect(cubit.state.switching, false);
    },
  );

  test(
    'failed End keeps same session and never starts the other scenario',
    () async {
      repo.snapshot = testSession([
        testTurn(speaker: 'STUDENT'),
        testTurn(id: 11, index: 2),
      ]);
      repo.activeCandidates = [repo.snapshot];
      repo.endResult = const Result.failure(_timeout);
      await cubit.initialize();
      expect(await cubit.endAndStartNew(2, 42), false);
      expect(repo.starts, isEmpty);
      expect(journal.entry!.sessionId, 42);
      expect(journal.entry!.endRequested, true);
      expect(cubit.state.failure, isNotNull);
    },
  );

  test('legacy second ongoing prevents Start after ending current', () async {
    repo.snapshot = testSession([
      testTurn(speaker: 'STUDENT'),
      testTurn(id: 11, index: 2),
    ]);
    repo.activeCandidates = [
      repo.snapshot,
      const SpeakingSession(
        id: 99,
        scenarioId: 3,
        status: SpeakingSessionStatus.ongoing,
        turns: [],
      ),
    ];
    await cubit.initialize();
    expect(await cubit.endAndStartNew(2, 42), false);
    expect(repo.ends, [42]);
    expect(repo.starts, isEmpty);
    expect(cubit.state.resumeCandidate!.sessionId, 99);
  });

  test('refresh on picker foreground does not automatically resume', () async {
    repo.activeCandidates = [repo.snapshot];
    journal.entry = const SpeakingJournalEntry(
      scenarioId: 1,
      startKey: 'old',
      sessionId: 42,
    );
    await cubit.initialize();
    await cubit.suspend();
    await cubit.foreground();
    expect(cubit.state.session, isNull);
    expect(repo.order, isEmpty);
    expect(cubit.state.resumeCandidate!.sessionId, 42);
  });

  test(
    'cancelled active check cannot reuse prior empty result to Start',
    () async {
      await cubit.initialize();
      expect(cubit.state.activeLoaded, true);
      repo.activeResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.unknown,
          message: 'Cancelled',
          cause: SpeakingRequestCancelled(),
        ),
      );
      await cubit.start(1);
      expect(cubit.state.activeLoaded, false);
      expect(repo.starts, isEmpty);
      expect(journal.writes, isEmpty);
    },
  );

  test('stale local End cannot override backend continuation', () async {
    repo.reportResults[99] = _missingSession;
    journal.entry = const SpeakingJournalEntry(
      scenarioId: 3,
      startKey: 'old',
      sessionId: 99,
      endRequested: true,
    );
    repo.activeCandidates = [repo.snapshot];
    await cubit.initialize();
    await cubit.resumeSpeakingSession(42);
    expect(journal.entry!.sessionId, 42);
    expect(cubit.state.session!.id, 42);
    expect(repo.reportIds, [99, 42]);
    expect(repo.ends, isEmpty);
    expect(repo.starts, isEmpty);
  });
}
