import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';

final class FakeAuthenticationRepository implements AuthenticationRepository {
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
  Future<Result<void>> register({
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
