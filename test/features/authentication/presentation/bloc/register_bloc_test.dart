import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';

import '../../../../helpers/fakes/fake_authentication_repository.dart';

void main() {
  group('RegisterBloc', () {
    late FakeAuthenticationRepository repository;

    blocTest<RegisterBloc, RegisterState>(
      'invalid local input activates validation without calling repository',
      build: () {
        repository = FakeAuthenticationRepository();
        return RegisterBloc(register: RegisterUseCase(repository));
      },
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          fullName: '',
          email: 'bad',
          password: 'short',
          confirmPassword: 'short',
          acceptedTerms: true,
        ),
      ),
      expect: () => <Matcher>[
        isA<RegisterState>()
            .having((state) => state.status, 'status', RegisterStatus.loading)
            .having((state) => state.wasSubmitted, 'wasSubmitted', isTrue),
        isA<RegisterState>()
            .having((state) => state.status, 'status', RegisterStatus.failure)
            .having(
              (state) => state.failure?.code,
              'failure.code',
              AppErrorCode.validation,
            ),
      ],
      verify: (_) {
        expect(repository.registerCallCount, 0);
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'terms acceptance remains local validation',
      build: () {
        repository = FakeAuthenticationRepository();
        return RegisterBloc(register: RegisterUseCase(repository));
      },
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          fullName: 'Test Learner',
          email: 'learner@example.test',
          password: 'Password1!',
          confirmPassword: 'Password1!',
          acceptedTerms: false,
        ),
      ),
      expect: () => <Matcher>[
        isA<RegisterState>().having(
          (state) => state.status,
          'status',
          RegisterStatus.loading,
        ),
        isA<RegisterState>()
            .having((state) => state.status, 'status', RegisterStatus.failure)
            .having(
              (state) => state.failure?.code,
              'failure.code',
              AppErrorCode.validation,
            ),
      ],
      verify: (_) {
        expect(repository.registerCallCount, 0);
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'successful registration completes without authenticating or OTP data',
      build: () => RegisterBloc(
        register: RegisterUseCase(
          FakeAuthenticationRepository(
            registerResult: const Result<void>.success(null),
          ),
        ),
      ),
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          fullName: 'Test Learner',
          email: 'learner@example.test',
          password: 'Password1!',
          confirmPassword: 'Password1!',
          acceptedTerms: true,
        ),
      ),
      expect: () => <Matcher>[
        isA<RegisterState>().having(
          (state) => state.status,
          'status',
          RegisterStatus.loading,
        ),
        isA<RegisterState>()
            .having((state) => state.status, 'status', RegisterStatus.success)
            .having((state) => state.failure, 'failure', isNull),
      ],
    );

    blocTest<RegisterBloc, RegisterState>(
      'backend registration failure stays in failure state with AppFailure',
      build: () => RegisterBloc(
        register: RegisterUseCase(
          FakeAuthenticationRepository(
            registerResult: const Result<void>.failure(
              AppFailure(
                code: AppErrorCode.server,
                message: 'Email already exists',
              ),
            ),
          ),
        ),
      ),
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          fullName: 'Test Learner',
          email: 'learner@example.test',
          password: 'Password1!',
          confirmPassword: 'Password1!',
          acceptedTerms: true,
        ),
      ),
      expect: () => <Matcher>[
        isA<RegisterState>().having(
          (state) => state.status,
          'status',
          RegisterStatus.loading,
        ),
        isA<RegisterState>()
            .having((state) => state.status, 'status', RegisterStatus.failure)
            .having(
              (state) => state.failure?.message,
              'failure.message',
              'Email already exists',
            ),
      ],
    );

    test('RegisterState does not carry OTP challenge state', () {
      final source = File(
        'lib/features/authentication/presentation/bloc/register/'
        'register_bloc.dart',
      ).readAsStringSync();

      expect(source, isNot(contains('OtpChallenge')));
      expect(source, isNot(contains('challenge')));
    });
  });
}
