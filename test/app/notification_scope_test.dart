import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/notification_scope.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/notifications/application/fcm_service.dart';
import 'package:nexlingo/features/notifications/data/push_notice_mapper.dart';
import 'package:nexlingo/features/notifications/presentation/notification_cubit.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/notifications/assignment_navigation_fake.dart';
import '../features/notifications/notification_fakes.dart';
import '../helpers/fakes/fake_app_preferences.dart';
import '../helpers/fakes/fake_authentication_repository.dart';
import '../helpers/fakes/fake_onboarding_repository.dart';
import '../helpers/notification_test_support.dart';

void main() {
  setUpNotificationTests();
  testWidgets('Home defers badge until ready or another destination opens', (
    tester,
  ) async {
    final repo = FakeNotificationRepository();
    final (router, session) = await _pump(
      tester,
      FakePushGateway(),
      repo,
      location: AppRoutes.home,
    );
    session.add(
      const SessionAuthenticatedDetected(
        AuthenticatedUser(
          id: 'a',
          fullName: 'Learner',
          email: 'learner@example.test',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.calls, isNot(contains('count:a')));
    router.push<void>('/messages/41');
    await tester.pumpAndSettle();
    expect(repo.calls.where((c) => c == 'count:a'), hasLength(1));
    router.pop();
    await tester.pumpAndSettle();
    final cubit = tester
        .element(find.byType(Scaffold))
        .read<NotificationCubit>();
    await cubit.loadDeferredCount();
    expect(repo.calls.where((c) => c == 'count:a'), hasLength(1));
    expect(tester.takeException(), isNull);
  });
  for (final inboxVisible in [false, true]) {
    testWidgets(
      'visible foreground push shows its content without navigating, inbox=$inboxVisible',
      (tester) async {
        final gateway = FakePushGateway();
        final repo = FakeNotificationRepository();
        final (router, session) = await _pump(tester, gateway, repo);
        session.add(
          const SessionAuthenticatedDetected(
            AuthenticatedUser(
              id: 'a',
              fullName: 'Learner',
              email: 'learner@example.test',
            ),
          ),
        );
        await tester.pumpAndSettle();
        final cubit = tester
            .element(find.byType(Scaffold))
            .read<NotificationCubit>();
        cubit.inboxVisible = inboxVisible;
        repo.calls.clear();
        repo.count = 9;
        gateway.messages.add(
          parsePushNotice(
            {'eventId': 'new'},
            fallbackId: 'new',
            title: 'Course update',
            body: 'Your schedule is ready.',
          ),
        );
        await tester.pumpAndSettle();
        expect(repo.calls, contains('count:a'));
        expect(cubit.state.unreadCount, 9);
        expect(repo.calls.contains('load:a:0'), inboxVisible);
        expect(AppNotification.listenable.value, isNull);
        expect(gateway.presented.single.title, 'Course update');
        expect(gateway.presented.single.body, 'Your schedule is ready.');
        expect(router.state.uri.path, AppRoutes.appIntro);
        AppNotification.showSuccess(message: 'Saved');
        final existing = AppNotification.listenable.value;
        gateway.messages.add(
          parsePushNotice({'eventId': 'next'}, fallbackId: 'next'),
        );
        await tester.pumpAndSettle();
        expect(AppNotification.listenable.value, same(existing));
        expect(gateway.presented, hasLength(1));
        AppNotification.removeCurrent();
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'push target opens once and refreshes inbox and badge in background',
    (tester) async {
      final gateway = FakePushGateway();
      final repo = FakeNotificationRepository();
      final (router, session) = await _pump(tester, gateway, repo);
      session.add(
        const SessionAuthenticatedDetected(
          AuthenticatedUser(
            id: 'a',
            fullName: 'Learner',
            email: 'learner@example.test',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(session.state, isA<SessionAuthenticated>());
      repo.calls.clear();
      final data = {
        'eventId': '812',
        'target': '{"route":"ASSIGNMENT","courseId":10,"assignmentId":3}',
      };
      gateway.taps.add(parsePushNotice(data, fallbackId: 'first'));
      gateway.taps.add(parsePushNotice(data, fallbackId: 'retry'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/learning/assignments/10/3');
      expect(repo.calls, containsAll(['load:a:0', 'count:a']));
      expect(repo.calls.where((call) => call == 'load:a:0'), hasLength(1));
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.appIntro);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'CHAT taps preserve inbox and can open another conversation while chat is visible',
    (tester) async {
      final gateway = FakePushGateway(), repo = FakeNotificationRepository();
      final (router, session) = await _pump(tester, gateway, repo);
      session.add(
        const SessionAuthenticatedDetected(
          AuthenticatedUser(
            id: 'a',
            fullName: 'Learner',
            email: 'learner@example.test',
          ),
        ),
      );
      await tester.pumpAndSettle();
      repo.calls.clear();
      gateway.taps.add(
        parsePushNotice({
          'eventId': 'chat-41',
          'route': 'CHAT',
          'conversationId': '41',
          'senderId': '15',
        }, fallbackId: 'chat'),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/messages/41');
      expect(repo.calls, isEmpty);
      final next = parsePushNotice({
        'eventId': 'chat-42',
        'route': 'CHAT',
        'conversationId': '42',
        'senderId': '16',
      }, fallbackId: 'chat');
      gateway.taps.add(next);
      gateway.taps.add(next);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/messages/42');
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/messages/41');
      expect(repo.calls, isEmpty);
    },
  );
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
        AppRoutes.home,
        AppRoutes.appIntro,
        AppRoutes.login,
        AppRoutes.register,
        '/learning/assignments/10/3',
        '/messages/41',
        '/messages/42',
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
      assignmentRepository: NotificationAssignmentFake(),
      repository: repo,
      service: service,
      session: session,
      router: router,
      child: MaterialApp.router(
        routerConfig: router,
        scaffoldMessengerKey: AppNotification.scaffoldMessengerKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (router, session);
}
