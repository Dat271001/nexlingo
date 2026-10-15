import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import '../../domain/entities/custom_scenario.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/repositories/custom_scenario_repository.dart';
import '../../domain/repositories/speaking_repository.dart';
import '../dto/custom_scenario_dtos.dart';
import '../dto/speaking_dtos.dart';

final class CustomScenarioRepositoryImpl implements CustomScenarioRepository {
  CustomScenarioRepositoryImpl(this._dio, this._tokens);
  final Dio _dio;
  final TokenManager _tokens;
  final _requests = <CancelToken>{};
  static const _path = '/api/v1/me/speaking-scenarios';
  Future<Result<T>> _invalid<T>() => Future.value(
    const Result.failure(
      AppFailure(
        code: AppErrorCode.validation,
        message: 'Invalid scenario request.',
      ),
    ),
  );
  @override
  CustomScenarioRepository scoped() =>
      CustomScenarioRepositoryImpl(_dio, _tokens);
  @override
  void cancel() {
    for (final request in _requests.toList()) {
      request.cancel();
    }
    _requests.clear();
  }

  Future<Result<T>> _call<T>(
    String method,
    String path,
    T Function(Object?) decode, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    Duration? timeout,
  }) async {
    final revision = _tokens.sessionRevision;
    final cancel = CancelToken();
    _requests.add(cancel);
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        cancelToken: cancel,
        options: Options(
          method: method,
          receiveTimeout: timeout,
          extra: {if (method != 'GET') RequestExtraKeys.skipTokenRefresh: true},
        ),
      );
      if (cancel.isCancelled) throw const SpeakingRequestCancelled();
      if (revision != _tokens.sessionRevision) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.unauthorized,
            message: 'Session changed.',
          ),
        );
      }
      final envelope = speakingObject(response.data);
      if (envelope['success'] != true) {
        throw const FormatException('Unacknowledged operation.');
      }
      return Result.success(decode(envelope['data']));
    } on Object catch (error) {
      if (cancel.isCancelled || error is SpeakingRequestCancelled) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.unknown,
            message: 'Cancelled.',
            cause: SpeakingRequestCancelled(),
          ),
        );
      }
      final mapped = ExceptionMapper.toFailure(error);
      final response = error is DioException ? error.response : null;
      final data = response?.data;
      return Result.failure(
        AppFailure(
          code: mapped.code,
          message: 'Scenario request failed.',
          cause: SpeakingError(
            httpStatus: response?.statusCode,
            code: data is Map && data['code'] is int
                ? data['code'] as int
                : null,
          ),
        ),
      );
    } finally {
      _requests.remove(cancel);
    }
  }

  @override
  Future<Result<CustomScenarioPage>> list({int page = 0}) => page < 0
      ? _invalid()
      : _call('GET', _path, (value) {
          final result = customScenarioPageFromJson(speakingObject(value));
          if (result.currentPage != page) {
            throw const FormatException('Page mismatch.');
          }
          return result;
        }, query: {'page': page, 'size': 20, 'sort': 'createdAt,desc'});
  @override
  Future<Result<CustomScenario>> detail(int id) => id <= 0
      ? _invalid()
      : _call('GET', '$_path/${speakingId(id)}', (value) {
          final result = customScenarioFromJson(speakingObject(value));
          if (result.id != id) {
            throw const FormatException('Scenario mismatch.');
          }
          return result;
        });
  @override
  Future<Result<CustomScenario>> save(ScenarioDraft draft, {int? id}) {
    if (draft.invalidFields.isNotEmpty || (id != null && id <= 0)) {
      return Future.value(
        const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Invalid scenario.',
          ),
        ),
      );
    }
    return _call(
      id == null ? 'POST' : 'PUT',
      id == null ? _path : '$_path/${speakingId(id)}',
      (value) {
        final result = customScenarioFromJson(speakingObject(value));
        if (id != null && result.id != id) {
          throw const FormatException('Scenario mismatch.');
        }
        return result;
      },
      body: scenarioDraftToJson(draft),
    );
  }

  @override
  Future<Result<void>> delete(int id) => id <= 0
      ? _invalid()
      : _call('DELETE', '$_path/${speakingId(id)}', (_) {});
  @override
  Future<Result<ScenarioSuggestion>> suggest(
    String description,
    ScenarioDraft draft,
  ) {
    if ((description.trim().isEmpty && draft.situation.trim().isEmpty) ||
        description.length > 300 ||
        draft.title.length > 100 ||
        draft.situation.length > 500 ||
        draft.aiRole.length > 80 ||
        draft.aiBehavior.length > 300 ||
        draft.goals.length > 3 ||
        draft.goals.any((s) => s.length > 150) ||
        draft.hints.length > 5 ||
        draft.hints.any((s) => s.length > 120) ||
        (draft.cefrLevel != null &&
            !ScenarioDraft.levels.contains(draft.cefrLevel))) {
      return Future.value(
        const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Invalid suggestion request.',
          ),
        ),
      );
    }
    return _call(
      'POST',
      '$_path/suggest',
      (value) => scenarioSuggestionFromJson(speakingObject(value)),
      body: {'description': description.trim(), ...scenarioDraftToJson(draft)},
      timeout: const Duration(seconds: 60),
    );
  }

  @override
  Future<Result<SpeakingAiUsage>> usage() => _call(
    'GET',
    '/api/v1/me/ai-usage',
    (value) => speakingAiUsageFromJson(speakingObject(value)),
  );
}
