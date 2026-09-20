import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/cache_storage.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';

void main() {
  late DateTime now;
  late SwrCache cache;
  final key = CacheKeys.stats;
  const policy = CachePolicies.metrics;
  final codec = CacheCodec<int>(encode: (v) => v, decode: (v) => v as int);
  setUp(() async {
    now = DateTime.utc(2026, 9, 19);
    cache = SwrCache(now: () => now);
    await cache.activateAccount('a');
  });

  test(
    'fresh skips network; stale emits immediately then one shared refresh',
    () async {
      await cache.put(key, 10);
      var calls = 0;
      final pending = Completer<Result<int>>();
      Future<Result<int>> fetch() {
        calls++;
        return pending.future;
      }

      expect((await cache.read(key, policy, fetch).single).dataOrNull, 10);
      expect(calls, 0);
      now = now.add(const Duration(seconds: 61));
      final a = <Result<int>>[], b = <Result<int>>[];
      final doneA = cache.read(key, policy, fetch).forEach(a.add);
      final doneB = cache.read(key, policy, fetch).forEach(b.add);
      await Future<void>.delayed(Duration.zero);
      expect(a.single.dataOrNull, 10);
      expect(b.single.dataOrNull, 10);
      expect(calls, 1);
      pending.complete(const Result.success(20));
      await Future.wait([doneA, doneB]);
      expect(a.last.dataOrNull, 20);
      expect(b.last.dataOrNull, 20);
    },
  );

  test(
    'one-shot stale read still refreshes and failed future is removed',
    () async {
      await cache.put(key, 10);
      now = now.add(const Duration(seconds: 61));
      var calls = 0;
      Future<Result<int>> fetch() async {
        calls++;
        return const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'timeout'),
        );
      }

      expect((await cache.read(key, policy, fetch).first).dataOrNull, 10);
      await Future<void>.delayed(Duration.zero);
      expect(calls, 1);
      final results = await cache.read(key, policy, fetch).toList();
      expect(results.first.dataOrNull, 10);
      expect(results.last.isFailure, true);
      expect(cache.get<int>(key, policy)!.data, 10);
      expect(calls, 2);
    },
  );

  test(
    'forced read waits for backend while retaining cache on failure',
    () async {
      await cache.put(key, 10);
      final pending = Completer<Result<int>>();
      final values = <Result<int>>[];
      final done = cache
          .read(key, policy, () => pending.future, force: true)
          .forEach(values.add);
      await Future<void>.delayed(Duration.zero);
      expect(values, isEmpty);
      expect(cache.get<int>(key, policy)!.data, 10);
      pending.complete(const Result.success(11));
      await done;
      expect(values.single.dataOrNull, 11);
    },
  );

  test('invalidated request A cannot overwrite newer request B', () async {
    final a = Completer<Result<int>>();
    final old = cache.read(key, policy, () => a.future).single;
    await Future<void>.delayed(Duration.zero);
    await cache.invalidateWhere((r, _) => r == CacheResource.stats);
    expect(
      (await cache
              .read(key, policy, () async => const Result.success(20))
              .single)
          .dataOrNull,
      20,
    );
    a.complete(const Result.success(10));
    expect((await old).isFailure, true);
    expect(cache.get<int>(key, policy)!.data, 20);
  });

  test(
    'logout and account switch reject old completion and old snapshots',
    () async {
      await cache.put(key, 10);
      final pending = Completer<Result<int>>();
      final old = cache
          .read(key, policy, () => pending.future, force: true)
          .single;
      await Future<void>.delayed(Duration.zero);
      await cache.clearAccount();
      await cache.activateAccount('b');
      pending.complete(const Result.success(99));
      expect((await old).isFailure, true);
      expect(cache.get<int>(key, policy), isNull);
    },
  );

  test(
    'persisted snapshot restores only for verified same account; clear is durable',
    () async {
      final store = _Store();
      final first = SwrCache(storage: store, now: () => now);
      await first.activateAccount('a');
      await first.put(key, 42, codec: codec);
      final restarted = SwrCache(storage: store, now: () => now);
      expect(restarted.get<int>(key, policy, codec: codec), isNull);
      await restarted.activateAccount('a');
      expect(restarted.get<int>(key, policy, codec: codec)!.data, 42);
      await restarted.clearAccount();
      final other = SwrCache(storage: store, now: () => now);
      await other.activateAccount('b');
      expect(other.get<int>(key, policy, codec: codec), isNull);
      expect(store.data['entries'], isEmpty);
    },
  );

  test(
    'expired and future-dated entries are missing; memory stays bounded',
    () async {
      await cache.put(key, 5);
      now = now.add(const Duration(days: 2));
      expect(cache.get<int>(key, policy), isNull);
      await cache.put(key, 6);
      now = now.subtract(const Duration(seconds: 1));
      expect(cache.get<int>(key, policy), isNull);
      final bounded = SwrCache(capacity: 2);
      await bounded.activateAccount('a');
      for (var id = 1; id <= 3; id++) {
        await bounded.put(CacheKeys.word(id), id);
      }
      expect(bounded.get<int>(CacheKeys.word(1), policy), isNull);
      expect(bounded.get<int>(CacheKeys.word(3), policy)!.data, 3);
    },
  );
}

class _Store implements CacheStorage {
  Map<String, dynamic> data = {};
  @override
  Future<Map<String, dynamic>> read() async =>
      jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
  @override
  Future<void> write(Map<String, dynamic> value) async {
    data = jsonDecode(jsonEncode(value)) as Map<String, dynamic>;
  }
}
