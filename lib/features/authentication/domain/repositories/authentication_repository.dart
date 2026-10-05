import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';

abstract interface class AuthenticationRepository {
  Future<Result<AuthSession>> exchangeOAuthCode(String code);

  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  });

  Future<Result<void>> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Result<AuthSession?>> restoreSession();

  Future<Result<void>> logout();

  Future<Result<void>> deleteAccount();

  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  });
}
