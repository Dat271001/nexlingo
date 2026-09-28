import 'package:dio/dio.dart';

bool isExpectedCancellation(Object error) =>
    error is DioException && error.type == DioExceptionType.cancel;
