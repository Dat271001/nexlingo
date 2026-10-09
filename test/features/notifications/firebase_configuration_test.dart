import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final config in {
    'production': ('android/app/google-services.json', 'app.nexlingo'),
    'development': (
      'android/app/src/development/google-services.json',
      'app.nexlingo.dev',
    ),
  }.entries) {
    test('${config.key} has a matching registered Firebase Android client', () {
      final (path, packageName) = config.value;
      final json =
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      final project = json['project_info'] as Map<String, dynamic>;
      expect(project['project_id'], 'englishapp-97a3e');
      final clients = (json['client'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map((client) => client['client_info'] as Map<String, dynamic>)
          .where(
            (info) =>
                (info['android_client_info']
                    as Map<String, dynamic>)['package_name'] ==
                packageName,
          );
      expect(clients, hasLength(1));
      expect(
        clients.single['mobilesdk_app_id'],
        startsWith('1:${project['project_number']}:android:'),
      );
    });
  }
}
