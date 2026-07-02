// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:nexlingo/app/di/modules/network_module.dart' as _i997;
import 'package:nexlingo/app/di/modules/service_module.dart' as _i279;
import 'package:nexlingo/app/di/modules/storage_module.dart' as _i862;
import 'package:nexlingo/core/auth/session_expiration_notifier.dart' as _i843;
import 'package:nexlingo/core/network/dio_factory.dart' as _i987;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final networkModule = _$NetworkModule();
    final serviceModule = _$ServiceModule();
    final storageModule = _$StorageModule();
    gh.factory<_i987.DioFactory>(() => networkModule.dioFactory);
    gh.factory<_i843.SessionExpirationNotifier>(
      () => serviceModule.sessionExpirationNotifier,
    );
    gh.factory<_i558.FlutterSecureStorage>(() => storageModule.secureStorage);
    return this;
  }
}

class _$NetworkModule extends _i997.NetworkModule {}

class _$ServiceModule extends _i279.ServiceModule {}

class _$StorageModule extends _i862.StorageModule {}
