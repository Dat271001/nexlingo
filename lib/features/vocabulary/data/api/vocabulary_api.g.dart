// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vocabulary_api.dart';

// dart format off

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers,unused_element,unnecessary_string_interpolations,unused_element_parameter,avoid_unused_constructor_parameters,unreachable_from_main,avoid_redundant_argument_values

class _VocabularyApi implements VocabularyApi {
  _VocabularyApi(this._dio, {this.baseUrl, this.errorLogger});

  final Dio _dio;

  String? baseUrl;

  final ParseErrorLogger? errorLogger;

  @override
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyTopicDto>>>
  getTopics({
    int page = 0,
    int size = 20,
    String? nameSearch,
    bool isActive = true,
  }) async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'page': page,
      r'size': size,
      r'nameSearch': nameSearch,
      r'isActive': isActive,
    };
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{};
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<
          VocabularyEnvelopeDto<VocabularyPageDto<VocabularyTopicDto>>
        >(
          Options(method: 'GET', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/v1/topic',
                queryParameters: queryParameters,
                data: _data,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late VocabularyEnvelopeDto<VocabularyPageDto<VocabularyTopicDto>> _value;
    try {
      _value =
          VocabularyEnvelopeDto<VocabularyPageDto<VocabularyTopicDto>>.fromJson(
            _result.data!,
            (json) => VocabularyPageDto<VocabularyTopicDto>.fromJson(
              json as Map<String, dynamic>,
              (json) =>
                  VocabularyTopicDto.fromJson(json as Map<String, dynamic>),
            ),
          );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<VocabularyEnvelopeDto<VocabularyTopicDto>> getTopic(int id) async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<VocabularyEnvelopeDto<VocabularyTopicDto>>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/v1/topic/${id}',
            queryParameters: queryParameters,
            data: _data,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late VocabularyEnvelopeDto<VocabularyTopicDto> _value;
    try {
      _value = VocabularyEnvelopeDto<VocabularyTopicDto>.fromJson(
        _result.data!,
        (json) => VocabularyTopicDto.fromJson(json as Map<String, dynamic>),
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyWordDto>>> getWords({
    int page = 0,
    int size = 20,
    int? topicId,
    String? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
  }) async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'page': page,
      r'size': size,
      r'topicId': topicId,
      r'cefrLevel': cefrLevel,
      r'wordSearch': wordSearch,
      r'partOfSpeech': partOfSpeech,
    };
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{};
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<
          VocabularyEnvelopeDto<VocabularyPageDto<VocabularyWordDto>>
        >(
          Options(method: 'GET', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/v1/vocabulary',
                queryParameters: queryParameters,
                data: _data,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late VocabularyEnvelopeDto<VocabularyPageDto<VocabularyWordDto>> _value;
    try {
      _value =
          VocabularyEnvelopeDto<VocabularyPageDto<VocabularyWordDto>>.fromJson(
            _result.data!,
            (json) => VocabularyPageDto<VocabularyWordDto>.fromJson(
              json as Map<String, dynamic>,
              (json) =>
                  VocabularyWordDto.fromJson(json as Map<String, dynamic>),
            ),
          );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<VocabularyEnvelopeDto<VocabularyWordDto>> getWord(int id) async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<VocabularyEnvelopeDto<VocabularyWordDto>>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/v1/vocabulary/${id}',
            queryParameters: queryParameters,
            data: _data,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late VocabularyEnvelopeDto<VocabularyWordDto> _value;
    try {
      _value = VocabularyEnvelopeDto<VocabularyWordDto>.fromJson(
        _result.data!,
        (json) => VocabularyWordDto.fromJson(json as Map<String, dynamic>),
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<VocabularyEnvelopeDto<VocabularySummaryDto>> getSummary() async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<VocabularyEnvelopeDto<VocabularySummaryDto>>(
          Options(method: 'GET', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/v1/gamification/vocabulary-summary',
                queryParameters: queryParameters,
                data: _data,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late VocabularyEnvelopeDto<VocabularySummaryDto> _value;
    try {
      _value = VocabularyEnvelopeDto<VocabularySummaryDto>.fromJson(
        _result.data!,
        (json) => VocabularySummaryDto.fromJson(json as Map<String, dynamic>),
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<VocabularyEnvelopeDto<VocabularyStatsDto>> getStats() async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<VocabularyEnvelopeDto<VocabularyStatsDto>>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/v1/gamification/stat',
            queryParameters: queryParameters,
            data: _data,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late VocabularyEnvelopeDto<VocabularyStatsDto> _value;
    try {
      _value = VocabularyEnvelopeDto<VocabularyStatsDto>.fromJson(
        _result.data!,
        (json) => VocabularyStatsDto.fromJson(json as Map<String, dynamic>),
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyProgressDto>>>
  getProgress({
    int page = 0,
    int size = 20,
    String? status,
    bool dueOnly = false,
  }) async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'page': page,
      r'size': size,
      r'status': status,
      r'dueOnly': dueOnly,
    };
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{};
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<
          VocabularyEnvelopeDto<VocabularyPageDto<VocabularyProgressDto>>
        >(
          Options(method: 'GET', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/v1/gamification/vocabulary-progress',
                queryParameters: queryParameters,
                data: _data,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late VocabularyEnvelopeDto<VocabularyPageDto<VocabularyProgressDto>> _value;
    try {
      _value =
          VocabularyEnvelopeDto<
            VocabularyPageDto<VocabularyProgressDto>
          >.fromJson(
            _result.data!,
            (json) => VocabularyPageDto<VocabularyProgressDto>.fromJson(
              json as Map<String, dynamic>,
              (json) =>
                  VocabularyProgressDto.fromJson(json as Map<String, dynamic>),
            ),
          );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<VocabularyEnvelopeDto<VocabularyDuePageDto>> getDueReviews({
    int page = 0,
    int size = 20,
    int? topicId,
    String? cefrLevel,
  }) async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{
      r'page': page,
      r'size': size,
      r'topicId': topicId,
      r'cefrLevel': cefrLevel,
    };
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{};
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<VocabularyEnvelopeDto<VocabularyDuePageDto>>(
          Options(method: 'GET', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/v1/gamification/vocabulary-reviews/due',
                queryParameters: queryParameters,
                data: _data,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late VocabularyEnvelopeDto<VocabularyDuePageDto> _value;
    try {
      _value = VocabularyEnvelopeDto<VocabularyDuePageDto>.fromJson(
        _result.data!,
        (json) => VocabularyDuePageDto.fromJson(json as Map<String, dynamic>),
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<VocabularyEnvelopeDto<VocabularyReviewReceiptDto>> submitReview(
    VocabularyReviewRequestDto request,
  ) async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = <String, dynamic>{};
    _data.addAll(request.toJson());
    final _options =
        _setStreamType<VocabularyEnvelopeDto<VocabularyReviewReceiptDto>>(
          Options(method: 'POST', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/v1/gamification/vocabulary-reviews/submit',
                queryParameters: queryParameters,
                data: _data,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late VocabularyEnvelopeDto<VocabularyReviewReceiptDto> _value;
    try {
      _value = VocabularyEnvelopeDto<VocabularyReviewReceiptDto>.fromJson(
        _result.data!,
        (json) =>
            VocabularyReviewReceiptDto.fromJson(json as Map<String, dynamic>),
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<VocabularyEnvelopeDto<VocabularyMiniGameReceiptDto>> submitGame(
    VocabularyMiniGameRequestDto request,
  ) async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = <String, dynamic>{};
    _data.addAll(request.toJson());
    final _options =
        _setStreamType<VocabularyEnvelopeDto<VocabularyMiniGameReceiptDto>>(
          Options(method: 'POST', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/v1/vocabularies/minigames/submit',
                queryParameters: queryParameters,
                data: _data,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late VocabularyEnvelopeDto<VocabularyMiniGameReceiptDto> _value;
    try {
      _value = VocabularyEnvelopeDto<VocabularyMiniGameReceiptDto>.fromJson(
        _result.data!,
        (json) =>
            VocabularyMiniGameReceiptDto.fromJson(json as Map<String, dynamic>),
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyMiniGameHistoryDto>>>
  getGameHistory({int page = 0, int size = 20}) async {
    final _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{r'page': page, r'size': size};
    final _headers = <String, dynamic>{};
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<
          VocabularyEnvelopeDto<VocabularyPageDto<VocabularyMiniGameHistoryDto>>
        >(
          Options(method: 'GET', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/v1/gamification/minigame-results',
                queryParameters: queryParameters,
                data: _data,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late VocabularyEnvelopeDto<VocabularyPageDto<VocabularyMiniGameHistoryDto>>
    _value;
    try {
      _value =
          VocabularyEnvelopeDto<
            VocabularyPageDto<VocabularyMiniGameHistoryDto>
          >.fromJson(
            _result.data!,
            (json) => VocabularyPageDto<VocabularyMiniGameHistoryDto>.fromJson(
              json as Map<String, dynamic>,
              (json) => VocabularyMiniGameHistoryDto.fromJson(
                json as Map<String, dynamic>,
              ),
            ),
          );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  RequestOptions _setStreamType<T>(RequestOptions requestOptions) {
    if (T != dynamic &&
        !(requestOptions.responseType == ResponseType.bytes ||
            requestOptions.responseType == ResponseType.stream)) {
      if (T == String) {
        requestOptions.responseType = ResponseType.plain;
      } else {
        requestOptions.responseType = ResponseType.json;
      }
    }
    return requestOptions;
  }

  String _combineBaseUrls(String dioBaseUrl, String? baseUrl) {
    if (baseUrl == null || baseUrl.trim().isEmpty) {
      return dioBaseUrl;
    }

    final url = Uri.parse(baseUrl);

    if (url.isAbsolute) {
      return url.toString();
    }

    return Uri.parse(dioBaseUrl).resolveUri(url).toString();
  }
}

// dart format on
