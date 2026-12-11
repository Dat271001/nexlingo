import 'dart:convert';

enum CacheResource {
  profile,
  stats,
  summary,
  topics,
  topic,
  words,
  word,
  progress,
  gameHistory,
  learningProgress,
}

final class CacheKey {
  CacheKey(this.resource, [List<Object?> arguments = const []])
    : arguments = List.unmodifiable(arguments);
  final CacheResource resource;
  final List<Object?> arguments;
  String get value => jsonEncode([resource.name, ...arguments]);
}

abstract final class CacheKeys {
  static final profile = CacheKey(CacheResource.profile);
  static final stats = CacheKey(CacheResource.stats);
  static final summary = CacheKey(CacheResource.summary);
  static CacheKey topics(int page, int size, String? search) =>
      CacheKey(CacheResource.topics, [page, size, search]);
  static CacheKey topic(int id) => CacheKey(CacheResource.topic, [id]);
  static CacheKey words(
    int page,
    int size,
    int? topic,
    String? level,
    String? search, {
    String? partOfSpeech,
  }) => CacheKey(CacheResource.words, [
    page,
    size,
    topic,
    level,
    search,
    ?partOfSpeech,
  ]);
  static CacheKey word(int id) => CacheKey(CacheResource.word, [id]);
  static CacheKey progress(int page, int size, String? status, bool due) =>
      CacheKey(CacheResource.progress, [page, size, status, due]);
  static CacheKey gameHistory(int page, int size) =>
      CacheKey(CacheResource.gameHistory, [page, size]);
}
