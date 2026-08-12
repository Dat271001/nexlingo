import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/storage/token_storage.dart';

final class TokenManager {
  TokenManager(this._storage);

  final TokenStorage _storage;

  TokenPair? _tokenPair;
  int _sessionRevision = 0;

  TokenPair? get currentTokenPair => _tokenPair;

  String? get accessToken => _tokenPair?.accessToken;

  String? get refreshToken => _tokenPair?.refreshToken;

  int get sessionRevision => _sessionRevision;

  Future<TokenPair?> restore() async {
    final tokenPair = await _storage.readTokenPair();
    _tokenPair = tokenPair;
    return tokenPair;
  }

  Future<void> writeTokenPair(TokenPair tokenPair) async {
    _tokenPair = tokenPair;
    await _storage.writeTokenPair(tokenPair);
  }

  Future<bool> writeTokenPairFromRefresh(
    TokenPair tokenPair, {
    required int expectedRevision,
  }) async {
    if (expectedRevision != _sessionRevision) {
      return false;
    }
    await writeTokenPair(tokenPair);
    return true;
  }

  Future<void> clear() async {
    _sessionRevision += 1;
    _tokenPair = null;
    await _storage.clear();
  }
}
