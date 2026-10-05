import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  setUp(calls.clear);
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('external browser success launches once without auth headers', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
    expect(await openAppExternalLink(AppExternalLinks.terms), isTrue);
    expect(calls, hasLength(1));
    final arguments = calls.single.arguments as Map<Object?, Object?>;
    expect(arguments['url'], AppExternalLinks.terms.toString());
    expect(arguments['useWebView'], isFalse);
    expect(arguments['headers'], isEmpty);
  });

  for (final throws in [false, true]) {
    test(
      'external failure falls back to in-app browser, throws=$throws',
      () async {
        messenger.setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (calls.length > 1) return true;
          if (throws) throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
          return false;
        });
        expect(await openAppExternalLink(AppExternalLinks.privacy), isTrue);
        expect(calls, hasLength(2));
        final arguments = calls.last.arguments as Map<Object?, Object?>;
        expect(arguments['url'], AppExternalLinks.privacy.toString());
        expect(arguments['useWebView'], isTrue);
        expect(arguments['useSafariVC'], isTrue);
        expect(arguments['headers'], isEmpty);
      },
    );
  }

  test('both browser modes failing returns a recoverable failure', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
    });
    expect(await openAppExternalLink(AppExternalLinks.support), isFalse);
    expect(calls, hasLength(2));
  });

  test('missing native plugin does not pretend the page opened', () async {
    await expectLater(
      openAppExternalLink(AppExternalLinks.support),
      throwsA(isA<MissingPluginException>()),
    );
  });
}
