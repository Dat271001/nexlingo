import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/network/dio_factory.dart';

@module
abstract class NetworkModule {
  DioFactory get dioFactory => const DioFactory();
}
