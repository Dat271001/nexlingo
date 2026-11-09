import 'package:dio/dio.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_learning_api.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_learning_dtos.dart';

abstract interface class PronunciationLearningRemoteDataSource {
  Future<IpaPhonemeListEnvelopeDto> getPhonemes({
    String? type,
    bool? isCommonError,
  });

  Future<IpaPhonemeDetailEnvelopeDto> getPhonemeDetail(int id);
  Future<BooleanMapEnvelopeDto> toggleBookmark(int id);
  Future<IpaPracticeHistoryEnvelopeDto> getPhonemeHistory(
    int id, {
    int page = 0,
    int size = 20,
    int? exampleWordId,
  });
  Future<IpaPracticeHistoryDetailEnvelopeDto> getPracticeHistoryDetail(
    int practiceId,
  );
  Future<IpaBookmarksEnvelopeDto> getBookmarks();
  Future<IpaMasteryEnvelopeDto> getMastery();
  Future<IpaMinimalPairsEnvelopeDto> getMinimalPairs();
  Future<IpaPracticeResultEnvelopeDto> submitPractice({
    required int exampleWordId,
    required MultipartFile audio,
  });

  Future<PronunciationRulesEnvelopeDto> getRules({String? category});
  Future<PronunciationRuleDetailEnvelopeDto> getRuleDetail(int id);
  Future<List<int>> getTtsStream({
    required String text,
    String type,
    String voice,
  });
}

final class ApiPronunciationLearningRemoteDataSource
    implements PronunciationLearningRemoteDataSource {
  const ApiPronunciationLearningRemoteDataSource(this._api);

  final PronunciationLearningApi _api;

  @override
  Future<IpaBookmarksEnvelopeDto> getBookmarks() => _api.getBookmarks();

  @override
  Future<IpaMasteryEnvelopeDto> getMastery() => _api.getMastery();

  @override
  Future<IpaMinimalPairsEnvelopeDto> getMinimalPairs() =>
      _api.getMinimalPairs();

  @override
  Future<IpaPhonemeDetailEnvelopeDto> getPhonemeDetail(int id) =>
      _api.getPhonemeDetail(id);

  @override
  Future<IpaPhonemeListEnvelopeDto> getPhonemes({
    String? type,
    bool? isCommonError,
  }) => _api.getPhonemes(type: type, isCommonError: isCommonError);

  @override
  Future<IpaPracticeHistoryEnvelopeDto> getPhonemeHistory(
    int id, {
    int page = 0,
    int size = 20,
    int? exampleWordId,
  }) => _api.getPhonemeHistory(
    id,
    page: page,
    size: size,
    exampleWordId: exampleWordId,
  );

  @override
  Future<IpaPracticeHistoryDetailEnvelopeDto> getPracticeHistoryDetail(
    int practiceId,
  ) => _api.getPracticeHistoryDetail(practiceId);

  @override
  Future<PronunciationRuleDetailEnvelopeDto> getRuleDetail(int id) =>
      _api.getRuleDetail(id);

  @override
  Future<PronunciationRulesEnvelopeDto> getRules({String? category}) =>
      _api.getRules(category: category);

  @override
  Future<List<int>> getTtsStream({
    required String text,
    String type = 'WORD',
    String voice = 'MALE',
  }) async {
    final response = await _api.getTtsStream(
      text: text,
      type: type,
      voice: voice,
    );
    return response.data;
  }

  @override
  Future<IpaPracticeResultEnvelopeDto> submitPractice({
    required int exampleWordId,
    required MultipartFile audio,
  }) => _api.submitPractice(exampleWordId: exampleWordId, audio: audio);

  @override
  Future<BooleanMapEnvelopeDto> toggleBookmark(int id) =>
      _api.toggleBookmark(id);
}
