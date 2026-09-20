import 'dart:async';

import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/storage/token_storage.dart';

final class TokenManager {
  TokenManager(this._storage, {Future<void> Function()? onSessionCleared})
    : _onSessionCleared = onSessionCleared;

  final TokenStorage _storage;
  final Future<void> Function()? _onSessionCleared;

  TokenPair? _tokenPair;
  int _sessionRevision = 0;
  Future<void> _mutationTail = Future<void>.value();
  bool _canRestoreFromStorage = true;

  TokenPair? get currentTokenPair => _tokenPair;

  String? get accessToken => _tokenPair?.accessToken;

  String? get refreshToken => _tokenPair?.refreshToken;

  int get sessionRevision => _sessionRevision;

  Future<TokenPair?> restore() {
    final expectedRevision = _sessionRevision;
    return _serializeMutation(() async {
      if (expectedRevision != _sessionRevision || !_canRestoreFromStorage) {
        return null;
      }

      final tokenPair = await _storage.readTokenPair();
      if (expectedRevision != _sessionRevision || !_canRestoreFromStorage) {
        return null;
      }

      _tokenPair = tokenPair;
      return tokenPair;
    });
  }

  Future<void> writeTokenPair(TokenPair tokenPair) {
    final expectedRevision = _sessionRevision;
    return _serializeMutation(() async {
      if (expectedRevision != _sessionRevision) {
        return;
      }

      await _storage.writeTokenPair(tokenPair);
      if (expectedRevision != _sessionRevision) {
        return;
      }

      _canRestoreFromStorage = true;
      _tokenPair = tokenPair;
    });
  }

  Future<bool> writeTokenPairFromRefresh(
    TokenPair tokenPair, {
    required int expectedRevision,
  }) {
    return _serializeMutation(() async {
      if (expectedRevision != _sessionRevision) {
        return false;
      }

      await _storage.writeTokenPair(tokenPair);
      if (expectedRevision != _sessionRevision) {
        return false;
      }

      _canRestoreFromStorage = true;
      _tokenPair = tokenPair;
      return true;
    });
  }

  Future<void> clear() {
    _sessionRevision += 1;
    _tokenPair = null;
    _canRestoreFromStorage = false;
    final clearRevision = _sessionRevision;
    final clearData = _onSessionCleared?.call();

    return _serializeMutation(() async {
      await clearData;
      await _storage.clear();
      if (clearRevision == _sessionRevision) {
        _canRestoreFromStorage = true;
      }
    });
  }

  Future<T> _serializeMutation<T>(Future<T> Function() mutation) {
    final result = Completer<T>();
    _mutationTail = _mutationTail.then((_) async {
      try {
        result.complete(await mutation());
      } catch (error, stackTrace) {
        result.completeError(error, stackTrace);
      }
    });
    return result.future;
  }
}
