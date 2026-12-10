import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/data/dto/speaking_dtos.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';

import '../speaking_fakes.dart';
import '../speaking_fixtures.dart';

void main() {
  testWidgets('terminal corrupt input restores mic and stops waiting', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository();
    final cubit = SpeakingSessionCubit(
      repository: repo,
      journal: SpeakingFakeJournal(),
    );
    await cubit.initialize();
    await cubit.start(131);
    await cubit.reconcile();
    await cubit.submitRecording('corrupt.wav');
    repo.send(
      SpeakingTurnEvent(
        SpeakingTurnDto.fromJson({
          ...speakingTurnJson(id: 102, index: 2, speaker: 'STUDENT', text: ''),
          'status': 'SKIPPED',
          'errorCode': 'AUDIO_EMPTY_OR_CORRUPT',
          'audioAnalysisStatus': 'UNSUPPORTED_OR_CORRUPT_AUDIO',
          'evaluationStatus': 'NOT_APPLICABLE',
        }).toDomain(),
      ),
    );
    await tester.pump();
    expect(cubit.state.phase, SpeakingPhase.ready);
    expect(cubit.state.canRecord, true);
    expect(cubit.state.pendingInput, false);
    expect(cubit.state.localMessage, isNull);
    expect(cubit.state.failure?.cause, isA<SpeakingError>());
    expect(cubit.canRetryTurn(102), false);
    await tester.runAsync(() async {
      await cubit.close();
      await repo.dispose();
    });
  });

  for (final code in [5010, 5011, 5012, 4009]) {
    testWidgets(
      '$code releases rejected audio and restores mic without replay',
      (tester) async {
        final repo = SpeakingFakeRepository()
          ..uploadResult = Result.failure(
            AppFailure(
              code: AppErrorCode.validation,
              message: 'Invalid audio',
              cause: SpeakingError(httpStatus: 400, code: code),
            ),
          );
        final journal = SpeakingFakeJournal();
        final cubit = SpeakingSessionCubit(repository: repo, journal: journal);
        await cubit.initialize();
        await cubit.start(131);
        await cubit.reconcile();
        await cubit.submitRecording('invalid.wav');
        expect(repo.uploads, hasLength(1));
        expect(cubit.state.canRecord, true);
        expect(cubit.state.pendingInput, false);
        expect(cubit.state.localMessage, isNull);
        expect(journal.entry?.unresolvedInput, false);
        expect(cubit.state.turnLimitReached, false);
        await cubit.reconcile();
        expect(repo.uploads, hasLength(1));
        await tester.runAsync(() async {
          await cubit.close();
          await repo.dispose();
        });
      },
    );
  }

  testWidgets('ending a conversation without usable input allows switching', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository()
      ..endResult = Result.success(
        testSession([
          testTurn(),
        ]).replace(status: SpeakingSessionStatus.cancelled),
      );
    final cubit = SpeakingSessionCubit(
      repository: repo,
      journal: SpeakingFakeJournal(),
    );
    await cubit.initialize();
    await cubit.start(131);
    await cubit.reconcile();
    repo.activeCandidates = [repo.snapshot];
    await cubit.loadActive();
    expect(await cubit.endAndStartNew(132, 42), true);
    expect(repo.ends, [42]);
    expect(repo.starts.map((e) => e.$1), [131, 132]);
    await tester.runAsync(() async {
      await cubit.close();
      await repo.dispose();
    });
  });
}
