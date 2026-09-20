import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';

import '../../helpers/fakes/fake_token_storage.dart';

void main() {
  const originalTokenPair = TokenPair(
    accessToken: 'original-access',
    refreshToken: 'original-refresh',
  );
  const rotatedTokenPair = TokenPair(
    accessToken: 'rotated-access',
    refreshToken: 'rotated-refresh',
  );

  group('TokenManager', () {
    test('restores persisted tokens into memory', () async {
      final storage = FakeTokenStorage()
        ..tokenPair = const TokenPair(
          accessToken: 'access-1',
          refreshToken: 'refresh-1',
        );
      final manager = TokenManager(storage);

      final restored = await manager.restore();

      expect(restored?.accessToken, 'access-1');
      expect(manager.accessToken, 'access-1');
      expect(storage.readCount, 1);
    });

    test('commits a normal write to memory after durable success', () async {
      final writeDelay = Completer<void>();
      final storage = FakeTokenStorage()..writeDelay = writeDelay;
      final manager = TokenManager(storage);

      final write = manager.writeTokenPair(rotatedTokenPair);
      await storage.writeStarted;

      expect(storage.tokenPair, isNull);
      expect(manager.currentTokenPair, isNull);

      writeDelay.complete();
      await write;

      expect(storage.tokenPair, rotatedTokenPair);
      expect(manager.currentTokenPair, rotatedTokenPair);
      expect(storage.writeCount, 1);
    });

    test(
      'keeps the previous durable and memory tokens when a normal write fails',
      () async {
        final writeFailure = StateError('durable write failed');
        final storage = FakeTokenStorage()
          ..tokenPair = originalTokenPair
          ..writeFailure = writeFailure;
        final manager = TokenManager(storage);
        await manager.restore();

        final write = manager.writeTokenPair(rotatedTokenPair);

        await expectLater(write, throwsA(same(writeFailure)));

        expect(storage.tokenPair, originalTokenPair);
        expect(manager.currentTokenPair, originalTokenPair);
      },
    );

    test('clear removes tokens and advances session revision', () async {
      final storage = FakeTokenStorage();
      final manager = TokenManager(storage);
      final revision = manager.sessionRevision;
      await manager.writeTokenPair(
        const TokenPair(accessToken: 'access-3', refreshToken: 'refresh-3'),
      );

      await manager.clear();

      expect(manager.currentTokenPair, isNull);
      expect(manager.sessionRevision, revision + 1);
      expect(storage.clearCount, 1);
    });

    test('rejects refresh result created for stale session revision', () async {
      final storage = FakeTokenStorage();
      final manager = TokenManager(storage);
      final revision = manager.sessionRevision;

      await manager.clear();
      final stored = await manager.writeTokenPairFromRefresh(
        const TokenPair(accessToken: 'new-access', refreshToken: 'new-refresh'),
        expectedRevision: revision,
      );

      expect(stored, isFalse);
      expect(manager.currentTokenPair, isNull);
      expect(storage.writeCount, 0);
    });

    test(
      'session revocation clears account cache before durable token cleanup',
      () async {
        final cache = SwrCache();
        await cache.activateAccount('a');
        await cache.put(CacheKeys.stats, 42);
        final delay = Completer<void>();
        final storage = FakeTokenStorage()..clearDelay = delay;
        final manager = TokenManager(
          storage,
          onSessionCleared: cache.clearAccount,
        );

        final clear = manager.clear();
        expect(cache.accountId, isNull);
        expect(cache.get<int>(CacheKeys.stats, CachePolicies.metrics), isNull);
        await storage.clearStarted;
        delay.complete();
        await clear;
        await cache.activateAccount('b');
        expect(cache.get<int>(CacheKeys.stats, CachePolicies.metrics), isNull);
      },
    );

    test('commits a current refresh result exactly once', () async {
      final storage = FakeTokenStorage()..tokenPair = originalTokenPair;
      final manager = TokenManager(storage);
      await manager.restore();

      final stored = await manager.writeTokenPairFromRefresh(
        rotatedTokenPair,
        expectedRevision: manager.sessionRevision,
      );

      expect(stored, isTrue);
      expect(storage.tokenPair, rotatedTokenPair);
      expect(manager.currentTokenPair, rotatedTokenPair);
      expect(storage.writeCount, 1);
    });

    test(
      'clear invalidates a refresh while its durable write is delayed',
      () async {
        final writeDelay = Completer<void>();
        final storage = FakeTokenStorage()
          ..tokenPair = originalTokenPair
          ..writeDelay = writeDelay;
        final manager = TokenManager(storage);
        await manager.restore();
        final revision = manager.sessionRevision;

        final refreshWrite = manager.writeTokenPairFromRefresh(
          rotatedTokenPair,
          expectedRevision: revision,
        );
        await storage.writeStarted;

        final clear = manager.clear();
        expect(manager.currentTokenPair, isNull);
        expect(manager.sessionRevision, revision + 1);

        writeDelay.complete();

        expect(await refreshWrite, isFalse);
        await clear;
        expect(manager.currentTokenPair, isNull);
        expect(storage.tokenPair, isNull);
        expect(storage.writeCount, 1);
        expect(storage.clearCount, 1);
      },
    );

    test('clear is serialized after a delayed normal write', () async {
      final writeDelay = Completer<void>();
      final storage = FakeTokenStorage()..writeDelay = writeDelay;
      final manager = TokenManager(storage);

      final write = manager.writeTokenPair(rotatedTokenPair);
      await storage.writeStarted;
      final clear = manager.clear();

      expect(storage.clearCount, 0);
      expect(manager.currentTokenPair, isNull);

      writeDelay.complete();
      await write;
      await clear;

      expect(manager.currentTokenPair, isNull);
      expect(storage.tokenPair, isNull);
      expect(storage.writeCount, 1);
      expect(storage.clearCount, 1);
    });

    test(
      'clear prevents a delayed restore from reviving the session',
      () async {
        final readDelay = Completer<void>();
        final storage = FakeTokenStorage()
          ..tokenPair = originalTokenPair
          ..readDelay = readDelay;
        final manager = TokenManager(storage);

        final restore = manager.restore();
        await storage.readStarted;
        final clear = manager.clear();
        readDelay.complete();

        expect(await restore, isNull);
        await clear;
        expect(manager.currentTokenPair, isNull);
        expect(storage.tokenPair, isNull);
      },
    );

    test(
      'durable clear failure keeps memory revoked and remains observable',
      () async {
        final clearFailure = StateError('durable clear failed');
        final storage = FakeTokenStorage()
          ..tokenPair = originalTokenPair
          ..clearFailure = clearFailure;
        final manager = TokenManager(storage);
        await manager.restore();
        final revision = manager.sessionRevision;

        final clear = manager.clear();

        expect(manager.currentTokenPair, isNull);
        expect(manager.sessionRevision, revision + 1);
        await expectLater(clear, throwsA(same(clearFailure)));
        expect(storage.tokenPair, originalTokenPair);
        expect(storage.clearCount, 1);

        expect(await manager.restore(), isNull);
        expect(manager.currentTokenPair, isNull);
      },
    );
  });
}
