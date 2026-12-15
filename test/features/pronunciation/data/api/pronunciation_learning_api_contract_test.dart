import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/network/dio_factory.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/core/network/network_config.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_learning_api.dart';
import 'package:nexlingo/features/pronunciation/data/data_sources/pronunciation_learning_remote_data_source.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_learning_dtos.dart';

import '../../../../helpers/fakes/fake_token_storage.dart';
import '../../../../helpers/network/fake_dio_adapter.dart';

class MockPronunciationLearningApi extends Mock
    implements PronunciationLearningApi {}

void main() {
  test(
    'TTS requests MPEG bytes with the current bearer and keeps JSON defaults',
    () async {
      final tokens = TokenManager(FakeTokenStorage());
      final adapter = FakeDioAdapter(responseData: (_) => {'audio': 'fixture'});
      final dio = const DioFactory().create(
        const NetworkConfig(baseUrl: 'https://api.example.test'),
        tokenManager: tokens,
      )..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final api = PronunciationLearningApi(dio);
      for (final access in ['before-refresh', 'after-refresh']) {
        await tokens.establishSession(
          TokenPair(accessToken: access, refreshToken: 'refresh'),
        );
        await api.getTtsStream(text: 'hello');
        expect(
          adapter.requests.last.headers[Headers.acceptHeader],
          'audio/mpeg',
        );
        expect(adapter.requests.last.responseType, ResponseType.bytes);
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
      expect(
        dio.options.headers[Headers.acceptHeader],
        Headers.jsonContentType,
      );
      expect(dio.options.responseType, ResponseType.json);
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

  test(
    'requests paginated phoneme history with page, size, and optional exampleWordId',
    () async {
      final adapter = FakeDioAdapter(
        responseData: (_) => <String, Object?>{
          'success': true,
          'data': <String, Object?>{
            'currentPage': 1,
            'pageSize': 20,
            'totalPages': 3,
            'totalElements': 42,
            'content': <Map<String, Object?>>[
              <String, Object?>{
                'id': 52,
                'exampleWordId': 20,
                'phonemeId': 10,
                'word': 'ball',
                'ipaTranscription': '/bɔːl/',
                'meaningVi': 'quả bóng',
                'overallScore': 88,
                'scoreLevel': 'GOOD',
                'scoreColor': 'GREEN',
                'fluencyScore': 85,
                'completenessScore': 95,
                'stressCorrect': true,
                'practicedAt': '2026-11-07T11:45:00',
              },
            ],
          },
        },
      );
      final dio = Dio()..httpClientAdapter = adapter;
      final api = PronunciationLearningApi(dio);
      addTearDown(dio.close);

      final filtered = await api.getPhonemeHistory(
        10,
        page: 1,
        size: 20,
        exampleWordId: 20,
      );
      final unfiltered = await api.getPhonemeHistory(10);

      expect(adapter.requests[0].method, 'GET');
      expect(adapter.requests[0].path, '/api/v1/ipa/phonemes/10/history');
      expect(adapter.requests[0].queryParameters, <String, Object?>{
        'page': 1,
        'size': 20,
        'exampleWordId': 20,
      });
      expect(adapter.requests[1].queryParameters, <String, Object?>{
        'page': 0,
        'size': 20,
      });
      expect(filtered.data?.currentPage, 1);
      expect(filtered.data?.totalPages, 3);
      expect(filtered.data?.totalElements, 42);
      expect(filtered.data?.content?.single.id, 52);
      expect(unfiltered.data?.content, hasLength(1));
    },
  );

  test(
    'requests practice history detail by practiceId with bearer token',
    () async {
      final tokens = TokenManager(FakeTokenStorage());
      await tokens.establishSession(
        const TokenPair(accessToken: 'detail-token', refreshToken: 'refresh'),
      );
      final adapter = FakeDioAdapter(
        responseData: (_) => <String, Object?>{
          'success': true,
          'data': <String, Object?>{
            'practiceId': 52,
            'exampleWordId': 20,
            'phonemeId': 10,
            'phonemeSymbol': '/ɔː/',
            'word': 'ball',
            'ipaTranscription': '/bɔːl/',
            'meaningVi': 'quả bóng',
            'wordAudioUrl': 'https://cdn.example/ball.mp3',
            'ttsUrl': '/api/v1/ipa/phonemes/tts/stream?text=ball&type=WORD',
            'overallScore': 88,
            'scoreLevel': 'GOOD',
            'scoreColor': 'GREEN',
            'fluencyScore': 85,
            'completenessScore': 95,
            'stressCorrect': true,
            'practicedAt': '2026-11-07T11:45:00',
            'phonemes': <Map<String, Object?>>[
              <String, Object?>{
                'phoneme': 'ɔː',
                'expectedPhoneme': 'ɔː',
                'recognizedPhoneme': 'ɒ',
                'accuracyScore': 72,
                'errorType': 'MISPRONUNCIATION',
                'correctionHint': 'Giữ âm dài hơn.',
                'scoreLevel': 'NEEDS_PRACTICE',
                'color': 'ORANGE',
              },
            ],
            'syllables': <Object?>[],
          },
        },
      );
      final dio = Dio()
        ..httpClientAdapter = adapter
        ..interceptors.add(AuthInterceptor(tokens));
      final api = PronunciationLearningApi(dio);
      addTearDown(dio.close);

      final envelope = await api.getPracticeHistoryDetail(52);

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/api/v1/ipa/phonemes/history/52');
      expect(request.headers['authorization'], 'Bearer detail-token');
      expect(envelope.data?.practiceId, 52);
      expect(envelope.data?.syllables, isEmpty);
      expect(envelope.data?.phonemes?.single.recognizedPhoneme, 'ɒ');
    },
  );

  test(
    'remote source delegates paginated history and history detail to IPA API',
    () async {
      final api = MockPronunciationLearningApi();
      when(
        () => api.getPhonemeHistory(10, page: 2, size: 15, exampleWordId: 20),
      ).thenAnswer(
        (_) async => const IpaPracticeHistoryEnvelopeDto(
          success: true,
          data: IpaPracticeHistoryPageDto(
            currentPage: 2,
            pageSize: 15,
            totalPages: 3,
            totalElements: 42,
            content: <IpaPracticeHistoryResponseDto>[],
          ),
        ),
      );
      when(() => api.getPracticeHistoryDetail(52)).thenAnswer(
        (_) async => const IpaPracticeHistoryDetailEnvelopeDto(
          success: true,
          data: IpaPracticeHistoryDetailResponseDto(practiceId: 52),
        ),
      );
      final source = ApiPronunciationLearningRemoteDataSource(api);

      await source.getPhonemeHistory(10, page: 2, size: 15, exampleWordId: 20);
      await source.getPracticeHistoryDetail(52);

      verify(
        () => api.getPhonemeHistory(10, page: 2, size: 15, exampleWordId: 20),
      ).called(1);
      verify(() => api.getPracticeHistoryDetail(52)).called(1);
    },
  );
}
