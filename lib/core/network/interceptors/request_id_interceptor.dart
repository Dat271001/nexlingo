import 'package:dio/dio.dart';

final class RequestIdInterceptor extends Interceptor {
  static const String headerName = 'x-request-id';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.putIfAbsent(headerName, () {
      final micros = DateTime.now().microsecondsSinceEpoch;
      return 'req-$micros';
    });
    handler.next(options);
  }
}
