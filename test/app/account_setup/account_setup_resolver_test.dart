import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AccountSetupResolver', () {
    test(
      'complete backend status without cache resolves directly to Home',
      () async {
        final (:resolver, :repository, cache: _) = await _fixture(
          status: _status(
            placement: true,
            goal: true,
            settings: true,
            complete: true,
            nextStep: 'COMPLETE',
          ),
        );

        final result = await resolver.resolve(DemoAuthenticatedUsers.learner);

        expect(result.isSuccess, true);
        expect(result.dataOrNull?.kind, AccountSetupDestinationKind.mainApp);
        expect(repository.statusCallCount, 1);
      },
    );

    test(
      'acknowledged cache still waits for backend; in-flow revalidation preserves setup',
      () async {
        final (:resolver, :repository, :cache) = await _fixture(
          status: _status(
            placement: true,
            goal: true,
            settings: true,
            complete: true,
            nextStep: 'COMPLETE',
          ),
        );
        final accountKey = AccountSetupCache.accountKeyFor(
          DemoAuthenticatedUsers.learner,
        )!;
        await cache.write(
          accountKey,
          _snapshot(backendComplete: true, acknowledged: true),
        );

        final fastPath = await resolver.resolve(DemoAuthenticatedUsers.learner);
        final revalidated = await resolver.revalidate(
          DemoAuthenticatedUsers.learner,
        );

        expect(fastPath.dataOrNull?.kind, AccountSetupDestinationKind.mainApp);
        expect(fastPath.dataOrNull?.fromCompleteCache, false);
        expect(repository.statusCallCount, 2);
        expect(
          revalidated.dataOrNull?.kind,
          AccountSetupDestinationKind.completionPending,
        );
      },
    );

    test(
      'complete backend cache without local acknowledgement resolves through backend status',
      () async {
        final (:resolver, :repository, :cache) = await _fixture(
          status: _status(
            placement: true,
            goal: true,
            settings: true,
            complete: true,
            nextStep: 'COMPLETE',
          ),
        );
        final accountKey = AccountSetupCache.accountKeyFor(
          DemoAuthenticatedUsers.learner,
        )!;
        await cache.write(
          accountKey,
          _snapshot(backendComplete: true, acknowledged: false),
        );

        final result = await resolver.resolve(DemoAuthenticatedUsers.learner);

        expect(result.dataOrNull?.kind, AccountSetupDestinationKind.mainApp);
        expect(repository.statusCallCount, 1);
      },
    );

    test(
      'placement incomplete with only PLACEMENT_TEST is recoverable ambiguous unsupported',
      () async {
        final (:resolver, :repository, cache: _) = await _fixture(
          status: _status(
            placement: false,
            goal: false,
            settings: false,
            complete: false,
            nextStep: 'PLACEMENT_TEST',
          ),
        );

        final result = await resolver.resolve(DemoAuthenticatedUsers.learner);
        final destination = result.dataOrNull;

        expect(destination?.kind, AccountSetupDestinationKind.unsupported);
        expect(destination?.status?.nextStep.rawValue, 'PLACEMENT_TEST');
        expect(destination?.failure?.code, AppErrorCode.parsing);
        expect(repository.startPlacementCallCount, 0);
      },
    );

    test(
      'placement incomplete with GOAL_SURVEY next step resolves to placement intro',
      () async {
        final (:resolver, :repository, cache: _) = await _fixture(
          status: _status(
            placement: false,
            goal: false,
            settings: false,
            complete: false,
            nextStep: 'GOAL_SURVEY',
          ),
        );

        final result = await resolver.resolve(DemoAuthenticatedUsers.learner);
        final destination = result.dataOrNull;

        expect(destination?.kind, AccountSetupDestinationKind.placementIntro);
        expect(destination?.status?.nextStep.rawValue, 'GOAL_SURVEY');
        expect(destination?.status?.placementTestCompleted, false);
        expect(destination?.status?.goalSurveyCompleted, false);
        expect(repository.startPlacementCallCount, 0);
      },
    );

    test(
      'completed placement goes Home even with goal survey pending',
      () async {
        final (:resolver, repository: _, cache: _) = await _fixture(
          status: _status(
            placement: true,
            goal: false,
            settings: false,
            complete: false,
            nextStep: 'GOAL_SURVEY',
          ),
        );

        final result = await resolver.resolve(DemoAuthenticatedUsers.learner);

        expect(result.dataOrNull?.kind, AccountSetupDestinationKind.mainApp);
      },
    );

    test(
      'goal survey backend state tolerates settings already complete',
      () async {
        final (:resolver, repository: _, cache: _) = await _fixture(
          status: _status(
            placement: true,
            goal: false,
            settings: true,
            complete: false,
            nextStep: 'GOAL_SURVEY',
          ),
        );

        final result = await resolver.resolve(DemoAuthenticatedUsers.learner);

        expect(result.dataOrNull?.kind, AccountSetupDestinationKind.mainApp);
        expect(result.dataOrNull?.status?.settingsCompleted, true);
      },
    );

    test('completed placement goes Home even with settings pending', () async {
      final (:resolver, repository: _, cache: _) = await _fixture(
        status: _status(
          placement: true,
          goal: true,
          settings: false,
          complete: false,
          nextStep: 'SETTINGS',
        ),
      );

      final result = await resolver.resolve(DemoAuthenticatedUsers.learner);

      expect(result.dataOrNull?.kind, AccountSetupDestinationKind.mainApp);
    });

    test(
      'unknown nextStep preserves raw evidence in unsupported destination',
      () async {
        final (:resolver, repository: _, cache: _) = await _fixture(
          status: _status(
            placement: false,
            goal: false,
            settings: false,
            complete: false,
            nextStep: 'SOMETHING_UNKNOWN',
          ),
        );

        final result = await resolver.resolve(DemoAuthenticatedUsers.learner);
        final destination = result.dataOrNull;

        expect(destination?.kind, AccountSetupDestinationKind.unsupported);
        expect(destination?.status?.nextStep.rawValue, 'SOMETHING_UNKNOWN');
        expect(destination?.failure?.cause, same(destination?.status));
      },
    );

    test(
      'internally inconsistent status preserves raw evidence in unsupported destination',
      () async {
        final (:resolver, repository: _, cache: _) = await _fixture(
          status: _status(
            placement: false,
            goal: true,
            settings: false,
            complete: false,
            nextStep: 'GOAL_SURVEY',
          ),
        );

        final result = await resolver.resolve(DemoAuthenticatedUsers.learner);
        final destination = result.dataOrNull;

        expect(destination?.kind, AccountSetupDestinationKind.unsupported);
        expect(destination?.status?.goalSurveyCompleted, true);
        expect(destination?.status?.placementTestCompleted, false);
      },
    );

    test(
      'completed placement goes Home independently of later roadmap step',
      () async {
        final (:resolver, repository: _, cache: _) = await _fixture(
          status: _status(
            placement: true,
            goal: true,
            settings: true,
            complete: false,
            nextStep: 'ROADMAP',
          ),
        );

        final result = await resolver.resolve(DemoAuthenticatedUsers.learner);

        expect(result.isSuccess, true);
        expect(result.failureOrNull, isNull);
        expect(result.dataOrNull?.kind, AccountSetupDestinationKind.mainApp);
      },
    );

    test(
      'repository failure passes through as recoverable setup failure',
      () async {
        const failure = AppFailure(
          code: AppErrorCode.server,
          message: 'Status unavailable',
        );
        final (:resolver, repository: _, cache: _) = await _fixture(
          statusResult: const Result<OnboardingStatus>.failure(failure),
        );

        final result = await resolver.resolve(DemoAuthenticatedUsers.learner);

        expect(result.failureOrNull, failure);
      },
    );
    test(
      'stale complete cache cannot override current incomplete status',
      () async {
        final (:resolver, :repository, :cache) = await _fixture(
          status: _status(
            placement: false,
            goal: false,
            settings: false,
            complete: false,
            nextStep: 'GOAL_SURVEY',
          ),
        );
        await cache.write(
          AccountSetupCache.accountKeyFor(DemoAuthenticatedUsers.learner)!,
          _snapshot(backendComplete: true, acknowledged: true),
        );
        final result = await resolver.resolve(DemoAuthenticatedUsers.learner);
        expect(
          result.dataOrNull?.kind,
          AccountSetupDestinationKind.placementIntro,
        );
        expect(repository.statusCallCount, 1);
      },
    );
  });
}

Future<
  ({
    AccountSetupResolver resolver,
    _ResolverRepository repository,
    SharedPreferencesAccountSetupCache cache,
  })
>
_fixture({
  OnboardingStatus? status,
  Result<OnboardingStatus>? statusResult,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final preferences = await SharedPreferences.getInstance();
  final cache = SharedPreferencesAccountSetupCache(preferences);
  final repository = _ResolverRepository(
    status: status,
    statusResult: statusResult,
  );
  return (
    resolver: AccountSetupResolver(repository: repository, cache: cache),
    repository: repository,
    cache: cache,
  );
}

final class _ResolverRepository implements OnboardingRepository {
  _ResolverRepository({OnboardingStatus? status, this.statusResult})
    : _status = status;

  final OnboardingStatus? _status;
  final Result<OnboardingStatus>? statusResult;
  int statusCallCount = 0;
  int startPlacementCallCount = 0;

  @override
  Future<Result<OnboardingStatus>> getStatus() async {
    statusCallCount += 1;
    return statusResult ?? Result<OnboardingStatus>.success(_status!);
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
  Future<Result<void>> saveSettings(
    OnboardingSettingsSubmission submission,
  ) async => const Result<void>.success(null);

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

AccountSetupSnapshot _snapshot({
  required bool backendComplete,
  required bool acknowledged,
}) {
  return AccountSetupSnapshot(
    backendOnboardingCompleted: backendComplete,
    placementCompleted: backendComplete,
    goalCompleted: backendComplete,
    settingsCompleted: backendComplete,
    completionAcknowledged: acknowledged,
    cachedAt: DateTime.utc(2026, 8, 30),
  );
}
