import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/data_sources/api_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/entities/email_request_limit.dart';

import '../../../helpers/fakes/fake_token_storage.dart';
import '../../../helpers/network/fake_dio_adapter.dart';

void main() {
  for (final code in [1006, 1012, 1013, 1014, 1017, 2002, 2003]) {
    test(
      'email error $code retains a typed, non-sensitive recovery reason',
      () async {
        final f = _Fixture()..errorCode = code;
        final result = await f.repo.verifyRegistration(_email, '123456');
        expect((result.failureOrNull!.cause! as EmailAuthError).code, code);
        expect(f.storage.writeCount, 0);
      },
    );
  }
  for (final code in [1015, 1016]) {
    test('email rate limit $code honors JSON retryAfterSeconds', () async {
      final f = _Fixture()..errorCode = code;
      const retryDelay = Duration(seconds: 90);
      // Match retryAt's millisecond precision and allow actual request latency.
      final before = DateTime.now().millisecondsSinceEpoch;
      final result = await f.repo.resendRegistrationOtp(_email);
      final after = DateTime.now().millisecondsSinceEpoch;
      expect(result.isFailure, isTrue);
      final limit = result.failureOrNull!.cause! as EmailRequestLimit;
      expect(limit.code, code);
      expect(limit.retryAt, isNotNull);
      expect(
        limit.retryAt!.millisecondsSinceEpoch,
        inInclusiveRange(
          before + retryDelay.inMilliseconds,
          after + retryDelay.inMilliseconds,
        ),
      );
      expect(f.adapter.requests, hasLength(1));
      expect(f.storage.writeCount, 0);
    });
  }

  test(
    'registration stays anonymous until verification establishes the session',
    () async {
      final f = _Fixture();
      final challenge = await f.repo.register(
        fullName: 'Learner',
        email: _email,
        password: 'Password1!',
      );
      expect(challenge.dataOrNull!.expiresInSeconds, 600);
      expect(challenge.dataOrNull!.resendAfterSeconds, 45);
      expect(f.storage.writeCount, 0);
      await f.repo.resendRegistrationOtp(_email);
      final resend = f.adapter.requests.last;
      expect(resend.path, '/api/v1/auth/register/resend-otp');
      expect(resend.queryParameters, {'email': _email});
      expect(resend.data, isNull);
      expect(f.storage.writeCount, 0);
      final session = await f.repo.verifyRegistration(_email, '012345');
      expect(session.isSuccess, isTrue);
      expect(f.adapter.requests.last.data, {'email': _email, 'otp': '012345'});
      expect(f.storage.writeCount, 1);
      expect(f.storage.tokenPair, isNotNull);
      expect(session.dataOrNull!.user.email, _email);
      expect(
        session.dataOrNull!.tokenPair.snapshot!.onboardingCompleted,
        isFalse,
      );
      expect(
        f.adapter.requests.map((r) => r.extra),
        everyElement(AuthenticationRequestExtras.publicAuth),
      );
    },
  );

  test(
    'reset uses email/otp then token/newPassword; never stores login credentials',
    () async {
      final f = _Fixture();
      await f.repo.forgotPassword(_email);
      expect(f.adapter.requests.last.queryParameters, {'email': _email});
      expect(f.adapter.requests.last.data, isNull);
      final grant = await f.repo.verifyResetOtp(_email, '012345');
      expect(grant.dataOrNull!.token, 'reset-grant');
      expect(grant.dataOrNull!.expiresInSeconds, 120);
      expect(f.adapter.requests.last.path, '/api/v1/auth/verify-reset-otp');
      expect(f.adapter.requests.last.data, {'email': _email, 'otp': '012345'});
      final result = await f.repo.resetPassword(
        grant.dataOrNull!.token,
        'Password2!',
      );
      expect(result.isSuccess, isTrue);
      expect(f.adapter.requests.last.path, '/api/v1/auth/reset-password');
      expect(f.adapter.requests.last.data, {
        'token': 'reset-grant',
        'newPassword': 'Password2!',
      });
      expect(f.storage.writeCount, 0);
      expect(f.storage.tokenPair, isNull);
      expect(grant.dataOrNull.toString(), isNot(contains('reset-grant')));
    },
  );

  for (final invalid in ['email', 'expiresInSeconds', 'resendAfterSeconds']) {
    test(
      'registration rejects missing critical $invalid rather than inventing metadata',
      () async {
        final f = _Fixture()..removeField = invalid;
        final result = await f.repo.register(
          fullName: 'Learner',
          email: _email,
          password: 'Password1!',
        );
        expect(result.isFailure, isTrue);
        expect(f.storage.writeCount, 0);
      },
    );
  }

  test(
    'verification identity mismatch and invalid reset grant fail closed',
    () async {
      final f = _Fixture()..removeField = 'email';
      final result = await f.repo.verifyRegistration(_email, '123456');
      expect(result.isFailure, isTrue);
      expect(f.storage.writeCount, 0);
      f.removeField = 'resetToken';
      expect((await f.repo.verifyResetOtp(_email, '123456')).isFailure, isTrue);
    },
  );

  test(
    'verification and resend honor server Retry-After without replay or token writes',
    () async {
      final f = _Fixture()..limited = true;
      final first = await f.repo.verifyRegistration(_email, '123456');
      final second = await f.repo.resendRegistrationOtp(_email);
      final third = await f.repo.verifyResetOtp(_email, '123456');
      for (final failure in [
        first.failureOrNull,
        second.failureOrNull,
        third.failureOrNull,
      ]) {
        expect(failure!.cause, isA<EmailRequestLimit>());
        expect((failure.cause! as EmailRequestLimit).retryAt, isNotNull);
      }
      expect(f.adapter.requests, hasLength(3));
      expect(f.storage.writeCount, 0);
    },
  );
}

const _email = 'learner@example.test';

final class _Fixture {
  _Fixture() {
    adapter = FakeDioAdapter(
      responseData: (request) {
        if (errorCode != null) {
          throw DioException(
            requestOptions: request,
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: request,
              statusCode: 400,
              data: {
                'code': errorCode,
                'data': {'retryAfterSeconds': 90},
              },
            ),
          );
        }
        if (limited) {
          throw DioException(
            requestOptions: request,
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: request,
              statusCode: 429,
              headers: Headers.fromMap({
                'retry-after': ['60'],
              }),
            ),
          );
        }
        final data = switch (request.path) {
          '/api/v1/auth/register' ||
          '/api/v1/auth/register/resend-otp' => <String, dynamic>{
            'email': _email,
            'expiresInSeconds': 600,
            'resendAfterSeconds': 45,
          },
          '/api/v1/auth/register/verify' => <String, dynamic>{
            'email': removeField == 'email' ? 'other@example.test' : _email,
            'userId': 42,
            'fullName': 'Learner',
            'accessToken': 'access',
            'refreshToken': 'refresh',
            'tokenType': 'Bearer',
            'expiresIn': 3600,
            'role': 'STUDENT',
            'provider': 'LOCAL',
            'onboardingCompleted': false,
          },
          '/api/v1/auth/verify-reset-otp' => <String, dynamic>{
            'resetToken': 'reset-grant',
            'expiresInSeconds': 120,
          },
          _ => null,
        };
        if (removeField != null &&
            request.path != '/api/v1/auth/register/verify') {
          data?.remove(removeField);
        }
        return {'success': true, 'message': 'ok', 'data': data};
      },
    );
    final api = AuthenticationApi(
      Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter,
    );
    repo = AuthenticationRepositoryImpl(
      remoteDataSource: ApiAuthenticationRemoteDataSource(
        publicApi: api,
        authenticatedApi: api,
      ),
      tokenManager: TokenManager(storage),
    );
  }
  final storage = FakeTokenStorage();
  late final FakeDioAdapter adapter;
  late final AuthenticationRepositoryImpl repo;
  String? removeField;
  bool limited = false;
  int? errorCode;
}
