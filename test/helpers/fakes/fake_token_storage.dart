import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/storage/token_storage.dart';

final class FakeTokenStorage implements TokenStorage {
  TokenPair? tokenPair;
  int readCount = 0;
  int writeCount = 0;
  int clearCount = 0;

  @override
  Future<void> clear() async {
    clearCount += 1;
    tokenPair = null;
  }

  @override
  Future<TokenPair?> readTokenPair() async {
    readCount += 1;
    return tokenPair;
  }

  @override
  Future<void> writeTokenPair(TokenPair tokenPair) async {
    writeCount += 1;
    this.tokenPair = tokenPair;
  }
}
