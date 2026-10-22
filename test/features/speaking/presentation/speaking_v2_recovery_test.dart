import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import '../speaking_fakes.dart';

void main() {
  testWidgets('stale stream snapshots cannot replace finalized text', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository();
    final cubit = SpeakingSessionCubit(
      repository: repo,
      journal: SpeakingFakeJournal(),
    );
    await cubit.initialize();
    await cubit.start(1);
    repo.send(
      SpeakingTurnEvent(
        testTurn(status: 'PENDING', text: 'Final answer', audio: 'PENDING'),
        textFinal: true,
      ),
    );
    await tester.pump();
    final finalized = cubit.state.session!.turns.single;
    repo.send(
      SpeakingTurnEvent(
        testTurn(status: 'PENDING', text: 'Final', audio: 'PENDING'),
      ),
    );
    await tester.pump();
    expect(cubit.state.session!.turns.single.transcriptText, 'Final answer');
    expect(identical(cubit.state.session!.turns.single, finalized), isTrue);
    expect(repo.starts, hasLength(1));
    await tester.runAsync(() async {
      await cubit.close();
      await repo.dispose();
    });
  });

  testWidgets(
    'explicit foreground recovery clears obsolete local failure, not real turns',
    (tester) async {
      final repo = SpeakingFakeRepository();
      final cubit = SpeakingSessionCubit(
        repository: repo,
        journal: SpeakingFakeJournal(),
        reconnectDelay: Duration.zero,
      );
      await cubit.initialize();
      await cubit.start(1);
      repo.snapshot = testSession([
        testTurn(
          status: 'FAILED',
          text: 'Persisted text',
          errorCode: 'AI_FAILED',
        ),
      ]);
      repo.send(const SpeakingErrorEvent(42, 10, 'AI_FAILED'));
      await tester.pump();
      expect(cubit.state.failure, isNotNull);
      repo.snapshot = testSession([
        testTurn(status: 'PENDING', text: 'Persisted text'),
      ]);
      await tester.runAsync(() async {
        await cubit.suspend();
        await cubit.foreground();
      });
      await tester.pump();
      expect(cubit.state.failure, isNull);
      expect(cubit.state.session!.id, 42);
      expect(
        cubit.state.session!.turns.single.transcriptText,
        'Persisted text',
      );
      expect(cubit.state.phase, isNot(SpeakingPhase.failure));
      expect(repo.starts, hasLength(1));
      expect(repo.processingRetries, isEmpty);
      await tester.runAsync(() async {
        await cubit.close();
        await repo.dispose();
      });
    },
  );

  test('duplicate stream snapshot preserves element identity', () {
    final turn = testTurn();
    final result = upsertSpeakingTurns([turn], [testTurn()]);
    expect(identical(result.single, turn), isTrue);
  });
}
