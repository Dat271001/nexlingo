import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/firebase_options.dart';

void main() {
  test('iOS push and opt-in symbol upload are wired to Runner', () {
    final project = File(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).readAsStringSync();
    expect(
      RegExp(
        'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;',
      ).allMatches(project),
      hasLength(3),
    );
    for (final capability in ['com.apple.Push', 'com.apple.BackgroundModes']) {
      expect(
        project,
        matches(
          RegExp(
            RegExp.escape(capability) + r'\s*=\s*\{\s*enabled\s*=\s*1;\s*\};',
          ),
        ),
      );
    }
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, contains('<string>remote-notification</string>'));
    expect(plist, contains('<string>fetch</string>'));
    expect(plist, contains('<key>FirebaseAppDelegateProxyEnabled</key>'));
    expect(
      File('ios/Runner/Runner.entitlements').readAsStringSync(),
      contains('<key>aps-environment</key>'),
    );
    final script = File(
      'ios/scripts/upload_crashlytics_symbols.sh',
    ).readAsStringSync();
    expect(script, contains('CRASHLYTICS_UPLOAD_SYMBOLS:-NO'));
    expect(script, contains('App.framework.dSYM'));
    expect(script, contains('GOOGLE_APP_ID'));
  });

  test(
    'registered iOS Firebase app is consistent across native and Dart config',
    () {
      const appId = '1:644463890163:ios:fbadaf0391e72df654f186';
      final config =
          jsonDecode(File('firebase.json').readAsStringSync())
              as Map<String, dynamic>;
      final flutter = config['flutter'] as Map<String, dynamic>;
      final platforms = flutter['platforms'] as Map<String, dynamic>;
      final ios = platforms['ios'] as Map<String, dynamic>;
      final native = ios['default'] as Map<String, dynamic>;
      final dart = platforms['dart'] as Map<String, dynamic>;
      final options = dart['lib/firebase_options.dart'] as Map<String, dynamic>;
      final configurations = options['configurations'] as Map<String, dynamic>;
      expect(native['appId'], appId);
      expect(native['projectId'], DefaultFirebaseOptions.ios.projectId);
      expect(native['fileOutput'], 'ios/Runner/GoogleService-Info.plist');
      expect(configurations['ios'], appId);
      expect(DefaultFirebaseOptions.ios.appId, appId);
      final plist = File(native['fileOutput'] as String).readAsStringSync();
      expect(plist, contains('<string>$appId</string>'));
      expect(plist, contains('<string>app.nexlingo</string>'));
      expect(
        plist,
        contains('<string>${DefaultFirebaseOptions.ios.projectId}</string>'),
      );
      final project = File(
        'ios/Runner.xcodeproj/project.pbxproj',
      ).readAsStringSync();
      expect(project, contains('GoogleService-Info.plist in Resources'));
    },
  );

  test(
    'iOS build configurations use the canonical app and test bundle IDs',
    () {
      final project = File(
        'ios/Runner.xcodeproj/project.pbxproj',
      ).readAsStringSync();
      final ids = RegExp(
        r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);',
      ).allMatches(project).map((match) => match.group(1)!).toList();
      expect(ids.where((id) => id == 'app.nexlingo'), hasLength(3));
      expect(ids.where((id) => id == 'app.nexlingo.RunnerTests'), hasLength(3));
      expect(ids, hasLength(6));
      expect(DefaultFirebaseOptions.ios.iosBundleId, 'app.nexlingo');
      expect(
        File('ios/Runner/Info.plist').readAsStringSync(),
        contains(r'<string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>'),
      );
    },
  );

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
