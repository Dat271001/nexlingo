import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_minimal_pair.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

abstract interface class PronunciationLearningRepository {
  Future<Result<List<IpaPhoneme>>> getPhonemes({
    IpaPhonemeTypeValue? type,
    bool? isCommonError,
  });

  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id);
  Future<Result<IpaBookmarkState>> toggleBookmark(int phonemeId);
  Future<Result<List<IpaPracticeHistoryItem>>> getPhonemeHistory(int phonemeId);
  Future<Result<IpaPracticeHistoryPage>> getPhonemeHistoryPage(
    int phonemeId, {
    int page = 0,
    int size = 20,
    int? exampleWordId,
    bool forceRefresh = false,
  });
  Future<Result<IpaPracticeHistoryDetail>> getPracticeHistoryDetail(
    int practiceId,
  );
  Future<Result<List<IpaBookmark>>> getBookmarks();
  Future<Result<IpaMasterySummary>> getMastery();
  Future<Result<List<IpaMinimalPair>>> getMinimalPairs();
  Future<Result<IpaPracticeResult>> submitPractice({
    required int exampleWordId,
    required RecordedAudio audio,
  });

  Future<Result<List<PronunciationRule>>> getRules({
    PronunciationRuleCategoryValue? category,
  });

  Future<Result<PronunciationRuleDetail>> getRuleDetail(int id);
  Future<Result<PlayableAudioSource>> prepareAudioSource(
    PronunciationAudioRequest request,
  );

  Future<Result<void>> releaseTemporaryAudio(PlayableAudioSource source);
  void invalidateAfterPracticeSuccess({required int phonemeId});
  void invalidateAfterBookmarkSuccess({required int phonemeId});
}
