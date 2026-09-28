import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/account_setup/session_destination.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes/fake_app_preferences.dart';
import '../../helpers/fakes/fake_authentication_repository.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';

const _user = AuthenticatedUser(
  id: '42',
  fullName: 'Learner',
  email: 'test@example.test',
);
const _mapping = {
  'GOAL_SURVEY': AccountSetupDestinationKind.goalSurvey,
  'PLACEMENT_TEST': AccountSetupDestinationKind.placementIntro,
  'ROADMAP_GENERATING': AccountSetupDestinationKind.roadmapWaiting,
  'ROADMAP_FAILED': AccountSetupDestinationKind.roadmapFailed,
  'SETTINGS': AccountSetupDestinationKind.settings,
  'COMPLETE': AccountSetupDestinationKind.completionPending,
  'COMPLETED': AccountSetupDestinationKind.mainApp,
};

void main() {
  late SharedPreferencesAccountSetupCache cache;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cache = SharedPreferencesAccountSetupCache(
      await SharedPreferences.getInstance(),
    );
  });

  for (final entry in _mapping.entries) {
    testWidgets(
      'login ${entry.key} routes and mounts with zero status requests',
      (tester) async {
        final repository = FakeOnboardingRepository();
        final bloc = _bloc(cache, repository);
        addTearDown(bloc.close);
        bloc.add(
          SessionAuthenticatedDetected(_user, snapshot: _snapshot(entry.key)),
        );
        await tester.pump();
        expect(_kind(bloc.state), entry.value);
        expect((await cache.read('id:42'))?.nextStep, entry.key);
        await tester.pumpWidget(
          SessionDestination(session: bloc, child: const SizedBox()),
        );
        await tester.pump();
        expect(repository.statusCallCount, 0);
        expect(repository.completeCallCount, 0);
        expect(repository.roadmapRetryCallCount, 0);
      },
    );
  }

  for (final raw in <String?>[null, 'FUTURE', 'SETTINGS']) {
    test('login completion outranks $raw without GET', () async {
      final repository = FakeOnboardingRepository();
      final resolver = AccountSetupResolver(
        repository: repository,
        cache: cache,
      );
      expect(
        (await resolver.fromLogin(
          _user,
          _snapshot(raw, completed: true),
        )).dataOrNull?.kind,
        AccountSetupDestinationKind.mainApp,
      );
      expect(repository.statusCallCount, 0);
    });
  }

  test(
    'unknown login performs exactly one recovery GET, never guesses completion',
    () async {
      final repository = FakeOnboardingRepository(status: _status('FUTURE'));
      final resolver = AccountSetupResolver(
        repository: repository,
        cache: cache,
      );
      expect(
        (await resolver.fromLogin(_user, _snapshot(null))).dataOrNull?.kind,
        AccountSetupDestinationKind.unsupported,
      );
      expect(repository.statusCallCount, 1);
      expect(repository.completeCallCount, 0);
    },
  );

  for (final step in ['COMPLETED', 'SETTINGS', 'PLACEMENT_TEST']) {
    testWidgets(
      'cached $step is visible before slow background status; rebuilds dedupe',
      (tester) async {
        final pending = Completer<Result<OnboardingStatus>>();
        final repository = FakeOnboardingRepository(statusCompleter: pending);
        final bloc = _bloc(cache, repository, stored: _snapshot(step));
        addTearDown(bloc.close);
        bloc.add(const SessionRestorationRequested());
        await tester.pump();
        expect(_kind(bloc.state), _mapping[step]);
        expect(repository.statusCallCount, 0);
        var taps = 0;
        Widget destination() => MaterialApp(
          home: SessionDestination(
            session: bloc,
            child: Scaffold(
              body: TextButton(
                onPressed: () => taps++,
                child: const Text('Usable'),
              ),
            ),
          ),
        );
        await tester.pumpWidget(destination());
        await tester.pump();
        expect(repository.statusCallCount, 1);
        await tester.tap(find.text('Usable'));
        await tester.pumpWidget(destination());
        bloc.add(const SessionDestinationMounted());
        await tester.pump();
        expect(taps, 1);
        expect(repository.statusCallCount, 1);
        pending.complete(
          const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'offline',
            ),
          ),
        );
        await tester.pump();
        expect(_kind(bloc.state), _mapping[step]);
        expect(find.text('Usable'), findsOneWidget);
      },
    );
  }

  testWidgets('cached settings reconciles to Home; logout clears its hint', (
    tester,
  ) async {
    final pending = Completer<Result<OnboardingStatus>>();
    final repository = FakeOnboardingRepository(statusCompleter: pending);
    final bloc = _bloc(cache, repository, stored: _snapshot('SETTINGS'));
    addTearDown(bloc.close);
    bloc.add(const SessionRestorationRequested());
    await tester.pump();
    expect(_kind(bloc.state), AccountSetupDestinationKind.settings);
    await tester.pumpWidget(
      SessionDestination(session: bloc, child: const SizedBox()),
    );
    await tester.pump();
    pending.complete(Result.success(_status('COMPLETED')));
    await tester.pump();
    expect(bloc.state, isA<SessionAuthenticated>());
    expect((await cache.read('id:42'))?.nextStep, 'COMPLETED');
    bloc.add(const SessionLogoutRequested());
    await tester.pump();
    expect(bloc.state, isA<SessionUnauthenticated>());
    expect(await cache.read('id:42'), isNull);
  });

  testWidgets('new login supersedes late cached-account status', (
    tester,
  ) async {
    final pending = Completer<Result<OnboardingStatus>>();
    final repository = FakeOnboardingRepository(statusCompleter: pending);
    final bloc = _bloc(cache, repository, stored: _snapshot('COMPLETED'));
    addTearDown(bloc.close);
    bloc.add(const SessionRestorationRequested());
    await tester.pump();
    await tester.pumpWidget(
      SessionDestination(session: bloc, child: const SizedBox()),
    );
    await tester.pump();
    const other = AuthenticatedUser(
      id: '99',
      fullName: 'Other',
      email: 'other@example.test',
    );
    bloc.add(
      SessionAuthenticatedDetected(
        other,
        snapshot: _snapshot('GOAL_SURVEY', user: other),
      ),
    );
    await tester.pump();
    expect(_kind(bloc.state), AccountSetupDestinationKind.goalSurvey);
    pending.complete(Result.success(_status('COMPLETED')));
    await tester.pump();
    expect((bloc.state as SessionOnboardingRequired).user.id, '99');
    expect(_kind(bloc.state), AccountSetupDestinationKind.goalSurvey);
    expect((await cache.read('id:99'))?.nextStep, 'GOAL_SURVEY');
    expect(
      await cache.read('id:42'),
      isNull,
      reason: 'Late result must not write an old account hint',
    );
    expect(repository.statusCallCount, 1);
  });

  testWidgets(
    'completion tap supersedes background GET rather than being dropped',
    (tester) async {
      final pending = Completer<Result<OnboardingStatus>>();
      var calls = 0;
      final repository = FakeOnboardingRepository(
        statusLoader: () {
          if (++calls == 1) return pending.future;
          return Future.value(Result.success(_status('COMPLETED')));
        },
      );
      final bloc = _bloc(cache, repository, stored: _snapshot('COMPLETE'));
      addTearDown(bloc.close);
      bloc.add(const SessionRestorationRequested());
      await tester.pump();
      await tester.pumpWidget(
        SessionDestination(session: bloc, child: const SizedBox()),
      );
      await tester.pump();
      bloc.add(const SessionAccountSetupAcknowledged());
      await tester.pump();
      expect(repository.completeCallCount, 1);
      expect(bloc.state, isA<SessionAuthenticated>());
      pending.complete(Result.success(_status('COMPLETE')));
      await tester.pump();
      expect(bloc.state, isA<SessionAuthenticated>());
      expect((await cache.read('id:42'))?.nextStep, 'COMPLETED');
    },
  );

  test('new status hint wins over older login snapshot on next boot', () async {
    final repository = FakeOnboardingRepository(status: _status('SETTINGS'));
    final resolver = AccountSetupResolver(repository: repository, cache: cache);
    await resolver.revalidate(_user);
    expect(
      (await resolver.fromStoredSession(
        _user,
        _snapshot('PLACEMENT_TEST'),
      )).dataOrNull?.kind,
      AccountSetupDestinationKind.settings,
    );
    expect(repository.statusCallCount, 1);
    expect(
      (await resolver.fromStoredSession(
        _user,
        _snapshot(null),
      )).dataOrNull?.kind,
      AccountSetupDestinationKind.settings,
    );
  });
}

SessionSnapshot _snapshot(
  String? step, {
  bool completed = false,
  AuthenticatedUser user = _user,
}) => SessionSnapshot(
  userId: user.id,
  fullName: user.fullName,
  email: user.email,
  onboardingCompleted: completed,
  nextStep: step,
  updatedAt: DateTime.utc(2026),
);

AccountSetupDestinationKind? _kind(SessionState state) => switch (state) {
  SessionAuthenticated() => AccountSetupDestinationKind.mainApp,
  SessionOnboardingRequired(:final destination) => destination.kind,
  _ => null,
};

SessionBloc _bloc(
  AccountSetupCache cache,
  FakeOnboardingRepository repository, {
  SessionSnapshot? stored,
}) {
  final auth = FakeAuthenticationRepository(
    restoreSessionResult: Result.success(
      stored == null
          ? null
          : AuthSession(
              user: _user,
              tokenPair: TokenPair(
                accessToken: 'test-access',
                refreshToken: 'test-refresh',
                snapshot: stored,
              ),
            ),
    ),
    logoutResult: const Result.success(null),
  );
  return SessionBloc(
    appPreferences: FakeAppPreferences(),
    restoreSession: RestoreSessionUseCase(auth),
    logout: LogoutUseCase(auth),
    accountSetupResolver: AccountSetupResolver(
      repository: repository,
      cache: cache,
    ),
    accountSetupCache: cache,
    sessionExpirationNotifier: SessionExpirationNotifier(),
  );
}

OnboardingStatus _status(String step) => OnboardingStatus(
  onboardingCompleted: step == 'COMPLETED',
  nextStep: OnboardingStep.fromRaw(step),
  goalSurveyCompleted: false,
  placementTestCompleted: false,
  settingsCompleted: false,
  stepNumber: 1,
  totalSteps: 4,
  userName: null,
  placementCefrLevel: null,
  dailyGoalXp: null,
  roadmapGenerated: false,
);
