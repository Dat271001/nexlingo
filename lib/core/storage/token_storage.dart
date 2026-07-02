import 'package:nexlingo/core/auth/token_pair.dart';

abstract interface class TokenStorage {
  Future<TokenPair?> readTokenPair();

  Future<void> writeTokenPair(TokenPair tokenPair);

  Future<void> clear();
}
