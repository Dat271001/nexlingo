import 'dart:async';

import 'package:nexlingo/core/auth/session_snapshot.dart';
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

  Future<int> establishSession(TokenPair tokenPair) async {
    final revision = ++_sessionRevision;
    _tokenPair = null;
    await writeTokenPair(tokenPair);
    return revision;
  }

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

      final previous = _tokenPair?.snapshot;
      if (previous != null &&
          tokenPair.snapshot != null &&
          previous.userId != tokenPair.snapshot!.userId) {
        return false;
      }
      var snapshot = tokenPair.snapshot ?? previous;
      if (snapshot != null &&
          previous != null &&
          snapshot.onboardingCompleted == null &&
          snapshot.nextStep == null) {
        snapshot = SessionSnapshot(
          userId: snapshot.userId,
          fullName: snapshot.fullName,
          email: snapshot.email,
          role: snapshot.role,
          provider: snapshot.provider,
          avatarUrl: snapshot.avatarUrl,
          onboardingCompleted: previous.onboardingCompleted,
          nextStep: previous.nextStep,
          updatedAt: previous.updatedAt,
        );
      }
      final updated = TokenPair(
        accessToken: tokenPair.accessToken,
        refreshToken: tokenPair.refreshToken,
        snapshot: snapshot,
      );
      await _storage.writeTokenPair(updated);
      if (expectedRevision != _sessionRevision) {
        return false;
      }

      _canRestoreFromStorage = true;
      _tokenPair = updated;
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
