import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/cache_storage.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';

/// Account activation is owned by successful authentication, never by a widget.
final class SwrCache {
  SwrCache({
    CacheStorage? storage,
    DateTime Function()? now,
    this.capacity = 128,
  }) : _storage = storage,
       _now = now ?? DateTime.now;
  final CacheStorage? _storage;
  final DateTime Function() _now;
  final int capacity;
  final _memory = <String, CacheEntry<Object>>{};
  final _disk = <String, dynamic>{};
  final _inFlight = <String, Future<Result<Object>>>{};
  String? _account;
  int _epoch = 0;
  Future<void> _ready = Future.value();
  Future<void> _writes = Future.value();
  String? get accountId => _account;
  int get generation => _epoch;

  Future<void> activateAccount(String account) {
    if (_account == account) return _ready;
    final previous = _account;
    _account = account;
    final epoch = ++_epoch;
    _memory.clear();
    _disk.clear();
    _inFlight.clear();
    return _ready = () async {
      await _writes;
      try {
        final stored = previous == null ? await _storage?.read() : null;
        if (epoch != _epoch) return;
        if (stored?['account'] == account && stored?['entries'] is Map) {
          for (final entry in (stored!['entries'] as Map).entries) {
            try {
              final key = entry.key as String;
              final parts = jsonDecode(key) as List;
              if (parts.isNotEmpty &&
                  CacheResource.values.any((r) => r.name == parts.first) &&
                  entry.value is Map) {
                _disk[key] = entry.value;
              }
            } catch (_) {
              /* Ignore malformed cache keys. */
            }
          }
          while (_disk.length > capacity) {
            _disk.remove(_disk.keys.first);
          }
        }
      } catch (_) {
        // Cache corruption/IO failure must never prevent an authenticated read.
      }
      if (epoch == _epoch) await _persist();
    }();
  }

  Future<void> clearAccount() {
    _account = null;
    _epoch++;
    _memory.clear();
    _disk.clear();
    _inFlight.clear();
    return _persist();
  }

  CacheEntry<T>? get<T extends Object>(
    CacheKey key,
    CachePolicy policy, {
    CacheCodec<T>? codec,
  }) {
    if (_account == null) return null;
    var entry = _memory.remove(key.value);
    final stored = _disk[key.value];
    if (entry == null && codec != null && stored is Map) {
      try {
        entry = CacheEntry<T>(
          codec.decode(stored['data']),
          DateTime.parse(stored['fetchedAt'] as String),
          invalidated: stored['invalidated'] == true,
        );
      } catch (_) {
        _disk.remove(key.value);
      }
    }
    if (entry == null ||
        entry.freshness(_now(), policy) == CacheFreshness.missing) {
      _disk.remove(key.value);
      return null;
    }
    if (entry.data is! T) return null;
    _memory[key.value] = entry;
    _trim();
    return CacheEntry(
      entry.data as T,
      entry.fetchedAt,
      invalidated: entry.invalidated,
    );
  }

  Future<void> put<T extends Object>(
    CacheKey key,
    T data, {
    CacheCodec<T>? codec,
  }) {
    _inFlight.remove(key.value);
    return _store(key, data, codec: codec);
  }

  Future<void> _store<T extends Object>(
    CacheKey key,
    T data, {
    CacheCodec<T>? codec,
  }) async {
    if (_account == null) return;
    final time = _now();
    var retained = data;
    final old = _memory.remove(key.value);
    if (codec != null && old?.data is T) {
      try {
        if (jsonEncode(codec.encode(old!.data as T)) ==
            jsonEncode(codec.encode(data))) {
          retained = old.data as T;
        }
      } catch (_) {
        /* Replace incompatible snapshots. */
      }
    }
    _memory[key.value] = CacheEntry(retained, time);
    if (codec != null) {
      try {
        final encoded = codec.encode(data);
        // Bound individual snapshots as well as the number of retained keys.
        if (jsonEncode(encoded).length <= 65536) {
          _disk.remove(key.value);
          _disk[key.value] = {
            'data': encoded,
            'fetchedAt': time.toIso8601String(),
          };
        } else {
          _disk.remove(key.value);
        }
      } catch (_) {
        _disk.remove(key.value);
      }
    }
    _trim();
    await _persist();
  }

  void _trim() {
    while (_memory.length > capacity) {
      _memory.remove(_memory.keys.first);
    }
    while (_disk.length > capacity) {
      _disk.remove(_disk.keys.first);
    }
    while (_disk.isNotEmpty && jsonEncode(_disk).length > 2 * 1024 * 1024) {
      _disk.remove(_disk.keys.first);
    }
  }

  Future<void> invalidateWhere(
    bool Function(CacheResource, List<Object?>) matches,
  ) {
    final keys = {..._memory.keys, ..._disk.keys, ..._inFlight.keys};
    for (final key in keys) {
      final parts = jsonDecode(key) as List;
      final resource = CacheResource.values
          .where((r) => r.name == parts.first)
          .firstOrNull;
      if (resource == null || !matches(resource, parts.skip(1).toList())) {
        continue;
      }
      _inFlight.remove(key);
      final old = _memory[key];
      if (old != null) {
        _memory[key] = CacheEntry(old.data, old.fetchedAt, invalidated: true);
      }
      if (_disk[key] case final Map<Object?, Object?> raw) {
        _disk[key] = {...raw, 'invalidated': true};
      }
    }
    return _persist();
  }

  Stream<Result<T>> read<T extends Object>(
    CacheKey key,
    CachePolicy policy,
    Future<Result<T>> Function() fetch, {
    bool force = false,
    CacheCodec<T>? codec,
  }) async* {
    final epoch = _epoch;
    await _ready;
    if (_account == null || epoch != _epoch) {
      yield Result.failure(_cancelled);
      return;
    }
    final entry = get(key, policy, codec: codec);
    final fresh = entry?.freshness(_now(), policy) == CacheFreshness.fresh;
    // Start before yielding: one-shot callers can stop listening at cached data.
    final refresh = force || !fresh ? _fetch(key, fetch, codec) : null;
    if (entry != null && !force) yield Result.success(entry.data);
    if (refresh != null) {
      final result = await refresh;
      if (epoch != _epoch) {
        yield Result.failure(_cancelled);
        return;
      }
      if (force ||
          entry == null ||
          result.isFailure ||
          !identical(result.dataOrNull, entry.data)) {
        yield result;
      }
    }
  }

  Future<Result<T>> _fetch<T extends Object>(
    CacheKey key,
    Future<Result<T>> Function() fetch,
    CacheCodec<T>? codec,
  ) {
    final active = _inFlight[key.value];
    if (active != null) return active.then(_cast<T>);
    final epoch = _epoch;
    final complete = Completer<Result<Object>>();
    _inFlight[key.value] = complete.future;
    unawaited(() async {
      Result<T> result;
      try {
        result = await fetch();
      } catch (error) {
        result = Result.failure(ExceptionMapper.toFailure(error));
      }
      if (epoch != _epoch ||
          !identical(_inFlight[key.value], complete.future)) {
        result = Result.failure(_cancelled);
      } else if (result.dataOrNull case final T data) {
        await _store(key, data, codec: codec);
        if (epoch != _epoch ||
            !identical(_inFlight[key.value], complete.future)) {
          result = Result.failure(_cancelled);
        } else {
          result = Result.success((_memory[key.value]?.data as T?) ?? data);
        }
      }
      if (identical(_inFlight[key.value], complete.future)) {
        _inFlight.remove(key.value);
      }
      complete.complete(
        result.fold(
          onSuccess: (v) => Result<Object>.success(v),
          onFailure: Result<Object>.failure,
        ),
      );
    }());
    return complete.future.then(_cast<T>);
  }

  static Result<T> _cast<T>(Result<Object> value) => value.fold(
    onSuccess: (v) => Result<T>.success(v as T),
    onFailure: Result<T>.failure,
  );
  static const _cancelled = AppFailure(
    code: AppErrorCode.unknown,
    message: 'Read owner changed.',
  );

  Future<void> _persist() {
    final storage = _storage;
    if (storage == null) return Future.value();
    final snapshot = _account == null
        ? <String, dynamic>{}
        : <String, dynamic>{
            'account': _account,
            'entries': Map<String, dynamic>.from(_disk),
          };
    return _writes = _writes.then((_) async {
      try {
        await storage.write(snapshot);
      } catch (_) {
        /* Optional cache only. */
      }
    });
  }
}
