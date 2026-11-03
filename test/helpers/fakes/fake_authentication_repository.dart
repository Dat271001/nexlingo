import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';

final class FakeAuthenticationRepository implements AuthenticationRepository {
  OtpChallenge challenge = const OtpChallenge(
    email: 'learner@example.test',
    expiresInSeconds: 600,
    resendAfterSeconds: 30,
  );
  static const registrationSession = AuthSession(
    user: DemoAuthenticatedUsers.learner,
    tokenPair: TokenPair(
      accessToken: 'verified-access',
      refreshToken: 'verified-refresh',
    ),
  );
  Result<AuthSession>? verifyRegistrationResult;
  Future<Result<AuthSession>> Function()? onVerifyRegistration;
  Result<OtpChallenge>? resendRegistrationResult;
  Result<PasswordResetGrant>? verifyResetResult;
  Result<void> resetPasswordResult = const Result.success(null);
  int verifyRegistrationCalls = 0,
      resendRegistrationCalls = 0,
      verifyResetCalls = 0,
      resetPasswordCalls = 0;
  String? lastOtp, lastResetToken;

  @override
  Future<Result<OtpChallenge>> resendRegistrationOtp(String email) async {
    resendRegistrationCalls++;
    return resendRegistrationResult ?? Result.success(challenge);
  }

  @override
  Future<Result<AuthSession>> verifyRegistration(
    String email,
    String otp,
  ) async {
    verifyRegistrationCalls++;
    lastOtp = otp;
    return onVerifyRegistration?.call() ??
        verifyRegistrationResult ??
        _unexpected<AuthSession>();
  }

  @override
  Future<Result<PasswordResetGrant>> verifyResetOtp(
    String email,
    String otp,
  ) async {
    verifyResetCalls++;
    lastOtp = otp;
    return verifyResetResult ?? _unexpected<PasswordResetGrant>();
  }

  @override
  Future<Result<void>> resetPassword(String token, String newPassword) async {
    resetPasswordCalls++;
    lastResetToken = token;
    lastNewPassword = newPassword;
    return resetPasswordResult;
  }

  @override
  Future<Result<AuthSession>> exchangeOAuthCode(String code) async {
    exchangeCallCount++;
    return exchangeResult ?? _unexpected<AuthSession>();
  }

  Result<AuthSession>? exchangeResult;
  int exchangeCallCount = 0;
  Result<void> deleteAccountResult = const Result.success(null);
  Future<Result<void>> Function()? onDeleteAccount;
  int deleteAccountCallCount = 0;
  Result<void> forgotPasswordResult = const Result.success(null);
  Future<Result<void>> Function(String)? onForgotPassword;
  Future<Result<void>> Function()? onRegister;
  int forgotPasswordCallCount = 0;
  String? lastForgotPasswordEmail;

  @override
  Future<Result<void>> forgotPassword(String email) async {
    forgotPasswordCallCount++;
    lastForgotPasswordEmail = email;
    return onForgotPassword?.call(email) ?? forgotPasswordResult;
  }

  @override
  Future<Result<void>> deleteAccount() async {
    deleteAccountCallCount++;
    return onDeleteAccount?.call() ?? deleteAccountResult;
  }

  FakeAuthenticationRepository({
    Result<AuthSession>? loginResult,
    Result<void>? registerResult,
    Result<AuthSession?>? restoreSessionResult,
    Result<void>? logoutResult,
    Result<void>? changePasswordResult,
  }) : _loginResult = loginResult ?? _unexpected<AuthSession>(),
       _registerResult = registerResult ?? _unexpected<void>(),
       _restoreSessionResult =
           restoreSessionResult ?? _unexpected<AuthSession?>(),
       _logoutResult = logoutResult ?? _unexpected<void>(),
       _changePasswordResult = changePasswordResult ?? _unexpected<void>();

  final Result<AuthSession> _loginResult;
  final Result<void> _registerResult;
  final Result<AuthSession?> _restoreSessionResult;
  final Result<void> _logoutResult;
  final Result<void> _changePasswordResult;

  int loginCallCount = 0;
  int registerCallCount = 0;
  int restoreSessionCallCount = 0;
  int logoutCallCount = 0;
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
    final result = await (onRegister?.call() ?? Future.value(_registerResult));
    return result.fold(
      onSuccess: (_) => Result.success(
        OtpChallenge(
          email: email,
          expiresInSeconds: challenge.expiresInSeconds,
          resendAfterSeconds: challenge.resendAfterSeconds,
        ),
      ),
      onFailure: Result.failure,
    );
  }

  @override
  Future<Result<AuthSession?>> restoreSession() async {
    restoreSessionCallCount += 1;
    return _restoreSessionResult;
  }

  @override
  Future<Result<void>> logout() async {
    logoutCallCount += 1;
    return _logoutResult;
  }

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

  static Result<T> _unexpected<T>() {
    return Result<T>.failure(
      const AppFailure(
        code: AppErrorCode.unknown,
        message: 'Unexpected fake authentication repository call',
      ),
    );
  }
}
