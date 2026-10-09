import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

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

  void failMarkSeen() =>
      _markSeenCompleter.completeError(StateError('write failed'));
}

final class _FakeAccountSetupCache implements AccountSetupCache {
  final clearedKeys = <String>[];
  final Map<String, AccountSetupSnapshot> snapshots =
      <String, AccountSetupSnapshot>{};
  int markCompletionAcknowledgedCount = 0;

  @override
  Future<void> clear(String accountKey) async {
    clearedKeys.add(accountKey);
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
    if (current == null || current.backendOnboardingCompleted != true) return;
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
  OnboardingRepository? onboardingRepository,
  AccountSetupCache? accountSetupCache,
  SessionExpirationNotifier? sessionExpirationNotifier,
  Future<void> Function()? beforeLogout,
}) {
  final resolvedOnboardingRepository =
      onboardingRepository ?? FakeOnboardingRepository();
  final resolvedAccountSetupCache =
      accountSetupCache ?? _FakeAccountSetupCache();
  return SessionBloc(
    beforeLogout: beforeLogout,
    appPreferences: appPreferences,
    restoreSession: RestoreSessionUseCase(authenticationRepository),
    deleteAccount: DeleteAccountUseCase(authenticationRepository),
    logout: LogoutUseCase(authenticationRepository),
    accountSetupResolver: AccountSetupResolver(
      repository: resolvedOnboardingRepository,
      cache: resolvedAccountSetupCache,
    ),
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
    onboardingCompleted: false,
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
  test(
    'logout waits for notification cleanup before credentials clear; failure still signs out',
    () async {
      final repository = FakeAuthenticationRepository(
        logoutResult: const Result.success(null),
      );
      final cleanup = Completer<void>(), entered = Completer<void>();
      final bloc = _createSessionBloc(
        appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
        authenticationRepository: repository,
        beforeLogout: () {
          entered.complete();
          return cleanup.future;
        },
      );
      addTearDown(bloc.close);
      bloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      await bloc.stream.firstWhere((state) => state is SessionAuthenticated);
      bloc.add(const SessionLogoutRequested());
      await entered.future;
      expect(repository.logoutCallCount, 0);
      expect(bloc.state, isA<SessionAuthenticated>());
      final signedOut = bloc.stream.firstWhere(
        (state) => state is SessionUnauthenticated,
      );
      cleanup.completeError(StateError('token removal unavailable'));
      await signedOut;
      expect(repository.logoutCallCount, 1);
    },
  );
  for (final roadmap in [false, true]) {
    final kind = roadmap
        ? AccountSetupDestinationKind.roadmapFailed
        : AccountSetupDestinationKind.completionPending;
    final event = roadmap
        ? const SessionRoadmapRetryRequested()
        : const SessionAccountSetupAcknowledged();
    late FakeOnboardingRepository repository;
    late Completer<Result<void>> mutation;
    var reads = 0;
    blocTest<SessionBloc, SessionState>(
      'guarded mutation roadmap=$roadmap; accepted POST then failed GET never replays POST',
      build: () {
        mutation = Completer<Result<void>>();
        reads = 0;
        repository = FakeOnboardingRepository(
          completeAction: () => mutation.future,
          roadmapRetryAction: () => mutation.future,
          statusLoader: () async {
            reads++;
            return reads == 1
                ? const Result.failure(
                    AppFailure(
                      code: AppErrorCode.timeout,
                      message: 'raw status error',
                    ),
                  )
                : Result.success(
                    _status(
                      placementTestCompleted: false,
                      goalSurveyCompleted: false,
                      settingsCompleted: false,
                      onboardingCompleted: false,
                      nextStep: 'COMPLETED',
                    ),
                  );
          },
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: FakeAuthenticationRepository(),
          onboardingRepository: repository,
        );
      },
      seed: () => SessionState.onboardingRequired(
        user: DemoAuthenticatedUsers.learner,
        destination: AccountSetupDestination(kind: kind),
      ),
      act: (bloc) async {
        final started = bloc.stream.firstWhere(
          (s) => s is SessionOnboardingRequired && s.destination.isMutating,
        );
        bloc.add(event);
        await started;
        bloc.add(event);
        await Future<void>.delayed(Duration.zero);
        final failedRead = bloc.stream.firstWhere(
          (s) =>
              s is SessionOnboardingRequired && s.destination.failure != null,
        );
        mutation.complete(const Result.success(null));
        await failedRead;
        expect(
          (bloc.state as SessionOnboardingRequired)
              .destination
              .needsStatusRefresh,
          true,
        );
        bloc.add(event);
      },
      expect: () => [
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.isMutating,
          'mutation',
          true,
        ),
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.isRefreshing,
          'read',
          true,
        ),
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.needsStatusRefresh,
          'GET only',
          true,
        ),
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.isRefreshing,
          'retry GET',
          true,
        ),
        isA<SessionAuthenticated>(),
      ],
      verify: (_) {
        expect(reads, 2);
        expect(repository.completeCallCount, roadmap ? 0 : 1);
        expect(repository.roadmapRetryCallCount, roadmap ? 1 : 0);
      },
    );
    blocTest<SessionBloc, SessionState>(
      'failed mutation roadmap=$roadmap waits for explicit retry then follows SETTINGS',
      build: () {
        var calls = 0;
        Future<Result<void>> action() async => ++calls == 1
            ? const Result.failure(
                AppFailure(
                  code: AppErrorCode.server,
                  message: 'raw mutation error',
                ),
              )
            : const Result.success(null);
        repository = FakeOnboardingRepository(
          completeAction: action,
          roadmapRetryAction: action,
          status: _status(
            placementTestCompleted: false,
            goalSurveyCompleted: false,
            settingsCompleted: false,
            onboardingCompleted: false,
            nextStep: 'SETTINGS',
          ),
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: FakeAuthenticationRepository(),
          onboardingRepository: repository,
        );
      },
      seed: () => SessionState.onboardingRequired(
        user: DemoAuthenticatedUsers.learner,
        destination: AccountSetupDestination(kind: kind),
      ),
      act: (bloc) async {
        final failure = bloc.stream.firstWhere(
          (s) =>
              s is SessionOnboardingRequired && s.destination.failure != null,
        );
        bloc.add(event);
        await failure;
        expect(repository.statusCallCount, 0);
        bloc.add(event);
      },
      expect: () => [
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.isMutating,
          'posting',
          true,
        ),
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.failure,
          'failure',
          isNotNull,
        ),
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.isMutating,
          'posting again',
          true,
        ),
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.isRefreshing,
          'GET',
          true,
        ),
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.kind,
          'backend route',
          AccountSetupDestinationKind.settings,
        ),
      ],
      verify: (_) {
        expect(repository.statusCallCount, 1);
        expect(
          roadmap
              ? repository.roadmapRetryCallCount
              : repository.completeCallCount,
          2,
        );
      },
    );
    blocTest<SessionBloc, SessionState>(
      'late mutation roadmap=$roadmap cannot refresh or restore setup after logout',
      build: () {
        mutation = Completer<Result<void>>();
        repository = FakeOnboardingRepository(
          completeAction: () => mutation.future,
          roadmapRetryAction: () => mutation.future,
        );
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: FakeAuthenticationRepository(),
          onboardingRepository: repository,
        );
      },
      seed: () => SessionState.onboardingRequired(
        user: DemoAuthenticatedUsers.learner,
        destination: AccountSetupDestination(kind: kind),
      ),
      act: (bloc) async {
        final started = bloc.stream.firstWhere(
          (s) => s is SessionOnboardingRequired && s.destination.isMutating,
        );
        bloc.add(event);
        await started;
        final loggedOut = bloc.stream.firstWhere(
          (s) => s is SessionUnauthenticated,
        );
        bloc.add(const SessionLogoutRequested());
        await loggedOut;
        mutation.complete(const Result.success(null));
      },
      expect: () => [
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.isMutating,
          'posting',
          true,
        ),
        isA<SessionUnauthenticated>(),
      ],
      verify: (_) {
        expect(repository.statusCallCount, 0);
        expect(
          roadmap
              ? repository.roadmapRetryCallCount
              : repository.completeCallCount,
          1,
        );
      },
    );
  }
  group('SessionBloc', () {
    for (final succeed in [true, false]) {
      late FakeAuthenticationRepository auth;
      late _FakeAccountSetupCache deletionCache;
      final pending = Completer<Result<void>>();
      final started = Completer<void>();
      const failure = AppFailure(
        code: AppErrorCode.timeout,
        message: 'private',
      );
      blocTest<SessionBloc, SessionState>(
        'account deletion success=$succeed blocks duplicate submit and logout',
        build: () {
          auth = FakeAuthenticationRepository()
            ..onDeleteAccount = () {
              started.complete();
              return pending.future;
            };
          return _createSessionBloc(
            appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
            authenticationRepository: auth,
            accountSetupCache: deletionCache = _FakeAccountSetupCache(),
          );
        },
        seed: () => const SessionState.authenticated(
          user: DemoAuthenticatedUsers.learner,
        ),
        act: (bloc) async {
          final event = SessionAccountDeletionRequested(
            userId: DemoAuthenticatedUsers.learner.id,
          );
          bloc.add(event);
          bloc.add(event);
          bloc.add(const SessionLogoutRequested());
          await started.future;
          pending.complete(
            succeed
                ? const Result.success(null)
                : const Result.failure(failure),
          );
        },
        expect: () => [
          const SessionState.authenticated(
            user: DemoAuthenticatedUsers.learner,
            isDeletingAccount: true,
          ),
          if (succeed)
            const SessionState.unauthenticated()
          else
            const SessionState.authenticated(
              user: DemoAuthenticatedUsers.learner,
              accountDeletionFailure: failure,
            ),
        ],
        verify: (_) {
          expect(auth.deleteAccountCallCount, 1);
          expect(auth.logoutCallCount, 0);
          expect(
            deletionCache.clearedKeys,
            succeed
                ? [
                    AccountSetupCache.accountKeyFor(
                      DemoAuthenticatedUsers.learner,
                    ),
                  ]
                : isEmpty,
          );
        },
      );
    }

    late FakeAuthenticationRepository staleDeletionAuth;
    final staleDeletion = Completer<Result<void>>();
    blocTest<SessionBloc, SessionState>(
      'late deletion response cannot override a changed session',
      build: () {
        staleDeletionAuth = FakeAuthenticationRepository()
          ..onDeleteAccount = () => staleDeletion.future;
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: staleDeletionAuth,
        );
      },
      seed: () => const SessionState.authenticated(
        user: DemoAuthenticatedUsers.learner,
      ),
      act: (bloc) async {
        final busy = bloc.stream.firstWhere(
          (s) => s is SessionAuthenticated && s.isDeletingAccount,
        );
        bloc.add(
          SessionAccountDeletionRequested(
            userId: DemoAuthenticatedUsers.learner.id,
          ),
        );
        await busy;
        final changed = bloc.stream.firstWhere(
          (s) => s is SessionUnauthenticated,
        );
        bloc.add(const SessionLoginRequested());
        await changed;
        staleDeletion.complete(const Result.success(null));
      },
      expect: () => [
        const SessionState.authenticated(
          user: DemoAuthenticatedUsers.learner,
          isDeletingAccount: true,
        ),
        const SessionState.unauthenticated(),
      ],
      verify: (_) => expect(staleDeletionAuth.deleteAccountCallCount, 1),
    );

    late FakeAuthenticationRepository wrongAccountAuth;
    blocTest<SessionBloc, SessionState>(
      'account deletion rejects a stale confirmation identity',
      build: () => _createSessionBloc(
        appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
        authenticationRepository: wrongAccountAuth =
            FakeAuthenticationRepository(),
      ),
      seed: () => const SessionState.authenticated(
        user: DemoAuthenticatedUsers.learner,
      ),
      act: (bloc) => bloc.add(
        const SessionAccountDeletionRequested(userId: 'another-account'),
      ),
      expect: () => <SessionState>[],
      verify: (_) => expect(wrongAccountAuth.deleteAccountCallCount, 0),
    );

    for (final target in [
      (
        'ROADMAP_GENERATING',
        false,
        false,
        AccountSetupDestinationKind.roadmapWaiting,
      ),
      ('SETTINGS', false, false, AccountSetupDestinationKind.settings),
      ('GOAL_SURVEY', false, false, AccountSetupDestinationKind.goalSurvey),
      ('COMPLETE', true, false, AccountSetupDestinationKind.completionPending),
    ]) {
      final (step, settings, complete, expected) = target;
      late _StatusOnlyRepository repository;
      blocTest<SessionBloc, SessionState>(
        'recovery GET routes $step without splash or duplicate reads',
        build: () {
          repository = _StatusOnlyRepository();
          return _createSessionBloc(
            appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
            authenticationRepository: FakeAuthenticationRepository(),
            onboardingRepository: repository,
          );
        },
        seed: () => SessionState.onboardingRequired(
          user: DemoAuthenticatedUsers.learner,
          destination: _waitingDestination().withActivity(
            needsStatusRefresh: true,
          ),
        ),
        act: (bloc) async {
          bloc.add(const SessionOnboardingStatusRetryRequested());
          await repository.started.future;
          bloc.add(const SessionOnboardingStatusRetryRequested());
          // Flush the queued duplicate while the first read is still pending.
          await Future<void>.delayed(Duration.zero);
          repository.response.complete(
            Result.success(
              _status(
                placementTestCompleted: true,
                goalSurveyCompleted: step != 'GOAL_SURVEY',
                settingsCompleted: settings,
                onboardingCompleted: complete,
                nextStep: step,
              ),
            ),
          );
        },
        expect: () => [
          isA<SessionOnboardingRequired>()
              .having((s) => s.destination.isRefreshing, 'refreshing', true)
              .having(
                (s) => s.destination.kind,
                'retained waiting',
                AccountSetupDestinationKind.roadmapWaiting,
              ),
          isA<SessionOnboardingRequired>()
              .having((s) => s.destination.kind, 'resolved', expected)
              .having((s) => s.destination.isRefreshing, 'finished', false),
        ],
        verify: (_) => expect(repository.calls, 1),
      );
    }

    late _StatusOnlyRepository failingStatus;
    blocTest<SessionBloc, SessionState>(
      'failed waiting refresh retains backend completion evidence and does not logout',
      build: () {
        failingStatus = _StatusOnlyRepository();
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: FakeAuthenticationRepository(),
          onboardingRepository: failingStatus,
        );
      },
      seed: () => SessionState.onboardingRequired(
        user: DemoAuthenticatedUsers.learner,
        destination: _waitingDestination().withActivity(
          needsStatusRefresh: true,
        ),
      ),
      act: (bloc) async {
        bloc.add(const SessionOnboardingStatusRetryRequested());
        await failingStatus.started.future;
        failingStatus.response.complete(
          const Result.failure(
            AppFailure(code: AppErrorCode.timeout, message: 'raw failure'),
          ),
        );
      },
      expect: () => [
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.isRefreshing,
          'refreshing',
          true,
        ),
        isA<SessionOnboardingRequired>()
            .having(
              (s) => s.destination.kind,
              'recovery',
              AccountSetupDestinationKind.roadmapWaiting,
            )
            .having(
              (s) => s.destination.status?.goalSurveyCompleted,
              'saved evidence',
              true,
            )
            .having(
              (s) => s.destination.failure?.code,
              'failure',
              AppErrorCode.timeout,
            ),
      ],
    );

    late _StatusOnlyRepository staleStatus;
    blocTest<SessionBloc, SessionState>(
      'recovery result arriving after logout cannot restore setup',
      build: () {
        staleStatus = _StatusOnlyRepository();
        return _createSessionBloc(
          appPreferences: _FakeAppPreferences(initialHasSeenAppIntro: true),
          authenticationRepository: FakeAuthenticationRepository(
            logoutResult: const Result.success(null),
          ),
          onboardingRepository: staleStatus,
        );
      },
      seed: () => SessionState.onboardingRequired(
        user: DemoAuthenticatedUsers.learner,
        destination: _waitingDestination().withActivity(
          needsStatusRefresh: true,
        ),
      ),
      act: (bloc) async {
        bloc.add(const SessionOnboardingStatusRetryRequested());
        await staleStatus.started.future;
        bloc.add(const SessionLogoutRequested());
        await bloc.stream.firstWhere(
          (state) => state is SessionUnauthenticated,
        );
        staleStatus.response.complete(
          Result.success(_waitingDestination().status!),
        );
      },
      expect: () => [
        isA<SessionOnboardingRequired>(),
        isA<SessionUnauthenticated>(),
      ],
    );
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
      'App Onboarding completion after Start goes straight to Login',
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
        const SessionState.unauthenticated(),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'completing App Intro without Start persists and opens Login directly',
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
        const SessionState.unauthenticated(),
      ],
    );

    test(
      'opens Login before persistence and ignores duplicate intro completion',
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

        final intro = bloc.stream.firstWhere(
          (s) => s is SessionAppIntroRequired,
        );
        bloc.add(const SessionRestorationRequested());
        await intro;
        final login = bloc.stream.firstWhere(
          (s) => s is SessionUnauthenticated,
        );
        bloc
          ..add(const SessionAppIntroCompleted())
          ..add(const SessionAppIntroCompleted());
        await login;

        expect(preferences.markSeenCount, 1);
        expect(preferences.hasSeenIntro, isFalse);
        expect(repository.restoreSessionCallCount, 0);
        expect(onboardingRepository.statusCallCount, 0);

        preferences.completeMarkSeen();
        await bloc.close();

        expect(bloc.state, isA<SessionUnauthenticated>());
        expect(repository.restoreSessionCallCount, 0);
        expect(onboardingRepository.statusCallCount, 0);
      },
    );

    test(
      'late intro persistence cannot replace a newly authenticated session',
      () async {
        final preferences = _CompletingAppPreferences();
        final repository = FakeAuthenticationRepository();
        final bloc = _createSessionBloc(
          appPreferences: preferences,
          authenticationRepository: repository,
          onboardingRepository: FakeOnboardingRepository(completed: true),
        );
        addTearDown(bloc.close);
        final intro = bloc.stream.firstWhere(
          (s) => s is SessionAppIntroRequired,
        );
        bloc.add(const SessionRestorationRequested());
        await intro;
        final login = bloc.stream.firstWhere(
          (s) => s is SessionUnauthenticated,
        );
        bloc.add(const SessionAppIntroCompleted());
        await login;
        final authenticated = bloc.stream.firstWhere(
          (s) => s is SessionAuthenticated,
        );
        bloc.add(
          const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
        );
        await authenticated;
        preferences.completeMarkSeen();
        await bloc.close();
        expect(bloc.state, isA<SessionAuthenticated>());
        expect(repository.restoreSessionCallCount, 0);
      },
    );

    late _CompletingAppPreferences failingIntroPreferences;
    blocTest<SessionBloc, SessionState>(
      'intro write failure is reported without leaving Login',
      build: () => _createSessionBloc(
        appPreferences: failingIntroPreferences = _CompletingAppPreferences(),
        authenticationRepository: FakeAuthenticationRepository(),
      ),
      seed: () => const SessionState.appIntroRequired(),
      act: (bloc) async {
        final login = bloc.stream.firstWhere(
          (s) => s is SessionUnauthenticated,
        );
        bloc.add(const SessionAppIntroCompleted());
        await login;
        failingIntroPreferences.failMarkSeen();
      },
      expect: () => [const SessionState.unauthenticated()],
      errors: () => [isA<StateError>()],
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
      'restored session follows GOAL_SURVEY even when placement is completed',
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
          (s) => s.destination.kind,
          'goal',
          AccountSetupDestinationKind.goalSurvey,
        ),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'completed placement login goes directly Home without acknowledgement',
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
        isA<SessionAuthenticated>(),
      ],
    );

    late FakeAuthenticationRepository cacheFastPathAuthRepository;
    late FakeOnboardingRepository cacheFastPathOnboardingRepository;
    blocTest<SessionBloc, SessionState>(
      'legacy cache cannot route before authoritative status is available',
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
      act: (bloc) async {
        bloc.add(const SessionRestorationRequested());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state, isA<SessionOnboardingResolving>());
        expect(cacheFastPathOnboardingRepository.statusCallCount, 1);
        final resolved = bloc.stream.firstWhere(
          (state) => state is SessionOnboardingRequired,
        );
        cacheFastPathOnboardingRepository.completeStatus(
          _status(
            placementTestCompleted: true,
            goalSurveyCompleted: false,
            settingsCompleted: false,
            onboardingCompleted: false,
            nextStep: 'GOAL_SURVEY',
          ),
        );
        await resolved;
      },
      expect: () => <Matcher>[
        isA<SessionRestoring>(),
        isA<SessionOnboardingResolving>(),
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.kind,
          'goal',
          AccountSetupDestinationKind.goalSurvey,
        ),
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
      'restored PLACEMENT_TEST without active session opens intro',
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
          AccountSetupDestinationKind.placementIntro,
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
      'explicit completion posts then resolves without persisting detailed routing',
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
      expect: () => <Matcher>[
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.isMutating,
          'posting',
          true,
        ),
        isA<SessionOnboardingRequired>().having(
          (s) => s.destination.isRefreshing,
          'checking',
          true,
        ),
        isA<SessionAuthenticated>(),
      ],
      verify: (_) {
        expect(acknowledgementCache.markCompletionAcknowledgedCount, 0);
        final snapshot = acknowledgementCache.snapshots['id:demo-user'];
        expect(snapshot?.backendOnboardingCompleted, isTrue);
        expect(snapshot?.placementCompleted, isTrue);
        expect(snapshot?.goalCompleted, isTrue);
        expect(snapshot?.settingsCompleted, isTrue);
        expect(snapshot?.nextStep, isNull);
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

final class _StatusOnlyRepository extends Mock implements OnboardingRepository {
  final started = Completer<void>();
  final response = Completer<Result<OnboardingStatus>>();
  int calls = 0;

  @override
  Future<Result<OnboardingStatus>> getStatus() {
    calls++;
    if (!started.isCompleted) started.complete();
    return response.future;
  }
}

AccountSetupDestination _waitingDestination() => AccountSetupDestination(
  kind: AccountSetupDestinationKind.roadmapWaiting,
  status: _status(
    placementTestCompleted: true,
    goalSurveyCompleted: true,
    settingsCompleted: false,
    onboardingCompleted: false,
    nextStep: 'ROADMAP_GENERATING',
  ),
);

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
