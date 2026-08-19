import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';

final class FakeAuthenticationRepository implements AuthenticationRepository {
  FakeAuthenticationRepository({
    Result<AuthSession>? loginResult,
    Result<OtpChallenge>? registerResult,
    Result<void>? registerBackendResult,
    Result<AuthSession?>? restoreSessionResult,
    Result<void>? logoutResult,
    Result<void>? changePasswordResult,
  }) : _loginResult = loginResult ?? _unexpected<AuthSession>(),
       _registerResult = registerResult ?? _unexpected<OtpChallenge>(),
       _registerBackendResult = registerBackendResult ?? _unexpected<void>(),
       _restoreSessionResult =
           restoreSessionResult ?? _unexpected<AuthSession?>(),
       _logoutResult = logoutResult ?? _unexpected<void>(),
       _changePasswordResult = changePasswordResult ?? _unexpected<void>();

  final Result<AuthSession> _loginResult;
  final Result<OtpChallenge> _registerResult;
  final Result<void> _registerBackendResult;
  final Result<AuthSession?> _restoreSessionResult;
  final Result<void> _logoutResult;
  final Result<void> _changePasswordResult;

  int loginCallCount = 0;
  int registerCallCount = 0;
  int registerBackendCallCount = 0;
  int changePasswordCallCount = 0;

  String? lastLoginEmail;
  String? lastLoginPassword;
  String? lastRegisterFullName;
  String? lastRegisterEmail;
  String? lastRegisterPassword;
  String? lastOldPassword;
  String? lastNewPassword;
  String? lastConfirmPassword;

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    loginCallCount += 1;
    lastLoginEmail = email;
    lastLoginPassword = password;
    return _loginResult;
  }

  @override
  Future<Result<OtpChallenge>> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    registerCallCount += 1;
    lastRegisterFullName = fullName;
    lastRegisterEmail = email;
    lastRegisterPassword = password;
    return _registerResult;
  }

  @override
  Future<Result<void>> registerBackend({
    required String fullName,
    required String email,
    required String password,
  }) async {
    registerBackendCallCount += 1;
    lastRegisterFullName = fullName;
    lastRegisterEmail = email;
    lastRegisterPassword = password;
    return _registerBackendResult;
  }

  @override
  Future<Result<AuthSession?>> restoreSession() async => _restoreSessionResult;

  @override
  Future<Result<void>> logout() async => _logoutResult;

  @override
  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    changePasswordCallCount += 1;
    lastOldPassword = oldPassword;
    lastNewPassword = newPassword;
    lastConfirmPassword = confirmPassword;
    return _changePasswordResult;
  }

  @override
  Future<Result<AuthSession>> verifyOtp({
    required String challengeId,
    required String otp,
  }) async => _unexpected<AuthSession>();

  @override
  Future<Result<OtpChallenge>> resendOtp({required String challengeId}) async =>
      _unexpected<OtpChallenge>();

  static Result<T> _unexpected<T>() {
    return Result<T>.failure(
      const AppFailure(
        code: AppErrorCode.unknown,
        message: 'Unexpected fake authentication repository call',
      ),
    );
  }
}
