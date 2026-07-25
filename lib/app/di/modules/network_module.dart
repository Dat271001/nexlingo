import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart' hide Environment;
import 'package:nexlingo/app/app_config.dart';
import 'package:nexlingo/core/config/environment.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/network/dio_factory.dart';
import 'package:nexlingo/core/network/interceptors/request_id_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/safe_logging_interceptor.dart';
import 'package:nexlingo/core/network/network_config.dart';

@module
abstract class NetworkModule {
  DioFactory get dioFactory => const DioFactory();

  @lazySingleton
  NetworkConfig networkConfig(AppConfig config) {
    return NetworkConfig(baseUrl: config.buildConfig.baseUrl);
  }

  @lazySingleton
  RequestIdInterceptor get requestIdInterceptor => RequestIdInterceptor();

  @lazySingleton
  AppLogger appLogger(AppConfig config) {
    return config.buildConfig.environment == Environment.development
        ? const ConsoleAppLogger()
        : const NoopAppLogger();
  }

  @lazySingleton
  SafeLoggingInterceptor safeLoggingInterceptor(AppLogger logger) {
    return SafeLoggingInterceptor(logger);
  }

  @lazySingleton
  Dio dio(
    DioFactory factory,
    NetworkConfig config,
    RequestIdInterceptor requestIdInterceptor,
    SafeLoggingInterceptor safeLoggingInterceptor,
  ) {
    return factory.create(config)
      ..interceptors.addAll(<Interceptor>[
        requestIdInterceptor,
        safeLoggingInterceptor,
      ]);
  }
}
