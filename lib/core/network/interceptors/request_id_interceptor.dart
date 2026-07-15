import 'package:dio/dio.dart';

typedef RequestIdFactory = String Function();

final class RequestIdInterceptor extends Interceptor {
  RequestIdInterceptor({RequestIdFactory? requestIdFactory})
      : _requestIdFactory = requestIdFactory ?? _defaultRequestId;

  static const String headerName = 'X-Request-ID';

  final RequestIdFactory _requestIdFactory;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.putIfAbsent(headerName, _requestIdFactory);
    handler.next(options);
  }

  static String _defaultRequestId() {
    final micros = DateTime.now().microsecondsSinceEpoch;
    return 'req-$micros';
  }
}
