import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('development manifest uses development network security config', () {
    final manifest = File('android/app/src/development/AndroidManifest.xml');

    expect(manifest.existsSync(), isTrue);
    final content = manifest.readAsStringSync();
    expect(content, contains('android:networkSecurityConfig'));
    expect(content, contains('@xml/development_network_security_config'));
  });

  test(
    'development network config permits cleartext only in development source set',
    () {
      final config = File(
        'android/app/src/development/res/xml/development_network_security_config.xml',
      );

      expect(config.existsSync(), isTrue);
      final content = config.readAsStringSync();
      expect(content, contains('cleartextTrafficPermitted="true"'));
    },
  );

  test('main manifest declares pronunciation runtime permissions', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml');
    final content = manifest.readAsStringSync();

    expect(content, contains('android.permission.RECORD_AUDIO'));
    expect(content, contains('android.permission.INTERNET'));
  });
}
