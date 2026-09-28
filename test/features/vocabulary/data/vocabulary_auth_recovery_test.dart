import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/token_refresh_interceptor.dart';
import 'package:nexlingo/features/vocabulary/data/api/vocabulary_api.dart';
import 'package:nexlingo/features/vocabulary/data/data_sources/vocabulary_remote_data_source.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/vocabulary_repository_impl.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';

import '../../../helpers/fakes/fake_token_storage.dart';

void main() {
  for (final review in [true, false]) {
    for (final mode in [
      'refresh',
      'refresh failure',
      'temporary refresh failure',
      'stale account',
    ]) {
      test(
        '${review ? 'review' : 'game'} 401 handles $mode without replaying POST',
        () async {
          final manager = TokenManager(FakeTokenStorage());
          await manager.writeTokenPair(
            const TokenPair(accessToken: 'expired', refreshToken: 'refresh'),
          );
          final notifier = SessionExpirationNotifier();
          addTearDown(notifier.dispose);
          var refreshes = 0;
          var expirations = 0;
          final subscription = notifier.stream.listen((_) => expirations++);
          addTearDown(subscription.cancel);
          final coordinator = TokenRefreshCoordinator(
            tokenManager: manager,
            sessionExpirationNotifier: notifier,
            refresh: (_) async {
              refreshes++;
              if (mode == 'refresh failure') {
                // Only an authoritative auth rejection expires the session.
                final request = RequestOptions(path: '/auth/refresh-token');
                throw DioException(
                  requestOptions: request,
                  type: DioExceptionType.badResponse,
                  response: Response<dynamic>(
                    requestOptions: request,
                    statusCode: 401,
                  ),
                );
              }
              if (mode == 'temporary refresh failure') {
                throw StateError('Refresh failed');
              }
              return const TokenPair(
                accessToken: 'fresh',
                refreshToken: 'rotated',
              );
            },
          );
          final adapter = _Adapter();
          if (mode == 'stale account') adapter.beforeResponse = manager.clear;
          final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
            ..httpClientAdapter = adapter;
          addTearDown(dio.close);
          dio.interceptors.addAll([
            AuthInterceptor(manager),
            TokenRefreshInterceptor(
              dio: dio,
              tokenManager: manager,
              refreshCoordinator: coordinator,
            ),
          ]);
          final repository = VocabularyRepositoryImpl(
            remoteDataSource: ApiVocabularyRemoteDataSource(
              VocabularyApi(dio),
              tokenManager: manager,
              refreshCoordinator: coordinator,
            ),
          );
          const attempt = 'ba043b8c-40e1-4b87-9f52-a116b42bb15e';
          Future<Result<Object>> submit() async => review
              ? await repository.submitReview(
                  vocabularyId: 4,
                  rating: ReviewRating.good,
                  attemptId: attempt,
                  durationSeconds: 3,
                )
              : await repository.submitGame(
                  vocabularyId: 4,
                  gameType: MiniGameType.fillContext,
                  isCorrect: true,
                  attemptId: attempt,
                  durationSeconds: 3,
                );
          final result = await submit();
          expect(result.isFailure, isTrue);
          expect(result.failureOrNull?.code, AppErrorCode.unauthorized);
          expect(adapter.requests, hasLength(1));
          expect(adapter.requests.single.method, 'POST');
          if (mode == 'stale account') {
            expect(refreshes, 0);
            expect(expirations, 0);
            return;
          }
          expect(refreshes, 1);
          if (mode == 'refresh failure') {
            expect(manager.currentTokenPair, isNull);
            expect(expirations, 1);
            return;
          }
          if (mode == 'temporary refresh failure') {
            expect(
              manager.currentTokenPair,
              const TokenPair(accessToken: 'expired', refreshToken: 'refresh'),
            );
            expect(expirations, 0);
            return;
          }
          expect(manager.accessToken, 'fresh');
          expect((await submit()).isSuccess, isTrue);
          expect(adapter.requests, hasLength(2));
          expect(adapter.requests.last.data, adapter.requests.first.data);
          expect(
            adapter.requests.last.headers['authorization'],
            'Bearer fresh',
          );
        },
      );
    }
  }
}

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  Future<void> Function()? beforeResponse;
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    await beforeResponse?.call();
    final accepted = options.headers['authorization'] == 'Bearer fresh';
    return ResponseBody.fromString(
      jsonEncode(
        accepted
            ? {
                'success': true,
                'data': {'vocabularyId': 4, 'xpEarned': 5},
              }
            : {'message': 'unauthorized'},
      ),
      accepted ? 200 : 401,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}
