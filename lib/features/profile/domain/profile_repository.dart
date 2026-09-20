import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';

abstract interface class ProfileRepository {
  Stream<Result<AuthenticatedUser>> read({bool force = false});
}
