import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';

final class DeleteAccountUseCase {
  const DeleteAccountUseCase(this._repository);

  final AuthenticationRepository _repository;

  Future<Result<void>> call() => _repository.deleteAccount();
}
