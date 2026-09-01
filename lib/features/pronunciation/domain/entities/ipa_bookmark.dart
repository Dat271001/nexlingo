import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';

final class IpaBookmarkState {
  const IpaBookmarkState({required this.phonemeId, required this.isBookmarked});

  final int phonemeId;
  final bool isBookmarked;
}

final class IpaBookmark {
  const IpaBookmark({
    required this.phonemeId,
    required this.symbol,
    this.type,
    this.name,
    this.audioMaleUrl,
    this.audioFemaleUrl,
    this.isCommonVietnameseError,
    this.cefrIntroLevel,
    this.pronunciationTip,
    this.bookmarkedAt,
  });

  final int phonemeId;
  final String symbol;
  final IpaPhonemeTypeValue? type;
  final BackendLocalizedText? name;
  final String? audioMaleUrl;
  final String? audioFemaleUrl;
  final bool? isCommonVietnameseError;
  final IpaCefrLevelValue? cefrIntroLevel;
  final BackendLocalizedText? pronunciationTip;
  final DateTime? bookmarkedAt;
}
