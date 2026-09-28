import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

enum PlacementQuestionType {
  multipleChoice,
  fillBlank,
  readingComprehension,
  listening,
  pronunciation,
  unknown,
}

final class PlacementQuestion {
  const PlacementQuestion({
    required this.sessionId,
    required this.id,
    required this.type,
    required this.rawType,
    required this.cefrLevel,
    required this.skill,
    required this.timeoutSeconds,
    required this.content,
    required this.answers,
    required this.progress,
    required this.previousAnswerCorrect,
    required this.previousCorrectAnswer,
    required this.previousExplanation,
    required this.isCompleted,
    required this.result,
  });

  // A completed result can omit both identities; active questions cannot.
  final int? sessionId;
  final int? id;
  final PlacementQuestionType type;
  final String rawType;
  final String? cefrLevel;
  final String? skill;
  final int? timeoutSeconds;
  final PlacementQuestionContent content;
  final List<PlacementAnswer> answers;
  final PlacementProgress progress;
  final bool? previousAnswerCorrect;
  final String? previousCorrectAnswer;
  final String? previousExplanation;
  final bool isCompleted;
  final PlacementResult? result;
}

final class PlacementQuestionContent {
  const PlacementQuestionContent({
    required this.prompt,
    required this.passage,
    required this.audioUrl,
    required this.word,
    this.wordIndex,
    required this.ipaTranscription,
    required this.instruction,
    required this.audioGuideUrl,
    required this.explanation,
    required this.raw,
  });

  final String prompt;
  final String? passage;
  final String? audioUrl;
  final String? word;
  final int? wordIndex;
  final String? ipaTranscription;
  final String? instruction;
  final String? audioGuideUrl;
  final String? explanation;
  final Map<String, dynamic> raw;
}

final class PlacementAnswer {
  const PlacementAnswer({
    required this.id,
    required this.label,
    required this.value,
  });

  final String id;
  final String label;
  final String value;
}

final class PlacementProgress {
  const PlacementProgress({required this.current, required this.total});

  final int current;
  final int total;
}

final class PlacementAnswerSubmission {
  const PlacementAnswerSubmission({
    required this.submissionId,
    required this.sessionId,
    required this.questionId,
    required this.answer,
    required this.timeSpentMs,
  });

  final int sessionId;
  final int questionId;
  final String submissionId;
  final String answer;
  final int? timeSpentMs;
}

final class PlacementPronunciationSubmission {
  const PlacementPronunciationSubmission({
    required this.submissionId,
    required this.sessionId,
    required this.questionId,
    required this.word,
    required this.wordIndex,
    required this.audio,
  });

  final int sessionId;
  final int questionId;
  final String word;
  final int wordIndex;
  final RecordedAudio audio;
  final String submissionId;
}

PlacementQuestionType placementQuestionTypeFromRaw(String rawType) {
  final normalized = rawType.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
  return switch (normalized) {
    'multiplechoice' => PlacementQuestionType.multipleChoice,
    'fillblank' => PlacementQuestionType.fillBlank,
    'readingcomprehension' => PlacementQuestionType.readingComprehension,
    'listening' => PlacementQuestionType.listening,
    'pronunciation' => PlacementQuestionType.pronunciation,
    _ => PlacementQuestionType.unknown,
  };
}
