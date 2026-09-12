import 'dart:math';

import 'package:nexlingo/features/vocabulary/domain/entities/mini_game_question.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';

class MiniGameGenerator {
  MiniGameGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<MiniGameQuestion> generate({
    required MiniGameType type,
    required List<VocabularyWord> pool,
    int count = 5,
  }) {
    if (count <= 0) return const [];
    final ids = <int>{};
    final labels = <String>{};
    final words = pool.where((word) {
      final label = word.word.trim().toLowerCase();
      if (word.id <= 0 ||
          label.isEmpty ||
          ids.contains(word.id) ||
          labels.contains(label)) {
        return false;
      }
      ids.add(word.id);
      labels.add(label);
      return true;
    }).toList();
    if (type == MiniGameType.matchingFlash) return _matching(words, count);
    final targets = words.toList()..shuffle(_random);
    final questions = <MiniGameQuestion>[];
    for (final target in targets) {
      final question = switch (type) {
        MiniGameType.listenChoose => _listen(target, words),
        MiniGameType.wordScramble => _scramble(target),
        MiniGameType.fillContext => _fill(target, words),
        MiniGameType.matchingFlash => null,
      };
      if (question != null) questions.add(question);
      if (questions.length >= count) break;
    }
    return List.unmodifiable(questions);
  }

  List<VocabularyWord> _options(
    VocabularyWord target,
    List<VocabularyWord> words,
  ) {
    final distractors = words.where((word) => word.id != target.id).toList()
      ..shuffle(_random);
    int priority(VocabularyWord word) =>
        (target.topicId != null && word.topicId == target.topicId ? 2 : 0) +
        (target.cefrLevel != null && word.cefrLevel == target.cefrLevel
            ? 1
            : 0);
    distractors.sort((a, b) => priority(b).compareTo(priority(a)));
    return [target, ...distractors.take(3)]..shuffle(_random);
  }

  ListenChooseQuestion? _listen(
    VocabularyWord target,
    List<VocabularyWord> words,
  ) {
    if (words.length < 4) return null;
    final audio = [target.audioUsUrl, target.audioUkUrl]
        .whereType<String>()
        .where((value) {
          final uri = Uri.tryParse(value.trim());
          return uri != null &&
              (uri.scheme == 'https' || uri.scheme == 'http') &&
              uri.host.isNotEmpty;
        })
        .firstOrNull;
    if (audio == null) return null;
    return ListenChooseQuestion(
      target: target,
      options: _options(target, words),
      audioUrl: audio.trim(),
    );
  }

  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _wordCharacter = RegExp(r'[\p{L}\p{N}\p{M}_]', unicode: true);

  WordScrambleQuestion? _scramble(VocabularyWord target) {
    final image = Uri.tryParse(target.imageUrl ?? '');
    final hasImage =
        image != null &&
        image.hasAuthority &&
        (image.scheme == 'https' || image.scheme == 'http');
    if ((target.definitionVi?.trim().isEmpty ?? true) && !hasImage) return null;
    final characters = target.word.runes.map(String.fromCharCode).toList();
    final letters = characters.where(_letter.hasMatch).toList();
    if (letters.toSet().length < 2) return null;
    final tiles = letters.toList()..shuffle(_random);
    if (tiles.join() == letters.join()) {
      final other = tiles.indexWhere((tile) => tile != tiles.first);
      final first = tiles.first;
      tiles[0] = tiles[other];
      tiles[other] = first;
    }
    return WordScrambleQuestion(
      target: target,
      tiles: tiles,
      layout: characters
          .map((character) => _letter.hasMatch(character) ? null : character)
          .toList(),
    );
  }

  FillContextQuestion? _fill(
    VocabularyWord target,
    List<VocabularyWord> words,
  ) {
    if (words.length < 4) return null;
    final expression = RegExp(
      RegExp.escape(target.word.trim()),
      caseSensitive: false,
      unicode: true,
    );
    for (final example in target.exampleSentences) {
      var replaced = false;
      final sentence = example.sentence.replaceAllMapped(expression, (match) {
        final before = example.sentence
            .substring(0, match.start)
            .runes
            .lastOrNull;
        final after = example.sentence.substring(match.end).runes.firstOrNull;
        if ((before != null &&
                _wordCharacter.hasMatch(String.fromCharCode(before))) ||
            (after != null &&
                _wordCharacter.hasMatch(String.fromCharCode(after)))) {
          return match.group(0)!;
        }
        replaced = true;
        return '____';
      });
      if (replaced) {
        return FillContextQuestion(
          target: target,
          sentence: sentence,
          originalSentence: example.sentence,
          options: _options(target, words),
        );
      }
    }
    return null;
  }

  List<MiniGameQuestion> _matching(List<VocabularyWord> words, int count) {
    final meanings = <String>{};
    final eligible = words.where((word) {
      final meaning = word.definitionVi?.trim().toLowerCase();
      return meaning != null && meaning.isNotEmpty && meanings.add(meaning);
    }).toList()..shuffle(_random);
    final questions = <MiniGameQuestion>[];
    var offset = 0;
    while (eligible.length - offset >= 3 && questions.length < count) {
      final remaining = eligible.length - offset;
      final size = remaining == 3 || remaining == 6 ? 3 : 4;
      final pairs = eligible.sublist(offset, offset + size);
      questions.add(
        MatchingFlashQuestion(
          pairs: pairs,
          meaningOrder: pairs.toList()..shuffle(_random),
        ),
      );
      offset += size;
    }
    return List.unmodifiable(questions);
  }
}
