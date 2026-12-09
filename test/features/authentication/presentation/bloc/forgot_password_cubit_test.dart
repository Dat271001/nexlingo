import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/email_request_limit.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/forgot_password_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/forgot_password/forgot_password_cubit.dart';

import '../../../../helpers/fakes/fake_authentication_repository.dart';

void main() {
  test('validates and normalizes email before requesting recovery', () async {
    final repository = FakeAuthenticationRepository();
    final cubit = ForgotPasswordCubit(ForgotPasswordUseCase(repository));
    addTearDown(cubit.close);
    await cubit.submit('not-an-email');
    expect(cubit.state.invalidEmail, isTrue);
    expect(repository.forgotPasswordCallCount, 0);
    await cubit.submit(' Learner@Example.test ');
    expect(repository.lastForgotPasswordEmail, 'learner@example.test');
    expect(cubit.state.status, ForgotPasswordStatus.emailRequested);
    expect(repository.loginCallCount, 0);
  });

  test('ignores duplicates while loading and after email acceptance', () async {
    final pending = Completer<Result<void>>();
    final repository = FakeAuthenticationRepository()
      ..onForgotPassword = (_) => pending.future;
    final cubit = ForgotPasswordCubit(ForgotPasswordUseCase(repository));
    addTearDown(cubit.close);
    final first = cubit.submit('learner@example.test');
    await cubit.submit('other@example.test');
    expect(repository.forgotPasswordCallCount, 1);
    pending.complete(const Result.success(null));
    await first;
    await cubit.submit('learner@example.test');
    expect(repository.forgotPasswordCallCount, 1);
    expect(cubit.state.email, 'learner@example.test');
  });

  test('a failed request supports explicit retry, never auto retry', () async {
    final repository = FakeAuthenticationRepository()
      ..forgotPasswordResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.networkUnavailable,
          message: 'private backend error',
        ),
      );
    final cubit = ForgotPasswordCubit(ForgotPasswordUseCase(repository));
    addTearDown(cubit.close);
    await cubit.submit('learner@example.test');
    expect(cubit.state.status, ForgotPasswordStatus.failure);
    expect(repository.forgotPasswordCallCount, 1);
    repository.forgotPasswordResult = const Result.success(null);
    await cubit.submit('learner@example.test');
    expect(cubit.state.status, ForgotPasswordStatus.emailRequested);
    expect(repository.forgotPasswordCallCount, 2);
  });

  test(
    'server Retry-After blocks submits and re-enables after expiry',
    () async {
      final repository = FakeAuthenticationRepository()
        ..forgotPasswordResult = Result.failure(
          AppFailure(
            code: AppErrorCode.server,
            message: 'rate limit',
            cause: EmailRequestLimit(
              retryAt: DateTime.now().add(const Duration(milliseconds: 200)),
            ),
          ),
        );
      final cubit = ForgotPasswordCubit(ForgotPasswordUseCase(repository));
      addTearDown(cubit.close);
      await cubit.submit('learner@example.test');
      expect(cubit.state.retryBlocked, isTrue);
      await cubit.submit('other@example.test');
      expect(repository.forgotPasswordCallCount, 1);
      await cubit.stream
          .firstWhere((state) => !state.retryBlocked)
          .timeout(const Duration(seconds: 3));
      repository.forgotPasswordResult = const Result.success(null);
      await cubit.submit('learner@example.test');
      expect(repository.forgotPasswordCallCount, 2);
    },
  );

  test('closing during request ignores its late response', () async {
    final pending = Completer<Result<void>>();
    final repository = FakeAuthenticationRepository()
      ..onForgotPassword = (_) => pending.future;
    final cubit = ForgotPasswordCubit(ForgotPasswordUseCase(repository));
    final request = cubit.submit('learner@example.test');
    await cubit.close();
    pending.complete(const Result.success(null));
    await request;
    expect(cubit.state.status, ForgotPasswordStatus.loading);
  });

  test('use case rejects overlong email even without UI', () async {
    final repository = FakeAuthenticationRepository();
    final useCase = ForgotPasswordUseCase(repository);
    final result = await useCase('${'a' * 100}@example.test');
    expect(result.failureOrNull?.code, AppErrorCode.validation);
    expect(repository.forgotPasswordCallCount, 0);
  });
}
