import 'package:dio/dio.dart';
import 'package:nexlingo/core/network/network_config.dart';

final class DioFactory {
  const DioFactory();

  Dio create(NetworkConfig config) {
    return Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        sendTimeout: config.sendTimeout,
        receiveTimeout: config.receiveTimeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: const <String, Object?>{
          Headers.acceptHeader: Headers.jsonContentType,
        },
      ),
    );
  }
}
