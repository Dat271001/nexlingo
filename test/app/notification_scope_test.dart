import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/notification_scope.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/notifications/application/fcm_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/notifications/notification_fakes.dart';
import '../helpers/fakes/fake_app_preferences.dart';
import '../helpers/fakes/fake_authentication_repository.dart';
import '../helpers/fakes/fake_onboarding_repository.dart';
import '../helpers/notification_test_support.dart';

void main() {
  setUpNotificationTests();
  for (final allowed in [true, false]) {
    testWidgets(
      'Login prompts once without blocking the form (allowed: $allowed)',
      (tester) async {
        final gateway = FakePushGateway()
          ..pendingPermission = Completer<bool>();
        final repo = FakeNotificationRepository();
        final (router, _) = await _pump(tester, gateway, repo);
        expect(gateway.permissionRequests, 0);
        router.go(AppRoutes.register);
        await tester.pumpAndSettle();
        expect(gateway.permissionRequests, 0);
        router.go(AppRoutes.login);
        await tester.pumpAndSettle();
        expect(gateway.permissionRequests, 1);
        await tester.enterText(find.byType(TextField), 'learner@example.test');
        expect(find.text('learner@example.test'), findsOneWidget);
        expect(repo.calls, isEmpty);
        gateway.pendingPermission!.complete(allowed);
        await tester.pumpAndSettle();
        router.go(AppRoutes.register);
        await tester.pumpAndSettle();
        router.go(AppRoutes.login);
        await tester.pumpAndSettle();
        expect(gateway.permissionRequests, 1);
        expect(repo.calls, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'late initialization does not prompt on Register but prompts on return to Login',
    (tester) async {
      final gateway = FakePushGateway()
        ..pendingInitialization = Completer<bool>();
      final repo = FakeNotificationRepository();
      final (router, _) = await _pump(
        tester,
        gateway,
        repo,
        location: AppRoutes.login,
      );
      expect(gateway.permissionRequests, 0);
      router.go(AppRoutes.register);
      await tester.pumpAndSettle();
      gateway.pendingInitialization!.complete(true);
      await tester.pumpAndSettle();
      expect(gateway.permissionRequests, 0);
      router.go(AppRoutes.login);
      await tester.pumpAndSettle();
      expect(gateway.permissionRequests, 1);
      expect(repo.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'session becoming signed out on an unchanged Login route requests permission',
    (tester) async {
      final gateway = FakePushGateway();
      final repo = FakeNotificationRepository();
      final (_, session) = await _pump(
        tester,
        gateway,
        repo,
        location: AppRoutes.login,
        signedOut: false,
      );
      expect(gateway.permissionRequests, 0);
      session.add(const SessionLoginRequested());
      await tester.pumpAndSettle();
      expect(gateway.permissionRequests, 1);
      expect(repo.calls, isEmpty);
    },
  );

  testWidgets(
    'disposing during Firebase initialization never prompts or registers',
    (tester) async {
      final gateway = FakePushGateway()
        ..pendingInitialization = Completer<bool>();
      final repo = FakeNotificationRepository();
      await _pump(tester, gateway, repo, location: AppRoutes.login);
      await tester.pumpWidget(const SizedBox());
      gateway.pendingInitialization!.complete(true);
      await tester.pumpAndSettle();
      expect(gateway.permissionRequests, 0);
      expect(repo.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<(GoRouter, SessionBloc)> _pump(
  WidgetTester tester,
  FakePushGateway gateway,
  FakeNotificationRepository repo, {
  String location = AppRoutes.appIntro,
  bool signedOut = true,
}) async {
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
  if (signedOut) {
    final ready = session.stream.first;
    session.add(const SessionLoginRequested());
    await ready;
  }
  final service = FcmService(gateway, repo);
  final router = GoRouter(
    initialLocation: location,
    routes: [
      for (final path in [
        AppRoutes.appIntro,
        AppRoutes.login,
        AppRoutes.register,
      ])
        GoRoute(
          path: path,
          builder: (_, _) => Scaffold(
            body: path == AppRoutes.login ? const TextField() : Text(path),
          ),
        ),
    ],
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    router.dispose();
    await service.dispose();
    await gateway.close();
    await session.close();
    await expiration.dispose();
  });
  await tester.pumpWidget(
    NotificationScope(
      repository: repo,
      service: service,
      session: session,
      router: router,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return (router, session);
}
