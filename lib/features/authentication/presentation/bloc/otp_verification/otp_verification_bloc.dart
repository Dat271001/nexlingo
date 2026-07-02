import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/resend_otp_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/verify_otp_use_case.dart';

sealed class OtpVerificationEvent {
  const OtpVerificationEvent();
}

final class OtpSubmitted extends OtpVerificationEvent {
  const OtpSubmitted({required this.otp});

  final String otp;
}

final class OtpResendRequested extends OtpVerificationEvent {
  const OtpResendRequested();
}

enum OtpVerificationStatus { initial, loading, success, failure, resent }

final class OtpVerificationState {
  const OtpVerificationState({
    required this.status,
    this.failure,
    this.user,
    this.cooldownSeconds = 30,
  });

  const OtpVerificationState.initial()
    : status = OtpVerificationStatus.initial,
      failure = null,
      user = null,
      cooldownSeconds = 30;

  final OtpVerificationStatus status;
  final AppFailure? failure;
  final AuthenticatedUser? user;
  final int cooldownSeconds;

  OtpVerificationState copyWith({
    OtpVerificationStatus? status,
    AppFailure? failure,
    AuthenticatedUser? user,
    int? cooldownSeconds,
    bool clearFailure = false,
    bool clearUser = false,
  }) {
    return OtpVerificationState(
      status: status ?? this.status,
      failure: clearFailure ? null : failure ?? this.failure,
      user: clearUser ? null : user ?? this.user,
      cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
    );
  }
}

final class OtpVerificationBloc
    extends Bloc<OtpVerificationEvent, OtpVerificationState> {
  OtpVerificationBloc({
    required String challengeId,
    required VerifyOtpUseCase verifyOtp,
    required ResendOtpUseCase resendOtp,
  }) : _challengeId = challengeId,
       _verifyOtp = verifyOtp,
       _resendOtp = resendOtp,
       super(const OtpVerificationState.initial()) {
    on<OtpSubmitted>(_onSubmitted, transformer: droppable());
    on<OtpResendRequested>(_onResendRequested, transformer: restartable());
  }

  final String _challengeId;
  final VerifyOtpUseCase _verifyOtp;
  final ResendOtpUseCase _resendOtp;

  Future<void> _onSubmitted(
    OtpSubmitted event,
    Emitter<OtpVerificationState> emit,
  ) async {
    emit(
      state.copyWith(
        status: OtpVerificationStatus.loading,
        clearFailure: true,
        clearUser: true,
      ),
    );
    final result = await _verifyOtp(
      VerifyOtpCommand(challengeId: _challengeId, otp: event.otp),
    );
    result.fold(
      onSuccess: (session) {
        emit(
          state.copyWith(
            status: OtpVerificationStatus.success,
            user: session.user,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: OtpVerificationStatus.failure,
            failure: failure,
            clearUser: true,
          ),
        );
      },
    );
  }

  Future<void> _onResendRequested(
    OtpResendRequested event,
    Emitter<OtpVerificationState> emit,
  ) async {
    final result = await _resendOtp(_challengeId);
    result.fold(
      onSuccess: (challenge) {
        emit(
          state.copyWith(
            status: OtpVerificationStatus.resent,
            cooldownSeconds: challenge.cooldownSeconds,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: OtpVerificationStatus.failure,
            failure: failure,
          ),
        );
      },
    );
  }
}
