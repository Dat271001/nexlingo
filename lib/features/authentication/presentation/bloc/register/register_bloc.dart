import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/email_request_limit.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/domain/validators/email_validator.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';
import 'package:nexlingo/features/authentication/presentation/email_otp_status.dart';
import 'package:nexlingo/features/authentication/presentation/email_request_retry_timer.dart';

sealed class RegisterEvent {
  const RegisterEvent();
}

final class RegisterSubmitted extends RegisterEvent {
  const RegisterSubmitted({
    required this.fullName,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });

  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;
}

final class _RegisterRetryAvailable extends RegisterEvent {
  const _RegisterRetryAvailable();
}

final class RegisterOtpSubmitted extends RegisterEvent {
  const RegisterOtpSubmitted(this.otp);
  final String otp;
}

final class RegisterOtpResent extends RegisterEvent {
  const RegisterOtpResent();
}

final class RegisterOtpCancelled extends RegisterEvent {
  const RegisterOtpCancelled();
}

enum RegisterStatus {
  initial,
  loading,
  accepted,
  failure,
  verifying,
  resending,
  success,
}

final class RegisterState {
  const RegisterState({
    required this.status,
    required this.wasSubmitted,
    this.failure,
    this.email = '',
    this.retryBlocked = false,
    this.otp,
    this.invalidOtp = false,
    this.resendFailed = false,
    this.session,
  });

  const RegisterState.initial()
    : status = RegisterStatus.initial,
      wasSubmitted = false,
      failure = null,
      email = '',
      session = null,
      otp = null,
      invalidOtp = false,
      resendFailed = false,
      retryBlocked = false;

  final AuthSession? session;
  final RegisterStatus status;
  final bool wasSubmitted;
  final AppFailure? failure;
  final String email;
  final bool retryBlocked;
  final EmailOtpStatus? otp;
  final bool invalidOtp;
  final bool resendFailed;
  bool get isBusy =>
      status == RegisterStatus.loading ||
      status == RegisterStatus.verifying ||
      status == RegisterStatus.resending ||
      status == RegisterStatus.success;

  RegisterState copyWith({
    RegisterStatus? status,
    bool? wasSubmitted,
    AppFailure? failure,
    bool clearFailure = false,
    String? email,
    bool? retryBlocked,
    EmailOtpStatus? otp,
    bool invalidOtp = false,
    bool resendFailed = false,
    AuthSession? session,
  }) {
    return RegisterState(
      session: session ?? this.session,
      status: status ?? this.status,
      wasSubmitted: wasSubmitted ?? this.wasSubmitted,
      failure: clearFailure ? null : failure ?? this.failure,
      email: email ?? this.email,
      retryBlocked: retryBlocked ?? this.retryBlocked,
      otp: otp ?? this.otp,
      invalidOtp: invalidOtp,
      resendFailed: resendFailed,
    );
  }
}

final class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc({required RegisterUseCase register, DateTime Function()? now})
    : _register = register,
      _now = now ?? DateTime.now,
      super(const RegisterState.initial()) {
    on<RegisterSubmitted>(_onSubmitted, transformer: droppable());
    on<RegisterOtpSubmitted>(_verify, transformer: droppable());
    on<RegisterOtpResent>(_resend, transformer: droppable());
    on<RegisterOtpCancelled>((event, emit) {
      if (!state.isBusy) emit(const RegisterState.initial());
    });
    on<_RegisterRetryAvailable>((event, emit) {
      emit(state.copyWith(retryBlocked: false));
    });
  }

  final RegisterUseCase _register;
  final DateTime Function() _now;
  final _retryTimer = EmailRequestRetryTimer();

  @override
  Future<void> close() {
    _retryTimer.dispose();
    return super.close();
  }

  Future<void> _onSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    if (state.isBusy || state.otp != null || _retryTimer.isBlocked) {
      return;
    }
    if (_hasLocalValidationError(event)) {
      emit(
        state.copyWith(
          status: RegisterStatus.failure,
          wasSubmitted: true,
          clearFailure: true,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: RegisterStatus.loading,
        wasSubmitted: true,
        clearFailure: true,
      ),
    );
    final result = await _register(
      RegisterCommand(
        fullName: event.fullName,
        email: event.email,
        password: event.password,
      ),
    );
    if (emit.isDone) {
      return;
    }
    result.fold(
      onSuccess: (challenge) {
        emit(
          state.copyWith(
            status: RegisterStatus.accepted,
            email: event.email.trim().toLowerCase(),
            otp: EmailOtpStatus.start(challenge, _now()),
          ),
        );
      },
      onFailure: (failure) {
        _retryTimer.start(failure.cause, () {
          if (!isClosed) {
            add(const _RegisterRetryAvailable());
          }
        });
        emit(
          state.copyWith(
            status: RegisterStatus.failure,
            failure: failure,
            retryBlocked: _retryTimer.isBlocked,
          ),
        );
      },
    );
  }

  Future<void> _verify(
    RegisterOtpSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    final otp = state.otp;
    if (state.isBusy || otp == null) return;
    if (!RegExp(r'^[0-9]{6}$').hasMatch(event.otp) || !otp.canVerify(_now())) {
      emit(state.copyWith(invalidOtp: true, clearFailure: true));
      return;
    }
    emit(state.copyWith(status: RegisterStatus.verifying, clearFailure: true));
    final result = await _register.verify(otp.email, event.otp);
    if (emit.isDone) return;
    result.fold(
      onSuccess: (session) => emit(
        state.copyWith(status: RegisterStatus.success, session: session),
      ),
      onFailure: (failure) => emit(
        failure.cause is EmailAuthError &&
                (failure.cause! as EmailAuthError).code == 1017
            ? RegisterState(
                status: RegisterStatus.failure,
                wasSubmitted: true,
                email: state.email,
                failure: failure,
              )
            : state.copyWith(
                status: RegisterStatus.failure,
                failure: failure,
                otp: otp.withLimit(failure.cause, _now()),
              ),
      ),
    );
  }

  Future<void> _resend(
    RegisterOtpResent event,
    Emitter<RegisterState> emit,
  ) async {
    final otp = state.otp;
    if (state.isBusy || otp == null || !otp.canResend(_now())) return;
    emit(state.copyWith(status: RegisterStatus.resending, clearFailure: true));
    final result = await _register.resend(otp.email);
    if (emit.isDone) return;
    result.fold(
      onSuccess: (challenge) => emit(
        state.copyWith(
          status: RegisterStatus.accepted,
          otp: EmailOtpStatus.start(challenge, _now()),
        ),
      ),
      onFailure: (failure) => emit(
        failure.cause is EmailAuthError &&
                (failure.cause! as EmailAuthError).code == 1017
            ? RegisterState(
                status: RegisterStatus.failure,
                wasSubmitted: true,
                email: state.email,
                failure: failure,
              )
            : state.copyWith(
                status: RegisterStatus.failure,
                failure: failure,
                otp: otp.withLimit(failure.cause, _now()),
                resendFailed: true,
              ),
      ),
    );
  }

  bool _hasLocalValidationError(RegisterSubmitted event) {
    return event.fullName.trim().length < 2 ||
        event.fullName.trim().length > 100 ||
        event.email.trim().length > 100 ||
        EmailValidator.validate(event.email) != null ||
        PasswordValidator.validate(event.password) != null ||
        event.password != event.confirmPassword;
  }
}
