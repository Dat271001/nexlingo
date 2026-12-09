import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';
import 'final_assessment_fixtures.dart';

void main() {
  late FakeFinalRepository repo;
  late FakeOnboardingRepository onboarding;
  late FinalAssessmentCubit cubit;
  setUp(() {
    repo = FakeFinalRepository();
    onboarding = FakeOnboardingRepository();
    cubit = FinalAssessmentCubit(repo, onboarding);
  });
  tearDown(() => cubit.close());
  test(
    'completion evidence survives report refresh only for its assessment',
    () async {
      const completion = FinalAssessmentCompletion(
        assessmentId: 8,
        overallCefr: 'B1',
        assessmentModel: 'BAYES_1PL_V1',
      );
      repo.access = const Result.success(finalActive);
      repo.completion = const Result.success(completion);
      expect(await cubit.complete(91), 8);
      expect(cubit.state.copyWith(busy: true).completion, same(completion));
      repo.access = const Result.success(
        FinalEligibility(eligible: false, roadmapVersion: 3, latestReportId: 8),
      );
      await cubit.refresh(force: true);
      expect(cubit.state.completion, same(completion));
      expect(cubit.state.report?.id, 8);
      repo.access = const Result.success(finalReady);
      await cubit.refresh(force: true);
      expect(cubit.state.completion, isNull);
      expect(repo.completeCalls, 1);
    },
  );
  test(
    'definite roadmap rejection permits corrected explicit submission',
    () async {
      await cubit.loadReport(8);
      repo.generate = () async => const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Invalid settings',
          cause: FinalAssessmentFailure.requestRejected,
        ),
      );
      await cubit.generateRoadmap();
      expect(cubit.state.phase, FinalAssessmentPhase.error);
      repo.generate = null;
      await cubit.generateRoadmap(
        options: const NextRoadmapOptions(dailyStudyMinutes: 30),
      );
      expect(repo.generationCalls, 2);
    },
  );
  test('options enforce minutes and achieved CEFR before mutation', () async {
    await cubit.loadReport(8);
    await cubit.generateRoadmap(
      options: const NextRoadmapOptions(targetCefr: 'A1'),
    );
    expect(repo.generationCalls, 0);
    await cubit.generateRoadmap(
      options: const NextRoadmapOptions(dailyStudyMinutes: 121),
    );
    expect(repo.generationCalls, 0);
    await cubit.generateRoadmap(
      options: const NextRoadmapOptions(
        targetCefr: 'B1',
        dailyStudyMinutes: 20,
      ),
    );
    expect(repo.generationCalls, 1);
    expect(repo.lastOptions!.targetCefr, 'B1');
  });
  test('eligibility never starts assessment and deduplicates reads', () async {
    await Future.wait([cubit.refresh(), cubit.refresh()]);
    await cubit.refresh();
    expect(cubit.state.phase, FinalAssessmentPhase.readyToStart);
    expect(repo.eligibilityCalls, 1);
    expect(repo.startCalls, 0);
  });
  test('active session takes precedence over eligibility and report', () async {
    repo.access = const Result.success(
      FinalEligibility(
        eligible: true,
        roadmapVersion: 3,
        activeSessionId: 91,
        latestReportId: 8,
      ),
    );
    await cubit.refresh();
    expect(cubit.state.phase, FinalAssessmentPhase.inProgress);
    expect(repo.reportCalls, 0);
  });
  test('old report cannot replace eligible current roadmap', () async {
    repo.access = const Result.success(
      FinalEligibility(eligible: true, roadmapVersion: 4, latestReportId: 8),
    );
    await cubit.refresh();
    expect(cubit.state.phase, FinalAssessmentPhase.readyToStart);
    expect(cubit.state.report, isNull);
  });
  test('missing roadmap version never enables start', () async {
    repo.access = const Result.success(FinalEligibility(eligible: true));
    await cubit.refresh();
    expect(cubit.state.phase, FinalAssessmentPhase.notEligible);
  });
  for (final status in ['PENDING', 'READY', 'FUTURE']) {
    test('report status $status is conservative', () async {
      repo.access = const Result.success(
        FinalEligibility(eligible: false, roadmapVersion: 3, latestReportId: 8),
      );
      repo.currentReport = finalReport(status: status);
      await cubit.refresh();
      expect(cubit.state.phase, switch (status) {
        'PENDING' => FinalAssessmentPhase.reportPending,
        'READY' => FinalAssessmentPhase.reportReady,
        _ => FinalAssessmentPhase.error,
      });
    });
  }
  test('dismissal belongs only to one roadmap version', () async {
    await cubit.refresh();
    cubit.dismissHome();
    expect(cubit.state.dismissedVersion, 3);
    repo.access = const Result.success(
      FinalEligibility(eligible: true, roadmapVersion: 4),
    );
    await cubit.refresh(force: true);
    expect(cubit.state.dismissedVersion, 3);
    expect(cubit.state.eligibility!.roadmapVersion, 4);
  });
  test('completed report recovered without repeat completion', () async {
    repo.access = const Result.success(
      FinalEligibility(eligible: false, roadmapVersion: 3),
    );
    repo.history = [finalReport()];
    expect(await cubit.complete(91), 8);
    expect(repo.completeCalls, 0);
    expect(onboarding.completeCallCount, 0);
  });
  test('uncertain completion retries only reads', () async {
    repo.access = const Result.success(finalActive);
    repo.completion = const Result.failure(finalTimeout);
    expect(await cubit.complete(91), isNull);
    expect(await cubit.complete(91), isNull);
    expect(repo.completeCalls, 1);
    repo.access = const Result.success(
      FinalEligibility(eligible: false, roadmapVersion: 3),
    );
    repo.history = [finalReport(status: 'PENDING')];
    expect(await cubit.complete(91), 8);
    expect(repo.completeCalls, 1);
  });
  test('double completion locked during reconciliation', () async {
    repo.delayedAccess = Completer();
    final first = cubit.complete(91);
    await Future<void>.delayed(Duration.zero);
    expect(await cubit.complete(91), isNull);
    repo.delayedAccess!.complete(const Result.success(finalActive));
    expect(await first, 8);
    expect(repo.completeCalls, 1);
  });
  test('next roadmap requires matching version and explicit action', () async {
    await cubit.loadReport(8);
    expect(repo.generationCalls, 0);
    repo.access = const Result.success(
      FinalEligibility(eligible: false, roadmapVersion: 4),
    );
    await cubit.generateRoadmap();
    expect(repo.generationCalls, 0);
  });
  test('already generated report never invokes generation', () async {
    repo.currentReport = finalReport(next: 4);
    await cubit.loadReport(8);
    await cubit.generateRoadmap();
    expect(repo.generationCalls, 0);
    expect(cubit.state.phase, FinalAssessmentPhase.roadmapGenerating);
  });
  test('ready status alone cannot navigate to an old roadmap', () async {
    await cubit.close();
    onboarding = FakeOnboardingRepository(
      roadmapStatusLoader: () async => const Result.success(
        RoadmapGenerationStatus(kind: RoadmapGenerationKind.ready),
      ),
      progressLoader: () async =>
          Result.success(RoadmapProgress(roadmapVersion: 3)),
    );
    cubit = FinalAssessmentCubit(repo, onboarding);
    repo.currentReport = finalReport(next: 4);
    await cubit.loadReport(8);
    expect(cubit.state.phase, FinalAssessmentPhase.roadmapGenerating);
  });
  test('new version confirmed refreshes read models', () async {
    await cubit.close();
    onboarding = FakeOnboardingRepository(
      roadmapStatusLoader: () async => const Result.success(
        RoadmapGenerationStatus(kind: RoadmapGenerationKind.ready),
      ),
      progressLoader: () async =>
          Result.success(RoadmapProgress(roadmapVersion: 4)),
    );
    cubit = FinalAssessmentCubit(repo, onboarding);
    repo.currentReport = finalReport(next: 4);
    await cubit.loadReport(8);
    expect(cubit.state.phase, FinalAssessmentPhase.nextRoadmapReady);
    expect(onboarding.roadmapCallCount, 1);
    expect(repo.generationCalls, 0);
  });
  test('closed account ignores late requests', () async {
    repo.delayedAccess = Completer();
    final pending = cubit.refresh();
    await cubit.close();
    repo.delayedAccess!.complete(const Result.success(finalReady));
    await pending;
    expect(cubit.state.phase, FinalAssessmentPhase.loading);
  });
  test(
    'terminal question may clear active session before completion',
    () async {
      repo.access = const Result.success(
        FinalEligibility(eligible: false, roadmapVersion: 3),
      );
      expect(await cubit.complete(91, expectedVersion: 3), 8);
      expect(repo.completeCalls, 1);
    },
  );
  test('new roadmap never completes a session from the old version', () async {
    repo.access = const Result.success(
      FinalEligibility(eligible: false, roadmapVersion: 4),
    );
    expect(await cubit.complete(91, expectedVersion: 3), isNull);
    expect(repo.completeCalls, 0);
  });
  test('generation ambiguity cannot replay POST on retry', () async {
    repo.generate = () async => const Result.failure(finalTimeout);
    await cubit.loadReport(8);
    await cubit.generateRoadmap();
    await cubit.generateRoadmap();
    expect(repo.generationCalls, 1);
    expect(cubit.state.phase, FinalAssessmentPhase.roadmapGenerating);
  });
  test('pending report never generates a roadmap', () async {
    repo.currentReport = finalReport(status: 'PENDING');
    await cubit.loadReport(8);
    await cubit.generateRoadmap();
    expect(repo.generationCalls, 0);
  });
  test(
    'cold report opening recovers ongoing generation without POST',
    () async {
      repo.access = const Result.success(
        FinalEligibility(eligible: false, roadmapVersion: 3, latestReportId: 8),
      );
      await cubit.loadReport(8);
      expect(cubit.state.phase, FinalAssessmentPhase.roadmapGenerating);
      expect(repo.generationCalls, 0);
      await cubit.generateRoadmap();
      expect(repo.generationCalls, 0);
    },
  );
}
