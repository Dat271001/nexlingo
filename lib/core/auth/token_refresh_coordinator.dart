import 'dart:async';

import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_exception.dart';

typedef RefreshTokenOperation = Future<TokenPair> Function(String refreshToken);

final class StaleSessionRefreshException implements Exception {
  const StaleSessionRefreshException();

  @override
  String toString() => 'Refresh completed for a stale session revision.';
}

final class MissingRefreshTokenException implements Exception {
  const MissingRefreshTokenException();

  @override
  String toString() => 'No refresh token is available.';
}

final class TokenRefreshCoordinator {
  TokenRefreshCoordinator({
    required TokenManager tokenManager,
    required SessionExpirationNotifier sessionExpirationNotifier,
    required RefreshTokenOperation refresh,
  }) : _tokenManager = tokenManager,
       _sessionExpirationNotifier = sessionExpirationNotifier,
       _refresh = refresh;

  final TokenManager _tokenManager;
  final SessionExpirationNotifier _sessionExpirationNotifier;
  final RefreshTokenOperation _refresh;

  Future<TokenPair>? _refreshingFuture;
  int? _refreshRevision;

  Future<TokenPair> refreshOnce() {
    final activeRefresh = _refreshingFuture;
    if (activeRefresh != null &&
        _refreshRevision == _tokenManager.sessionRevision) {
      return activeRefresh;
    }

    _refreshRevision = _tokenManager.sessionRevision;
    final refreshFuture = _performRefresh();
    _refreshingFuture = refreshFuture;
    return refreshFuture.whenComplete(() {
      Timer.run(() {
        if (identical(_refreshingFuture, refreshFuture)) {
          _refreshingFuture = null;
        }
      });
    });
  }

  Future<TokenPair> _performRefresh() async {
    final revision = _tokenManager.sessionRevision;
    final refreshToken = _tokenManager.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      await _expireSession();
      throw const MissingRefreshTokenException();
    }

    try {
      final tokenPair = await _refresh(refreshToken);
      final stored = await _tokenManager.writeTokenPairFromRefresh(
        tokenPair,
        expectedRevision: revision,
      );
      if (!stored) {
        throw const StaleSessionRefreshException();
      }
      return tokenPair;
    } on StaleSessionRefreshException {
      rethrow;
    } catch (error) {
      final rejected =
          error is DioException &&
              const [401, 403].contains(error.response?.statusCode) ||
          error is AppException &&
              const [
                AppErrorCode.unauthorized,
                AppErrorCode.sessionExpired,
              ].contains(error.code);
      if (rejected && revision == _tokenManager.sessionRevision) {
        await _expireSession();
      }
      rethrow;
    }
  }

  Future<void> _expireSession() async {
    var revision = _tokenManager.sessionRevision;
    if (_tokenManager.currentTokenPair != null) {
      final clearing = _tokenManager.clear();
      revision = _tokenManager.sessionRevision;
      try {
        await clearing;
      } finally {
        if (revision == _tokenManager.sessionRevision) {
          _sessionExpirationNotifier.notifyExpired();
        }
      }
    } else if (revision == _tokenManager.sessionRevision) {
      _sessionExpirationNotifier.notifyExpired();
    }
  }
}
