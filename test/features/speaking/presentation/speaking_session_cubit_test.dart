import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_journal.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_repository.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import '../speaking_fakes.dart';

Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 5));

class _SlowCleanupJournal extends SpeakingFakeJournal {
  final cleanup = Completer<void>();
  @override
  Future<void> releaseRecording(String path) async {
    released.add(path);
    await cleanup.future;
  }
}

void main() {
  test(
    'complete Start snapshot is usable without an opening SSE or report fetch',
    () async {
      final repo = SpeakingFakeRepository()..startPending = Completer();
      final cubit = SpeakingSessionCubit(
        repository: repo,
        journal: SpeakingFakeJournal(),
      );
      await cubit.initialize();
      final starting = cubit.start(1);
      repo.startPending!.complete(Result.success(repo.snapshot));
      await starting;
      expect(cubit.state.phase, SpeakingPhase.ready);
      expect(cubit.state.session!.id, 42);
      expect(cubit.state.session!.turns.single.transcriptText, 'Hello');
      expect(cubit.state.canRecord, isTrue);
      expect(cubit.state.finalTextIds, {10});
      expect(cubit.state.audioReadyIds, {10});
      expect(repo.starts, hasLength(1));
      expect(repo.streams, isEmpty);
      expect(repo.reportIds, isEmpty);
      await cubit.close();
      await repo.dispose();
    },
  );
  test(
    'transcript gate distinguishes greeting, local audio and resumed STT',
    () {
      expect(const SpeakingSessionState().awaitingStudentTranscript, isFalse);
      expect(
        SpeakingSessionState(
          session: testSession([testTurn(status: 'PENDING', text: '')]),
        ).awaitingStudentTranscript,
        isFalse,
      );
      expect(
        const SpeakingSessionState(
          localMessage: SpeakingPendingMessage(key: 'audio'),
        ).awaitingStudentTranscript,
        isTrue,
      );
      expect(
        const SpeakingSessionState(
          localMessage: SpeakingPendingMessage(key: 'text', text: 'Hello'),
        ).awaitingStudentTranscript,
        isFalse,
      );
      for (final status in ['PENDING', 'COMPLETED', 'FAILED']) {
        for (final text in ['', '   ', 'Actual transcript']) {
          final state = SpeakingSessionState(
            session: testSession([
              testTurn(),
              testTurn(
                id: 102,
                index: 2,
                speaker: 'STUDENT',
                status: status,
                text: text,
              ),
              testTurn(id: 103, index: 3, status: 'PENDING', text: ''),
            ]),
          );
          expect(
            state.awaitingStudentTranscript,
            status == 'PENDING' && text.trim().isEmpty,
            reason: '$status / "$text"',
          );
        }
      }
    },
  );

  late SpeakingFakeRepository repo;
  late SpeakingFakeJournal journal;
  late SpeakingSessionCubit cubit;
  setUp(() async {
    repo = SpeakingFakeRepository();
    journal = SpeakingFakeJournal();
    var n = 0;
    cubit = SpeakingSessionCubit(
      repository: repo,
      journal: journal,
      newKey: () => 'action-key-${++n}',
      reconnectDelay: const Duration(milliseconds: 1),
    );
    await cubit.initialize();
  });
  tearDown(() async {
    await cubit.close();
    await repo.dispose();
  });
  Future<void> greet() async {
    await cubit.start(1);
    repo.send(SpeakingTurnEvent(testTurn()));
    repo.send(const SpeakingDoneEvent(42, 10));
    await tick();
    expect(cubit.state.canRecord, true);
  }

  Future<void> failedGreeting() async {
    await cubit.start(1);
    repo.snapshot = testSession([
      testTurn(status: 'FAILED', text: 'Retained final greeting'),
    ]);
    await cubit.reconcile();
    expect(cubit.canRetryGreeting, true);
  }

  test(
    'SKIPPED immediately releases recorder without waiting for AI or using a turn',
    () async {
      await greet();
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
      await tick();
      expect(cubit.state.canRecord, isTrue);
      expect(cubit.state.localMessage, isNull);
      expect(cubit.state.session!.studentTurnCount, 0);
      expect(cubit.canRetryTurn(102), isFalse);
      expect(repo.streams.last.hasListener, isFalse);
      expect(cubit.state.failure, isNull);
    },
  );
  test(
    'restored skipped turn is ready and cancelled session has no report',
    () async {
      repo.snapshot = testSession([
        testTurn(),
        testTurn(
          id: 102,
          index: 2,
          speaker: 'STUDENT',
          status: 'SKIPPED',
          text: '',
        ),
      ]);
      repo.activeCandidates = [repo.snapshot];
      await cubit.resumeSpeakingSession(42);
      expect(cubit.state.canRecord, isTrue);
      expect(repo.streams, isEmpty);
      repo.snapshot = repo.snapshot.replace(
        status: SpeakingSessionStatus.cancelled,
      );
      repo.activeCandidates = [];
      await cubit.reconcile();
      expect(cubit.state.session, isNull);
      expect(cubit.state.phase, isNot(SpeakingPhase.report));
    },
  );
  test(
    '8119 hides all processing retry actions and prevents repeat POST',
    () async {
      await failedGreeting();
      repo.retryResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.server,
          message: 'Retry limit reached',
          cause: SpeakingError(code: 8119),
        ),
      );
      await cubit.retryGreetingProcessing();
      expect(cubit.canRetryGreeting, isFalse);
      expect(cubit.canRetryTurn(10), isFalse);
      expect(cubit.canRetrySession, isFalse);
      await cubit.retryGreetingProcessing();
      expect(repo.processingRetries, hasLength(1));
    },
  );

  test(
    'early audio readiness survives until its AI text snapshot arrives',
    () async {
      await cubit.start(1);
      repo.send(const SpeakingAudioEvent(10, '/audio/10'));
      expect(cubit.state.audioReadyIds, contains(10));
      repo.send(
        SpeakingTurnEvent(
          testTurn(status: 'PENDING', audio: 'PENDING'),
          textFinal: true,
        ),
      );
      expect(cubit.targetAi!.id, 10);
      expect(cubit.state.audioReadyIds, contains(10));
      expect(repo.starts, hasLength(1));
    },
  );

  test(
    'accepted input connects SSE before slow retained-file cleanup finishes',
    () async {
      final slow = _SlowCleanupJournal();
      await cubit.close();
      cubit = SpeakingSessionCubit(repository: repo, journal: slow);
      await cubit.initialize();
      await greet();
      final streamsBefore = repo.streams.length;
      await cubit.submitRecording('sample.wav');
      expect(slow.entry!.studentTurnId, 102);
      expect(slow.released, hasLength(1));
      expect(slow.cleanup.isCompleted, isFalse);
      expect(repo.streams.length, streamsBefore + 1);
      repo.send(
        SpeakingTurnEvent(
          testTurn(
            id: 102,
            index: 2,
            speaker: 'STUDENT',
            text: 'Fast transcript',
          ),
        ),
      );
      expect(cubit.state.session!.turns.last.transcriptText, 'Fast transcript');
      slow.cleanup.complete();
    },
  );

  test(
    'text bubble appears immediately and silent cancel preserves retry identity',
    () async {
      await greet();
      repo.uploadPending = Completer();
      final sent = cubit.submitText('A room please.');
      expect(cubit.state.localMessage!.text, 'A room please.');
      expect(cubit.state.localMessage!.turnId, isNull);
      await tick();
      repo.uploadPending!.complete(
        const Result.failure(
          AppFailure(
            code: AppErrorCode.unknown,
            message: 'cancel',
            cause: SpeakingRequestCancelled(),
          ),
        ),
      );
      await sent;
      expect(cubit.state.failure, isNull);
      expect(cubit.state.phase, isNot(SpeakingPhase.failure));
      final key = repo.texts.single.$2;
      repo.uploadPending = null;
      await cubit.retryMutation();
      expect(repo.texts.last.$2, key);
      expect(cubit.state.localMessage!.turnId, 102);
      repo.send(
        SpeakingTurnEvent(
          testTurn(
            id: 102,
            index: 2,
            speaker: 'STUDENT',
            text: 'Authoritative transcript',
          ),
        ),
      );
      expect(cubit.state.localMessage, isNull);
      expect(
        cubit.state.session!.turns.where((t) => t.id == 102),
        hasLength(1),
      );
    },
  );

  test(
    'terminal snapshot stops SSE without waiting for done or reconnecting',
    () async {
      await cubit.start(1);
      repo.send(SpeakingTurnEvent(testTurn()));
      await tick();
      expect(repo.streams.single.hasListener, false);
      expect(cubit.state.canRecord, true);
      await tick();
      expect(repo.streams, hasLength(1));
      final previous = cubit.state;
      await cubit.close();
      await cubit.close();
      repo.send(SpeakingTurnEvent(testTurn(text: 'late')));
      expect(cubit.state, same(previous));
    },
  );

  test(
    'resume during hint cancellation unlocks composer and keeps hint key',
    () async {
      await greet();
      repo.hintsPending = Completer();
      final hints = cubit.requestHints();
      await tick();
      final key = repo.hintRequests.single.$2;
      await cubit.suspend();
      await cubit.foreground();
      repo.hintsPending!.complete(
        const Result.failure(
          AppFailure(
            code: AppErrorCode.unknown,
            message: 'cancel',
            cause: SpeakingRequestCancelled(),
          ),
        ),
      );
      await hints;
      await tick();
      expect(cubit.state.hintsLoading, false);
      expect(cubit.state.hintsFailure, isNull);
      expect(cubit.state.canRecord, true);
      repo.hintsPending = null;
      await cubit.requestHints();
      expect(repo.hintRequests.last.$2, key);
      expect(repo.starts, hasLength(1));
    },
  );
  test(
    'terminal SSE during hint request detaches once and reconciles when idle',
    () async {
      await cubit.start(1);
      repo.hintsPending = Completer();
      final hints = cubit.requestHints();
      await tick();
      repo.send(SpeakingTurnEvent(testTurn()));
      expect(repo.streams.single.hasListener, false);
      repo.hintsPending!.complete(const Result.success(['A room please.']));
      await hints;
      await tick();
      expect(cubit.state.canRecord, true);
      expect(repo.streams, hasLength(1));
    },
  );
  test(
    'Start persisted before one POST; double tap does not duplicate',
    () async {
      repo.startPending = Completer();
      final first = cubit.start(1);
      await tick();
      await cubit.start(1);
      expect(journal.writes.single.startKey, 'action-key-1');
      expect(repo.starts, hasLength(1));
      repo.startPending!.complete(Result.success(testSession([])));
      await first;
      expect(journal.entry!.sessionId, 42);
    },
  );
  test(
    'greeting and two complete turns, snapshot replacement, done is not End',
    () async {
      await greet();
      var turns = [testTurn()];
      for (var i = 0; i < 2; i++) {
        repo.nextInput = 102 + i * 100;
        await cubit.submitRecording('original.wav');
        final student = testTurn(
          id: repo.nextInput,
          index: 2 + i * 2,
          speaker: 'STUDENT',
          text: 'A real fixture reply',
        );
        final ai = testTurn(
          id: 987 + i,
          index: 3 + i * 2,
          text: 'A',
          status: 'PENDING',
        );
        repo.send(SpeakingTurnEvent(student));
        repo.send(SpeakingTurnEvent(ai));
        final shorter = testTurn(
          id: 987 + i,
          index: 3 + i * 2,
          text: '',
          status: 'PENDING',
        );
        repo.send(SpeakingTurnEvent(shorter, textFinal: true));
        expect(cubit.targetAi!.id, 987 + i);
        expect(cubit.targetAi!.transcriptText, '');
        expect(cubit.state.finalTextIds, contains(987 + i));
        final complete = testTurn(id: 987 + i, index: 3 + i * 2, text: 'Reply');
        turns = [...turns, student, complete];
        repo.snapshot = testSession(turns);
        repo.send(SpeakingTurnEvent(complete));
        repo.send(SpeakingAudioEvent(987 + i, '/audio'));
        repo.send(SpeakingDoneEvent(42, 987 + i));
        await tick();
        expect(cubit.state.canRecord, true);
      }
      expect(repo.uploads, hasLength(2));
      expect(repo.streams, hasLength(3));
      expect(repo.uploads.map((e) => e.$2).toSet(), hasLength(2));
      expect(cubit.state.session!.status, SpeakingSessionStatus.ongoing);
    },
  );
  test(
    'EOF reconciles report and reconnects without another mutation',
    () async {
      await cubit.start(1);
      repo.snapshot = testSession([testTurn(status: 'PENDING')]);
      await repo.streams.last.close();
      await tick();
      await tick();
      expect(repo.order, contains('report'));
      expect(repo.streams.length, greaterThan(1));
      expect(repo.starts, hasLength(1));
      expect(repo.uploads, isEmpty);
    },
  );
  test(
    'upload timeout Retry reads report and keeps key and retained path',
    () async {
      await greet();
      repo.uploadResult = const Result.failure(
        AppFailure(code: AppErrorCode.timeout, message: 'timeout'),
      );
      await cubit.submitRecording('original.wav');
      expect(cubit.state.phase, SpeakingPhase.failure);
      expect(journal.released, isEmpty);
      repo.uploadResult = null;
      await cubit.retryMutation();
      expect(repo.uploads, hasLength(2));
      expect(repo.uploads[0], repo.uploads[1]);
      final lastUpload = repo.order.lastIndexOf('upload');
      expect(repo.order[lastUpload - 1], 'report');
      expect(journal.released, hasLength(1));
    },
  );
  test('rapid second Stop/submit while upload pending is ignored', () async {
    await greet();
    repo.uploadPending = Completer();
    final pending = cubit.submitRecording('original.wav');
    await tick();
    await cubit.submitRecording('other.wav');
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
    await pending;
  });
  test('8104 conflict cannot mint a key or retry around conflict', () async {
    await greet();
    repo.uploadResult = const Result.failure(
      AppFailure(
        code: AppErrorCode.validation,
        message: 'conflict',
        cause: SpeakingError(code: 8104),
      ),
    );
    await cubit.submitRecording('original.wav');
    await cubit.retryMutation();
    expect(repo.uploads, hasLength(1));
    expect(journal.entry!.unresolvedInput, true);
  });
  test(
    'close during recording copy releases only unjournaled copy, no POST',
    () async {
      await greet();
      journal.retainedPending = Completer();
      final pending = cubit.submitRecording('original.wav');
      await tick();
      await cubit.close();
      journal.retainedPending!.complete(const Result.success('retained.wav'));
      await pending;
      expect(journal.released, ['retained.wav']);
      expect(journal.entry!.inputKey, isNull);
      expect(repo.uploads, isEmpty);
    },
  );
  test('unknown session or failed turn cannot enable new recording', () async {
    await cubit.start(1);
    repo.snapshot = testSession([testTurn(status: 'FAILED')]);
    await cubit.reconcile();
    expect(cubit.state.canRecord, false);
    await cubit.submitRecording('blocked.wav');
    expect(repo.uploads, isEmpty);
  });
  test(
    'app recovery uses original Start key, no automatic new Start',
    () async {
      await cubit.close();
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'persisted-key',
      );
      cubit = SpeakingSessionCubit(repository: repo, journal: journal);
      repo.activeCandidates = [repo.snapshot];
      await cubit.initialize();
      await cubit.recoverPrevious();
      expect(repo.starts, isEmpty);
      expect(repo.order, contains('recover'));
      expect(journal.entry!.startKey, 'persisted-key');
    },
  );
  test(
    'close cancels subscription and ignores late previous response',
    () async {
      await cubit.start(1);
      final old = repo.streams.last;
      await cubit.close();
      expect(old.hasListener, false);
      old.add(Success(SpeakingTurnEvent(testTurn())));
      expect(cubit.state.session!.turns, isEmpty);
    },
  );

  test(
    'retry locks duplicates, keeps IDs/text, and 202 is not completion',
    () async {
      await failedGreeting();
      repo.retryPending = Completer();
      repo.reportPending = Completer();
      final retry = cubit.retryGreetingProcessing();
      await tick();
      expect(cubit.state.phase, SpeakingPhase.retrying);
      expect(cubit.state.canRecord, false);
      expect(
        cubit.state.session!.turns.single.transcriptText,
        'Retained final greeting',
      );
      await cubit.retryGreetingProcessing();
      await cubit.retryMutation();
      await cubit.submitRecording('blocked.wav');
      expect(repo.processingRetries, [(42, 10)]);
      repo.retryPending!.complete(const Result.success(null));
      await tick();
      expect(cubit.state.phase, SpeakingPhase.recovering);
      expect(cubit.state.canRecord, false);
      expect(
        cubit.state.session!.turns.single.status,
        SpeakingTurnStatus.failed,
      );
      repo.reportPending!.complete(
        Result.success(
          testSession([
            testTurn(status: 'PENDING', text: 'Retained final greeting'),
          ]),
        ),
      );
      await retry;
      await tick();
      expect(cubit.state.canRecord, false);
      expect(cubit.state.session!.id, 42);
      expect(cubit.targetAi!.id, 10);
      final complete = testTurn(text: 'Retained final greeting');
      repo.reportPending = null;
      repo.snapshot = testSession([complete]);
      final ready = cubit.stream.firstWhere((state) => state.canRecord);
      repo.send(SpeakingTurnEvent(complete, textFinal: true));
      repo.send(const SpeakingAudioEvent(10, '/audio'));
      repo.send(const SpeakingDoneEvent(42, 10));
      await ready.timeout(const Duration(seconds: 2));
      expect(cubit.state.canRecord, true);
      expect(cubit.state.session!.turns, hasLength(1));
      expect(cubit.state.session!.status, SpeakingSessionStatus.ongoing);
      expect(repo.starts, hasLength(1));
      expect(repo.uploads, isEmpty);
      expect(repo.processingRetries, [(42, 10)]);
      expect(journal.entry!.sessionId, 42);
      expect(journal.entry!.greetingTurnId, 10);
    },
  );

  test(
    'HTTP retry failure retains failed greeting and never retries itself',
    () async {
      await failedGreeting();
      repo.retryResult = const Result.failure(
        AppFailure(code: AppErrorCode.server, message: 'Retry not accepted'),
      );
      await cubit.retryGreetingProcessing();
      expect(cubit.state.phase, SpeakingPhase.failure);
      expect(cubit.targetAi!.status, SpeakingTurnStatus.failed);
      expect(cubit.targetAi!.transcriptText, 'Retained final greeting');
      expect(cubit.state.canRecord, false);
      await cubit.foreground();
      expect(repo.processingRetries, [(42, 10)]);
      expect(repo.uploads, isEmpty);
    },
  );

  test('accepted retry followed by failed report is not resubmitted', () async {
    await failedGreeting();
    await cubit.retryGreetingProcessing();
    expect(cubit.state.phase, SpeakingPhase.failure);
    expect(cubit.state.canRecord, false);
    await cubit.retryMutation(); // Read-only Check status.
    await tick();
    expect(repo.processingRetries, [(42, 10)]);
    expect(cubit.state.session!.turns, hasLength(1));
    expect(repo.uploads, isEmpty);
  });

  test(
    'retry recovery SSE reconnect never re-POSTs processing retry',
    () async {
      await failedGreeting();
      repo.snapshot = testSession([testTurn(status: 'PENDING')]);
      await cubit.retryGreetingProcessing();
      await tick();
      final first = repo.streams.last;
      await first.close();
      await tick();
      await tick();
      expect(repo.streams.last, isNot(same(first)));
      expect(repo.processingRetries, [(42, 10)]);
      repo.send(SpeakingTurnEvent(testTurn(status: 'FAILED')));
      repo.send(
        const SpeakingErrorEvent(42, 10, 'PROVIDER_OR_PROCESSING_ERROR'),
      );
      expect(cubit.state.phase, SpeakingPhase.failure);
      expect(cubit.targetAi!.id, 10);
      expect(cubit.state.canRecord, false);
      expect(repo.processingRetries, [(42, 10)]);
    },
  );

  test(
    'close during retry does not start another stream or mutation',
    () async {
      await failedGreeting();
      repo.retryPending = Completer();
      final retry = cubit.retryGreetingProcessing();
      await tick();
      final streamCount = repo.streams.length;
      await cubit.close();
      repo.retryPending!.complete(const Result.success(null));
      await retry;
      expect(repo.streams, hasLength(streamCount));
      expect(repo.processingRetries, [(42, 10)]);
    },
  );

  test('paused retry reconciles on foreground without another POST', () async {
    await failedGreeting();
    repo.retryPending = Completer();
    final retry = cubit.retryGreetingProcessing();
    await tick();
    await cubit.suspend();
    repo.snapshot = testSession([testTurn()]);
    repo.retryPending!.complete(const Result.success(null));
    await retry;
    expect(cubit.state.canRecord, false);
    await cubit.foreground();
    expect(cubit.state.canRecord, true);
    expect(repo.processingRetries, [(42, 10)]);
  });

  test(
    'greeting-only retry rejects completed greeting and failed later reply',
    () async {
      await greet();
      await cubit.retryGreetingProcessing();
      repo.snapshot = testSession([
        testTurn(),
        testTurn(id: 102, index: 2, speaker: 'STUDENT'),
        testTurn(id: 103, index: 3, status: 'FAILED'),
      ]);
      await cubit.reconcile();
      await cubit.retryGreetingProcessing();
      expect(cubit.canRetryGreeting, false);
      expect(repo.processingRetries, isEmpty);
    },
  );
}
