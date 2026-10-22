import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/speaking/data/services/mlkit_translation_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('google_mlkit_on_device_translator');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'preparation checks cached models once without downloading or translating',
    () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        if (call.method == 'nlp#manageLanguageModelModels') return false;
        return null;
      });
      final service = MlKitTranslationService();
      await service.prepare();
      await service.prepare();
      expect(calls, hasLength(1));
      expect((calls.single.arguments as Map)['task'], 'check');
      await service.close();
    },
  );

  test(
    'loads EN/VI only on demand, reuses translator, closes native resources',
    () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        if (call.method == 'nlp#manageLanguageModelModels') {
          return (call.arguments as Map)['task'] == 'check' ? false : 'success';
        }
        if (call.method == 'nlp#startLanguageTranslator') return 'Xin chao';
        return null;
      });
      final service = MlKitTranslationService();
      expect(calls, isEmpty);
      expect(
        (await service.translateEnglishToVietnamese('Hello')).dataOrNull,
        'Xin chao',
      );
      await service.translateEnglishToVietnamese('Good morning');
      final modelCalls = calls
          .where((c) => c.method == 'nlp#manageLanguageModelModels')
          .toList();
      expect(modelCalls.map((c) => (c.arguments as Map)['model']), [
        'en',
        'en',
        'vi',
        'vi',
      ]);
      final translationCalls = calls
          .where((c) => c.method == 'nlp#startLanguageTranslator')
          .toList();
      expect(translationCalls, hasLength(2));
      expect((translationCalls.first.arguments as Map)['source'], 'en');
      expect((translationCalls.first.arguments as Map)['target'], 'vi');
      expect(
        (translationCalls.first.arguments as Map)['id'],
        (translationCalls.last.arguments as Map)['id'],
      );
      await service.close();
      expect(calls.last.method, 'nlp#closeLanguageTranslator');
      expect(
        (await service.translateEnglishToVietnamese('Closed')).isFailure,
        true,
      );
    },
  );

  test(
    'download failure is recoverable and does not expose native details',
    () async {
      var failed = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (failed) {
          throw PlatformException(
            code: 'download-failed',
            message: 'Internal details',
          );
        }
        if (call.method == 'nlp#manageLanguageModelModels') return true;
        if (call.method == 'nlp#startLanguageTranslator') return 'Xin chao';
        return null;
      });
      final service = MlKitTranslationService();
      final result = await service.translateEnglishToVietnamese('Hello');
      expect(result.isFailure, true);
      expect(
        result.failureOrNull!.message,
        isNot(contains('Internal details')),
      );
      failed = false;
      expect(
        (await service.translateEnglishToVietnamese('Hello')).isSuccess,
        true,
      );
      await service.close();
    },
  );
}
