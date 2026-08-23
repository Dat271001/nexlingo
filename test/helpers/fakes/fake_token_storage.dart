import 'dart:async';

import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/storage/token_storage.dart';

final class FakeTokenStorage implements TokenStorage {
  TokenPair? tokenPair;
  int readCount = 0;
  int writeCount = 0;
  int clearCount = 0;

  Completer<void>? readDelay;
  Completer<void>? writeDelay;
  Completer<void>? clearDelay;

  Object? readFailure;
  Object? writeFailure;
  Object? clearFailure;

  final Completer<void> _readStarted = Completer<void>();
  final Completer<void> _writeStarted = Completer<void>();
  final Completer<void> _clearStarted = Completer<void>();

  Future<void> get readStarted => _readStarted.future;

  Future<void> get writeStarted => _writeStarted.future;

  Future<void> get clearStarted => _clearStarted.future;

  @override
  Future<void> clear() async {
    clearCount += 1;
    if (!_clearStarted.isCompleted) {
      _clearStarted.complete();
    }
    final delay = clearDelay;
    if (delay != null) {
      await delay.future;
    }
    final failure = clearFailure;
    if (failure != null) {
      throw failure;
    }
    tokenPair = null;
  }

  @override
  Future<TokenPair?> readTokenPair() async {
    readCount += 1;
    if (!_readStarted.isCompleted) {
      _readStarted.complete();
    }
    final tokenPairAtRead = tokenPair;
    final delay = readDelay;
    if (delay != null) {
      await delay.future;
    }
    final failure = readFailure;
    if (failure != null) {
      throw failure;
    }
    return tokenPairAtRead;
  }

  @override
  Future<void> writeTokenPair(TokenPair tokenPair) async {
    writeCount += 1;
    if (!_writeStarted.isCompleted) {
      _writeStarted.complete();
    }
    final delay = writeDelay;
    if (delay != null) {
      await delay.future;
    }
    final failure = writeFailure;
    if (failure != null) {
      throw failure;
    }
    this.tokenPair = tokenPair;
  }
}
