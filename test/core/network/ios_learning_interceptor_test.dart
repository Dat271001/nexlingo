import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/ios_learning_interceptor.dart';
import 'package:nexlingo/core/preferences/ai_sharing_consent.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/ai_sharing_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../helpers/fakes/fake_token_storage.dart';
import '../../helpers/network/fake_dio_adapter.dart';

void main() {
  late SharedPreferences prefs;
  late TokenManager tokens;
  late AiSharingConsent consent;
  late IosLearningInterceptor policy;
  late FakeDioAdapter adapter;
  late Dio dio;
  var sandbox = false;
  const tutor = '/api/v1/tutor/conversations/4/messages';
  const usage = '/api/v1/me/ai-usage';
  const header = 'X-NexLingo-Apple-Environment';
  Future<int> login(String id) => tokens.establishSession(
    TokenPair(
      accessToken: 'test',
      refreshToken: 'test',
      snapshot: SessionSnapshot(
        userId: id,
        fullName: 'Tester',
        email: 'test@example.org',
        updatedAt: DateTime(2026),
      ),
    ),
  );
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    tokens = TokenManager(FakeTokenStorage());
    await login('1');
    consent = AiSharingConsent(prefs);
    sandbox = false;
    policy = IosLearningInterceptor(
      tokens: tokens,
      consent: consent,
      hasVerifiedSandbox: () => sandbox,
    );
    adapter = FakeDioAdapter(responseData: (_) => {'success': true});
    dio = Dio(BaseOptions(baseUrl: 'https://example.org'))
      ..httpClientAdapter = adapter
      ..interceptors.addAll([AuthInterceptor(tokens), policy]);
  });
  tearDown(() {
    dio.close(force: true);
    debugDefaultTargetPlatformOverride = null;
  });
  test(
    'iOS prompts once across concurrent requests, persists, revokes and separates accounts',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final decision = Completer<bool?>();
      var asks = 0;
      policy.ask = () {
        asks++;
        return decision.future;
      };
      await dio.get<dynamic>(usage);
      expect(asks, 0);
      final waiting = Future.wait([
        dio.post<dynamic>(tutor),
        dio.post<dynamic>('/api/v1/speaking-session/start'),
      ]);
      await pumpEventQueue();
      expect(asks, 1);
      expect(adapter.requests, hasLength(1));
      decision.complete(true);
      await waiting;
      expect(AiSharingConsent(prefs).choice('1'), isTrue);
      await dio.post<dynamic>(tutor);
      expect(asks, 1);
      await consent.request('1', () async => false, fromSettings: true);
      await expectLater(dio.post<dynamic>(tutor), throwsA(isA<DioException>()));
      expect(AiSharingConsent(prefs).choice('1'), isFalse);
      expect(asks, 1);
      await login('2');
      policy.ask = () async {
        asks++;
        return false;
      };
      for (var i = 0; i < 2; i++) {
        await expectLater(
          dio.post<dynamic>(tutor),
          throwsA(isA<DioException>()),
        );
      }
      expect(asks, 2);
      expect(adapter.requests, hasLength(4));
    },
  );
  test('logout during consent cannot send as a different user', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final decision = Completer<bool?>();
    policy.ask = () => decision.future;
    final result = expectLater(
      dio.post<dynamic>(tutor),
      throwsA(isA<DioException>()),
    );
    await pumpEventQueue();
    await login('2');
    decision.complete(true);
    await result;
    expect(adapter.requests, isEmpty);
    expect(consent.choice('1'), isNull);
    expect(consent.choice('2'), isNull);
  });
  test(
    'iOS sandbox requests require an active verified purchase and clear when expired',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      for (final active in [false, true, false]) {
        sandbox = active;
        await dio.get<dynamic>(usage);
        expect(
          adapter.requests.last.headers[header],
          active ? 'SANDBOX' : null,
        );
      }
    },
  );
  test('Android does not prompt or request Apple sandbox', () async {
    sandbox = true;
    policy.ask = () => fail('unexpected prompt');
    await dio.post<dynamic>(tutor);
    expect(adapter.requests.single.headers[header], isNull);
  });
  test(
    'protects uploads and AI generation without blocking history or cancellation',
    () {
      for (final path in [
        'ipa/phonemes/practice',
        'onboarding/placement-test/pronunciation/submit-answer',
        'final-test/pronunciation/submit-answer',
        'final-test/12/complete',
        'speaking-session/42/audio-input',
        'speaking-session/42/text-input',
        'me/speaking-scenarios/suggest',
        'tutor/conversations/1/attachments',
      ]) {
        expect(
          IosLearningInterceptor.needsConsent('POST', '/api/v1/$path'),
          isTrue,
          reason: path,
        );
      }
      expect(IosLearningInterceptor.needsConsent('GET', tutor), isFalse);
      expect(
        IosLearningInterceptor.needsConsent(
          'POST',
          '/api/v1/tutor/messages/1/cancel',
        ),
        isFalse,
      );
    },
  );
  testWidgets(
    'Vietnamese dialog fits narrow screen, explicit refusal returns false',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: Text('home')),
        ),
      );
      final result = showAiSharingDialog(tester.element(find.text('home')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Google Gemini'), findsOneWidget);
      final decline = find.byKey(const Key('aiSharingDecline'));
      await tester.ensureVisible(decline);
      await tester.pumpAndSettle();
      await tester.tap(decline);
      await tester.pumpAndSettle();
      expect(await result, isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}
