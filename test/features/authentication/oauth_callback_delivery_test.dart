import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/authentication_flow.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/data/data_sources/system_oauth_browser.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/exchange_oauth_code_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';

import '../../helpers/fakes/fake_app_preferences.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';

const _code = '550e8400-e29b-41d4-a716-446655440000';
const _callback = 'englishapp://oauth2/redirect?code=$_code';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'initial and platform URI share one owner, duplicates never reach Router',
    (tester) async {
      final browser = SystemOAuthBrowser(baseUrl: 'https://backend.test');
      addTearDown(browser.dispose);
      final fallback = _RouteObserver();
      browser.attach(initialUri: _callback);
      browser.attach(initialUri: _callback);
      tester.binding.addObserver(fallback);
      addTearDown(() => tester.binding.removeObserver(fallback));

      expect(await browser.takePendingCallback(), _callback);
      await _deliver(_callback);
      await _deliver(_callback.replaceFirst(_code, _code.toUpperCase()));
      expect(await browser.hasPendingCallback(), false);
      expect(fallback.deliveries, 0);
      await _deliver('englishapp://other/route');
      expect(fallback.deliveries, 1);
      await browser.dispose();
      await _deliver(_callback);
      expect(fallback.deliveries, 2);
    },
  );

  for (final uri in [
    'https://oauth2/redirect?code=$_code',
    'englishapp://other/redirect?code=$_code',
    'englishapp://oauth2/other?code=$_code',
  ]) {
    test('ignores unrelated URI $uri', () async {
      final browser = SystemOAuthBrowser(baseUrl: 'https://backend.test');
      addTearDown(browser.dispose);
      expect(browser.handleIncomingOAuthUri(Uri.parse(uri)), false);
      expect(await browser.hasPendingCallback(), false);
    });
  }

  testWidgets('missing code produces safe login error without exchange', (
    tester,
  ) async {
    final f = _Fixture();
    addTearDown(f.dispose);
    await tester.pumpWidget(f.app());
    f.browser.handleIncomingOAuthUri(Uri.parse('englishapp://oauth2/redirect'));
    await tester.pump();
    expect(f.login.state.failure?.cause, OAuthFailure.invalidCallback);
    expect(f.login.state.isBusy, false);
    verifyNever(() => f.repository.exchangeOAuthCode(any()));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'in-flight, rebuild, success and logout duplicates exchange and authenticate once',
    (tester) async {
      final f = _Fixture();
      addTearDown(f.dispose);
      final exchange = Completer<Result<AuthSession>>();
      var exchanges = 0;
      when(() => f.repository.exchangeOAuthCode(any())).thenAnswer((_) {
        exchanges++;
        return exchange.future;
      });
      var authenticated = 0;
      final subscription = f.session.stream.listen((state) {
        if (state is SessionAuthenticated) authenticated++;
      });
      addTearDown(subscription.cancel);
      f.browser.attach(initialUri: _callback);
      await tester.pumpWidget(f.app());
      await tester.pump();
      expect(f.login.state.oauthPhase, OAuthPhase.exchangingCode);
      await _deliver(_callback);
      await tester.pumpWidget(
        f.app(child: const SizedBox(key: Key('recreated-login'))),
      );
      await tester.pump();
      await _deliver(_callback);
      expect(exchanges, 1);
      exchange.complete(Result.success(_session));
      await tester.pump();
      await tester.pump();
      expect(authenticated, 1);
      expect(f.onboarding.statusCallCount, 0);
      await _deliver(_callback);
      await tester.pump();
      expect(authenticated, 1);

      f.session.add(const SessionLoginRequested());
      await tester.pump();
      expect(f.login.state.status, LoginStatus.initial);
      await _deliver(_callback);
      await tester.pump();
      expect(exchanges, 1);
      expect(f.session.state, isA<SessionUnauthenticated>());
      expect(f.login.state.failure, isNull);
      // The old code stays consumed, but a new sign-in can still succeed.
      f.browser.handleIncomingOAuthUri(
        Uri.parse('${_callback.substring(0, _callback.length - 1)}1'),
      );
      await tester.pump();
      await tester.pump();
      expect(exchanges, 2);
      expect(authenticated, 2);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'return without callback cancels; late callback is still delivered',
    (tester) async {
      final browser = SystemOAuthBrowser(
        baseUrl: 'https://backend.test',
        launch: (_) async => true,
      );
      addTearDown(browser.dispose);
      String? result = 'waiting';
      unawaited(browser.open().then((value) => result = value));
      browser.didChangeAppLifecycleState(AppLifecycleState.paused);
      browser.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 1));
      expect(result, isNull);
      browser.handleIncomingOAuthUri(Uri.parse(_callback));
      expect(await browser.takePendingCallback(), _callback);
    },
  );

  testWidgets('callback after resume wins over cancellation grace', (
    tester,
  ) async {
    final browser = SystemOAuthBrowser(
      baseUrl: 'https://backend.test',
      launch: (_) async => true,
    );
    addTearDown(browser.dispose);
    final result = browser.open();
    browser.didChangeAppLifecycleState(AppLifecycleState.paused);
    browser.didChangeAppLifecycleState(AppLifecycleState.resumed);
    browser.handleIncomingOAuthUri(Uri.parse(_callback));
    expect(await result, _callback);
    await tester.pump(const Duration(seconds: 2));
    expect(await browser.hasPendingCallback(), false);
  });

  test(
    'browser launch failure is typed and disposal releases pending wait',
    () async {
      final browser = SystemOAuthBrowser(
        baseUrl: 'https://backend.test',
        launch: (_) async => false,
      );
      await expectLater(browser.open(), throwsA(OAuthFailure.unavailable));
      await browser.dispose();
      final pending = SystemOAuthBrowser(
        baseUrl: 'https://backend.test',
        launch: (_) async => true,
      );
      final result = pending.open();
      await pending.dispose();
      expect(await result, isNull);
    },
  );
}

Future<void> _deliver(String uri) async {
  await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .handlePlatformMessage(
        'flutter/navigation',
        const JSONMethodCodec().encodeMethodCall(
          MethodCall('pushRouteInformation', {'location': uri}),
        ),
        (_) {},
      );
}

final class _RouteObserver with WidgetsBindingObserver {
  int deliveries = 0;
  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async {
    deliveries++;
    return true;
  }
}

final class _Repository extends Mock implements AuthenticationRepository {}

final class _Cache extends Mock implements AccountSetupCache {}

final _session = AuthSession(
  user: const AuthenticatedUser(
    id: '42',
    fullName: 'Learner',
    email: 'learner@test.com',
  ),
  tokenPair: TokenPair(
    accessToken: 'test-access',
    refreshToken: 'test-refresh',
    snapshot: SessionSnapshot(
      userId: '42',
      fullName: 'Learner',
      email: 'learner@test.com',
      updatedAt: DateTime.utc(2026),
      onboardingCompleted: true,
    ),
  ),
);

final class _Fixture {
  final repository = _Repository();
  final browser = SystemOAuthBrowser(
    baseUrl: 'https://backend.test',
    launch: (_) async => true,
  );
  final onboarding = FakeOnboardingRepository();
  late final login = LoginBloc(
    login: LoginUseCase(repository),
    exchangeOAuthCode: ExchangeOAuthCodeUseCase(repository),
    oauthBrowser: browser,
  );
  late final session = SessionBloc(
    appPreferences: FakeAppPreferences(),
    restoreSession: RestoreSessionUseCase(repository),
    logout: LogoutUseCase(repository),
    deleteAccount: DeleteAccountUseCase(repository),
    sessionExpirationNotifier: SessionExpirationNotifier(),
    accountSetupResolver: AccountSetupResolver(
      repository: onboarding,
      cache: _Cache(),
    ),
  );

  Widget app({Widget child = const SizedBox()}) => AuthenticationFlow(
    loginBloc: login,
    sessionBloc: session,
    oauthBrowser: browser,
    child: MaterialApp(home: child),
  );

  Future<void> dispose() async {
    await browser.dispose();
    unawaited(login.close());
    await session.close();
  }
}
