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
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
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

  for (final restored in [false, true]) {
    for (final completed in <bool?>[true, false, null]) {
      testWidgets('restored=$restored aggregate=$completed uses one resolver', (
        tester,
      ) async {
        final repository = FakeOnboardingRepository(
          status: _status('SETTINGS'),
        );
        final snapshot = _snapshot(completed);
        final bloc = _bloc(cache, repository, stored: snapshot);
        addTearDown(bloc.close);
        bloc.add(
          restored
              ? const SessionRestorationRequested()
              : SessionAuthenticatedDetected(_user, snapshot: snapshot),
        );
        await tester.pump();
        expect(
          _kind(bloc.state),
          completed == false
              ? AccountSetupDestinationKind.settings
              : AccountSetupDestinationKind.mainApp,
        );
        await tester.pumpWidget(const SessionDestination(child: SizedBox()));
        await tester.pump();
        expect(repository.statusCallCount, completed == false ? 1 : 0);
        bloc.add(const SessionOnboardingStatusRetryRequested());
        await tester.pump();
        expect(repository.statusCallCount, completed == false ? 2 : 0);
      });
    }
  }

  for (final entry in _mapping.entries) {
    test('false aggregate uses backend ${entry.key}', () async {
      final repository = FakeOnboardingRepository(status: _status(entry.key));
      final resolver = AccountSetupResolver(
        repository: repository,
        cache: cache,
      );
      expect(
        (await resolver.resolveAfterAuthentication(
          _user,
          _snapshot(false),
        )).dataOrNull?.kind,
        entry.value,
      );
      expect(repository.statusCallCount, 1);
    });
  }

  testWidgets(
    'restore waits for authoritative step; late result cannot replace new login',
    (tester) async {
      final pending = Completer<Result<OnboardingStatus>>();
      final repository = FakeOnboardingRepository(statusCompleter: pending);
      final bloc = _bloc(cache, repository, stored: _snapshot(false));
      addTearDown(bloc.close);
      bloc.add(const SessionRestorationRequested());
      await tester.pump();
      expect(bloc.state, isA<SessionOnboardingResolving>());
      expect(repository.statusCallCount, 1);
      const other = AuthenticatedUser(
        id: '99',
        fullName: 'Other',
        email: 'other@example.test',
      );
      bloc.add(
        SessionAuthenticatedDetected(
          other,
          snapshot: _snapshot(true, user: other),
        ),
      );
      await tester.pump();
      pending.complete(Result.success(_status('GOAL_SURVEY')));
      await tester.pump();
      expect((bloc.state as SessionAuthenticated).user.id, '99');
    },
  );

  test('overlapping resolution joins the same status request', () async {
    final pending = Completer<Result<OnboardingStatus>>();
    final repository = FakeOnboardingRepository(statusCompleter: pending);
    final resolver = AccountSetupResolver(repository: repository, cache: cache);
    final first = resolver.resolveAfterAuthentication(_user, _snapshot(false));
    final second = resolver.resolveAfterAuthentication(_user, _snapshot(false));
    expect(repository.statusCallCount, 1);
    pending.complete(Result.success(_status('PLACEMENT_TEST')));
    expect(
      (await first).dataOrNull?.kind,
      AccountSetupDestinationKind.placementIntro,
    );
    expect(
      (await second).dataOrNull?.kind,
      AccountSetupDestinationKind.placementIntro,
    );
  });
}

SessionSnapshot _snapshot(bool? completed, {AuthenticatedUser user = _user}) =>
    SessionSnapshot(
      userId: user.id,
      fullName: user.fullName,
      email: user.email,
      onboardingCompleted: completed,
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
    deleteAccount: DeleteAccountUseCase(auth),
    logout: LogoutUseCase(auth),
    accountSetupResolver: AccountSetupResolver(
      repository: repository,
      cache: cache,
    ),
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
