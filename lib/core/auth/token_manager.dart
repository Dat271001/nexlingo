import 'dart:async';

import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/storage/token_storage.dart';

final class TokenManager {
  TokenManager(
    this._storage, {
    Future<void> Function()? onSessionCleared,
    Future<void> Function(String? accountId)? onSessionEnding,
    Future<void> Function(String? accountId)? onSessionRestoring,
  }) : _onSessionCleared = onSessionCleared,
       _onSessionEnding = onSessionEnding,
       _onSessionRestoring = onSessionRestoring;

  final TokenStorage _storage;
  final Future<void> Function()? _onSessionCleared;
  final Future<void> Function(String? accountId)? _onSessionEnding;
  final Future<void> Function(String? accountId)? _onSessionRestoring;

  TokenPair? _tokenPair;
  int _sessionRevision = 0;
  Future<void> _mutationTail = Future<void>.value();
  bool _canRestoreFromStorage = true;

  TokenPair? get currentTokenPair => _tokenPair;

  String? get accessToken => _tokenPair?.accessToken;

  String? get refreshToken => _tokenPair?.refreshToken;

  int get sessionRevision => _sessionRevision;

  Future<int> establishSession(TokenPair tokenPair) async {
    final previous = _tokenPair;
    final revision = ++_sessionRevision;
    _tokenPair = null;
    _canRestoreFromStorage = false;
    await _serializeMutation(() async {
      try {
        if (previous != null) {
          await _onSessionEnding?.call(previous.snapshot?.userId);
        }
        if (previous == null ||
            previous.snapshot?.userId != tokenPair.snapshot?.userId) {
          // Explicit login starts a new session, never revives recovery left by
          // an interrupted sign-out. Secure restoration takes the other path.
          await _onSessionEnding?.call(tokenPair.snapshot?.userId);
        }
      } on Object {
        // Cleanup failure must not leave a restorable previous credential.
        await _storage.clear();
        rethrow;
      }
      if (revision != _sessionRevision) return;
      await _storage.writeTokenPair(tokenPair);
      if (revision != _sessionRevision) return;
      _tokenPair = tokenPair;
      _canRestoreFromStorage = true;
    });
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

      await _onSessionRestoring?.call(tokenPair?.snapshot?.userId);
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
          !snapshot.hasOnboardingStatus) {
        snapshot = SessionSnapshot(
          userId: snapshot.userId,
          fullName: snapshot.fullName,
          email: snapshot.email,
          role: snapshot.role,
          provider: snapshot.provider,
          avatarUrl: snapshot.avatarUrl,
          onboardingCompleted: previous.onboardingCompleted,
          hasOnboardingStatus: previous.hasOnboardingStatus,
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

  /// Update display identity inside the token queue without restoring stale tokens.
  Future<bool> updateProfileSnapshot({
    required int expectedRevision,
    required String userId,
    required String fullName,
    required String email,
    required String? avatarUrl,
  }) => _serializeMutation(() async {
    final pair = _tokenPair;
    final previous = pair?.snapshot;
    if (expectedRevision != _sessionRevision ||
        pair == null ||
        previous == null ||
        previous.userId != userId) {
      return false;
    }
    final updated = TokenPair(
      accessToken: pair.accessToken,
      refreshToken: pair.refreshToken,
      snapshot: SessionSnapshot(
        userId: userId,
        fullName: fullName,
        email: email,
        role: previous.role,
        provider: previous.provider,
        avatarUrl: avatarUrl,
        onboardingCompleted: previous.onboardingCompleted,
        hasOnboardingStatus: previous.hasOnboardingStatus,
        updatedAt: previous.updatedAt,
      ),
    );
    await _storage.writeTokenPair(updated);
    if (expectedRevision != _sessionRevision) return false;
    _tokenPair = updated;
    return true;
  });

  Future<void> clear() {
    final accountId = _tokenPair?.snapshot?.userId;
    _sessionRevision += 1;
    _tokenPair = null;
    _canRestoreFromStorage = false;
    final clearRevision = _sessionRevision;
    final clearData = _onSessionCleared == null
        ? null
        : Future<void>.sync(_onSessionCleared);
    // The serialized token queue may still be awaiting a previous mutation.
    // Observe errors immediately, then propagate them from clear() below.
    clearData?.ignore();

    return _serializeMutation(() async {
      try {
        await Future.wait<void>([
          ?clearData,
          if (_onSessionEnding != null) _onSessionEnding(accountId),
        ]);
      } finally {
        await _storage.clear();
      }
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
