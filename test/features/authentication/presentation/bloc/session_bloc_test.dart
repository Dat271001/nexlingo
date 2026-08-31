import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/preferences/app_preferences.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';

import '../../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../../helpers/fakes/fake_token_storage.dart';

final class _FakeAppPreferences implements AppPreferences {
  _FakeAppPreferences({required this.initialHasSeenAppIntro});

  bool initialHasSeenAppIntro;
  int readCount = 0;
  int markSeenCount = 0;

  @override
  Future<bool> hasSeenAppIntro() async {
    readCount += 1;
    return initialHasSeenAppIntro;
  }

  @override
  Future<void> markAppIntroSeen() async {
    markSeenCount += 1;
    initialHasSeenAppIntro = true;
  }
}

final class _CompletingAppPreferences implements AppPreferences {
  _CompletingAppPreferences();

  bool hasSeenIntro = false;
  int markSeenCount = 0;
  final Completer<void> _markSeenCompleter = Completer<void>();

  @override
  Future<bool> hasSeenAppIntro() async => hasSeenIntro;

  @override
  Future<void> markAppIntroSeen() {
    markSeenCount += 1;
    return _markSeenCompleter.future;
  }

  void completeMarkSeen() {
    hasSeenIntro = true;
    _markSeenCompleter.complete();
  }
}

final class _FakeAccountSetupCache implements AccountSetupCache {
  final Map<String, AccountSetupSnapshot> snapshots =
      <String, AccountSetupSnapshot>{};
  int markCompletionAcknowledgedCount = 0;

  @override
  Future<void> clear(String accountKey) async {
    snapshots.remove(accountKey);
  }

  @override
  Future<AccountSetupSnapshot?> read(String accountKey) async {
    return snapshots[accountKey];
  }

  @override
  Future<void> write(String accountKey, AccountSetupSnapshot snapshot) async {
    snapshots[accountKey] = snapshot;
  }

  @override
  Future<void> markCompletionAcknowledged(String accountKey) async {
    markCompletionAcknowledgedCount += 1;
    final current = snapshots[accountKey];
    if (current == null || !current.backendOnboardingCompleted) return;
    snapshots[accountKey] = AccountSetupSnapshot(
      backendOnboardingCompleted: current.backendOnboardingCompleted,
      placementCompleted: current.placementCompleted,
      goalCompleted: current.goalCompleted,
      settingsCompleted: current.settingsCompleted,
      completionAcknowledged: true,
      cachedAt: DateTime.now().toUtc(),
    );
  }
}

SessionBloc _createSessionBloc({
  required AppPreferences appPreferences,
  required AuthenticationRepository authenticationRepository,
  FakeOnboardingRepository? onboardingRepository,
  AccountSetupCache? accountSetupCache,
  SessionExpirationNotifier? sessionExpirationNotifier,
}) {
  final resolvedOnboardingRepository =
      onboardingRepository ?? FakeOnboardingRepository();
  final resolvedAccountSetupCache =
      accountSetupCache ?? _FakeAccountSetupCache();
  return SessionBloc(
    appPreferences: appPreferences,
    restoreSession: RestoreSessionUseCase(authenticationRepository),
    logout: LogoutUseCase(authenticationRepository),
    accountSetupResolver: AccountSetupResolver(
      repository: resolvedOnboardingRepository,
      cache: resolvedAccountSetupCache,
    ),
    accountSetupCache: resolvedAccountSetupCache,
    sessionExpirationNotifier:
        sessionExpirationNotifier ?? SessionExpirationNotifier(),
  );
}

const _completionPendingDestination = AccountSetupDestination(
  kind: AccountSetupDestinationKind.completionPending,
  status: OnboardingStatus(
    goalSurveyCompleted: true,
    placementTestCompleted: true,
    settingsCompleted: true,
    onboardingCompleted: true,
    nextStep: OnboardingStep(
      rawValue: 'COMPLETE',
      kind: OnboardingStepKind.complete,
    ),
    stepNumber: 3,
    totalSteps: 3,
    userName: null,
    placementCefrLevel: 'A2',
    dailyGoalXp: 20,
    roadmapGenerated: true,
  ),
);

void main() {
  group('SessionBloc', () {
    blocTest<SessionBloc, SessionState>(
      'shows App Intro before auth restoration when hasSeenAppIntro is false',
      build: () {
        final repository = AuthenticationRepositoryImpl.demo(
          FakeTokenStorage(),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: false),
          authenticationRepository: repository,
        );
      },
      act: (bloc) => bloc.add(const SessionRestorationRequested()),
      expect: () => const <SessionState>[
        SessionState.restoring(),
        SessionState.appIntroRequired(),
      ],
    );

    late _FakeAppPreferences startingPreferences;
    late FakeAuthenticationRepository startingAuthRepository;
    blocTest<SessionBloc, SessionState>(
      'starting App Onboarding persists hasSeenAppIntro and opens slide flow without restoring auth',
      build: () {
        startingPreferences = _FakeAppPreferences(
          initialHasSeenAppIntro: false,
        );
        startingAuthRepository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        return _createSessionBloc(
          appPreferences: startingPreferences,
          authenticationRepository: startingAuthRepository,
          onboardingRepository: FakeOnboardingRepository(completed: true),
        );
      },
      act: (bloc) async {
        bloc.add(const SessionRestorationRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SessionAppIntroStarted());
      },
      wait: const Duration(milliseconds: 10),
      expect: () => const <SessionState>[
        SessionState.restoring(),
        SessionState.appIntroRequired(),
        SessionState.appIntroRequired(isStarting: true),
        SessionState.appIntroRequired(hasStarted: true),
      ],
      verify: (_) {
        expect(startingPreferences.markSeenCount, 1);
        expect(startingAuthRepository.restoreSessionCallCount, 0);
      },
    );

    blocTest<SessionBloc, SessionState>(
      'App Onboarding completion after Start preserves secure session and restores auth',
      build: () {
        final repository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: false),
          authenticationRepository: repository,
          onboardingRepository: FakeOnboardingRepository(completed: true),
        );
      },
      act: (bloc) async {
        bloc.add(const SessionRestorationRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SessionAppIntroStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SessionAppIntroCompleted());
      },
      wait: const Duration(milliseconds: 10),
      expect: () => <Object>[
        isA<SessionRestoring>(),
        const SessionState.appIntroRequired(),
        const SessionState.appIntroRequired(isStarting: true),
        const SessionState.appIntroRequired(hasStarted: true),
        const SessionState.appIntroRequired(
          hasStarted: true,
          isCompleting: true,
        ),
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionOnboardingRequired>().having(
          (state) => state.destination.kind,
          'destination kind',
          AccountSetupDestinationKind.completionPending,
        ),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'completing App Intro preserves secure session and continues restoration',
      build: () {
        final repository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: false),
          authenticationRepository: repository,
          onboardingRepository: FakeOnboardingRepository(completed: true),
        );
      },
      act: (bloc) {
        bloc
          ..add(const SessionRestorationRequested())
          ..add(const SessionAppIntroCompleted());
      },
      wait: const Duration(milliseconds: 10),
      expect: () => <Object>[
        isA<SessionRestoring>(),
        const SessionState.appIntroRequired(),
        const SessionState.appIntroRequired(isCompleting: true),
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionOnboardingRequired>().having(
          (state) => state.destination.kind,
          'destination kind',
          AccountSetupDestinationKind.completionPending,
        ),
      ],
    );

    test(
      'ignores duplicate App Intro completion while persistence is pending',
      () async {
        final preferences = _CompletingAppPreferences();
        final repository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        final onboardingRepository = FakeOnboardingRepository(completed: true);
        final bloc = _createSessionBloc(
          appPreferences: preferences,
          authenticationRepository: repository,
          onboardingRepository: onboardingRepository,
        );
        addTearDown(bloc.close);

        bloc.add(const SessionRestorationRequested());
        await Future<void>.delayed(Duration.zero);
        bloc
          ..add(const SessionAppIntroCompleted())
          ..add(const SessionAppIntroCompleted());
        await Future<void>.delayed(Duration.zero);

        expect(preferences.markSeenCount, 1);

        preferences.completeMarkSeen();
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(repository.restoreSessionCallCount, 1);
        expect(onboardingRepository.statusCallCount, 1);
      },
    );

    blocTest<SessionBloc, SessionState>(
      'restores to unauthenticated when no token exists',
      build: () {
        final repository = AuthenticationRepositoryImpl.demo(
          FakeTokenStorage(),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
        );
      },
      act: (bloc) => bloc.add(const SessionRestorationRequested()),
      expect: () => const <SessionState>[
        SessionState.restoring(),
        SessionState.unauthenticated(),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'does not require onboarding before a session exists',
      build: () {
        final repository = AuthenticationRepositoryImpl.demo(
          FakeTokenStorage(),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
          onboardingRepository: FakeOnboardingRepository(
            status: _status(
              placementTestCompleted: true,
              goalSurveyCompleted: false,
              settingsCompleted: false,
              onboardingCompleted: false,
              nextStep: 'GOAL_SURVEY',
            ),
          ),
        );
      },
      act: (bloc) => bloc.add(const SessionRestorationRequested()),
      expect: () => const <SessionState>[
        SessionState.restoring(),
        SessionState.unauthenticated(),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'routes restored authenticated users to onboarding when backend status is incomplete',
      build: () {
        final repository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
          onboardingRepository: FakeOnboardingRepository(
            status: _status(
              placementTestCompleted: true,
              goalSurveyCompleted: false,
              settingsCompleted: false,
              onboardingCompleted: false,
              nextStep: 'GOAL_SURVEY',
            ),
          ),
        );
      },
      act: (bloc) => bloc.add(const SessionRestorationRequested()),
      expect: () => <Matcher>[
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionOnboardingRequired>().having(
          (state) => state.destination.kind,
          'destination kind',
          AccountSetupDestinationKind.goalSurvey,
        ),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'complete backend setup without complete cache routes to completion pending before Home',
      build: () {
        final repository = AuthenticationRepositoryImpl.demo(
          FakeTokenStorage(),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
        );
      },
      act: (bloc) async {
        final repository = AuthenticationRepositoryImpl.demo(
          FakeTokenStorage(),
        );
        final result = await LoginUseCase(repository)(
          const LoginCommand(
            email: DemoAuthenticationRemoteDataSource.demoEmail,
            password: DemoAuthenticationRemoteDataSource.demoPassword,
          ),
        );
        bloc.add(SessionAuthenticatedDetected(result.dataOrNull!.user));
      },
      expect: () => <Matcher>[
        isA<SessionOnboardingResolving>(),
        isA<SessionOnboardingRequired>().having(
          (state) => state.destination.kind,
          'destination kind',
          AccountSetupDestinationKind.completionPending,
        ),
      ],
    );

    late FakeAuthenticationRepository cacheFastPathAuthRepository;
    late FakeOnboardingRepository cacheFastPathOnboardingRepository;
    blocTest<SessionBloc, SessionState>(
      'complete acknowledged account setup cache fast paths authenticated users to Home only after auth restore',
      build: () {
        cacheFastPathAuthRepository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        cacheFastPathOnboardingRepository = FakeOnboardingRepository(
          statusCompleter: Completer<Result<OnboardingStatus>>(),
        );
        final cache = _FakeAccountSetupCache()
          ..snapshots['id:demo-user'] = AccountSetupSnapshot(
            backendOnboardingCompleted: true,
            placementCompleted: true,
            goalCompleted: true,
            settingsCompleted: true,
            completionAcknowledged: true,
            cachedAt: DateTime.utc(2026, 8, 30),
          );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: cacheFastPathAuthRepository,
          onboardingRepository: cacheFastPathOnboardingRepository,
          accountSetupCache: cache,
        );
      },
      act: (bloc) => bloc.add(const SessionRestorationRequested()),
      wait: const Duration(milliseconds: 10),
      expect: () => <Matcher>[
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionAuthenticated>(),
      ],
      verify: (_) {
        expect(cacheFastPathAuthRepository.restoreSessionCallCount, 1);
        expect(cacheFastPathOnboardingRepository.statusCallCount, 1);
      },
    );

    blocTest<SessionBloc, SessionState>(
      'routes newly authenticated users to onboarding when backend status is incomplete',
      build: () {
        final repository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
          onboardingRepository: FakeOnboardingRepository(completed: false),
        );
      },
      act: (bloc) => bloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      ),
      expect: () => <Matcher>[
        isA<SessionOnboardingResolving>(),
        isA<SessionOnboardingRequired>(),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'ambiguous placement backend status resolves to unsupported setup destination, not request failure',
      build: () {
        final repository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
          onboardingRepository: FakeOnboardingRepository(
            status: _status(
              placementTestCompleted: false,
              goalSurveyCompleted: false,
              settingsCompleted: false,
              onboardingCompleted: false,
              nextStep: 'PLACEMENT_TEST',
            ),
          ),
        );
      },
      act: (bloc) => bloc.add(const SessionRestorationRequested()),
      expect: () => <Matcher>[
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionOnboardingRequired>().having(
          (state) => state.destination.kind,
          'destination kind',
          AccountSetupDestinationKind.unsupported,
        ),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'keeps onboarding status failures recoverable instead of logging out',
      build: () {
        final repository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
          onboardingRepository: FakeOnboardingRepository(
            statusResult: const Result<OnboardingStatus>.failure(
              AppFailure(
                code: AppErrorCode.server,
                message: 'Status unavailable',
              ),
            ),
          ),
        );
      },
      act: (bloc) => bloc.add(const SessionRestorationRequested()),
      expect: () => <Matcher>[
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionOnboardingStatusFailure>(),
      ],
    );

    late _FakeAccountSetupCache acknowledgementCache;
    blocTest<SessionBloc, SessionState>(
      'acknowledging completion marks local acknowledgement without fabricating backend evidence',
      build: () {
        final repository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        acknowledgementCache = _FakeAccountSetupCache()
          ..snapshots['id:demo-user'] = AccountSetupSnapshot(
            backendOnboardingCompleted: true,
            placementCompleted: true,
            goalCompleted: true,
            settingsCompleted: true,
            completionAcknowledged: false,
            cachedAt: DateTime.utc(2026, 8, 30),
          );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
          accountSetupCache: acknowledgementCache,
        );
      },
      seed: () => const SessionState.onboardingRequired(
        user: DemoAuthenticatedUsers.learner,
        destination: _completionPendingDestination,
      ),
      act: (bloc) => bloc.add(const SessionAccountSetupAcknowledged()),
      expect: () => <SessionState>[
        const SessionState.onboardingRequired(
          user: DemoAuthenticatedUsers.learner,
          destination: _completionPendingDestination,
          isCompleting: true,
        ),
        const SessionState.authenticated(user: DemoAuthenticatedUsers.learner),
      ],
      verify: (_) {
        expect(acknowledgementCache.markCompletionAcknowledgedCount, 1);
        final snapshot = acknowledgementCache.snapshots['id:demo-user'];
        expect(snapshot?.backendOnboardingCompleted, isTrue);
        expect(snapshot?.placementCompleted, isTrue);
        expect(snapshot?.goalCompleted, isTrue);
        expect(snapshot?.settingsCompleted, isTrue);
        expect(snapshot?.completionAcknowledged, isTrue);
      },
    );

    late FakeOnboardingRepository staleLogoutRepository;
    blocTest<SessionBloc, SessionState>(
      'logout emits unauthenticated once',
      build: () {
        final repository = AuthenticationRepositoryImpl.demo(
          FakeTokenStorage(),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
        );
      },
      seed: () => const SessionState.authenticated(
        user: DemoAuthenticatedUsers.learner,
      ),
      act: (bloc) => bloc.add(const SessionLogoutRequested()),
      expect: () => const <SessionState>[SessionState.unauthenticated()],
    );

    blocTest<SessionBloc, SessionState>(
      'does not emit an authenticated destination from a stale onboarding resolution after logout',
      build: () {
        final repository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
          onboardingRepository: staleLogoutRepository =
              FakeOnboardingRepository(
                statusCompleter: Completer<Result<OnboardingStatus>>(),
              ),
        );
      },
      act: (bloc) async {
        bloc.add(const SessionRestorationRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SessionLogoutRequested());
        await Future<void>.delayed(Duration.zero);
        staleLogoutRepository.completeStatus(
          _status(
            placementTestCompleted: false,
            goalSurveyCompleted: false,
            settingsCompleted: false,
            onboardingCompleted: false,
            nextStep: 'PLACEMENT_TEST',
          ),
        );
      },
      wait: const Duration(milliseconds: 10),
      expect: () => <Matcher>[
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionUnauthenticated>(),
      ],
    );

    late FakeOnboardingRepository staleExpiryRepository;
    late SessionExpirationNotifier expiryNotifier;
    blocTest<SessionBloc, SessionState>(
      'does not emit an authenticated destination from a stale onboarding resolution after session expiration',
      build: () {
        final repository = FakeAuthenticationRepository(
          restoreSessionResult: const Result<AuthSession?>.success(
            AuthSession(
              user: DemoAuthenticatedUsers.learner,
              tokenPair: TokenPair(
                accessToken: 'access-token',
                refreshToken: 'refresh-token',
              ),
            ),
          ),
        );
        expiryNotifier = SessionExpirationNotifier();
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
          onboardingRepository: staleExpiryRepository =
              FakeOnboardingRepository(
                statusCompleter: Completer<Result<OnboardingStatus>>(),
              ),
          sessionExpirationNotifier: expiryNotifier,
        );
      },
      act: (bloc) async {
        bloc.add(const SessionRestorationRequested());
        await Future<void>.delayed(Duration.zero);
        expiryNotifier.notifyExpired();
        await Future<void>.delayed(Duration.zero);
        staleExpiryRepository.completeStatus(
          _status(
            placementTestCompleted: false,
            goalSurveyCompleted: false,
            settingsCompleted: false,
            onboardingCompleted: false,
            nextStep: 'PLACEMENT_TEST',
          ),
        );
      },
      wait: const Duration(milliseconds: 10),
      expect: () => <Matcher>[
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionExpired>(),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'logout emits unauthenticated even when logout result is failure',
      build: () {
        final repository = FakeAuthenticationRepository(
          logoutResult: const Result<void>.failure(
            AppFailure(
              code: AppErrorCode.unknown,
              message: 'Local clear failed',
            ),
          ),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
        );
      },
      seed: () => const SessionState.authenticated(
        user: DemoAuthenticatedUsers.learner,
      ),
      act: (bloc) => bloc.add(const SessionLogoutRequested()),
      expect: () => const <SessionState>[SessionState.unauthenticated()],
    );

    blocTest<SessionBloc, SessionState>(
      'session expiration notifier emits expired once',
      build: () {
        final notifier = SessionExpirationNotifier();
        final repository = AuthenticationRepositoryImpl.demo(
          FakeTokenStorage(),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: repository,
          sessionExpirationNotifier: notifier,
        );
      },
      seed: () => const SessionState.authenticated(
        user: DemoAuthenticatedUsers.learner,
      ),
      act: (bloc) {
        bloc.sessionExpirationNotifier.notifyExpired();
        bloc.sessionExpirationNotifier.notifyExpired();
      },
      expect: () => const <SessionState>[SessionState.expired()],
    );
  });
}

OnboardingStatus _status({
  required bool placementTestCompleted,
  required bool goalSurveyCompleted,
  required bool settingsCompleted,
  required bool onboardingCompleted,
  required String nextStep,
}) {
  return OnboardingStatus(
    placementTestCompleted: placementTestCompleted,
    goalSurveyCompleted: goalSurveyCompleted,
    settingsCompleted: settingsCompleted,
    onboardingCompleted: onboardingCompleted,
    nextStep: OnboardingStep.fromRaw(nextStep),
    stepNumber: 1,
    totalSteps: 3,
    userName: null,
    placementCefrLevel: placementTestCompleted ? 'A2' : null,
    dailyGoalXp: settingsCompleted ? 20 : null,
    roadmapGenerated: onboardingCompleted,
  );
}
