import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';

final class RefreshSessionUseCase {
  const RefreshSessionUseCase(this._repository);

  final AuthenticationRepository _repository;

  Future<Result<AuthSession>> call(String refreshToken) {
    return _repository.refreshSession(refreshToken);
  }
}
