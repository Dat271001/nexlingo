import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/billing_scope.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/premium/presentation/billing_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../helpers/fakes/fake_app_preferences.dart';
import '../../helpers/fakes/fake_authentication_repository.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';
import 'billing_fakes.dart';

void main() {
  testWidgets(
    'session lifecycle restores once, not per route, and clears on logout',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final auth = FakeAuthenticationRepository();
      final expiration = SessionExpirationNotifier();
      final session = SessionBloc(
        appPreferences: FakeAppPreferences(),
        restoreSession: RestoreSessionUseCase(auth),
        logout: LogoutUseCase(auth),
        deleteAccount: DeleteAccountUseCase(auth),
        accountSetupResolver: AccountSetupResolver(
          repository: FakeOnboardingRepository(),
          cache: SharedPreferencesAccountSetupCache(
            await SharedPreferences.getInstance(),
          ),
        ),
        sessionExpirationNotifier: expiration,
      );
      addTearDown(() async {
        await session.close();
        await expiration.dispose();
      });
      final events = <String>[];
      final store = FakeBillingStore(events);
      final cubit = BillingCubit(
        repository: FakeBillingRepository(events),
        store: store,
      );
      const user = AuthenticatedUser(
        id: '1',
        fullName: 'Test',
        email: 'test@example.test',
      );
      await tester.pumpWidget(
        BillingScope(session: session, cubit: cubit, child: const SizedBox()),
      );
      expect(store.restoreCount, 0);
      session.add(const SessionAuthenticatedDetected(user));
      await tester.pumpAndSettle();
      expect(store.restoreCount, 1);
      session.add(const SessionUserUpdated(user));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        BillingScope(
          session: session,
          cubit: cubit,
          child: const Text('Another route', textDirection: TextDirection.ltr),
        ),
      );
      expect(store.restoreCount, 1);
      session.add(const SessionLoginRequested());
      await tester.pumpAndSettle();
      expect(store.controller.hasListener, false);
      expect(cubit.state.entitlements, isEmpty);
      session.add(const SessionAuthenticatedDetected(user));
      await tester.pumpAndSettle();
      expect(store.restoreCount, 2);
      final closed = cubit.stream.drain<void>();
      await tester.pumpWidget(const SizedBox());
      await closed;
      expect(cubit.isClosed, true);
      expect(store.controller.hasListener, false);
      expect(store.resetCount, 4);
      await store.controller.close();
    },
  );
}
