import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';

import '../../helpers/fakes/fake_token_storage.dart';

void main() {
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

    test('persists token updates and keeps access token in memory', () async {
      final storage = FakeTokenStorage();
      final manager = TokenManager(storage);

      await manager.writeTokenPair(
        const TokenPair(accessToken: 'access-2', refreshToken: 'refresh-2'),
      );

      expect(manager.accessToken, 'access-2');
      expect(storage.tokenPair?.refreshToken, 'refresh-2');
      expect(storage.writeCount, 1);
    });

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
  });
}
