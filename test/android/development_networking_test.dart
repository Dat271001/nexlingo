import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'development manifest does not enable cleartext for every build type',
    () {
      final manifest = File('android/app/src/development/AndroidManifest.xml');

      expect(manifest.existsSync(), isTrue);
      final content = manifest.readAsStringSync();
      expect(content, isNot(contains('android:usesCleartextTraffic="true"')));
      expect(content, isNot(contains('android:networkSecurityConfig')));
    },
  );

  test('main manifest declares pronunciation runtime permissions', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml');
    final content = manifest.readAsStringSync();

    expect(content, contains('android.permission.RECORD_AUDIO'));
    expect(content, contains('android.permission.INTERNET'));
  });

  test('debug manifest allows cleartext HTTP for local development only', () {
    final manifest = File('android/app/src/debug/AndroidManifest.xml');
    final content = manifest.readAsStringSync();

    expect(content, contains('android:usesCleartextTraffic="true"'));
  });
}
