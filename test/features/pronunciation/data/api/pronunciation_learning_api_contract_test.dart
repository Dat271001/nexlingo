import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_learning_api.dart';
import 'package:nexlingo/features/pronunciation/data/data_sources/pronunciation_learning_remote_data_source.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_learning_dtos.dart';

import '../../../../helpers/fakes/fake_token_storage.dart';
import '../../../../helpers/network/fake_dio_adapter.dart';

class MockPronunciationLearningApi extends Mock
    implements PronunciationLearningApi {}

void main() {
  test(
    'TTS stream reads the current bearer per request, never a token query',
    () async {
      final tokens = TokenManager(FakeTokenStorage());
      final adapter = FakeDioAdapter(responseData: (_) => {'audio': 'fixture'});
      final dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(AuthInterceptor(tokens));
      final api = PronunciationLearningApi(dio);
      for (final access in ['before-refresh', 'after-refresh']) {
        await tokens.establishSession(
          TokenPair(accessToken: access, refreshToken: 'refresh'),
        );
        await api.getTtsStream(text: 'hello');
        expect(
          adapter.requests.last.headers['authorization'],
          'Bearer $access',
        );
        expect(adapter.requests.last.path, '/api/v1/ipa/phonemes/tts/stream');
        expect(adapter.requests.last.queryParameters, {
          'text': 'hello',
          'type': 'WORD',
          'voice': 'MALE',
        });
      }
      dio.close();
    },
  );
  test('remote source delegates phoneme filters to the IPA API', () async {
    final api = MockPronunciationLearningApi();
    when(
      () => api.getPhonemes(
        type: any(named: 'type'),
        isCommonError: any(named: 'isCommonError'),
      ),
    ).thenAnswer(
      (_) async => const IpaPhonemeListEnvelopeDto(
        success: true,
        message: 'OK',
        data: <IpaPhonemeResponseDto>[],
      ),
    );
    final source = ApiPronunciationLearningRemoteDataSource(api);

    await source.getPhonemes(type: 'VOWEL_MONO', isCommonError: true);

    verify(
      () => api.getPhonemes(type: 'VOWEL_MONO', isCommonError: true),
    ).called(1);
  });

  test('lists phonemes through the IPA endpoint with filters', () async {
    final adapter = FakeDioAdapter(
      responseData: (_) {
        return <String, dynamic>{
          'success': true,
          'message': 'OK',
          'data': <Object?>[],
        };
      },
    );
    final dio = Dio()..httpClientAdapter = adapter;
    final api = PronunciationLearningApi(dio);

    await api.getPhonemes(type: 'VOWEL_MONO', isCommonError: true);

    expect(adapter.requests.single.path, '/api/v1/ipa/phonemes');
    expect(adapter.requests.single.queryParameters['type'], 'VOWEL_MONO');
    expect(adapter.requests.single.queryParameters['isCommonError'], true);
  });

  test(
    'submits practice with exampleWordId query and audio part only',
    () async {
      final adapter = FakeDioAdapter(
        responseData: (_) {
          return <String, dynamic>{
            'success': true,
            'message': 'OK',
            'data': <String, Object?>{
              'overallScore': 91,
              'phonemes': <Object?>[],
            },
          };
        },
      );
      final dio = Dio()..httpClientAdapter = adapter;
      final api = PronunciationLearningApi(dio);
      final audio = MultipartFile.fromBytes(
        <int>[1, 2, 3],
        filename: 'sample.wav',
        contentType: DioMediaType('audio', 'wav'),
      );

      await api.submitPractice(exampleWordId: 42, audio: audio);

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/ipa/phonemes/practice');
      expect(request.queryParameters, <String, dynamic>{'exampleWordId': 42});
      final formData = request.data as FormData;
      expect(formData.files, hasLength(1));
      expect(formData.files.single.key, 'audio');
      expect(formData.files.single.value.filename, 'sample.wav');
      expect(formData.files.single.value.contentType.toString(), 'audio/wav');
      expect(formData.fields, isEmpty);
    },
  );
}
