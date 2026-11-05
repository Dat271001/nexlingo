import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/email_request_limit.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/forgot_password_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/forgot_password/forgot_password_cubit.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';

import '../../../../helpers/fakes/fake_authentication_repository.dart';

const _email = 'learner@example.test';
const _submit = RegisterSubmitted(
  fullName: 'Test Learner',
  email: _email,
  password: 'Password1!',
  confirmPassword: 'Password1!',
);
const _network = AppFailure(
  code: AppErrorCode.networkUnavailable,
  message: 'fixture',
);

Future<void> _event(RegisterBloc bloc, RegisterEvent event) async {
  bloc.add(event);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  test(
    'expired registration returns to the form without authenticating',
    () async {
      final repo =
          FakeAuthenticationRepository(
              registerResult: const Result.success(null),
            )
            ..verifyRegistrationResult = const Result.failure(
              AppFailure(
                code: AppErrorCode.validation,
                message: 'expired',
                cause: EmailAuthError(1017),
              ),
            );
      final bloc = RegisterBloc(register: RegisterUseCase(repo));
      addTearDown(bloc.close);
      await _event(bloc, _submit);
      await _event(bloc, const RegisterOtpSubmitted('123456'));
      expect(bloc.state.otp, isNull);
      expect(bloc.state.session, isNull);
      expect(bloc.state.isBusy, isFalse);
      await _event(bloc, _submit);
      expect(repo.registerCallCount, 2);
    },
  );

  test('server-revoked reset grant cannot be submitted again', () async {
    final now = DateTime.utc(2026, 11, 3);
    final repo = FakeAuthenticationRepository()
      ..verifyResetResult = const Result.success(
        PasswordResetGrant(token: 'grant', expiresInSeconds: 600),
      )
      ..resetPasswordResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'expired',
          cause: EmailAuthError(1006),
        ),
      );
    final cubit = ForgotPasswordCubit(
      ForgotPasswordUseCase(repo),
      now: () => now,
    );
    addTearDown(cubit.close);
    await cubit.submit(_email);
    await cubit.verify('123456');
    await cubit.reset('Password2!', 'Password2!');
    expect(cubit.state.grantExpiresAt, now);
    await cubit.reset('Password2!', 'Password2!');
    expect(repo.resetPasswordCalls, 1);
    cubit.restart();
    expect(cubit.state.otp, isNull);
  });

  test(
    'registration verifies once and exposes the authenticated session',
    () async {
      final pending = Completer<Result<AuthSession>>();
      final repo = FakeAuthenticationRepository(
        registerResult: const Result.success(null),
      )..onVerifyRegistration = () => pending.future;
      final bloc = RegisterBloc(register: RegisterUseCase(repo));
      addTearDown(bloc.close);
      await _event(bloc, _submit);
      expect(bloc.state.status, RegisterStatus.accepted);
      expect(bloc.state.otp!.email, _email);
      await _event(bloc, const RegisterOtpSubmitted('12345'));
      expect(repo.verifyRegistrationCalls, 0);
      expect(bloc.state.invalidOtp, isTrue);
      await _event(bloc, const RegisterOtpSubmitted('012345'));
      await _event(bloc, const RegisterOtpSubmitted('012345'));
      await _event(bloc, const RegisterOtpResent());
      await _event(bloc, const RegisterOtpCancelled());
      expect(bloc.state.isBusy, isTrue);
      expect(repo.verifyRegistrationCalls, 1);
      expect(repo.resendRegistrationCalls, 0);
      expect(repo.lastOtp, '012345');
      pending.complete(
        const Result.success(FakeAuthenticationRepository.registrationSession),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.status, RegisterStatus.success);
      expect(repo.loginCallCount, 0);
      expect(
        bloc.state.session,
        same(FakeAuthenticationRepository.registrationSession),
      );
    },
  );

  test(
    'registration expiry and resend use server timing, failed resend preserves it',
    () async {
      var now = DateTime.utc(2026, 10, 28);
      final repo = FakeAuthenticationRepository(
        registerResult: const Result.success(null),
      );
      final bloc = RegisterBloc(
        register: RegisterUseCase(repo),
        now: () => now,
      );
      addTearDown(bloc.close);
      await _event(bloc, _submit);
      final original = bloc.state.otp!;
      await _event(bloc, const RegisterOtpResent());
      expect(repo.resendRegistrationCalls, 0);
      now = now.add(const Duration(seconds: 601));
      await _event(bloc, const RegisterOtpSubmitted('123456'));
      expect(repo.verifyRegistrationCalls, 0);
      repo.resendRegistrationResult = const Result.failure(_network);
      await _event(bloc, const RegisterOtpResent());
      expect(bloc.state.otp!.expiresAt, original.expiresAt);
      expect(repo.registerCallCount, 1);
      repo.resendRegistrationResult = const Result.success(
        OtpChallenge(
          email: _email,
          expiresInSeconds: 600,
          resendAfterSeconds: 90,
        ),
      );
      await _event(bloc, const RegisterOtpResent());
      expect(bloc.state.otp!.expiresAt, now.add(const Duration(minutes: 10)));
      expect(bloc.state.otp!.resendAt, now.add(const Duration(seconds: 90)));
      await _event(bloc, const RegisterOtpCancelled());
      expect(bloc.state.otp, isNull);
    },
  );

  test(
    'OTP verification Retry-After locks verify and resend until that deadline',
    () async {
      var now = DateTime.utc(2026, 10, 28);
      final repo =
          FakeAuthenticationRepository(
              registerResult: const Result.success(null),
            )
            ..verifyRegistrationResult = Result.failure(
              AppFailure(
                code: AppErrorCode.server,
                message: 'limited',
                cause: EmailRequestLimit(
                  retryAt: now.add(const Duration(seconds: 120)),
                ),
              ),
            );
      final bloc = RegisterBloc(
        register: RegisterUseCase(repo),
        now: () => now,
      );
      addTearDown(bloc.close);
      await _event(bloc, _submit);
      await _event(bloc, const RegisterOtpSubmitted('123456'));
      now = now.add(const Duration(seconds: 60));
      await _event(bloc, const RegisterOtpSubmitted('123456'));
      await _event(bloc, const RegisterOtpResent());
      expect(repo.verifyRegistrationCalls, 1);
      expect(repo.resendRegistrationCalls, 0);
      now = now.add(const Duration(seconds: 61));
      repo.verifyRegistrationResult = const Result.success(
        FakeAuthenticationRepository.registrationSession,
      );
      await _event(bloc, const RegisterOtpSubmitted('123456'));
      expect(bloc.state.status, RegisterStatus.success);
    },
  );

  test(
    'reset requires verified token and valid confirmed password, never logs in',
    () async {
      final repo = FakeAuthenticationRepository()
        ..verifyResetResult = const Result.success(
          PasswordResetGrant(token: 'reset-only-secret', expiresInSeconds: 600),
        );
      final cubit = ForgotPasswordCubit(ForgotPasswordUseCase(repo));
      addTearDown(cubit.close);
      await cubit.submit(_email);
      await cubit.reset('Password2!', 'Password2!');
      expect(repo.resetPasswordCalls, 0);
      await cubit.verify('12a456');
      expect(repo.verifyResetCalls, 0);
      final first = cubit.verify('012345');
      await cubit.verify('012345');
      await first;
      expect(repo.verifyResetCalls, 1);
      expect(repo.lastOtp, '012345');
      expect(cubit.state.status, ForgotPasswordStatus.passwordRequired);
      await cubit.reset('weak', 'weak');
      await cubit.reset('Password2!', 'different');
      expect(repo.resetPasswordCalls, 0);
      repo.resetPasswordResult = const Result.failure(_network);
      await cubit.reset('Password2!', 'Password2!');
      expect(cubit.state.failure, _network);
      repo.resetPasswordResult = const Result.success(null);
      await cubit.reset('Password2!', 'Password2!');
      expect(repo.lastResetToken, 'reset-only-secret');
      expect(repo.lastNewPassword, 'Password2!');
      expect(cubit.state.status, ForgotPasswordStatus.success);
      expect(cubit.state.grantExpiresAt, isNull);
      expect(repo.loginCallCount, 0);
    },
  );

  test(
    'forgot expiry, resend failure and new code keep authoritative step state',
    () async {
      var now = DateTime.utc(2026, 10, 28);
      final repo = FakeAuthenticationRepository()
        ..verifyResetResult = const Result.success(
          PasswordResetGrant(token: 'grant', expiresInSeconds: 30),
        );
      final cubit = ForgotPasswordCubit(
        ForgotPasswordUseCase(repo),
        now: () => now,
      );
      addTearDown(cubit.close);
      await cubit.submit(_email);
      final expires = cubit.state.otp!.expiresAt;
      await cubit.resend();
      expect(repo.forgotPasswordCallCount, 1);
      await cubit.verify('123456');
      now = now.add(const Duration(seconds: 61));
      await cubit.reset('Password2!', 'Password2!');
      expect(repo.resetPasswordCalls, 0);
      repo.forgotPasswordResult = const Result.failure(_network);
      await cubit.resend();
      expect(cubit.state.grantExpiresAt, isNotNull);
      expect(cubit.state.otp!.expiresAt, expires);
      repo.forgotPasswordResult = const Result.success(null);
      await cubit.resend();
      expect(cubit.state.grantExpiresAt, isNull);
      expect(cubit.state.otp!.expiresAt, now.add(const Duration(minutes: 10)));
      now = now.add(const Duration(minutes: 11));
      await cubit.verify('123456');
      expect(repo.verifyResetCalls, 1);
      cubit.restart();
      expect(cubit.state.otp, isNull);
    },
  );
}
