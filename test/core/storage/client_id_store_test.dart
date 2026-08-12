import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:nexlingo/core/storage/client_id_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  test('creates and reuses stable client ID', () async {
    const secureStorage = FlutterSecureStorage();
    var count = 0;
    final store = SecureClientIdStore(
      secureStorage,
      idFactory: () => 'client-${++count}',
    );

    final first = await store.readOrCreateClientId();
    final second = await store.readOrCreateClientId();

    expect(first, 'client-1');
    expect(second, 'client-1');
    expect(count, 1);
  });

  test(
    'clears client ID when app data reset path calls clearClientId',
    () async {
      const secureStorage = FlutterSecureStorage();
      final store = SecureClientIdStore(
        secureStorage,
        idFactory: () => 'client-reset',
      );
      await store.readOrCreateClientId();

      await store.clearClientId();

      expect(
        await secureStorage.read(key: StorageKeys.pronunciationClientId),
        isNull,
      );
    },
  );
}
