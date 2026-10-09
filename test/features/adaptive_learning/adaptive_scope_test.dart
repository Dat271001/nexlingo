import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/adaptive_learning_scope.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes/fake_app_preferences.dart';
import '../../helpers/fakes/fake_authentication_repository.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';
import 'adaptive_fixtures.dart';

AuthenticatedUser _account(String id) =>
    AuthenticatedUser(id: id, fullName: id, email: '$id@example.test');

void main() {
  testWidgets(
    'account replacement and logout dispose plan and late responses',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final cache = SharedPreferencesAccountSetupCache(
        await SharedPreferences.getInstance(),
      );
      for (final id in ['first', 'second']) {
        await cache.write(
          AccountSetupCache.accountKeyFor(_account(id))!,
          AccountSetupSnapshot(
            backendOnboardingCompleted: true,
            placementCompleted: true,
            goalCompleted: true,
            settingsCompleted: true,
            completionAcknowledged: true,
            cachedAt: DateTime.now().toUtc(),
          ),
        );
      }
      final auth = FakeAuthenticationRepository();
      final session = SessionBloc(
        appPreferences: FakeAppPreferences(),
        restoreSession: RestoreSessionUseCase(auth),
        deleteAccount: DeleteAccountUseCase(auth),
        logout: LogoutUseCase(auth),
        accountSetupResolver: AccountSetupResolver(
          repository: FakeOnboardingRepository(),
          cache: cache,
        ),
        sessionExpirationNotifier: SessionExpirationNotifier(),
      );
      addTearDown(session.close);
      session.add(SessionAuthenticatedDetected(_account('first')));
      final pending = Completer<Result<TodayPlan>>();
      final repo = AdaptiveFakeRepository()..onLoad = () => pending.future;
      TodayPlanCubit? current;
      await tester.pumpWidget(
        BlocProvider<SessionBloc>.value(
          value: session,
          child: AdaptiveLearningScope(
            repository: repo,
            child: Builder(
              builder: (context) {
                current = context.read<TodayPlanCubit?>();
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final old = current!;
      final oldRequest = old.ensureLoaded();
      session.add(SessionAuthenticatedDetected(_account('second')));
      await tester.pumpAndSettle();
      final next = current!;
      expect(next, isNot(same(old)));
      expect(old.isClosed, true);
      expect(next.state.plan, isNull);
      repo.onLoad = null;
      repo.result = Result.success(fixturePlan(completed: true));
      await next.ensureLoaded();
      pending.complete(Result.success(fixturePlan()));
      await oldRequest;
      expect(next.state.plan!.isCompleted, true);
      session.add(const SessionLogoutRequested());
      await tester.pumpAndSettle();
      expect(current, isNull);
      expect(next.isClosed, true);
      session.add(SessionAuthenticatedDetected(_account('first')));
      await tester.pumpAndSettle();
      expect(current, isNot(same(old)));
      expect(current!.state.status, TodayPlanStatus.initial);
      expect(current!.state.plan, isNull);
    },
  );
}
