import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/storage/client_id_store.dart';

@module
abstract class StorageModule {
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  @lazySingleton
  ClientIdStore clientIdStore(FlutterSecureStorage storage) {
    return SecureClientIdStore(storage);
  }
}
