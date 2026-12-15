import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/data_sources/api_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/system_oauth_browser.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_callback.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/exchange_oauth_code_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes/fake_app_preferences.dart';
import '../../helpers/fakes/fake_oauth_browser.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';
import '../../helpers/fakes/fake_token_storage.dart';
import '../../helpers/network/fake_dio_adapter.dart';

const code = '550e8400-e29b-41d4-a716-446655440000';
const callback = 'englishapp://oauth2/redirect?code=$code';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Google account switch replaces secure identity and isolates SWR without stale authorization',
    () async {
      final cache = SwrCache();
      await cache.activateAccount('old');
      await cache.put(
        CacheKeys.profile,
        const AuthenticatedUser(
          id: 'old',
          fullName: 'Old User',
          email: 'old@test.com',
        ),
      );
      final f = await _Fixture.create(
        swrCache: cache,
        initialTokens: TokenPair(
          accessToken: 'stale-access',
          refreshToken: 'stale-refresh',
          snapshot: SessionSnapshot(
            userId: 'old',
            fullName: 'Old User',
            email: 'old@test.com',
            updatedAt: DateTime.utc(2026),
            onboardingCompleted: true,
          ),
        ),
        next: 'GOAL_SURVEY',
      );
      final finished = f.session.stream.firstWhere(
        (s) => s is SessionOnboardingRequired,
      );
      f.login.add(const LoginGoogleRequested());
      final state = await finished as SessionOnboardingRequired;
      expect(state.destination.kind, AccountSetupDestinationKind.goalSurvey);
      expect(f.storage.tokenPair?.snapshot?.userId, '42');
      expect(cache.accountId, '42');
      expect(
        cache
            .get<AuthenticatedUser>(CacheKeys.profile, CachePolicies.profile)
            ?.data
            .id,
        '42',
      );
      expect(
        f.adapter.requests.single.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('authorization')),
      );
      await f.repository.logout();
      expect(cache.accountId, isNull);
    },
  );

  for (final code in [3003, 1002, 4001, 2001]) {
    test(
      'HTTP error $code is not retried and never stores credentials',
      () async {
        final f = await _Fixture.create(httpError: code);
        final done = f.login.stream.firstWhere(
          (s) => s.status == LoginStatus.failure,
        );
        f.login.add(const LoginGoogleRequested());
        final state = await done;
        if (code == 3003) expect(state.failure?.cause, OAuthFailure.expired);
        if (code == 1002) {
          expect(state.failure?.cause, OAuthFailure.accountLocked);
        }
        expect(f.storage.writeCount, 0);
        expect(f.adapter.requests.length, 1);
        expect(state.isBusy, isFalse);
      },
    );
  }

  test(
    'unknown OAuth route uses the existing one-status recovery only',
    () async {
      final f = await _Fixture.create(next: null);
      final done = f.session.stream.firstWhere(
        (s) => s is SessionAuthenticated || s is SessionOnboardingRequired,
      );
      f.login.add(const LoginGoogleRequested());
      await done;
      expect(f.onboarding.statusCallCount, 1);
      expect(f.adapter.requests.map((r) => r.path), [
        '/api/v1/auth/oauth2/exchange',
      ]);
    },
  );
  test(
    'parses exact callback and rejects malformed, ambiguous and unrelated URIs',
    () {
      expect(OAuthCallback.parse(callback).code, code);
      expect(
        OAuthCallback.parse(
          'englishapp://oauth2/redirect?error=account_locked',
        ).failure,
        OAuthFailure.accountLocked,
      );
      for (final value in [
        'https://oauth2/redirect?code=$code',
        'englishapp://other/redirect?code=$code',
        'englishapp://oauth2/other?code=$code',
        'englishapp://oauth2/redirect',
        'englishapp://oauth2/redirect?code=',
        'englishapp://oauth2/redirect?code=abc',
        '$callback&code=$code',
        '$callback&error=account_locked',
        '$callback#token=secret',
        'englishapp://user@oauth2/redirect?code=$code',
        'englishapp://oauth2:443/redirect?code=$code',
      ]) {
        expect(
          OAuthCallback.parse(value).failure,
          OAuthFailure.invalidCallback,
        );
      }
    },
  );

  test(
    'iOS discards OAuth callbacks and never opens Google authorization',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final calls = <Uri>[];
      final browser = SystemOAuthBrowser(
        baseUrl: 'https://backend.test',
        launch: (uri) async {
          calls.add(uri);
          return true;
        },
      );
      addTearDown(browser.dispose);
      browser.attach(initialUri: callback);
      expect(browser.handleIncomingOAuthUri(Uri.parse(callback)), isTrue);
      expect(await browser.hasPendingCallback(), false);
      await expectLater(browser.open(), throwsA(OAuthFailure.unavailable));
      expect(calls, isEmpty);
    },
  );

  test(
    'system browser uses root HTTPS authorization URL and consumes cold callback',
    () async {
      final calls = <Uri>[];
      final browser = SystemOAuthBrowser(
        baseUrl: 'https://backend.test/api/v1?secret=no#no',
        launch: (uri) async {
          calls.add(uri);
          return true;
        },
      );
      addTearDown(browser.dispose);
      final result = browser.open();
      browser.handleIncomingOAuthUri(Uri.parse(callback));
      expect(await result, callback);
      expect(
        calls.single.toString(),
        'https://backend.test/oauth2/authorization/google',
      );
      const second =
          'englishapp://oauth2/redirect?code=550e8400-e29b-41d4-a716-446655440001';
      browser.attach(initialUri: second);
      expect(await browser.hasPendingCallback(), isTrue);
      expect(await browser.takePendingCallback(), second);
      expect(
        () =>
            SystemOAuthBrowser(baseUrl: 'http://backend.test').authorizationUri,
        throwsA(OAuthFailure.unavailable),
      );
    },
  );

  for (final next in [
    'COMPLETED',
    'GOAL_SURVEY',
    'PLACEMENT_TEST',
    'ROADMAP_GENERATING',
    'ROADMAP_FAILED',
    'SETTINGS',
    'COMPLETE',
  ]) {
    test(
      'Google $next uses one exchange and shared aggregate/status routing without me',
      () async {
        final f = await _Fixture.create(next: next);
        final destination = f.session.stream.firstWhere(
          (s) => s is SessionAuthenticated || s is SessionOnboardingRequired,
        );
        f.login.add(const LoginGoogleRequested());
        final state = await destination;
        expect(f.adapter.requests.map((r) => r.path), [
          '/api/v1/auth/oauth2/exchange',
        ]);
        final request = f.adapter.requests.single;
        expect(request.data, {'code': code});
        expect(request.extra, AuthenticationRequestExtras.publicAuth);
        expect(
          request.headers.keys.map((k) => k.toLowerCase()),
          isNot(contains('authorization')),
        );
        expect(f.storage.writeCount, 1);
        expect(f.storage.tokenPair?.snapshot?.provider, 'GOOGLE');
        expect(
          f.storage.tokenPair?.snapshot?.toJson().containsKey('nextStep'),
          false,
        );
        expect(f.onboarding.statusCallCount, next == 'COMPLETED' ? 0 : 1);
        if (state is SessionOnboardingRequired) {
          expect(state.destination.kind, switch (next) {
            'GOAL_SURVEY' => AccountSetupDestinationKind.goalSurvey,
            'PLACEMENT_TEST' => AccountSetupDestinationKind.placementIntro,
            'ROADMAP_GENERATING' => AccountSetupDestinationKind.roadmapWaiting,
            'ROADMAP_FAILED' => AccountSetupDestinationKind.roadmapFailed,
            'SETTINGS' => AccountSetupDestinationKind.settings,
            _ => AccountSetupDestinationKind.completionPending,
          });
        } else {
          expect(next, 'COMPLETED');
        }
        await f.repository.logout();
        expect(f.storage.tokenPair, isNull);
      },
    );
  }

  test(
    'cold callback exchanges exactly once without opening another browser',
    () async {
      final f = await _Fixture.create();
      f.browser.pending = callback;
      f.session.add(const SessionLoginRequested());
      final done = f.login.stream.firstWhere(
        (s) => s.status == LoginStatus.success,
      );
      f.login
        ..add(const LoginOAuthCallbackResumed())
        ..add(const LoginOAuthCallbackResumed());
      await done;
      expect(f.browser.openCount, 0);
      expect(f.adapter.requests.length, 1);
      expect(f.browser.pending, isNull);
      final duplicate = await f.repository.exchangeOAuthCode(code);
      expect(duplicate.failureOrNull?.cause, OAuthFailure.expired);
      expect(f.adapter.requests.length, 1);
    },
  );

  test(
    'double Google/password tap waits for one browser; cancel preserves Login without error',
    () async {
      final f = await _Fixture.create();
      final browser = Completer<String?>();
      f.browser.onOpen = () => browser.future;
      final waiting = f.login.stream.firstWhere(
        (s) => s.oauthPhase == OAuthPhase.waitingForCallback,
      );
      f.login
        ..add(const LoginGoogleRequested())
        ..add(const LoginGoogleRequested())
        ..add(
          const LoginSubmitted(email: 'learner@test.com', password: 'English1'),
        );
      await waiting;
      final cancelled = f.login.stream.firstWhere(
        (s) => s.oauthPhase == OAuthPhase.cancelled,
      );
      browser.complete(null);
      final state = await cancelled;
      expect(state.failure, isNull);
      expect(state.isBusy, isFalse);
      expect(f.browser.openCount, 1);
      expect(f.adapter.requests, isEmpty);
    },
  );

  for (final (backend, expected) in [
    (3003, OAuthFailure.expired),
    (1002, OAuthFailure.accountLocked),
  ]) {
    test(
      'exchange backend $backend maps friendly typed error without storing a session',
      () async {
        final f = await _Fixture.create(
          response: {
            'success': false,
            'code': backend,
            'message': 'private raw backend message',
          },
        );
        final failed = f.login.stream.firstWhere(
          (s) => s.status == LoginStatus.failure,
        );
        f.login.add(const LoginGoogleRequested());
        expect((await failed).failure?.cause, expected);
        expect(f.storage.writeCount, 0);
        expect(f.adapter.requests.length, 1);
        expect(f.login.state.isBusy, isFalse);
      },
    );
  }

  test('account_locked callback never exchanges', () async {
    final f = await _Fixture.create();
    f.browser.onOpen = () async =>
        'englishapp://oauth2/redirect?error=account_locked';
    final failed = f.login.stream.firstWhere(
      (s) => s.status == LoginStatus.failure,
    );
    f.login.add(const LoginGoogleRequested());
    expect((await failed).failure?.cause, OAuthFailure.accountLocked);
    expect(f.adapter.requests, isEmpty);
  });

  test(
    'network failure is recoverable only through a new login flow, no code replay',
    () async {
      final f = await _Fixture.create();
      f.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) => h.reject(
            DioException(
              requestOptions: o,
              type: DioExceptionType.connectionTimeout,
            ),
          ),
        ),
      );
      final failed = f.login.stream.firstWhere(
        (s) => s.status == LoginStatus.failure,
      );
      f.login.add(const LoginGoogleRequested());
      await failed;
      expect(f.login.state.isBusy, isFalse);
      expect(f.storage.tokenPair, isNull);
      expect(f.browser.openCount, 1);
      expect(
        (await f.repository.exchangeOAuthCode(code)).failureOrNull?.cause,
        OAuthFailure.expired,
      );
    },
  );

  test(
    'password and Google both use the same completion listener and secure envelope',
    () async {
      final f = await _Fixture.create();
      final done = f.login.stream.firstWhere(
        (s) => s.status == LoginStatus.success,
      );
      f.login.add(
        const LoginSubmitted(email: 'learner@test.com', password: 'English1'),
      );
      await done;
      expect(f.storage.writeCount, 1);
      expect(f.adapter.requests.single.path, '/api/v1/auth/login');
    },
  );
}

final class _Fixture {
  _Fixture(
    this.dio,
    this.adapter,
    this.storage,
    this.repository,
    this.browser,
    this.login,
    this.session,
    this.onboarding,
  );
  final Dio dio;
  final FakeDioAdapter adapter;
  final FakeTokenStorage storage;
  final AuthenticationRepositoryImpl repository;
  final FakeOAuthBrowser browser;
  final LoginBloc login;
  final SessionBloc session;
  final FakeOnboardingRepository onboarding;
  static Future<_Fixture> create({
    String? next = 'COMPLETED',
    Map<String, dynamic>? response,
    int? httpError,
    SwrCache? swrCache,
    TokenPair? initialTokens,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final storage = FakeTokenStorage()..tokenPair = initialTokens;
    final tokens = TokenManager(storage);
    await tokens.restore();
    final adapter = FakeDioAdapter(
      responseData: (r) {
        if (httpError != null) {
          throw DioException(
            requestOptions: r,
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: r,
              statusCode: httpError == 2001 ? 404 : 400,
              data: {'code': httpError, 'message': 'private raw error'},
            ),
          );
        }
        return response ??
            {
              'code': 1000,
              'success': true,
              'data': {
                'accessToken': 'private-access',
                'refreshToken': 'private-refresh',
                'tokenType': 'Bearer',
                'expiresIn': 3600,
                'userId': 42,
                'fullName': 'Test Learner',
                'email': 'learner@test.com',
                'role': 'STUDENT',
                'provider': 'GOOGLE',
                'avatarUrl': null,
                'onboardingCompleted': next == 'COMPLETED',
              },
            };
      },
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://backend.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(AuthInterceptor(tokens));
    final api = AuthenticationApi(dio);
    final repository = AuthenticationRepositoryImpl(
      remoteDataSource: ApiAuthenticationRemoteDataSource(
        publicApi: api,
        authenticatedApi: api,
      ),
      tokenManager: tokens,
      cache: swrCache,
    );
    final browser = FakeOAuthBrowser()..onOpen = () async => callback;
    final login = LoginBloc(
      login: LoginUseCase(repository),
      exchangeOAuthCode: ExchangeOAuthCodeUseCase(repository),
      oauthBrowser: browser,
    );
    final cache = SharedPreferencesAccountSetupCache(
      await SharedPreferences.getInstance(),
    );
    final onboarding = FakeOnboardingRepository(
      status: OnboardingStatus(
        nextStep: OnboardingStep.fromRaw(next),
        onboardingCompleted: next == 'COMPLETED',
        goalSurveyCompleted: false,
        placementTestCompleted: false,
        settingsCompleted: false,
        stepNumber: 1,
        totalSteps: 5,
        userName: null,
        placementCefrLevel: null,
        dailyGoalXp: null,
        roadmapGenerated: false,
      ),
    );
    final session = SessionBloc(
      appPreferences: FakeAppPreferences(),
      restoreSession: RestoreSessionUseCase(repository),
      deleteAccount: DeleteAccountUseCase(repository),
      logout: LogoutUseCase(repository),
      accountSetupResolver: AccountSetupResolver(
        repository: onboarding,
        cache: cache,
      ),
      sessionExpirationNotifier: SessionExpirationNotifier(),
    );
    final subscription = login.stream
        .where((s) => s.status == LoginStatus.success)
        .listen((s) {
          session.add(
            SessionAuthenticatedDetected(s.user!, snapshot: s.snapshot),
          );
        });
    addTearDown(() async {
      await subscription.cancel();
      await login.close();
      await session.close();
      dio.close();
    });
    return _Fixture(
      dio,
      adapter,
      storage,
      repository,
      browser,
      login,
      session,
      onboarding,
    );
  }
}
