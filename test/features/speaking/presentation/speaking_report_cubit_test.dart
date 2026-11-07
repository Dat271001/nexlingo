import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_report_cubit.dart';
import '../speaking_fakes.dart';

void main() {
  testWidgets(
    'pending polls boundedly then manual refresh reads actual report',
    (tester) async {
      final repo = SpeakingFakeRepository()
        ..snapshot = testSession([
          testTurn(),
          testTurn(id: 11, index: 2, speaker: 'STUDENT'),
        ]).replace(status: SpeakingSessionStatus.evaluating);
      final cubit = SpeakingReportCubit(repo, 42);
      await cubit.refresh();
      for (final seconds in [2, 1, 20]) {
        await tester.pump(Duration(seconds: seconds));
      }
      expect(repo.reportIds, [42, 42]);
      expect(cubit.state.pollingPaused, true);
      cubit.pause();
      cubit.resume();
      await tester.pump();
      expect(repo.reportIds, [42, 42, 42]);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(minutes: 1));
      expect(repo.reportIds, [42, 42, 42, 42]);
      expect(cubit.state.pollingPaused, true);
      repo.snapshot = SpeakingSession(
        id: 42,
        status: SpeakingSessionStatus.completed,
        turns: [testTurn(id: 11, speaker: 'STUDENT')],
        taskCompletionScore: 0,
      );
      await cubit.refresh();
      expect(cubit.state.phase, SpeakingReportPhase.ready);
      expect(cubit.state.session!.taskCompletionScore, 0);
      await cubit.close();
    },
  );
  testWidgets('background and disposal stop polling; foreground reconciles', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository()
      ..snapshot = testSession([
        testTurn(),
      ]).replace(status: SpeakingSessionStatus.evaluating);
    final cubit = SpeakingReportCubit(repo, 42);
    await cubit.refresh();
    cubit.pause();
    await tester.pump(const Duration(minutes: 1));
    expect(repo.reportIds.length, 1);
    cubit.resume();
    await tester.pump();
    expect(repo.reportIds.length, 2);
    await cubit.close();
    await tester.pump(const Duration(minutes: 1));
    expect(repo.reportIds.length, 2);
  });
  test('failed evaluation retries endpoint only explicitly', () async {
    final repo = SpeakingFakeRepository()
      ..snapshot = testSession([
        testTurn(),
      ]).replace(status: SpeakingSessionStatus.evaluationFailed);
    final cubit = SpeakingReportCubit(repo, 42);
    await cubit.refresh();
    expect(cubit.state.phase, SpeakingReportPhase.failed);
    expect(repo.sessionRetries, isEmpty);
    await cubit.retryEvaluation();
    expect(repo.sessionRetries, [42]);
    await cubit.close();
  });
  test(
    'unknown and empty completed payload never fabricate a ready report',
    () async {
      final repo = SpeakingFakeRepository()
        ..snapshot = testSession([
          testTurn(),
        ]).replace(status: SpeakingSessionStatus.completed);
      final cubit = SpeakingReportCubit(repo, 42);
      await cubit.refresh();
      expect(cubit.state.phase, SpeakingReportPhase.unavailable);
      repo.snapshot = testSession([
        testTurn(),
      ]).replace(status: SpeakingSessionStatus.unknown);
      await cubit.refresh();
      expect(cubit.state.phase, SpeakingReportPhase.unavailable);
      await cubit.close();
    },
  );
}
