import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';

import '../../../../helpers/fakes/fake_token_storage.dart';

void main() {
  group('LoginBloc', () {
    blocTest<LoginBloc, LoginState>(
      'LoginValidationActivated sets wasSubmitted without authentication state',
      build: () => LoginBloc(
        login: LoginUseCase(
          AuthenticationRepositoryImpl.demo(FakeTokenStorage()),
        ),
      ),
      act: (bloc) => bloc.add(const LoginValidationActivated()),
      expect: () => <Matcher>[
        isA<LoginState>()
            .having((state) => state.status, 'status', LoginStatus.initial)
            .having((state) => state.wasSubmitted, 'wasSubmitted', isTrue)
            .having((state) => state.obscurePassword, 'obscurePassword', isTrue)
            .having((state) => state.failure, 'failure', isNull)
            .having((state) => state.user, 'user', isNull),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'LoginFailureCleared clears stored failure and preserves validation state',
      build: () => LoginBloc(
        login: LoginUseCase(
          AuthenticationRepositoryImpl.demo(FakeTokenStorage()),
        ),
      ),
      seed: () => const LoginState.initial().copyWith(
        status: LoginStatus.failure,
        wasSubmitted: true,
        obscurePassword: false,
        failure: const AppFailure(
          code: AppErrorCode.unauthorized,
          message: 'Invalid credentials',
        ),
      ),
      act: (bloc) => bloc.add(const LoginFailureCleared()),
      expect: () => <Matcher>[
        isA<LoginState>()
            .having((state) => state.status, 'status', LoginStatus.initial)
            .having((state) => state.wasSubmitted, 'wasSubmitted', isTrue)
            .having(
              (state) => state.obscurePassword,
              'obscurePassword',
              isFalse,
            )
            .having((state) => state.failure, 'failure', isNull),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'LoginSubmitted succeeds through LoginUseCase',
      build: () => LoginBloc(
        login: LoginUseCase(
          AuthenticationRepositoryImpl.demo(FakeTokenStorage()),
        ),
      ),
      act: (bloc) => bloc.add(
        const LoginSubmitted(
          email: DemoAuthenticationRemoteDataSource.demoEmail,
          password: DemoAuthenticationRemoteDataSource.demoPassword,
        ),
      ),
      wait: const Duration(milliseconds: 10),
      expect: () => <Matcher>[
        isA<LoginState>()
            .having((state) => state.status, 'status', LoginStatus.loading)
            .having((state) => state.wasSubmitted, 'wasSubmitted', isTrue),
        isA<LoginState>()
            .having((state) => state.status, 'status', LoginStatus.success)
            .having(
              (state) => state.user?.email,
              'user.email',
              DemoAuthenticationRemoteDataSource.demoEmail,
            ),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'LoginSubmitted stores repository failure without replacing AppFailure',
      build: () => LoginBloc(
        login: LoginUseCase(
          AuthenticationRepositoryImpl.demo(FakeTokenStorage()),
        ),
      ),
      act: (bloc) => bloc.add(
        const LoginSubmitted(email: 'demo@nexlingo.app', password: 'Wrong123'),
      ),
      wait: const Duration(milliseconds: 10),
      expect: () => <Matcher>[
        isA<LoginState>().having(
          (state) => state.status,
          'status',
          LoginStatus.loading,
        ),
        isA<LoginState>()
            .having((state) => state.status, 'status', LoginStatus.failure)
            .having(
              (state) => state.failure?.code,
              'failure.code',
              AppErrorCode.unauthorized,
            )
            .having(
              (state) => state.failure?.message,
              'failure.message',
              'Invalid credentials',
            ),
      ],
    );
  });
}
