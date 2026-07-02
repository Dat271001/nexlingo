import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';

final class AuthSession {
  const AuthSession({required this.user, required this.tokenPair});

  final AuthenticatedUser user;
  final TokenPair tokenPair;
}
