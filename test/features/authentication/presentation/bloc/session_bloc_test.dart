import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/preferences/app_preferences.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_status_resolver.dart';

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

const _incompleteDestination = OnboardingDestination(
  kind: OnboardingDestinationKind.placementIntro,
  status: OnboardingStatus(
    goalSurveyCompleted: false,
    placementTestCompleted: false,
    settingsCompleted: false,
    onboardingCompleted: false,
    nextStep: OnboardingStep(
      rawValue: 'PLACEMENT_TEST',
      kind: OnboardingStepKind.placementTest,
    ),
    stepNumber: 1,
    totalSteps: 3,
    userName: null,
    placementCefrLevel: null,
    dailyGoalXp: null,
    roadmapGenerated: false,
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: false),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(),
          sessionExpirationNotifier: SessionExpirationNotifier(),
        );
      },
      act: (bloc) => bloc.add(const SessionRestorationRequested()),
      expect: () => const <SessionState>[
        SessionState.restoring(),
        SessionState.appIntroRequired(),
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: false),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(completed: true),
          sessionExpirationNotifier: SessionExpirationNotifier(),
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
        isA<SessionAuthenticated>(),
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
        final bloc = SessionBloc(
          appPreferences: preferences,
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: onboardingRepository,
          sessionExpirationNotifier: SessionExpirationNotifier(),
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(),
          sessionExpirationNotifier: SessionExpirationNotifier(),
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(completed: false),
          sessionExpirationNotifier: SessionExpirationNotifier(),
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(completed: false),
          sessionExpirationNotifier: SessionExpirationNotifier(),
        );
      },
      act: (bloc) => bloc.add(const SessionRestorationRequested()),
      expect: () => <Matcher>[
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionOnboardingRequired>().having(
          (state) => state.destination.kind,
          'destination kind',
          OnboardingDestinationKind.placementIntro,
        ),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'publishes authenticated session after login succeeds',
      build: () {
        final repository = AuthenticationRepositoryImpl.demo(
          FakeTokenStorage(),
        );
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(),
          sessionExpirationNotifier: SessionExpirationNotifier(),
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
        isA<SessionAuthenticated>(),
      ],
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(completed: false),
          sessionExpirationNotifier: SessionExpirationNotifier(),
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
      'resolves authenticated incomplete placement to placement intro destination',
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(),
          onboardingStatusResolver: OnboardingStatusResolver(
            FakeOnboardingRepository(
              status: _status(
                placementTestCompleted: false,
                goalSurveyCompleted: false,
                settingsCompleted: false,
                onboardingCompleted: false,
                nextStep: 'PLACEMENT_TEST',
              ),
            ),
          ),
          sessionExpirationNotifier: SessionExpirationNotifier(),
        );
      },
      act: (bloc) => bloc.add(const SessionRestorationRequested()),
      expect: () => <Matcher>[
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionOnboardingRequired>().having(
          (state) => state.destination.kind,
          'destination kind',
          OnboardingDestinationKind.placementIntro,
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(),
          onboardingStatusResolver: OnboardingStatusResolver(
            FakeOnboardingRepository(
              statusResult: const Result<OnboardingStatus>.failure(
                AppFailure(
                  code: AppErrorCode.server,
                  message: 'Status unavailable',
                ),
              ),
            ),
          ),
          sessionExpirationNotifier: SessionExpirationNotifier(),
        );
      },
      act: (bloc) => bloc.add(const SessionRestorationRequested()),
      expect: () => <Matcher>[
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionOnboardingStatusFailure>(),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'returns to onboarding when backend completion fails',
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(
            completed: false,
            completeResult: const Result<void>.failure(
              AppFailure(
                code: AppErrorCode.server,
                message: 'Could not complete onboarding',
              ),
            ),
          ),
          sessionExpirationNotifier: SessionExpirationNotifier(),
        );
      },
      seed: () => const SessionState.onboardingRequired(
        user: DemoAuthenticatedUsers.learner,
        destination: _incompleteDestination,
      ),
      act: (bloc) => bloc.add(const SessionOnboardingCompleted()),
      expect: () => <SessionState>[
        const SessionState.onboardingRequired(
          user: DemoAuthenticatedUsers.learner,
          destination: _incompleteDestination,
          isCompleting: true,
        ),
        const SessionState.onboardingRequired(
          user: DemoAuthenticatedUsers.learner,
          destination: _incompleteDestination,
        ),
      ],
    );

    late FakeOnboardingRepository staleLogoutRepository;
    blocTest<SessionBloc, SessionState>(
      'logout emits unauthenticated once',
      build: () {
        final repository = AuthenticationRepositoryImpl.demo(
          FakeTokenStorage(),
        );
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(),
          sessionExpirationNotifier: SessionExpirationNotifier(),
        )..add(
          const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
        );
      },
      skip: 2,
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: staleLogoutRepository =
              FakeOnboardingRepository(
                statusCompleter: Completer<Result<OnboardingStatus>>(),
              ),
          sessionExpirationNotifier: SessionExpirationNotifier(),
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(),
          sessionExpirationNotifier: SessionExpirationNotifier(),
        )..add(
          const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
        );
      },
      skip: 2,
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
        return SessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          restoreSession: RestoreSessionUseCase(repository),
          logout: LogoutUseCase(repository),
          onboardingRepository: FakeOnboardingRepository(),
          sessionExpirationNotifier: notifier,
        )..add(
          const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
        );
      },
      skip: 2,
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
