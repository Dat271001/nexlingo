import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/entities/placement_question.dart';
import 'package:nexlingo/features/onboarding/domain/entities/placement_result.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_status_resolver.dart';

void main() {
  group('OnboardingStatusResolver', () {
    test('resolves completed backend onboarding to main app', () async {
      final repository = _ResolverRepository(
        status: _status(
          placement: true,
          goal: true,
          settings: true,
          complete: true,
          nextStep: 'COMPLETE',
        ),
      );

      final result = await OnboardingStatusResolver(repository).resolve();

      expect(result.dataOrNull?.kind, OnboardingDestinationKind.mainApp);
      expect(repository.statusCallCount, 1);
    });

    test('resolves backend COMPLETED nextStep to main app', () async {
      final repository = _ResolverRepository(
        status: _status(
          placement: true,
          goal: true,
          settings: true,
          complete: true,
          nextStep: 'COMPLETED',
        ),
      );

      final result = await OnboardingStatusResolver(repository).resolve();

      expect(result.dataOrNull?.kind, OnboardingDestinationKind.mainApp);
      expect(repository.statusCallCount, 1);
    });

    test('does not accept unknown nextStep for completed onboarding', () async {
      final result = await OnboardingStatusResolver(
        _ResolverRepository(
          status: _status(
            placement: true,
            goal: true,
            settings: true,
            complete: true,
            nextStep: 'UNKNOWN',
          ),
        ),
      ).resolve();

      final destination = result.dataOrNull;
      expect(destination?.kind, OnboardingDestinationKind.unsupported);
      expect(destination?.status.nextStep.rawValue, 'UNKNOWN');
      expect(destination?.failure?.code, AppErrorCode.parsing);
    });

    test(
      'does not accept contradictory nextStep for completed onboarding',
      () async {
        final result = await OnboardingStatusResolver(
          _ResolverRepository(
            status: _status(
              placement: true,
              goal: true,
              settings: true,
              complete: true,
              nextStep: 'SETTINGS',
            ),
          ),
        ).resolve();

        final destination = result.dataOrNull;
        expect(destination?.kind, OnboardingDestinationKind.unsupported);
        expect(destination?.status.nextStep.rawValue, 'SETTINGS');
        expect(destination?.failure?.code, AppErrorCode.parsing);
      },
    );

    test(
      'resolves verified placement step to placement intro without starting placement',
      () async {
        final repository = _ResolverRepository(
          status: _status(
            placement: false,
            goal: false,
            settings: false,
            complete: false,
            nextStep: 'PLACEMENT_TEST',
          ),
        );

        final result = await OnboardingStatusResolver(repository).resolve();

        expect(
          result.dataOrNull?.kind,
          OnboardingDestinationKind.placementIntro,
        );
        expect(repository.startPlacementCallCount, 0);
      },
    );

    test('resolves goal and settings steps from exact backend state', () async {
      final goal = await OnboardingStatusResolver(
        _ResolverRepository(
          status: _status(
            placement: true,
            goal: false,
            settings: false,
            complete: false,
            nextStep: 'GOAL_SURVEY',
          ),
        ),
      ).resolve();

      final settings = await OnboardingStatusResolver(
        _ResolverRepository(
          status: _status(
            placement: true,
            goal: true,
            settings: false,
            complete: false,
            nextStep: 'SETTINGS',
          ),
        ),
      ).resolve();

      expect(goal.dataOrNull?.kind, OnboardingDestinationKind.goalSurvey);
      expect(settings.dataOrNull?.kind, OnboardingDestinationKind.settings);
    });

    test('does not guess when nextStep is unknown', () async {
      final result = await OnboardingStatusResolver(
        _ResolverRepository(
          status: _status(
            placement: false,
            goal: false,
            settings: false,
            complete: false,
            nextStep: 'SOMETHING_UNKNOWN',
          ),
        ),
      ).resolve();

      final destination = result.dataOrNull;
      expect(destination?.kind, OnboardingDestinationKind.unsupported);
      expect(destination?.status.nextStep.rawValue, 'SOMETHING_UNKNOWN');
      expect(destination?.failure?.code, AppErrorCode.parsing);
    });

    test(
      'treats internally inconsistent completed status as unsupported',
      () async {
        final result = await OnboardingStatusResolver(
          _ResolverRepository(
            status: _status(
              placement: false,
              goal: true,
              settings: true,
              complete: true,
              nextStep: 'COMPLETE',
            ),
          ),
        ).resolve();

        final destination = result.dataOrNull;
        expect(destination?.kind, OnboardingDestinationKind.unsupported);
        expect(destination?.status.onboardingCompleted, true);
        expect(destination?.status.placementTestCompleted, false);
        expect(destination?.failure?.code, AppErrorCode.parsing);
      },
    );

    test(
      'passes repository failure through as recoverable status failure',
      () async {
        const failure = AppFailure(
          code: AppErrorCode.server,
          message: 'Status unavailable',
        );
        final result = await OnboardingStatusResolver(
          _ResolverRepository(
            statusResult: const Result<OnboardingStatus>.failure(failure),
          ),
        ).resolve();

        expect(result.failureOrNull, failure);
      },
    );
  });
}

final class _ResolverRepository implements OnboardingRepository {
  _ResolverRepository({
    OnboardingStatus? status,
    Result<OnboardingStatus>? statusResult,
  }) : _status = status,
       _statusResult = statusResult;

  final OnboardingStatus? _status;
  final Result<OnboardingStatus>? _statusResult;
  int statusCallCount = 0;
  int startPlacementCallCount = 0;

  @override
  Future<Result<OnboardingStatus>> getStatus() async {
    statusCallCount += 1;
    return _statusResult ?? Result<OnboardingStatus>.success(_status!);
  }

  @override
  Future<Result<PlacementQuestion>> startPlacementTest() async {
    startPlacementCallCount += 1;
    throw StateError('Resolver must not start placement.');
  }

  @override
  Future<Result<void>> completeOnboarding() async =>
      const Result<void>.success(null);
  @override
  Future<Result<PlacementResult>> completePlacementTest(int sessionId) async =>
      throw UnimplementedError();
  @override
  Future<Result<PlacementQuestion>> getNextQuestion(int sessionId) async =>
      throw UnimplementedError();
  @override
  Future<Result<PlacementResult>> getPlacementResult() async =>
      throw UnimplementedError();
  @override
  Future<bool> isOnboardingCompleted() async =>
      _status?.onboardingCompleted ?? false;
  @override
  Future<void> resetOnboardingCompleted() async {}
  @override
  Future<Result<void>> saveSettings(
    OnboardingSettingsSubmission submission,
  ) async => const Result<void>.success(null);
  @override
  Future<void> setOnboardingCompleted() async {}
  @override
  Future<Result<void>> submitGoalSurvey(
    GoalSurveySubmission submission,
  ) async => const Result<void>.success(null);
  @override
  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  ) async => throw UnimplementedError();
  @override
  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  ) async => throw UnimplementedError();
}

OnboardingStatus _status({
  required bool placement,
  required bool goal,
  required bool settings,
  required bool complete,
  required String nextStep,
}) {
  return OnboardingStatus(
    placementTestCompleted: placement,
    goalSurveyCompleted: goal,
    settingsCompleted: settings,
    onboardingCompleted: complete,
    nextStep: OnboardingStep.fromRaw(nextStep),
    stepNumber: 1,
    totalSteps: 3,
    userName: null,
    placementCefrLevel: placement ? 'A2' : null,
    dailyGoalXp: settings ? 20 : null,
    roadmapGenerated: complete,
  );
}
