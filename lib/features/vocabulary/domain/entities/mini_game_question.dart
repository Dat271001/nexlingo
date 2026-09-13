import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';

sealed class MiniGameQuestion {
  const MiniGameQuestion({required this.target, required this.type});

  final VocabularyWord target;
  final MiniGameType type;
}

final class ListenChooseQuestion extends MiniGameQuestion {
  ListenChooseQuestion({
    required super.target,
    required List<VocabularyWord> options,
    required this.audioUrl,
  }) : options = List.unmodifiable(options),
       super(type: MiniGameType.listenChoose);

  final List<VocabularyWord> options;
  final String audioUrl;
}

final class WordScrambleQuestion extends MiniGameQuestion {
  WordScrambleQuestion({
    required super.target,
    required List<String> tiles,
    required List<String?> layout,
  }) : tiles = List.unmodifiable(tiles),
       layout = List.unmodifiable(layout),
       super(type: MiniGameType.wordScramble);

  final List<String> tiles;

  /// Null slots accept letter tiles; punctuation and whitespace stay fixed.
  final List<String?> layout;

  String compose(List<int> indices) {
    var cursor = 0;
    return layout.map((part) {
      if (part != null) return part;
      if (cursor >= indices.length) return '_';
      final index = indices[cursor++];
      return index >= 0 && index < tiles.length ? tiles[index] : '_';
    }).join();
  }
}

final class FillContextQuestion extends MiniGameQuestion {
  FillContextQuestion({
    required super.target,
    required this.sentence,
    required this.originalSentence,
    required List<VocabularyWord> options,
  }) : options = List.unmodifiable(options),
       super(type: MiniGameType.fillContext);

  final String sentence;
  final String originalSentence;
  final List<VocabularyWord> options;
}

final class MatchingFlashQuestion extends MiniGameQuestion {
  MatchingFlashQuestion({
    required List<VocabularyWord> pairs,
    required List<VocabularyWord> meaningOrder,
  }) : pairs = List.unmodifiable(pairs),
       meaningOrder = List.unmodifiable(meaningOrder),
       super(target: pairs.first, type: MiniGameType.matchingFlash);

  final List<VocabularyWord> pairs;
  final List<VocabularyWord> meaningOrder;
}
