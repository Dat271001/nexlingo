import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';

import '../../../../helpers/network/fake_dio_adapter.dart';

void main() {
  group('AuthenticationApi', () {
    test(
      'login uses the versioned public-auth endpoint and metadata',
      () async {
        final fixture = _ApiFixture();

        await fixture.api.login(
          const LoginRequestDto(
            email: 'learner@example.test',
            password: 'test',
          ),
          AuthenticationRequestExtras.publicAuth,
        );

        expect(fixture.singleRequest.path, '/api/v1/auth/login');
        expect(
          fixture.singleRequest.extra,
          AuthenticationRequestExtras.publicAuth,
        );
      },
    );

    test(
      'register uses the versioned public-auth endpoint and metadata',
      () async {
        final fixture = _ApiFixture();

        await fixture.api.register(
          const RegisterRequestDto(
            fullName: 'Test Learner',
            email: 'learner@example.test',
            password: 'test',
          ),
          AuthenticationRequestExtras.publicAuth,
        );

        expect(fixture.singleRequest.path, '/api/v1/auth/register');
        expect(
          fixture.singleRequest.extra,
          AuthenticationRequestExtras.publicAuth,
        );
      },
    );

    test('refresh sends a JSON body without credentials in the URL', () async {
      final fixture = _ApiFixture();

      await fixture.api.refreshToken({
        'refreshToken': 'refresh-token-for-test',
      }, AuthenticationRequestExtras.publicAuth);

      expect(fixture.singleRequest.path, '/api/v1/auth/refresh-token');
      expect(
        fixture.singleRequest.extra,
        AuthenticationRequestExtras.publicAuth,
      );
      expect(fixture.singleRequest.method, 'POST');
      expect(fixture.singleRequest.contentType, Headers.jsonContentType);
      expect(fixture.singleRequest.queryParameters, isEmpty);
      expect(fixture.singleRequest.uri.query, isEmpty);
      expect(
        fixture.singleRequest.uri.toString(),
        isNot(contains('refresh-token-for-test')),
      );
      expect(fixture.singleRequest.data, {
        'refreshToken': 'refresh-token-for-test',
      });
    });

    test('logout uses POST JSON without credentials in its URI', () async {
      final fixture = _ApiFixture();

      await fixture.api.logout({
        'refreshToken': 'refresh-token-for-test',
      }, AuthenticationRequestExtras.logout);

      expect(fixture.singleRequest.path, '/api/v1/auth/logout');
      expect(fixture.singleRequest.extra, AuthenticationRequestExtras.logout);
      expect(fixture.singleRequest.method, 'POST');
      expect(fixture.singleRequest.contentType, Headers.jsonContentType);
      expect(fixture.singleRequest.queryParameters, isEmpty);
      expect(fixture.singleRequest.uri.query, isEmpty);
      expect(
        fixture.singleRequest.uri.toString(),
        isNot(contains('refresh-token-for-test')),
      );
      expect(fixture.singleRequest.data, {
        'refreshToken': 'refresh-token-for-test',
      });
    });

    test(
      'me uses the current user endpoint without public-auth metadata',
      () async {
        final fixture = _ApiFixture();

        await fixture.api.me();

        expect(fixture.singleRequest.path, '/api/v1/users/me');
        expect(
          fixture.singleRequest.extra.containsKey(
            RequestExtraKeys.skipAuthentication,
          ),
          isFalse,
        );
        expect(
          fixture.singleRequest.extra.containsKey(
            RequestExtraKeys.skipTokenRefresh,
          ),
          isFalse,
        );
      },
    );

    test(
      'change password uses its versioned endpoint without public-auth metadata',
      () async {
        final fixture = _ApiFixture();

        await fixture.api.changePassword(
          const ChangePasswordRequestDto(
            oldPassword: 'test',
            newPassword: 'test',
            confirmPassword: 'test',
          ),
        );

        expect(fixture.singleRequest.path, '/api/v1/auth/change-password');
        expect(
          fixture.singleRequest.extra.containsKey(
            RequestExtraKeys.skipAuthentication,
          ),
          isFalse,
        );
        expect(
          fixture.singleRequest.extra.containsKey(
            RequestExtraKeys.skipTokenRefresh,
          ),
          isFalse,
        );
      },
    );
  });
}

final class _ApiFixture {
  _ApiFixture() {
    adapter = FakeDioAdapter(responseData: _responseFor);
    api = AuthenticationApi(
      Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter,
    );
  }

  late final FakeDioAdapter adapter;
  late final AuthenticationApi api;

  RequestOptions get singleRequest => adapter.requests.single;
}

Map<String, dynamic> _responseFor(RequestOptions options) {
  if (options.path.contains('login') || options.path.contains('refresh')) {
    return <String, dynamic>{
      'success': true,
      'message': 'ok',
      'data': <String, dynamic>{
        'accessToken': 'access-token-for-test',
        'refreshToken': 'refresh-token-for-test',
        'tokenType': 'Bearer',
        'expiresIn': 3600,
        'userId': 42,
        'email': 'learner@example.test',
        'fullName': 'Test Learner',
        'expiresInSeconds': 600,
        'resendAfterSeconds': 30,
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
