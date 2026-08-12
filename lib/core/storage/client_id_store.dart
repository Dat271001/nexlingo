import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nexlingo/core/constants/storage_keys.dart';

typedef ClientIdFactory = String Function();

abstract interface class ClientIdStore {
  Future<String> readOrCreateClientId();
  Future<void> clearClientId();
}

final class SecureClientIdStore implements ClientIdStore {
  SecureClientIdStore(this._storage, {ClientIdFactory? idFactory})
    : _idFactory = idFactory ?? _generateClientId;

  final FlutterSecureStorage _storage;
  final ClientIdFactory _idFactory;

  @override
  Future<void> clearClientId() {
    return _storage.delete(key: StorageKeys.pronunciationClientId);
  }

  @override
  Future<String> readOrCreateClientId() async {
    final existing = await _storage.read(
      key: StorageKeys.pronunciationClientId,
    );
    if (existing != null && existing.trim().isNotEmpty) {
      return existing;
    }
    final created = _idFactory();
    await _storage.write(
      key: StorageKeys.pronunciationClientId,
      value: created,
    );
    return created;
  }

  static String _generateClientId() {
    final random = Random.secure().nextInt(1 << 32);
    final micros = DateTime.now().microsecondsSinceEpoch;
    return 'client-$micros-$random';
  }
}
