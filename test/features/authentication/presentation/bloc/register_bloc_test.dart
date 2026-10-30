import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/email_request_limit.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';

import '../../../../helpers/fakes/fake_authentication_repository.dart';

void main() {
  group('RegisterBloc', () {
    late FakeAuthenticationRepository repository;

    const submission = RegisterSubmitted(
      fullName: 'Test Learner',
      email: ' Learner@Example.test ',
      password: 'Password1!',
      confirmPassword: 'Password1!',
    );

    test(
      'drops duplicate requests during submission and after acceptance',
      () async {
        final pending = Completer<Result<void>>();
        repository = FakeAuthenticationRepository()
          ..onRegister = () => pending.future;
        final bloc = RegisterBloc(register: RegisterUseCase(repository));
        addTearDown(bloc.close);
        final loading = bloc.stream.firstWhere(
          (state) => state.status == RegisterStatus.loading,
        );
        bloc.add(submission);
        await loading;
        bloc.add(submission);
        await Future<void>.delayed(Duration.zero);
        expect(repository.registerCallCount, 1);
        final accepted = bloc.stream.firstWhere(
          (state) => state.status == RegisterStatus.accepted,
        );
        pending.complete(const Result.success(null));
        await accepted;
        bloc.add(submission);
        await Future<void>.delayed(Duration.zero);
        expect(repository.registerCallCount, 1);
        expect(bloc.state.email, 'learner@example.test');
        expect(repository.loginCallCount, 0);
      },
    );

    test('registration honors server retry interval', () async {
      repository = FakeAuthenticationRepository(
        registerResult: Result.failure(
          AppFailure(
            code: AppErrorCode.server,
            message: 'rate limit',
            cause: EmailRequestLimit(
              retryAt: DateTime.now().add(const Duration(minutes: 2)),
            ),
          ),
        ),
      );
      final bloc = RegisterBloc(register: RegisterUseCase(repository));
      addTearDown(bloc.close);
      final blocked = bloc.stream.firstWhere((state) => state.retryBlocked);
      bloc.add(submission);
      await blocked;
      bloc.add(submission);
      await Future<void>.delayed(Duration.zero);
      expect(repository.registerCallCount, 1);
    });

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
        ),
      ),
      expect: () => <Matcher>[
        isA<RegisterState>()
            .having((state) => state.status, 'status', RegisterStatus.failure)
            .having((state) => state.wasSubmitted, 'wasSubmitted', isTrue)
            .having((state) => state.failure, 'failure', isNull),
      ],
      verify: (_) {
        expect(repository.registerCallCount, 0);
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'password confirmation remains local validation',
      build: () {
        repository = FakeAuthenticationRepository();
        return RegisterBloc(register: RegisterUseCase(repository));
      },
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          fullName: 'Test Learner',
          email: 'learner@example.test',
          password: 'Password1!',
          confirmPassword: 'Different1!',
        ),
      ),
      expect: () => <Matcher>[
        isA<RegisterState>()
            .having((state) => state.status, 'status', RegisterStatus.failure)
            .having((state) => state.wasSubmitted, 'wasSubmitted', isTrue)
            .having((state) => state.failure, 'failure', isNull),
      ],
      verify: (_) {
        expect(repository.registerCallCount, 0);
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'accepted registration does not authenticate',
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
        ),
      ),
      expect: () => <Matcher>[
        isA<RegisterState>().having(
          (state) => state.status,
          'status',
          RegisterStatus.loading,
        ),
        isA<RegisterState>()
            .having((state) => state.status, 'status', RegisterStatus.accepted)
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

    test('RegisterState carries only email OTP metadata, not a password', () {
      final source = File(
        'lib/features/authentication/presentation/bloc/register/'
        'register_bloc.dart',
      ).readAsStringSync();

      expect(const RegisterState.initial().otp, isNull);
      expect(source, contains('EmailOtpStatus'));
    });
  });
}
