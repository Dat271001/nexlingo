import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api_envelopes.dart';
import 'package:nexlingo/features/authentication/data/data_sources/api_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/backend_refresh_token_operation.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';

import '../../../../helpers/network/fake_dio_adapter.dart';

void main() {
  group('ApiAuthenticationRemoteDataSource', () {
    test(
      'recovery uses public POST query without a password or body',
      () async {
        final fixture = _RemoteFixture();
        await fixture.dataSource.forgotPassword('learner@example.test');
        final request = fixture.publicAdapter.requests.single;
        expect(request.method, 'POST');
        expect(request.path, '/api/v1/auth/forgot-password');
        expect(request.queryParameters, {'email': 'learner@example.test'});
        expect(request.data, isNull);
        expect(request.extra, AuthenticationRequestExtras.publicAuth);
        expect(fixture.authenticatedAdapter.requests, isEmpty);
      },
    );

    test('recovery rejects an unsuccessful envelope', () async {
      final fixture = _RemoteFixture(loginSuccess: false);
      await expectLater(
        fixture.dataSource.forgotPassword('learner@example.test'),
        throwsA(isA<ApiResponseContractException>()),
      );
    });

    test('uses the public API for login with public-auth metadata', () async {
      final fixture = _RemoteFixture();

      final session = await fixture.dataSource.login(
        const LoginRequestDto(
          email: 'learner@example.test',
          password: 'ExistingPassword',
        ),
      );

      expect(session.user.email, 'learner@example.test');
      expect(
        fixture.publicAdapter.requests.single.extra,
        AuthenticationRequestExtras.publicAuth,
      );
      expect(fixture.authenticatedAdapter.requests, isEmpty);
    });

    test(
      'uses the public API for register and omits an absent phone',
      () async {
        final fixture = _RemoteFixture();

        await fixture.dataSource.register(
          const RegisterRequestDto(
            fullName: 'Test Learner',
            email: 'learner@example.test',
            password: 'Password1!',
          ),
        );

        final request = fixture.publicAdapter.requests.single;
        expect(request.extra, AuthenticationRequestExtras.publicAuth);
        expect(request.data, isA<Map<String, dynamic>>());
        expect(
          (request.data as Map<String, dynamic>).containsKey('phone'),
          isFalse,
        );
        expect(fixture.authenticatedAdapter.requests, isEmpty);
      },
    );

    test('uses the authenticated API for me and change password', () async {
      final fixture = _RemoteFixture();

      final user = await fixture.dataSource.me();
      final tokens = await fixture.dataSource.changePassword(
        const ChangePasswordRequestDto(
          oldPassword: 'ExistingPassword',
          newPassword: 'Password2!',
          confirmPassword: 'Password2!',
        ),
      );

      expect(user.email, 'learner@example.test');
      expect(tokens.accessToken, 'changed-access');
      expect(tokens.refreshToken, 'changed-refresh');
      expect(
        fixture.authenticatedAdapter.requests.map((request) => request.path),
        <String>['/api/v1/users/me', '/api/v1/auth/change-password'],
      );
      expect(fixture.publicAdapter.requests, isEmpty);
    });

    test(
      'logout uses the captured bearer without token injection or refresh',
      () async {
        final fixture = _RemoteFixture();

        await fixture.dataSource.logout(
          'refresh-token-for-test',
          accessToken: 'captured-access-token',
        );

        final request = fixture.authenticatedAdapter.requests.single;
        expect(request.path, '/api/v1/auth/logout');
        expect(request.extra, {
          ...AuthenticationRequestExtras.logout,
          RequestExtraKeys.skipAuthentication: true,
        });
        expect(
          request.headers['authorization'],
          'Bearer captured-access-token',
        );
        expect((request.data as Map)['refreshToken'], 'refresh-token-for-test');
        expect(fixture.publicAdapter.requests, isEmpty);
      },
    );

    test('logout rejects an unsuccessful server envelope', () async {
      final fixture = _RemoteFixture(loginSuccess: false);
      await expectLater(
        fixture.dataSource.logout('synthetic-refresh'),
        throwsA(isA<ApiResponseContractException>()),
      );
      final request = fixture.authenticatedAdapter.requests.single;
      expect(request.queryParameters, isEmpty);
      expect(request.uri.query, isEmpty);
    });

    test('rejects a backend envelope that declares failure', () async {
      final fixture = _RemoteFixture(loginSuccess: false);

      await expectLater(
        fixture.dataSource.login(
          const LoginRequestDto(
            email: 'learner@example.test',
            password: 'ExistingPassword',
          ),
        ),
        throwsA(isA<ApiResponseContractException>()),
      );
    });

    test('rejects login data that omits a domain-critical token', () async {
      final fixture = _RemoteFixture(loginAccessToken: '');

      await expectLater(
        fixture.dataSource.login(
          const LoginRequestDto(
            email: 'learner@example.test',
            password: 'ExistingPassword',
          ),
        ),
        throwsA(isA<ApiResponseContractException>()),
      );
    });
  });

  group('BackendRefreshTokenOperation', () {
    test('returns a token pair from the public refresh API only', () async {
      final fixture = _RemoteFixture();
      final operation = BackendRefreshTokenOperation(fixture.publicApi);

      final tokenPair = await operation('refresh-token-for-test');

      final request = fixture.publicAdapter.requests.single;
      expect(request.uri.query, isEmpty);
      expect(request.data, {'refreshToken': 'refresh-token-for-test'});
      expect(request.contentType, Headers.jsonContentType);

      expect(
        tokenPair,
        const TokenPair(
          accessToken: 'access-token-for-test',
          refreshToken: 'refresh-token-for-test',
        ),
      );
      expect(
        fixture.publicAdapter.requests.single.extra,
        AuthenticationRequestExtras.publicAuth,
      );
      expect(fixture.authenticatedAdapter.requests, isEmpty);
    });
  });
}

final class _RemoteFixture {
  _RemoteFixture({
    this.loginSuccess = true,
    this.loginAccessToken = 'access-token-for-test',
  }) {
    publicAdapter = FakeDioAdapter(
      responseData: (options) => _responseFor(
        options,
        loginSuccess: loginSuccess,
        loginAccessToken: loginAccessToken,
      ),
    );
    authenticatedAdapter = FakeDioAdapter(
      responseData: (options) => _responseFor(
        options,
        loginSuccess: loginSuccess,
        loginAccessToken: loginAccessToken,
      ),
    );
    publicApi = AuthenticationApi(
      Dio(BaseOptions(baseUrl: 'https://public.example.test'))
        ..httpClientAdapter = publicAdapter,
    );
    final authenticatedApi = AuthenticationApi(
      Dio(BaseOptions(baseUrl: 'https://authenticated.example.test'))
        ..httpClientAdapter = authenticatedAdapter,
    );
    dataSource = ApiAuthenticationRemoteDataSource(
      publicApi: publicApi,
      authenticatedApi: authenticatedApi,
    );
  }

  final bool loginSuccess;
  final String loginAccessToken;
  late final FakeDioAdapter publicAdapter;
  late final FakeDioAdapter authenticatedAdapter;
  late final AuthenticationApi publicApi;
  late final ApiAuthenticationRemoteDataSource dataSource;
}

Map<String, dynamic> _responseFor(
  RequestOptions options, {
  required bool loginSuccess,
  required String loginAccessToken,
}) {
  if (options.path.contains('forgot-password') ||
      options.path.contains('logout')) {
    return {'success': loginSuccess, 'data': null};
  }
  if (options.path.contains('change-password')) {
    return {
      'success': true,
      'data': {
        'accessToken': 'changed-access',
        'refreshToken': 'changed-refresh',
        'tokenType': 'Bearer',
        'userId': 42,
        'email': 'learner@example.test',
        'role': 'STUDENT',
      },
    };
  }
  if (options.path.contains('login') || options.path.contains('refresh')) {
    return <String, dynamic>{
      'success': loginSuccess,
      'message': loginSuccess ? 'ok' : 'invalid credentials',
      'data': <String, dynamic>{
        'accessToken': loginAccessToken,
        'refreshToken': 'refresh-token-for-test',
        'tokenType': 'Bearer',
        'expiresIn': 3600,
        'userId': 42,
        'email': 'learner@example.test',
        'fullName': 'Test Learner',
        'role': 'LEARNER',
        'provider': 'LOCAL',
      },
      'timestamp': '2026-08-19T00:00:00Z',
    };
  }
  if (options.path.contains('register') || options.path.contains('me')) {
    return <String, dynamic>{
      'success': true,
      'message': 'ok',
      'data': <String, dynamic>{
        'id': 42,
        'expiresInSeconds': 600,
        'resendAfterSeconds': 30,
        'email': 'learner@example.test',
        'fullName': 'Test Learner',
        'role': 'LEARNER',
        'provider': 'LOCAL',
        'isActive': true,
        'createdAt': '2026-08-19T00:00:00Z',
        'updatedAt': '2026-08-19T00:00:00Z',
      },
      'timestamp': '2026-08-19T00:00:00Z',
    };
  }
  return <String, dynamic>{
    'success': true,
    'message': 'ok',
    'timestamp': '2026-08-19T00:00:00Z',
  };
}
