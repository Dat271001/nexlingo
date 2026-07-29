import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/config/build_config.dart';
import 'package:nexlingo/core/config/environment.dart';

void main() {
  test('development build config uses development environment', () {
    final config = BuildConfig.forEnvironment(Environment.development);

    expect(config.environment, Environment.development);
    expect(config.baseUrl, 'http://127.0.0.1:8000');
  });
}
