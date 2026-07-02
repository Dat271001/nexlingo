import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:nexlingo/core/storage/token_storage.dart';

final class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<void> clear() {
    return _storage.delete(key: StorageKeys.tokenPair);
  }

  @override
  Future<TokenPair?> readTokenPair() async {
    final rawValue = await _storage.read(key: StorageKeys.tokenPair);
    if (rawValue == null || rawValue.isEmpty) {
      return null;
    }
    final decoded = jsonDecode(rawValue) as Map<String, Object?>;
    return TokenPair.fromJson(decoded);
  }

  @override
  Future<void> writeTokenPair(TokenPair tokenPair) {
    return _storage.write(
      key: StorageKeys.tokenPair,
      value: jsonEncode(tokenPair.toJson()),
    );
  }
}
