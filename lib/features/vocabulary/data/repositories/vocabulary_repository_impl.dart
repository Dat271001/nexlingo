import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/data/data_sources/vocabulary_remote_data_source.dart';
import 'package:nexlingo/features/vocabulary/data/dto/vocabulary_dtos.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_review_failure.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';

final class VocabularyRepositoryImpl implements VocabularyRepository {
  const VocabularyRepositoryImpl({
    required VocabularyRemoteDataSource remoteDataSource,
  }) : _remote = remoteDataSource;
  final VocabularyRemoteDataSource _remote;

  @override
  Future<Result<VocabPage<VocabularyTopic>>> getTopics({
    int page = 0,
    int size = 20,
    String? nameSearch,
  }) => _call(() async {
    _query(page, size);
    return _page(
      _data(
        await _remote.getTopics(page: page, size: size, nameSearch: nameSearch),
      ),
      _topic,
    );
  });
  @override
  Future<Result<VocabularyTopic>> getTopic(int id) => _call(() async {
    _validId(id);
    final topic = _topic(_data(await _remote.getTopic(id)));
    if (topic.id != id) throw const FormatException('Topic identity mismatch.');
    return topic;
  });
  @override
  Future<Result<VocabPage<VocabularyWord>>> getWords({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
  }) => _call(() async {
    _query(page, size);
    if (topicId != null) _validId(topicId);
    return _page(
      _data(
        await _remote.getWords(
          page: page,
          size: size,
          topicId: topicId,
          cefrLevel: cefrLevel?.backendValue,
          wordSearch: wordSearch,
          partOfSpeech: partOfSpeech,
        ),
      ),
      _word,
    );
  });
  @override
  Future<Result<VocabularyWord>> getWord(int id) => _call(() async {
    _validId(id);
    final word = _word(_data(await _remote.getWord(id)));
    if (word.id != id) {
      throw const FormatException('Vocabulary identity mismatch.');
    }
    return word;
  });
  @override
  Future<Result<VocabularySummary>> getSummary() => _call(() async {
    final dto = _data(await _remote.getSummary());
    return VocabularySummary(
      total: _count(dto.total),
      newCount: _count(dto.newCount),
      learningCount: _count(dto.learningCount),
      reviewingCount: _count(dto.reviewingCount),
      masteredCount: _count(dto.masteredCount),
      proficientCount: _count(dto.proficientCount),
      dueTodayCount: _count(dto.dueTodayCount),
    );
  });
  @override
  Future<Result<VocabularyStats>> getStats() => _call(() async {
    final dto = _data(await _remote.getStats());
    return VocabularyStats(
      totalXp: _count(dto.totalXp),
      currentStreak: _count(dto.currentStreak),
      longestStreak: _count(dto.longestStreak),
    );
  });
  @override
  Future<Result<VocabPage<VocabularyProgress>>> getProgress({
    int page = 0,
    int size = 20,
    VocabularyStatus? status,
    bool dueOnly = false,
  }) => _call(() async {
    _query(page, size);
    if (status == VocabularyStatus.unknown) throw _validation;
    return _page(
      _data(
        await _remote.getProgress(
          page: page,
          size: size,
          status: status?.backendValue,
          dueOnly: dueOnly,
        ),
      ),
      (dto) => VocabularyProgress(
        id: _id(dto.id),
        vocabularyId: _id(dto.vocabularyId),
        word: _requiredText(dto.word),
        status: _status(dto.status),
        nextReviewAt: _date(dto.nextReviewAt),
        lastPracticedAt: _date(dto.lastPracticedAt),
        correctCount: _count(dto.correctCount),
        incorrectCount: _count(dto.incorrectCount),
      ),
    );
  });
  @override
  Future<Result<VocabularyDuePage>> getDueReviews({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
  }) => _call(() async {
    _query(page, size);
    if (topicId != null) _validId(topicId);
    final dto = _data(
      await _remote.getDueReviews(
        page: page,
        size: size,
        topicId: topicId,
        cefrLevel: cefrLevel?.backendValue,
      ),
    );
    final mapped = _page(
      VocabularyPageDto(
        currentPage: dto.page,
        pageSize: dto.size,
        totalPages: dto.totalPages,
        totalElements: dto.totalElements,
        content: dto.items,
      ),
      (value) => VocabularyWord(
        id: _id(value.vocabularyId),
        word: _requiredText(value.word),
        topicId: value.topicId,
        topicNameEn: _text(value.topicNameEn),
        partsOfSpeech: value.partsOfSpeech,
        attribution: value.attribution,
        ipaTranscription: _text(value.ipaTranscription),
        cefrLevel: _text(value.cefrLevel),
        definitionVi: _text(value.definitionVi),
        imageUrl: _text(value.imageUrl),
        audioUsUrl: _text(value.audioUsUrl),
        audioUkUrl: _text(value.audioUkUrl),
        progress: VocabularyUserProgress(
          status: _status(value.status),
          nextReviewAt: _date(value.nextReviewAt),
        ),
      ),
    );
    final dueCount = _count(dto.dueCount);
    if (dueCount == null) throw const FormatException('Missing due count.');
    if (dueCount < mapped.items.length ||
        (mapped.page == 0 && dueCount > 0 && mapped.items.isEmpty)) {
      throw const FormatException('Inconsistent due queue.');
    }
    return VocabularyDuePage(
      items: mapped.items,
      dueCount: dueCount,
      page: mapped.page,
      totalPages: mapped.totalPages,
      totalElements: mapped.totalElements,
    );
  });
  @override
  Future<Result<ReviewReceipt>> submitReview({
    required int vocabularyId,
    required ReviewRating rating,
    required String attemptId,
    required int durationSeconds,
  }) => _call(() async {
    _attempt(vocabularyId, attemptId, durationSeconds);
    final VocabularyReviewReceiptDto dto;
    try {
      dto = _data(
        await _remote.submitReview(
          VocabularyReviewRequestDto(
            vocabularyId: vocabularyId,
            rating: rating.backendValue,
            attemptId: attemptId,
            durationSeconds: durationSeconds,
          ),
        ),
      );
    } on DioException catch (error) {
      if (error.response?.data case {
        'code': 8005,
      } when error.response?.statusCode == 404) {
        throw const AppFailure(
          code: AppErrorCode.validation,
          message: 'Vocabulary learning progress was not found.',
          cause: VocabularyReviewFailure.progressMissing,
        );
      }
      rethrow;
    }
    if (_id(dto.vocabularyId) != vocabularyId) {
      throw const FormatException('Review identity mismatch.');
    }
    return ReviewReceipt(
      vocabularyId: vocabularyId,
      previousStatus: dto.previousStatus == null
          ? null
          : _status(dto.previousStatus),
      newStatus: dto.newStatus == null ? null : _status(dto.newStatus),
      nextReviewAt: _date(dto.nextReviewAt),
      intervalDays: _count(dto.intervalDays),
      xpEarned: _count(dto.xpEarned),
      totalXp: _count(dto.totalXp),
      currentStreak: _count(dto.currentStreak),
    );
  });
  @override
  Future<Result<MiniGameReceipt>> submitGame({
    required int vocabularyId,
    required MiniGameType gameType,
    required bool isCorrect,
    required String attemptId,
    required int durationSeconds,
  }) => _call(() async {
    _attempt(vocabularyId, attemptId, durationSeconds);
    final dto = _data(
      await _remote.submitGame(
        VocabularyMiniGameRequestDto(
          vocabularyId: vocabularyId,
          gameType: gameType.backendValue,
          isCorrect: isCorrect,
          attemptId: attemptId,
          durationSeconds: durationSeconds,
        ),
      ),
    );
    return MiniGameReceipt(
      xpEarned: _count(dto.xpEarned),
      totalXp: _count(dto.totalXp),
      currentStreak: _count(dto.currentStreak),
      newVocabularyStatus: dto.newVocabularyStatus == null
          ? null
          : _status(dto.newVocabularyStatus),
      levelUp: dto.levelUp,
      resultId: dto.resultId,
    );
  });
  @override
  Future<Result<VocabPage<MiniGameHistoryItem>>> getGameHistory({
    int page = 0,
    int size = 20,
  }) => _call(() async {
    _query(page, size);
    return _page(
      _data(await _remote.getGameHistory(page: page, size: size)),
      (dto) => MiniGameHistoryItem(
        id: _id(dto.id),
        gameType: MiniGameType.values
            .where((type) => type.backendValue == dto.gameType)
            .firstOrNull,
        topicId: dto.topicId,
        topicName: _text(dto.topicName),
        score: dto.score,
        xpEarned: _count(dto.xpEarned),
        durationSeconds: _count(dto.durationSeconds),
        playedAt: _date(dto.playedAt),
      ),
    );
  });

  static Future<Result<T>> _call<T>(Future<T> Function() action) async {
    try {
      return Result.success(await action());
    } on AppFailure catch (failure) {
      return Result.failure(failure);
    } on CheckedFromJsonException catch (error) {
      return Result.failure(
        AppFailure(
          code: AppErrorCode.parsing,
          message: 'Invalid vocabulary response.',
          cause: error,
        ),
      );
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  static T _data<T>(VocabularyEnvelopeDto<T> envelope) {
    if (envelope.success == false) {
      throw AppFailure(
        code: AppErrorCode.server,
        message: 'Vocabulary request failed.',
        cause: envelope.message,
      );
    }
    if (envelope.success != true || envelope.data == null) {
      throw const FormatException('Missing vocabulary response data.');
    }
    return envelope.data!;
  }

  static VocabPage<T> _page<D, T>(VocabularyPageDto<D> dto, T Function(D) map) {
    final page = _count(dto.currentPage),
        pages = _count(dto.totalPages),
        total = _count(dto.totalElements);
    if (page == null ||
        pages == null ||
        total == null ||
        dto.pageSize == null ||
        dto.pageSize! <= 0 ||
        dto.content == null ||
        (pages == 0 && total != 0) ||
        (pages > 0 && page >= pages)) {
      throw const FormatException('Invalid vocabulary pagination.');
    }
    return VocabPage(
      items: List.unmodifiable(dto.content!.map(map)),
      page: page,
      totalPages: pages,
      totalElements: total,
    );
  }

  static VocabularyTopic _topic(VocabularyTopicDto dto) => VocabularyTopic(
    id: _id(dto.id),
    nameEn: _text(dto.nameEn) ?? _requiredText(dto.nameVi),
    nameVi: _text(dto.nameVi) ?? _requiredText(dto.nameEn),
    iconUrl: _text(dto.iconUrl),
    vocabularyCount: _count(dto.vocabularyCount),
    masteredCount: _count(dto.masteredCount),
  );
  static VocabularyWord _word(VocabularyWordDto dto) => VocabularyWord(
    id: _id(dto.id),
    word: _requiredText(dto.word),
    topicId: dto.topic?.id,
    topicNameEn: _text(dto.topic?.nameEn),
    topicNameVi: _text(dto.topic?.nameVi),
    partsOfSpeech: dto.partsOfSpeech,
    attribution: dto.attribution,
    ipaTranscription: _text(dto.ipaTranscription),
    cefrLevel: _text(dto.cefrLevel),
    definitionVi: _text(dto.definitionVi),
    imageUrl: _text(dto.imageUrl),
    audioUsUrl: _text(dto.audioUsUrl),
    audioUkUrl: _text(dto.audioUkUrl),
    nuanceNote: _text(dto.nuanceNote),
    progress: dto.userProgress == null
        ? null
        : VocabularyUserProgress(
            status: _status(dto.userProgress!.status),
            lastReviewedAt: _date(dto.userProgress!.lastReviewedAt),
            nextReviewAt: _date(dto.userProgress!.nextReviewAt),
          ),
    exampleSentences: List.unmodifiable(
      (dto.exampleSentences ?? [])
          .where((e) => _text(e.sentence) != null)
          .map(
            (e) => VocabularyExample(
              sentence: e.sentence!.trim(),
              translationVi: _text(e.translationVi),
            ),
          ),
    ),
    collocations: List.unmodifiable(
      (dto.collocations ?? [])
          .where((e) => _text(e.phrase) != null)
          .map(
            (e) => VocabularyCollocation(
              phrase: e.phrase!.trim(),
              meaningVi: _text(e.meaningVi),
            ),
          ),
    ),
    dialogue: List.unmodifiable(
      (dto.dialogue ?? [])
          .where((e) => _text(e.text) != null)
          .map(
            (e) => VocabularyDialogueLine(
              speaker: _text(e.speaker),
              text: e.text!.trim(),
              translationVi: _text(e.translationVi),
            ),
          ),
    ),
  );
  static VocabularyStatus _status(String? value) =>
      VocabularyStatus.values
          .where(
            (status) =>
                status.backendValue != null && status.backendValue == value,
          )
          .firstOrNull ??
      VocabularyStatus.unknown;
  static String? _text(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();
  static String _requiredText(String? value) =>
      _text(value) ??
      (throw const FormatException('Missing vocabulary label.'));
  static int _id(int? value) => value == null || value <= 0
      ? throw const FormatException('Invalid vocabulary identity.')
      : value;
  static int? _count(int? value) {
    if (value != null && value < 0) {
      throw const FormatException('Negative vocabulary count.');
    }
    return value;
  }

  static DateTime? _date(String? value) =>
      _text(value) == null ? null : DateTime.tryParse(value!);
  static void _validId(int value) {
    if (value <= 0) throw _validation;
  }

  static void _query(int page, int size) {
    if (page < 0 || size <= 0) throw _validation;
  }

  static void _attempt(int id, String attemptId, int seconds) {
    _validId(id);
    if (seconds < 0 ||
        !RegExp(
          r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
        ).hasMatch(attemptId)) {
      throw _validation;
    }
  }

  static const _validation = AppFailure(
    code: AppErrorCode.validation,
    message: 'Invalid vocabulary request.',
  );
}
