import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';

import '../../../../helpers/fakes/fake_token_storage.dart';

void main() {
  group('Authentication use cases', () {
    test('login stores tokens and returns authenticated user', () async {
      final storage = FakeTokenStorage();
      final repository = AuthenticationRepositoryImpl.demo(storage);
      final useCase = LoginUseCase(repository);

      final result = await useCase(
        const LoginCommand(
          email: DemoAuthenticationRemoteDataSource.demoEmail,
          password: DemoAuthenticationRemoteDataSource.demoPassword,
        ),
      );

      expect(result.isSuccess, isTrue);
      expect(
        result.dataOrNull?.user.email,
        DemoAuthenticationRemoteDataSource.demoEmail,
      );
      expect(storage.tokenPair?.refreshToken, isNotEmpty);
    });

    test('login validation failure does not call storage', () async {
      final storage = FakeTokenStorage();
      final repository = AuthenticationRepositoryImpl.demo(storage);
      final useCase = LoginUseCase(repository);

      final result = await useCase(
        const LoginCommand(email: 'invalid', password: 'short'),
      );

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull?.code, AppErrorCode.validation);
      expect(storage.writeCount, 0);
    });

    test(
      'restore session returns unauthenticated when no token is stored',
      () async {
        final storage = FakeTokenStorage();
        final repository = AuthenticationRepositoryImpl.demo(storage);
        final useCase = RestoreSessionUseCase(repository);

        final result = await useCase();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, isNull);
      },
    );

    test('logout clears stored token pair', () async {
      final storage = FakeTokenStorage();
      final repository = AuthenticationRepositoryImpl.demo(storage);
      final login = LoginUseCase(repository);
      final logout = LogoutUseCase(repository);
      await login(
        const LoginCommand(
          email: DemoAuthenticationRemoteDataSource.demoEmail,
          password: DemoAuthenticationRemoteDataSource.demoPassword,
        ),
      );

      await logout();

      expect(storage.tokenPair, isNull);
      expect(storage.clearCount, 1);
    });
  });
}
