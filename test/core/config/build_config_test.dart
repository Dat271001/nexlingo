import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/config/build_config.dart';
import 'package:nexlingo/core/config/environment.dart';

void main() {
  group('BuildConfig', () {
    test('development defaults to USB-forwarded local Backend URL', () {
      final config = BuildConfig.forEnvironment(Environment.development);

      expect(config.baseUrl, 'http://127.0.0.1:8000');
      expect(config.environment, Environment.development);
      expect(BuildConfig.backendBaseUrlDefine, 'BACKEND_BASE_URL');
    });

    test('staging requires an explicit Backend URL', () {
      expect(
        () => BuildConfig.forEnvironment(Environment.staging),
        throwsStateError,
      );
    });

    test('production requires an explicit Backend URL', () {
      expect(
        () => BuildConfig.forEnvironment(Environment.production),
        throwsStateError,
      );
    });
  });
}
