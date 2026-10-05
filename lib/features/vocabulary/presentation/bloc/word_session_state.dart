import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';

enum VocabularyFlashcardMode { learning, review }

enum WordSessionStatus {
  initial,
  loading,
  ready,
  submitting,
  submitted,
  failure,
  complete,
}

final class WordSessionState {
  const WordSessionState({
    this.status = WordSessionStatus.initial,
    this.words = const [],
    this.index = 0,
    this.revealed = false,
    this.failure,
    this.receipt,
    this.earnedXp = 0,
    this.reviewed = 0,
    this.hasXp = false,
    this.dueCount,
    this.selectedRating,
  });
  final WordSessionStatus status;
  final List<VocabularyWord> words;
  final int index;
  final bool revealed;
  final AppFailure? failure;
  final ReviewReceipt? receipt;
  final int earnedXp;
  final int reviewed;
  final bool hasXp;
  final int? dueCount;
  final ReviewRating? selectedRating;
  VocabularyWord? get current => index < words.length ? words[index] : null;
}
