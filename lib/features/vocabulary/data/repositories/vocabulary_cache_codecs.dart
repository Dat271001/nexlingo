import 'package:nexlingo/core/cache/cache_storage.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';

/// Versioned, display-only snapshots; corrupt entries are discarded by the cache.
abstract final class VocabularyCacheCodecs {
  static final stats = CacheCodec<VocabularyStats>(
    encode: (v) => [v.totalXp, v.currentStreak, v.longestStreak],
    decode: (v) {
      final a = v as List;
      return VocabularyStats(
        totalXp: _count(a[0]),
        currentStreak: _count(a[1]),
        longestStreak: _count(a[2]),
      );
    },
  );
  static final summary = CacheCodec<VocabularySummary>(
    encode: (v) => [
      v.total,
      v.newCount,
      v.learningCount,
      v.reviewingCount,
      v.masteredCount,
      v.dueTodayCount,
      v.proficientCount,
    ],
    decode: (v) {
      final a = v as List;
      return VocabularySummary(
        total: _count(a[0]),
        newCount: _count(a[1]),
        learningCount: _count(a[2]),
        reviewingCount: _count(a[3]),
        masteredCount: _count(a[4]),
        dueTodayCount: _count(a[5]),
        proficientCount: a.length > 6 ? _count(a[6]) : null,
      );
    },
  );
  static final topic = CacheCodec<VocabularyTopic>(
    encode: (v) => {
      'id': v.id,
      'en': v.nameEn,
      'vi': v.nameVi,
      'icon': v.iconUrl,
      'total': v.vocabularyCount,
      'mastered': v.masteredCount,
    },
    decode: (v) {
      final m = v as Map;
      final id = m['id'] as int;
      if (id <= 0) throw const FormatException('Invalid cached topic.');
      return VocabularyTopic(
        id: id,
        nameEn: m['en'] as String,
        nameVi: m['vi'] as String,
        iconUrl: m['icon'] as String?,
        vocabularyCount: _count(m['total']),
        masteredCount: _count(m['mastered']),
      );
    },
  );
  static final topics = CacheCodec<VocabPage<VocabularyTopic>>(
    encode: (v) => {
      'page': v.page,
      'pages': v.totalPages,
      'total': v.totalElements,
      'items': v.items.map(topic.encode).toList(),
    },
    decode: (v) {
      final m = v as Map;
      final page = _count(m['page'])!,
          pages = _count(m['pages'])!,
          total = _count(m['total'])!;
      if ((pages == 0 && total != 0) || (pages > 0 && page >= pages)) {
        throw const FormatException('Invalid cached page.');
      }
      return VocabPage(
        items: List.unmodifiable((m['items'] as List).map(topic.decode)),
        page: page,
        totalPages: pages,
        totalElements: total,
      );
    },
  );
  static int? _count(Object? value) {
    final count = value as int?;
    if (count != null && count < 0) {
      throw const FormatException('Negative cached count.');
    }
    return count;
  }
}
