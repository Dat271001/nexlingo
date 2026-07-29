import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';

final class DialogueQuery {
  const DialogueQuery({
    this.page = 1,
    this.pageSize = 20,
    this.difficulty,
    this.topic,
    this.search,
  });

  final int page;
  final int pageSize;
  final String? difficulty;
  final String? topic;
  final String? search;
}

abstract interface class PronunciationDialogueRepository {
  Future<Result<PronunciationDialoguePage>> getDialogues(DialogueQuery query);

  Future<Result<PronunciationDialogueDetail>> getDialogueDetail(
    String dialogueId,
  );
}
