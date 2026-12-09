import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';

import '../domain/notification_item.dart';
import '../domain/notification_repository.dart';
import 'notification_target_mapper.dart';

final class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._dio, this._tokens, this._refresh);
  final Dio _dio;
  final TokenManager _tokens;
  final TokenRefreshCoordinator _refresh;
  static const _path = '/api/v1/notifications';

  @override
  Future<Result<void>> registerToken(String accountId, String token) => _call(
    accountId,
    'POST',
    '/token',
    (_) {},
    data: {
      'token': token,
      'deviceType': defaultTargetPlatform == TargetPlatform.iOS
          ? 'IOS'
          : 'ANDROID',
    },
    short: true,
  );

  @override
  Future<Result<void>> removeToken(String accountId, String token) => _call(
    accountId,
    'DELETE',
    '/token',
    (_) {},
    query: {'token': token},
    short: true,
  );

  @override
  Future<Result<NotificationPageData>> load(String accountId, {int page = 0}) =>
      _call(accountId, 'GET', '', (value) {
        final json = _object(value);
        final content = json['content'];
        if (content is! List) throw const FormatException('Invalid inbox.');
        return NotificationPageData(
          items: content
              .map((value) {
                final item = _object(value);
                return NotificationItem(
                  id: _integer(item['id']),
                  title: _string(item['title']) ?? '',
                  message: _string(item['message']) ?? '',
                  read: item['read'] == true,
                  createdAt: _createdAt(item['createdAt']),
                  type: _string(item['type']),
                  refUrl: item.containsKey('target')
                      ? null
                      : _string(item['refUrl']),
                  target: parseNotificationTarget(item['target']),
                );
              })
              .toList(growable: false),
          currentPage: _integer(json['currentPage']),
          totalPages: _integer(json['totalPages']),
        );
      }, query: {'page': page, 'size': 20, 'sort': 'createdAt,desc'});

  @override
  Future<Result<int>> unreadCount(String accountId) =>
      _call(accountId, 'GET', '/unread-count', _integer);

  @override
  Future<Result<void>> markRead(String accountId, int id) =>
      _call(accountId, 'PATCH', '/$id/read', (_) {});

  @override
  Future<Result<void>> markAllRead(String accountId) =>
      _call(accountId, 'PATCH', '/read-all', (_) {});

  Future<Result<T>> _call<T>(
    String accountId,
    String method,
    String suffix,
    T Function(Object?) parse, {
    Map<String, Object?>? data,
    Map<String, Object?>? query,
    bool short = false,
  }) async {
    final revision = _tokens.sessionRevision;
    final cancel = CancelToken();
    final timer = Timer(Duration(seconds: short ? 2 : 15), () {
      cancel.cancel('Notification request deadline');
    });
    bool current() =>
        _tokens.sessionRevision == revision &&
        _tokens.currentTokenPair?.snapshot?.userId == accountId &&
        _tokens.accessToken != null;
    try {
      if (!current()) throw const _StaleNotificationSession();
      // Pin credentials: shared interceptors must never replay an old account's
      // notification request using a newly signed-in account's token.
      Future<Response<dynamic>> send() => _dio.request<dynamic>(
        '$_path$suffix',
        data: data,
        queryParameters: query,
        cancelToken: cancel,
        options: Options(
          method: method,
          headers: {'authorization': 'Bearer ${_tokens.accessToken}'},
          extra: AuthenticationRequestExtras.publicAuth,
        ),
      );
      Response<dynamic> response;
      try {
        response = await send();
      } on DioException catch (error) {
        if ((short && method == 'DELETE') ||
            error.response?.statusCode != 401 ||
            !current()) {
          rethrow;
        }
        await _refresh.refreshOnce();
        if (!current()) throw const _StaleNotificationSession();
        response = await send();
      }
      if (!current()) throw const _StaleNotificationSession();
      final envelope = _object(response.data);
      if (envelope['success'] != true) {
        throw const FormatException('Notification request was not accepted.');
      }
      return Result.success(parse(envelope['data']));
    } on _StaleNotificationSession {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.unauthorized,
          message: 'Notification session changed.',
        ),
      );
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    } finally {
      timer.cancel();
    }
  }

  static Map<String, dynamic> _object(Object? value) {
    if (value is Map<String, dynamic>) return value;
    throw const FormatException('Invalid notification response.');
  }

  static String? _string(Object? value) => value is String ? value : null;
  static DateTime? _createdAt(Object? value) {
    if (value is! String || value.isEmpty) return null;
    // Offset-free backend timestamps are Vietnam time, not device-local time.
    final hasOffset = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(value);
    return DateTime.tryParse(hasOffset ? value : '$value+07:00');
  }

  static int _integer(Object? value) {
    if (value is int && value >= 0) return value;
    throw const FormatException('Invalid notification number.');
  }
}

final class _StaleNotificationSession implements Exception {
  const _StaleNotificationSession();
}
