import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_journal.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import '../speaking_fakes.dart';

void main() {
  late SpeakingFakeRepository repo;
  late SpeakingFakeJournal journal;
  late SpeakingSessionCubit cubit;
  const timeout = AppFailure(
    code: AppErrorCode.timeout,
    message: 'Unconfirmed',
  );
  Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 5));
  setUp(() async {
    repo = SpeakingFakeRepository();
    repo.activeCandidates = [repo.snapshot];
    journal = SpeakingFakeJournal()
      ..entry = const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'original-key',
        sessionId: 42,
        greetingTurnId: 10,
      );
    var n = 0;
    cubit = SpeakingSessionCubit(
      repository: repo,
      journal: journal,
      newKey: () => 'next-key-${++n}',
    );
    await cubit.initialize();
    await cubit.resumeSpeakingSession(42);
  });
  tearDown(() async {
    await cubit.close();
    await repo.dispose();
  });
  test(
    'text validates, freezes payload, locks duplicate Send and recovers same operation',
    () async {
      await cubit.submitText('   ');
      await cubit.submitText('x' * 4001);
      expect(repo.texts, isEmpty);
      repo.uploadPending = Completer();
      final first = cubit.submitText('  A room please  ');
      await tick();
      expect(cubit.state.canRecord, false);
      expect(journal.entry!.textPath, isNotNull);
      await cubit.submitText('different answer');
      expect(repo.texts, hasLength(1));
      repo.uploadPending!.complete(const Result.failure(timeout));
      await first;
      expect(journal.released, isEmpty);
      repo.uploadPending = null;
      await cubit.retryMutation();
      expect(repo.texts, hasLength(2));
      expect(repo.texts.first, repo.texts.last);
      expect(repo.order[repo.order.lastIndexOf('text') - 1], 'report');
      expect(journal.released, hasLength(1));
      expect(journal.entry!.textPath, isNull);
      expect(journal.entry!.studentTurnId, 102);
      expect(repo.uploads, isEmpty);
    },
  );
  test(
    'text timeout survives owner recreation without automatic POST',
    () async {
      repo.uploadResult = const Result.failure(timeout);
      await cubit.submitText('Retained original');
      final key = journal.entry!.inputKey;
      await cubit.close();
      cubit = SpeakingSessionCubit(repository: repo, journal: journal);
      await cubit.initialize();
      await cubit.resumeSpeakingSession(42);
      expect(repo.texts, hasLength(1));
      expect(cubit.state.canRecord, false);
      repo.uploadResult = null;
      await cubit.retryMutation();
      expect(repo.texts.last.$2, key);
      expect(repo.texts.last.$3, 'Retained original');
    },
  );
  test(
    'hints lock duplicate requests, retain failed key and keep conversation',
    () async {
      repo.hintsPending = Completer();
      final request = cubit.requestHints();
      await tick();
      await cubit.requestHints();
      await cubit.submitText('blocked during journal update');
      expect(repo.hintRequests, hasLength(1));
      expect(repo.texts, isEmpty);
      expect(cubit.state.session!.turns, hasLength(1));
      repo.hintsPending!.complete(const Result.failure(timeout));
      await request;
      expect(cubit.state.hintsFailure, isNotNull);
      expect(cubit.state.failure, isNull);
      repo.hintsPending = null;
      await cubit.requestHints();
      expect(repo.hintRequests.first, repo.hintRequests.last);
      expect(cubit.state.hints, ['A room, please.']);
      expect(cubit.state.hintsLoaded, true);
      expect(journal.entry!.hintKey, isNull);
      expect(cubit.state.session!.hintUsedCount, isNull);
    },
  );
  Future<void> student() async {
    repo.snapshot = testSession([
      testTurn(),
      testTurn(id: 35, index: 2, speaker: 'STUDENT'),
      testTurn(id: 36, index: 3),
    ]);
    await cubit.reconcile();
  }

  test(
    'read reconciliation cannot overwrite an in-flight text mutation',
    () async {
      repo.uploadPending = Completer();
      final send = cubit.submitText('Original');
      await tick();
      final count = repo.order.where((op) => op == 'report').length;
      await cubit.reconcile();
      expect(repo.order.where((op) => op == 'report').length, count);
      expect(cubit.state.phase, SpeakingPhase.uploading);
      repo.uploadPending!.complete(const Result.failure(timeout));
      await send;
    },
  );
  test(
    'Start recovery performs bounded reads, only explicit retry can re-POST',
    () async {
      await cubit.close();
      journal.entry = const SpeakingJournalEntry(
        scenarioId: 1,
        startKey: 'original-start-key',
      );
      repo.activeCandidates = [];
      repo.recoverResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.server,
          message: 'Not found',
          cause: SpeakingError(httpStatus: 404, code: 8103),
        ),
      );
      cubit = SpeakingSessionCubit(
        repository: repo,
        journal: journal,
        reconnectDelay: const Duration(milliseconds: 1),
      );
      await cubit.initialize();
      expect(repo.order.where((v) => v == 'recover'), hasLength(3));
      await cubit.recoverPrevious();
      expect(repo.order.where((v) => v == 'recover'), hasLength(6));
      expect(repo.starts, isEmpty);
      await cubit.retryMutation();
      expect(repo.order.where((v) => v == 'recover'), hasLength(9));
      expect(repo.starts, [(1, 'original-start-key')]);
    },
  );

  test(
    'End allows zero turns, persists intent, locks input, waits for evaluation',
    () async {
      expect(cubit.canEnd, true);
      await student();
      expect(cubit.canEnd, true);
      await cubit.endSession();
      expect(journal.entry!.endRequested, true);
      expect(repo.ends, [42]);
      expect(cubit.state.phase, SpeakingPhase.report);
      expect(cubit.state.session!.status, SpeakingSessionStatus.evaluating);
      expect(cubit.state.canRecord, false);
      await cubit.endSession();
      await cubit.submitText('blocked');
      expect(repo.ends, hasLength(1));
      expect(repo.texts, isEmpty);
      repo.snapshot = repo.snapshot.replace(
        status: SpeakingSessionStatus.completed,
      );
      await cubit.reconcile();
      expect(cubit.state.session!.xpEarned, isNull);
      await cubit.finishSelection();
      expect(journal.entry, isNull);
      expect(repo.starts, isEmpty);
    },
  );
  test(
    'End timeout recovery reads final report without repeating End',
    () async {
      await student();
      repo.endResult = const Result.failure(timeout);
      await cubit.endSession();
      expect(cubit.state.phase, SpeakingPhase.failure);
      expect(cubit.state.canRecord, false);
      repo.snapshot = repo.snapshot.replace(
        status: SpeakingSessionStatus.completed,
      );
      await cubit.retryMutation();
      expect(repo.ends, [42]);
      expect(cubit.state.phase, SpeakingPhase.report);
    },
  );
  test(
    'later failed turn has explicit processing retry, preserves IDs and no input',
    () async {
      repo.snapshot = testSession([
        testTurn(),
        testTurn(id: 75, index: 2, speaker: 'STUDENT', status: 'FAILED'),
      ]);
      await cubit.reconcile();
      expect(cubit.canRetryTurn(75), true);
      repo.retryPending = Completer();
      final retry = cubit.retryProcessing(turnId: 75);
      await tick();
      await cubit.retryProcessing(turnId: 75);
      expect(repo.processingRetries, [(42, 75)]);
      expect(cubit.state.canRecord, false);
      repo.retryPending!.complete(const Result.success(null));
      await retry;
      expect(cubit.state.session!.turns.last.id, 75);
      expect(repo.texts, isEmpty);
      expect(repo.uploads, isEmpty);
    },
  );
  test(
    'session evaluation retry does not mint Start or fabricate grades',
    () async {
      repo.snapshot = repo.snapshot.replace(
        status: SpeakingSessionStatus.evaluationFailed,
      );
      await cubit.reconcile();
      expect(cubit.canRetrySession, true);
      await cubit.retryProcessing();
      expect(repo.sessionRetries, [42]);
      expect(repo.starts, isEmpty);
      expect(cubit.state.session!.taskCompletionScore, isNull);
    },
  );
  test(
    'active candidates require choice and canonical report, no automatic Start',
    () async {
      await cubit.close();
      journal.entry = null;
      repo.activeCandidates = [repo.snapshot];
      cubit = SpeakingSessionCubit(repository: repo, journal: journal);
      await cubit.initialize();
      expect(cubit.state.activeSessions, hasLength(1));
      expect(cubit.state.session, isNull);
      await cubit.resumeSpeakingSession(repo.snapshot.id);
      expect(journal.entry!.sessionId, 42);
      expect(cubit.state.session!.id, 42);
      expect(repo.starts, isEmpty);
      expect(repo.order.last, 'report');
    },
  );
}
