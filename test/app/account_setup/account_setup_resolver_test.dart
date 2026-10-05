import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';

void main() {
  final user = DemoAuthenticatedUsers.learner;
  late SharedPreferencesAccountSetupCache cache;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cache = SharedPreferencesAccountSetupCache(
      await SharedPreferences.getInstance(),
    );
  });

  for (final kind in RoadmapGenerationKind.values) {
    test(
      'roadmap $kind uses dedicated endpoint and only terminal states fetch status',
      () async {
        final repository = FakeOnboardingRepository(
          status: _status(
            kind == RoadmapGenerationKind.failed
                ? 'ROADMAP_FAILED'
                : 'SETTINGS',
          ),
          roadmapStatusLoader: () async => Result.success(
            RoadmapGenerationStatus(kind: kind, retryAfterMs: 3700),
          ),
        );
        final resolver = AccountSetupResolver(
          repository: repository,
          cache: cache,
        );
        final result = await resolver.pollRoadmap(
          user,
          AccountSetupDestination(
            kind: AccountSetupDestinationKind.roadmapWaiting,
            status: _status('ROADMAP_GENERATING'),
          ),
        );
        expect(repository.roadmapStatusCallCount, 1);
        expect(repository.roadmapRetryCallCount, 0);
        switch (kind) {
          case RoadmapGenerationKind.pending:
          case RoadmapGenerationKind.processing:
            expect(
              result.dataOrNull?.kind,
              AccountSetupDestinationKind.roadmapWaiting,
            );
            expect(result.dataOrNull?.roadmapRetryAfterMs, 3700);
            expect(repository.statusCallCount, 0);
          case RoadmapGenerationKind.ready:
            expect(
              result.dataOrNull?.kind,
              AccountSetupDestinationKind.settings,
            );
            expect(result.dataOrNull?.roadmap, isNotNull);
            expect(repository.roadmapCallCount, 1);
            expect(repository.statusCallCount, 1);
          case RoadmapGenerationKind.failed:
            expect(
              result.dataOrNull?.kind,
              AccountSetupDestinationKind.roadmapFailed,
            );
            expect(repository.roadmapCallCount, 0);
            expect(repository.statusCallCount, 1);
          case RoadmapGenerationKind.unknown:
            expect(result.failureOrNull?.code, AppErrorCode.parsing);
            expect(repository.statusCallCount, 0);
        }
      },
    );
  }
  test(
    'terminal roadmap cannot silently restart polling on inconsistent nextStep',
    () async {
      final repository = FakeOnboardingRepository(
        status: _status('ROADMAP_GENERATING'),
        roadmapStatusLoader: () async => const Result.success(
          RoadmapGenerationStatus(kind: RoadmapGenerationKind.ready),
        ),
      );
      final resolver = AccountSetupResolver(
        repository: repository,
        cache: cache,
      );
      final result = await resolver.pollRoadmap(
        user,
        AccountSetupDestination(
          kind: AccountSetupDestinationKind.roadmapWaiting,
          status: _status('ROADMAP_GENERATING'),
        ),
      );
      expect(result.dataOrNull?.kind, AccountSetupDestinationKind.unsupported);
      expect(result.dataOrNull?.failure?.code, AppErrorCode.parsing);
      expect(repository.roadmapRetryCallCount, 0);
    },
  );

  const mapping = {
    'GOAL_SURVEY': AccountSetupDestinationKind.goalSurvey,
    'PLACEMENT_TEST': AccountSetupDestinationKind.placementIntro,
    'ROADMAP_GENERATING': AccountSetupDestinationKind.roadmapWaiting,
    'ROADMAP_FAILED': AccountSetupDestinationKind.roadmapFailed,
    'SETTINGS': AccountSetupDestinationKind.settings,
    'COMPLETE': AccountSetupDestinationKind.completionPending,
    'COMPLETED': AccountSetupDestinationKind.mainApp,
  };
  for (final entry in mapping.entries) {
    test(
      '${entry.key} is authoritative on startup and refresh despite supporting flags',
      () async {
        for (var mask = 0; mask < 16; mask++) {
          final status = _status(entry.key, mask: mask);
          final repository = FakeOnboardingRepository(status: status);
          final resolver = AccountSetupResolver(
            repository: repository,
            cache: cache,
          );
          for (final result in [
            await resolver.resolve(user),
            await resolver.revalidate(user),
          ]) {
            expect(result.dataOrNull?.kind, entry.value);
            expect(result.dataOrNull?.status, same(status));
            expect(result.dataOrNull?.failure, isNull);
          }
          expect(repository.statusCallCount, 2);
          expect(repository.completeCallCount, 0);
          expect(repository.roadmapRetryCallCount, 0);
        }
      },
    );
  }
  for (final sessionId in [null, 0, -1, 42]) {
    test('Placement resumes only a valid active session: $sessionId', () async {
      final resolver = AccountSetupResolver(
        repository: FakeOnboardingRepository(
          status: _status('PLACEMENT_TEST', activeSession: sessionId),
        ),
        cache: cache,
      );
      expect(
        (await resolver.resolve(user)).dataOrNull?.kind,
        sessionId == 42
            ? AccountSetupDestinationKind.placementResume
            : AccountSetupDestinationKind.placementIntro,
      );
    });
  }
  for (final raw in <String?>[
    null,
    '',
    'ROADMAP',
    'FUTURE_STEP',
    'INCOMPLETE',
    'COMPLETED_LATER',
    'goal-survey',
  ]) {
    test(
      'unknown $raw preserves diagnostic evidence without guessing',
      () async {
        final resolver = AccountSetupResolver(
          repository: FakeOnboardingRepository(status: _status(raw, mask: 15)),
          cache: cache,
        );
        final destination = (await resolver.resolve(user)).dataOrNull!;
        expect(destination.kind, AccountSetupDestinationKind.unsupported);
        expect(destination.failure?.code, AppErrorCode.parsing);
        expect(destination.status?.nextStep.rawValue, raw);
      },
    );
  }
  test(
    'detailed nextStep remains authoritative over summary completion flag',
    () async {
      for (final raw in [null, 'GOAL_SURVEY', 'ROADMAP_FAILED', 'COMPLETE']) {
        final resolver = AccountSetupResolver(
          repository: FakeOnboardingRepository(
            status: _status(raw, completed: true),
          ),
          cache: cache,
        );
        expect(
          (await resolver.resolve(user)).dataOrNull?.kind,
          mapping[raw] ?? AccountSetupDestinationKind.unsupported,
        );
      }
    },
  );
  test(
    'safe parser trims/case normalizes but distinguishes COMPLETE and COMPLETED',
    () {
      expect(
        OnboardingStep.fromRaw(' complete ').kind,
        OnboardingStepKind.complete,
      );
      expect(
        OnboardingStep.fromRaw('completed').kind,
        OnboardingStepKind.completed,
      );
      expect(
        OnboardingStep.fromRaw('NOT_COMPLETED').kind,
        OnboardingStepKind.unknown,
      );
    },
  );
  test(
    'cached acknowledgement cannot override current backend step or skip GET',
    () async {
      final accountKey = AccountSetupCache.accountKeyFor(user)!;
      await cache.write(
        accountKey,
        AccountSetupSnapshot(
          backendOnboardingCompleted: true,
          placementCompleted: true,
          goalCompleted: true,
          settingsCompleted: true,
          completionAcknowledged: true,
          cachedAt: DateTime.utc(2026),
        ),
      );
      final repository = FakeOnboardingRepository(
        status: _status('GOAL_SURVEY'),
      );
      final resolver = AccountSetupResolver(
        repository: repository,
        cache: cache,
      );
      expect(
        (await resolver.resolve(user)).dataOrNull?.kind,
        AccountSetupDestinationKind.goalSurvey,
      );
      expect(repository.statusCallCount, 1);
      expect((await cache.read(accountKey))?.completionAcknowledged, true);
    },
  );
  test('request failure passes through without granting Home', () async {
    const failure = AppFailure(code: AppErrorCode.server, message: 'raw error');
    final resolver = AccountSetupResolver(
      repository: FakeOnboardingRepository(
        statusResult: const Result.failure(failure),
      ),
      cache: cache,
    );
    final result = await resolver.resolve(user);
    expect(result.failureOrNull, same(failure));
    expect(result.dataOrNull, isNull);
  });
  test('pending retry metadata is preserved', () async {
    final resolver = AccountSetupResolver(
      repository: FakeOnboardingRepository(
        status: _status('ROADMAP_GENERATING'),
      ),
      cache: cache,
    );
    final status = (await resolver.resolve(user)).dataOrNull!.status!;
    expect(status.roadmapRetryAfterMs, 4500);
    expect(status.roadmapStatus, 'PENDING');
  });
}

OnboardingStatus _status(
  String? nextStep, {
  int mask = 0,
  bool completed = false,
  int? activeSession,
}) => OnboardingStatus(
  placementTestCompleted: mask & 1 != 0,
  goalSurveyCompleted: mask & 2 != 0,
  settingsCompleted: mask & 4 != 0,
  onboardingCompleted: completed,
  nextStep: OnboardingStep.fromRaw(nextStep),
  stepNumber: 1,
  totalSteps: 4,
  userName: null,
  placementCefrLevel: null,
  dailyGoalXp: null,
  roadmapGenerated: mask & 8 != 0,
  roadmapStatus: 'PENDING',
  roadmapRetryAfterMs: 4500,
  activePlacementSessionId: activeSession,
);
