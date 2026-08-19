import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';

final class LogoutUseCase {
  const LogoutUseCase(this._repository);

  final AuthenticationRepository _repository;

  Future<Result<void>> call() {
    return _repository.logout();
  }
}
