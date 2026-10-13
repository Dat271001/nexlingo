import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/data/dto/speaking_dtos.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import '../speaking_fakes.dart';

void main() {
  test('limit counts unique student IDs only, and null remains unlimited', () {
    final student = testTurn(id: 11, index: 2, speaker: 'STUDENT');
    final session = testSession([testTurn(), student, student]);
    expect(session.studentTurnCount, 1);
    expect(session.remainingStudentTurns, isNull);
    expect(session.replace(studentTurnLimit: 2).remainingStudentTurns, 1);
    expect(session.replace(studentTurnLimit: 1).canSubmit, false);
    expect(session.replace(studentTurnLimit: -1).canSubmit, false);
  });

  test('start and report parse server turn limit without plan defaults', () {
    for (final limit in <int?>[null, 7]) {
      final start = SpeakingStartDto.fromJson({
        'id': 42,
        'status': 'ONGOING',
        'studentTurnLimit': limit,
        'turns': <Object>[],
      }).toDomain();
      final report = SpeakingReportDto.fromJson({
        'sessionId': 42,
        'status': 'ONGOING',
        'studentTurnLimit': limit,
        'turns': <Object>[],
      }).toDomain();
      expect(start.studentTurnLimit, limit);
      expect(report.studentTurnLimit, limit);
    }
  });

  testWidgets(
    'SSE limit blocks text and mic without preventing response or End',
    (tester) async {
      final repo = SpeakingFakeRepository();
      final cubit = SpeakingSessionCubit(
        repository: repo,
        journal: SpeakingFakeJournal(),
      );
      await cubit.initialize();
      await cubit.start(131);
      repo.send(
        const SpeakingSessionEvent(
          42,
          SpeakingSessionStatus.ongoing,
          studentTurnLimit: 0,
          turnLimitIncluded: true,
        ),
      );
      await tester.pump();
      expect(cubit.state.turnLimitReached, true);
      expect(cubit.state.canRecord, false);
      await cubit.submitText('Not sent');
      await cubit.submitRecording('not-sent.wav');
      expect(repo.texts, isEmpty);
      expect(repo.uploads, isEmpty);
      repo.send(const SpeakingSessionEvent(42, SpeakingSessionStatus.ongoing));
      await tester.pump();
      expect(cubit.state.session!.studentTurnLimit, 0);
      repo.send(
        const SpeakingSessionEvent(
          42,
          SpeakingSessionStatus.ongoing,
          turnLimitIncluded: true,
        ),
      );
      await tester.pump();
      expect(cubit.state.session!.studentTurnLimit, isNull);
      await tester.runAsync(() async {
        await cubit.close();
        await repo.dispose();
      });
    },
  );

  testWidgets('8116 clears rejected input, blocks resubmit and permits End', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository()
      ..uploadResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.server,
          message: 'Limit',
          cause: SpeakingError(httpStatus: 403, code: 8116),
        ),
      );
    final journal = SpeakingFakeJournal();
    final cubit = SpeakingSessionCubit(repository: repo, journal: journal);
    await cubit.initialize();
    await cubit.start(131);
    await cubit.reconcile();
    await cubit.submitText('My answer');
    expect(repo.texts, hasLength(1));
    expect(cubit.state.turnLimitReached, true);
    expect(cubit.state.localMessage, isNull);
    expect(cubit.state.pendingInput, false);
    expect(journal.entry?.unresolvedInput, false);
    await cubit.submitText('Try again');
    expect(repo.texts, hasLength(1));
    await cubit.endSession();
    expect(repo.ends, [42]);
    await tester.runAsync(() async {
      await cubit.close();
      await repo.dispose();
    });
  });

  testWidgets(
    'empty hints are cached and do not increment server count locally',
    (tester) async {
      final repo = SpeakingFakeRepository()
        ..hintsResult = const Result.success([]);
      final cubit = SpeakingSessionCubit(
        repository: repo,
        journal: SpeakingFakeJournal(),
      );
      await cubit.initialize();
      await cubit.start(131);
      await cubit.reconcile();
      final used = cubit.state.session!.hintUsedCount;
      await cubit.requestHints();
      await cubit.requestHints();
      expect(repo.hintRequests, hasLength(1));
      expect(cubit.state.hintsLoaded, true);
      expect(cubit.state.hints, isEmpty);
      expect(cubit.state.session!.hintUsedCount, used);
      await tester.runAsync(() async {
        await cubit.close();
        await repo.dispose();
      });
    },
  );

  testWidgets(
    'slow restore unblocks after bounded wait and never recreates session',
    (tester) async {
      final repo = SpeakingFakeRepository();
      repo.activeCandidates = [repo.snapshot];
      final cubit = SpeakingSessionCubit(
        repository: repo,
        journal: SpeakingFakeJournal(),
      );
      await cubit.initialize();
      repo.reportPending = Completer();
      final restoring = cubit.resumeSpeakingSession(42);
      await tester.pump();
      expect(cubit.state.restoring, true);
      await tester.pump(const Duration(seconds: 8));
      expect(cubit.state.restoring, false);
      expect(cubit.state.session!.id, 42);
      expect(cubit.state.failure, isNotNull);
      repo.reportPending!.complete(Result.success(repo.snapshot));
      await restoring;
      expect(cubit.state.failure, isNull);
      expect(repo.starts, isEmpty);
      expect(repo.texts, isEmpty);
      expect(repo.processingRetries, isEmpty);
      await tester.runAsync(() async {
        await cubit.close();
        await repo.dispose();
      });
    },
  );
}
