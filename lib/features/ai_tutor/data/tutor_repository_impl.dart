import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import '../domain/tutor.dart';
import 'tutor_mapper.dart';

final class TutorRepositoryImpl implements TutorRepository {
  TutorRepositoryImpl(this._dio, this._tokens, this._refresh, {this.picker});
  final Dio _dio;
  final TokenManager _tokens;
  final TokenRefreshCoordinator _refresh;
  final Future<TutorFile?> Function()? picker;
  final _requests = <CancelToken>{};
  int _generation = 0;
  TutorConfig? _config;
  int? _configRevision;
  TutorConfig? get _currentConfig =>
      _configRevision == revision ? _config : null;
  _TutorAvailability _availability = _TutorAvailability();
  @override
  int get revision => _tokens.sessionRevision;
  @override
  bool get unavailable =>
      _availability.revision == revision && _availability.disabled;
  @override
  Stream<bool> get availabilityChanges => _availability.changes.stream;
  void _setAvailability(bool disabled) {
    if (_availability.revision == revision &&
        _availability.disabled == disabled) {
      return;
    }
    _availability.revision = revision;
    _availability.disabled = disabled;
    _availability.changes.add(disabled);
  }

  @override
  TutorRepository createScope() =>
      TutorRepositoryImpl(_dio, _tokens, _refresh, picker: picker)
        .._availability = _availability;
  @override
  void clearSession() {
    _generation++;
    _config = null;
    _configRevision = null;
    for (final request in _requests.toList()) {
      request.cancel();
    }
    _requests.clear();
  }

  static const _expired = AppFailure(
    code: AppErrorCode.sessionExpired,
    message: 'Tutor session ended',
  );
  static AppFailure issue(int code) => AppFailure(
    code: AppErrorCode.validation,
    message: 'Tutor request rejected',
    cause: TutorIssue(code),
  );
  static AppFailure _business(Map<Object?, Object?> body, Headers? headers) {
    final data = body['data'] is Map
        ? body['data'] as Map<Object?, Object?>
        : const <Object?, Object?>{};
    int? count(Object? value) => value is int && value >= 0 ? value : null;
    final raw = headers?.value('retry-after');
    var retry = count(data['retryAfterSeconds']) ?? int.tryParse(raw ?? '');
    if (retry == null && raw != null) {
      try {
        retry =
            (HttpDate.parse(raw).difference(DateTime.now()).inMilliseconds /
                    1000)
                .ceil()
                .clamp(0, 2147483647);
      } on Object {
        /* Ignore invalid server header. */
      }
    }
    return AppFailure(
      code: AppErrorCode.validation,
      message: 'Tutor request rejected',
      cause: TutorIssue(
        body['code'] is int ? body['code'] as int : 0,
        retryAfterSeconds: retry != null && retry >= 0 ? retry : null,
        limit: count(data['limit']),
        used: count(data['used']),
        resetAt: TutorMapper.date(data['resetAt']),
        upgradeTo: TutorMapper.text(data['upgradeTo']),
        currentPlan: TutorMapper.text(data['currentPlan']),
        limitType: TutorMapper.text(data['limitType']),
      ),
    );
  }

  Future<Result<T>> _call<T>(
    String method,
    String path,
    T Function(Object?) map, {
    Object? data,
    Map<String, dynamic>? query,
    String? key,
    void Function(int, int)? progress,
  }) async {
    final rev = revision,
        generation = _generation,
        access = _tokens.accessToken;
    final cancel = CancelToken();
    _requests.add(cancel);
    try {
      final response = await _dio.request<Map<String, dynamic>>(
        path.startsWith('/') ? path : '/api/v1/tutor/$path',
        data: data,
        queryParameters: query,
        cancelToken: cancel,
        options: Options(
          method: method,
          extra: {
            'privatePayload': true,
            if (key != null) RequestExtraKeys.allowTokenRefreshRetry: true,
          },
          headers: key == null ? null : {'idempotency-key': key},
        ),
        onSendProgress: progress,
      );
      if (rev != revision || generation != _generation) {
        return const Result.failure(_expired);
      }
      final body = response.data;
      if (body?['success'] != true) {
        if (body?['code'] == 9512) _setAvailability(true);
        return Result.failure(_business(body ?? const {}, response.headers));
      }
      final mapped = map(body?['data']);
      if (path == 'config') {
        _setAvailability(!(mapped as TutorConfig).enabled);
      }
      return Result.success(mapped);
    } on DioException catch (e) {
      if (rev != revision || generation != _generation || cancel.isCancelled) {
        return const Result.failure(_expired);
      }
      // Non-idempotent operations refresh credentials, but are never replayed.
      if (method != 'GET' &&
          key == null &&
          e.response?.statusCode == 401 &&
          access == _tokens.accessToken) {
        try {
          await _refresh.refreshOnce();
        } on Object {
          /* Auth owns expiration. */
        }
      }
      if (rev != revision || generation != _generation) {
        return const Result.failure(_expired);
      }
      final body = e.response?.data,
          code = e.response?.data is Map
              ? (e.response!.data as Map)['code']
              : null;
      if (body is Map &&
          code is int &&
          ((code >= 9500 && code <= 9515) ||
              TutorIssue(code).isLimit ||
              TutorIssue(code).isRateLimit)) {
        if (code == 9512) _setAvailability(true);
        return Result.failure(_business(body, e.response?.headers));
      }
      return Result.failure(
        AppFailure(
          code: switch (e.type) {
            DioExceptionType.connectionTimeout ||
            DioExceptionType.sendTimeout ||
            DioExceptionType.receiveTimeout => AppErrorCode.timeout,
            DioExceptionType.connectionError => AppErrorCode.networkUnavailable,
            _ =>
              e.response?.statusCode == 401
                  ? AppErrorCode.unauthorized
                  : AppErrorCode.server,
          },
          message: 'Tutor transport unavailable',
        ),
      );
    } on Object {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.parsing,
          message: 'Invalid tutor response',
        ),
      );
    } finally {
      _requests.remove(cancel);
    }
  }

  @override
  Future<Result<TutorConfig>> config() async {
    final rev = revision, generation = _generation;
    final result = await _call('GET', 'config', TutorMapper.config);
    if (rev == revision && generation == _generation && result.isSuccess) {
      _config = result.dataOrNull;
      _configRevision = rev;
    }
    return result;
  }

  @override
  Future<Result<TutorUsage?>> usage() =>
      _call('GET', '/api/v1/me/ai-usage', TutorMapper.usage);
  @override
  Future<Result<TutorMessage>> message(int id) =>
      _call('GET', 'messages/$id', (v) {
        final m = TutorMapper.message(v);
        if (m.id != id) throw const FormatException('Tutor message mismatch');
        return m;
      });

  @override
  Future<Result<TutorConversationPage>> conversations({int page = 0}) => _call(
    'GET',
    'conversations',
    TutorMapper.page,
    query: {'page': page, 'size': 20},
  );
  @override
  Future<Result<TutorConversation>> create({int? materialId}) => _call(
    'POST',
    'conversations',
    TutorMapper.conversation,
    data: {'materialId': ?materialId},
  );
  @override
  Future<Result<TutorConversation>> conversation(int id) =>
      _call('GET', 'conversations/$id', (v) {
        final c = TutorMapper.conversation(v);
        if (c.id != id ||
            c.attachments.any(
              (d) => d.conversationId != null && d.conversationId != id,
            )) {
          throw const FormatException('Tutor identity mismatch');
        }
        return c;
      });
  @override
  Future<Result<List<TutorMessage>>> messages(int id, {int? beforeId}) => _call(
    'GET',
    'conversations/$id/messages',
    (v) {
      final messages = TutorMapper.list(v).map(TutorMapper.message).toList();
      if (messages.any(
        (m) => m.conversationId != id || (beforeId != null && m.id >= beforeId),
      )) {
        throw const FormatException('Tutor history mismatch');
      }
      return List.unmodifiable(messages);
    },
    query: {'size': TutorLimits.messagePageSize, 'beforeId': ?beforeId},
  );
  @override
  Future<Result<TutorSendReceipt>> send(int id, TutorSendRequest request) {
    if (_currentConfig?.enabled == false) {
      return Future.value(Result.failure(issue(9512)));
    }
    if (request.mode == TutorMessageMode.unknown ||
        !RegExp(r'^[A-Za-z0-9_-]{8,90}$').hasMatch(request.clientMessageId) ||
        (request.mode == TutorMessageMode.ask &&
            (request.content?.trim().isEmpty ?? true)) ||
        (request.context != null && !request.context!.valid) ||
        (_currentConfig != null &&
            (request.content?.length ?? 0) > _currentConfig!.maxMessageChars)) {
      return Future.value(Result.failure(issue(9501)));
    }
    return _call(
      'POST',
      'conversations/$id/messages',
      TutorMapper.receipt,
      data: TutorMapper.request(request),
      key: request.clientMessageId,
    );
  }

  @override
  Future<Result<void>> cancel(int messageId) =>
      _call('POST', 'messages/$messageId/cancel', (_) {});
  @override
  Future<Result<void>> delete(int id) =>
      _call('DELETE', 'conversations/$id', (_) {});
  @override
  Future<Result<TutorDocument>> document(int id) =>
      _call('GET', 'documents/$id', (v) {
        final d = TutorMapper.document(v);
        if (d.id != id) {
          throw const FormatException('Tutor document mismatch');
        }
        return d;
      });
  @override
  Future<Result<TutorFile?>> chooseFile() async {
    final rev = revision, generation = _generation;
    try {
      final settings = _currentConfig == null
          ? await config()
          : Result.success(_currentConfig!);
      if (rev != revision || generation != _generation) {
        return const Result.failure(_expired);
      }
      if (settings.isFailure) return Result.failure(settings.failureOrNull!);
      if (!settings.dataOrNull!.enabled) return Result.failure(issue(9512));
      final policy = settings.dataOrNull!.attachment;
      if (policy.fileTypes.isEmpty || policy.maxPerConversation == 0) {
        return Result.failure(issue(9510));
      }
      final file = await (picker != null ? picker!() : _pick(policy));
      if (rev != revision || generation != _generation) {
        return const Result.failure(_expired);
      }
      if (file != null && policy.validate(file) != null) {
        final code = policy.validate(file)!;
        return Result.failure(issue(code));
      }
      return Result.success(file);
    } on Object {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.unknown,
          message: 'Document selection unavailable',
        ),
      );
    }
  }

  static Future<TutorFile?> _pick(TutorAttachmentPolicy policy) async {
    final file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(
          label: policy.fileTypes.join(', '),
          extensions: policy.fileTypes.map((t) => t.toLowerCase()).toList(),
          uniformTypeIdentifiers: policy.fileTypes
              .map(
                (t) => switch (t.toUpperCase()) {
                  'PDF' => 'com.adobe.pdf',
                  'DOCX' => 'org.openxmlformats.wordprocessingml.document',
                  'PPTX' => 'org.openxmlformats.presentationml.presentation',
                  'XLSX' => 'org.openxmlformats.spreadsheetml.sheet',
                  'TXT' => 'public.plain-text',
                  _ => 'public.data',
                },
              )
              .toList(),
        ),
      ],
    );
    if (file == null) {
      return null;
    }
    return TutorFile(
      name: file.name,
      size: await file.length(),
      openRead: file.openRead,
    );
  }

  @override
  Future<Result<TutorDocument>> upload(
    int id,
    TutorFile file, {
    required void Function(double) onProgress,
  }) async {
    final rev = revision, generation = _generation;
    final settings = _currentConfig == null
        ? await config()
        : Result.success(_currentConfig!);
    if (rev != revision || generation != _generation) {
      return const Result.failure(_expired);
    }
    if (settings.isFailure) return Result.failure(settings.failureOrNull!);
    if (!settings.dataOrNull!.enabled) return Result.failure(issue(9512));
    if (settings.dataOrNull!.attachment.validate(file) case final int code) {
      return Result.failure(issue(code));
    }
    final mime = switch (file.extension) {
      'pdf' => 'application/pdf',
      'txt' => 'text/plain',
      'docx' =>
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'pptx' =>
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      'xlsx' =>
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      _ => 'application/octet-stream',
    };
    return _call(
      'POST',
      'conversations/$id/attachments',
      (v) {
        final d = TutorMapper.document(v);
        if (d.conversationId != null && d.conversationId != id) {
          throw const FormatException('Tutor upload mismatch');
        }
        return d;
      },
      data: FormData.fromMap({
        'file': MultipartFile.fromStream(
          file.openRead,
          file.size,
          filename: file.name,
          contentType: DioMediaType.parse(mime),
        ),
      }),
      progress: (sent, total) {
        if (total > 0) {
          onProgress((sent / total).clamp(0, 1));
        }
      },
    );
  }
}

// One small, nonpersistent flag shared by request scopes for this auth session.
final class _TutorAvailability {
  int? revision;
  bool disabled = false;
  final changes = StreamController<bool>.broadcast();
}
