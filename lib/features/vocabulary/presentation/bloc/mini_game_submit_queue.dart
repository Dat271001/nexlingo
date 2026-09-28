import 'dart:async';
import 'dart:collection';

import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';

final class MinigameSubmitRequest {
  const MinigameSubmitRequest({
    required this.vocabularyId,
    required this.gameType,
    required this.isCorrect,
    required this.durationSeconds,
    required this.attemptId,
  });
  final int vocabularyId, durationSeconds;
  final MiniGameType gameType;
  final bool isCorrect;
  final String attemptId;
}

/// Best effort, scoped to one game route; persistence never drives gameplay.
final class MiniGameSubmitQueue {
  MiniGameSubmitQueue({
    required VocabularyRepository repository,
    required VocabularyRevision revision,
  }) : _repository = repository,
       _revision = revision,
       _account = revision.generation {
    _subscription = revision.stream.listen((_) {
      if (_account != revision.generation) dispose();
    });
  }
  final VocabularyRepository _repository;
  final VocabularyRevision _revision;
  final int _account;
  final _items = Queue<MinigameSubmitRequest>();
  late final StreamSubscription<int> _subscription;
  Timer? _backoff;
  Completer<void>? _waiting;
  bool _closed = false, _working = false;
  bool get _active => !_closed && _account == _revision.generation;

  // A new game must not overlap the previous route's still-running POST.
  static final _lanes = Expando<Future<void>>();

  void enqueue(MinigameSubmitRequest request) {
    if (!_active) return;
    _items.addLast(request);
    if (!_working) unawaited(_drain());
  }

  Future<Result<MiniGameReceipt>?> _send(MinigameSubmitRequest item) async {
    final previous = _lanes[_repository];
    final done = Completer<void>();
    _lanes[_repository] = done.future;
    try {
      if (previous != null) await previous;
      if (!_active) return null;
      return await _repository.submitGame(
        vocabularyId: item.vocabularyId,
        gameType: item.gameType,
        isCorrect: item.isCorrect,
        attemptId: item.attemptId,
        durationSeconds: item.durationSeconds,
      );
    } finally {
      done.complete();
    }
  }

  Future<void> _drain() async {
    _working = true;
    try {
      while (_active && _items.isNotEmpty) {
        final item = _items.removeFirst();
        for (var retry = 0; _active; retry++) {
          Result<MiniGameReceipt>? result;
          try {
            result = await _send(item);
          } catch (_) {
            // Unexpected repository exceptions are not classified as retryable.
            break;
          }
          if (!_active || result == null) break;
          if (result.isSuccess) {
            _revision.increment();
            break;
          }
          final code = result.failureOrNull?.code;
          final transient =
              code == AppErrorCode.timeout ||
              code == AppErrorCode.networkUnavailable ||
              code == AppErrorCode.server;
          if (!transient || retry == 2) break;
          _waiting = Completer<void>();
          _backoff = Timer(
            Duration(seconds: retry == 0 ? 1 : 3),
            _waiting!.complete,
          );
          await _waiting!.future;
          _waiting = null;
          _backoff = null;
        }
      }
    } finally {
      _working = false;
    }
  }

  void dispose() {
    if (_closed) return;
    _closed = true;
    _items.clear();
    _backoff?.cancel();
    if (_waiting case final waiting? when !waiting.isCompleted) {
      waiting.complete();
    }
    unawaited(_subscription.cancel());
  }
}
