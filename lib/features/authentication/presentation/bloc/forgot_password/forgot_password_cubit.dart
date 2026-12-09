import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/authentication/domain/entities/email_request_limit.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/forgot_password_use_case.dart';
import 'package:nexlingo/features/authentication/domain/validators/email_validator.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';
import 'package:nexlingo/features/authentication/presentation/email_otp_status.dart';
import 'package:nexlingo/features/authentication/presentation/email_request_retry_timer.dart';

enum ForgotPasswordStatus {
  initial,
  loading,
  emailRequested,
  failure,
  verifying,
  resending,
  passwordRequired,
  resetting,
  success,
}

final class ForgotPasswordState {
  const ForgotPasswordState({
    this.status = ForgotPasswordStatus.initial,
    this.email = '',
    this.invalidEmail = false,
    this.failure,
    this.retryBlocked = false,
    this.otp,
    this.grantExpiresAt,
    this.invalidOtp = false,
    this.passwordSubmitted = false,
    this.resendFailed = false,
  });
  final ForgotPasswordStatus status;
  final String email;
  final bool invalidEmail, retryBlocked, invalidOtp, passwordSubmitted;
  final bool resendFailed;
  final AppFailure? failure;
  final EmailOtpStatus? otp;
  final DateTime? grantExpiresAt;
  bool get isBusy => {
    ForgotPasswordStatus.loading,
    ForgotPasswordStatus.verifying,
    ForgotPasswordStatus.resending,
    ForgotPasswordStatus.resetting,
    ForgotPasswordStatus.success,
  }.contains(status);
}

final class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._forgotPassword, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const ForgotPasswordState());
  final ForgotPasswordUseCase _forgotPassword;
  final DateTime Function() _now;
  final _retryTimer = EmailRequestRetryTimer();
  PasswordResetGrant? _grant;

  Future<void> submit(String rawEmail) async {
    if (isClosed ||
        state.isBusy ||
        state.otp != null ||
        _retryTimer.isBlocked) {
      return;
    }
    final email = rawEmail.trim().toLowerCase();
    if (EmailValidator.validate(email) != null || email.length > 100) {
      emit(const ForgotPasswordState(invalidEmail: true));
      return;
    }
    emit(
      ForgotPasswordState(status: ForgotPasswordStatus.loading, email: email),
    );
    final result = await _forgotPassword(email);
    if (isClosed) return;
    result.fold(
      onSuccess: (_) => _sent(email),
      onFailure: (failure) {
        _retryTimer.start(failure.cause, () {
          if (!isClosed && state.otp == null) {
            emit(
              ForgotPasswordState(
                status: ForgotPasswordStatus.failure,
                email: email,
                failure: failure,
              ),
            );
          }
        });
        emit(
          ForgotPasswordState(
            status: ForgotPasswordStatus.failure,
            email: email,
            failure: failure,
            retryBlocked: _retryTimer.isBlocked,
          ),
        );
      },
    );
  }

  void _sent(String email) {
    _grant = null;
    emit(
      ForgotPasswordState(
        status: ForgotPasswordStatus.emailRequested,
        email: email,
        otp: EmailOtpStatus.start(
          OtpChallenge(
            email: email,
            expiresInSeconds: 600,
            resendAfterSeconds: 60,
          ),
          _now(),
        ),
      ),
    );
  }

  void restart() {
    if (isClosed || state.isBusy) return;
    _grant = null;
    emit(const ForgotPasswordState());
  }

  Future<void> verify(String code) async {
    final otp = state.otp;
    if (isClosed || state.isBusy || otp == null || _grant != null) return;
    if (!RegExp(r'^[0-9]{6}$').hasMatch(code) || !otp.canVerify(_now())) {
      emit(
        ForgotPasswordState(
          status: state.status,
          email: state.email,
          otp: otp,
          invalidOtp: true,
        ),
      );
      return;
    }
    emit(
      ForgotPasswordState(
        status: ForgotPasswordStatus.verifying,
        email: state.email,
        otp: otp,
      ),
    );
    final result = await _forgotPassword.verify(otp.email, code);
    if (isClosed) return;
    result.fold(
      onSuccess: (grant) {
        _grant = grant;
        emit(
          ForgotPasswordState(
            status: ForgotPasswordStatus.passwordRequired,
            email: state.email,
            otp: otp,
            grantExpiresAt: _now().add(
              Duration(seconds: grant.expiresInSeconds),
            ),
          ),
        );
      },
      onFailure: (failure) => emit(
        ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          email: state.email,
          otp: otp.withLimit(failure.cause, _now()),
          failure: failure,
        ),
      ),
    );
  }

  Future<void> resend() async {
    final otp = state.otp;
    if (isClosed || state.isBusy || otp == null || !otp.canResend(_now())) {
      return;
    }
    final expires = state.grantExpiresAt;
    emit(
      ForgotPasswordState(
        status: ForgotPasswordStatus.resending,
        email: state.email,
        otp: otp,
        grantExpiresAt: expires,
      ),
    );
    final result = await _forgotPassword(otp.email);
    if (isClosed) return;
    result.fold(
      onSuccess: (_) => _sent(otp.email),
      onFailure: (failure) => emit(
        ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          email: state.email,
          otp: otp.withLimit(failure.cause, _now()),
          grantExpiresAt: expires,
          failure: failure,
          resendFailed: true,
        ),
      ),
    );
  }

  Future<void> reset(String password, String confirm) async {
    final grant = _grant, expires = state.grantExpiresAt, otp = state.otp;
    if (isClosed ||
        state.isBusy ||
        grant == null ||
        expires == null ||
        !_now().isBefore(expires) ||
        otp == null ||
        (otp.blockedUntil != null && _now().isBefore(otp.blockedUntil!))) {
      return;
    }
    final valid =
        PasswordValidator.validateNewPassword(password) == null &&
        password == confirm;
    emit(
      ForgotPasswordState(
        status: valid
            ? ForgotPasswordStatus.resetting
            : ForgotPasswordStatus.passwordRequired,
        email: state.email,
        otp: otp,
        grantExpiresAt: expires,
        passwordSubmitted: true,
      ),
    );
    if (!valid) return;
    final result = await _forgotPassword.reset(grant.token, password, confirm);
    if (isClosed) return;
    result.fold(
      onSuccess: (_) {
        _grant = null;
        emit(
          ForgotPasswordState(
            status: ForgotPasswordStatus.success,
            email: state.email,
          ),
        );
      },
      onFailure: (failure) {
        final expired =
            failure.cause is EmailAuthError &&
            (failure.cause! as EmailAuthError).code == 1006;
        if (expired) _grant = null;
        emit(
          ForgotPasswordState(
            status: ForgotPasswordStatus.passwordRequired,
            email: state.email,
            otp: otp.withLimit(failure.cause, _now()),
            grantExpiresAt: expired ? _now() : expires,
            passwordSubmitted: true,
            failure: failure,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _grant = null;
    _retryTimer.dispose();
    return super.close();
  }
}
