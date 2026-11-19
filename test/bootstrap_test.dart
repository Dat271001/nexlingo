import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/app_config.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/config/build_config.dart';
import 'package:nexlingo/core/config/environment.dart';
import 'package:nexlingo/core/network/backend_dio_qualifiers.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/data_sources/api_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';

void main() {
  tearDown(() async {
    await getIt.reset();
  });

  test('generated dependencies expose the qualified backend auth graph', () {
    getIt.registerSingleton<AppConfig>(
      const AppConfig(
        buildConfig: BuildConfig(
          environment: Environment.development,
          baseUrl: 'https://example.test',
        ),
      ),
    );

    configureGeneratedDependencies();
    expect(getIt.isRegistered<ChatRepository>(), true);
    expect(getIt.isRegistered<ChatRealtime>(), true);

    expect(
      getIt.isRegistered<Dio>(
        instanceName: BackendDioQualifiers.publicBackendDio,
      ),
      true,
    );
    expect(
      getIt.isRegistered<Dio>(
        instanceName: BackendDioQualifiers.authenticatedBackendDio,
      ),
      true,
    );
    expect(
      getIt.isRegistered<AuthenticationApi>(
        instanceName: BackendDioQualifiers.publicAuthenticationApi,
      ),
      true,
    );
    expect(
      getIt.isRegistered<AuthenticationApi>(
        instanceName: BackendDioQualifiers.authenticatedAuthenticationApi,
      ),
      true,
    );

    final publicDio = getIt<Dio>(
      instanceName: BackendDioQualifiers.publicBackendDio,
    );
    final authenticatedDio = getIt<Dio>(
      instanceName: BackendDioQualifiers.authenticatedBackendDio,
    );

    expect(identical(publicDio, authenticatedDio), false);
    expect(identical(getIt<Dio>(), authenticatedDio), true);
    expect(
      getIt<AuthenticationRemoteDataSource>(),
      isA<ApiAuthenticationRemoteDataSource>(),
    );
    expect(getIt.isRegistered<AuthenticationRepository>(), true);
  });

  test('bootstrap runtime auth graph uses real backend data source', () {
    final source = File('lib/bootstrap.dart').readAsStringSync();

    expect(source, contains('getIt<AuthenticationRepository>()'));
    expect(source, contains('SharedPreferencesAppPreferences(preferences)'));
    expect(source, contains('SharedPreferencesAccountSetupCache(preferences)'));
    expect(source, contains('AccountSetupResolver('));
    expect(source, isNot(contains('DemoAuthenticationRemoteDataSource')));
  });

  test('runtime dependencies do not require production OTP use cases', () {
    final dependenciesSource = File(
      'lib/app/app_dependencies.dart',
    ).readAsStringSync();
    final bootstrapSource = File('lib/bootstrap.dart').readAsStringSync();

    expect(dependenciesSource, isNot(contains('VerifyOtpUseCase')));
    expect(dependenciesSource, isNot(contains('ResendOtpUseCase')));
    expect(bootstrapSource, isNot(contains('VerifyOtpUseCase')));
    expect(bootstrapSource, isNot(contains('ResendOtpUseCase')));
  });
}
