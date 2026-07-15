import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/config/build_config.dart';
import 'package:nexlingo/core/config/environment.dart';

void main() {
  group('BuildConfig', () {
    test('development defaults to Android Emulator Backend URL', () {
      final config = BuildConfig.forEnvironment(Environment.development);

      expect(config.baseUrl, 'http://10.0.2.2:8000');
      expect(config.environment, Environment.development);
    });

    test('staging does not use Android Emulator Backend URL', () {
      final config = BuildConfig.forEnvironment(Environment.staging);

      expect(config.baseUrl, isNot('http://10.0.2.2:8000'));
      expect(config.baseUrl, startsWith('https://'));
    });

    test('production does not use Android Emulator Backend URL', () {
      final config = BuildConfig.forEnvironment(Environment.production);

      expect(config.baseUrl, isNot('http://10.0.2.2:8000'));
      expect(config.baseUrl, startsWith('https://'));
    });
  });
}
