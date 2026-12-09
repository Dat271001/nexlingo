import 'package:nexlingo/features/learning/domain/learning_module_type.dart';

enum ExerciseSkill { reading, listening, grammar }

ExerciseSkill? exerciseSkillFor(LearningModuleType type) => const {
  'READING': ExerciseSkill.reading,
  'LISTENING': ExerciseSkill.listening,
  'GRAMMAR': ExerciseSkill.grammar,
}[type.code];

extension ExerciseSkillValue on ExerciseSkill {
  String get apiValue => name.toUpperCase();
}

enum ExerciseItemType {
  multipleChoice,
  trueFalse,
  fillBlank,
  errorCorrection,
  ordering,
  matching,
}

final class ExerciseOption {
  const ExerciseOption(this.key, this.text);
  final String key, text;
}

final class ExerciseItem {
  const ExerciseItem({
    required this.id,
    required this.position,
    required this.type,
    required this.prompt,
    this.hint,
    this.options = const [],
    this.tokens = const [],
    this.left = const [],
    this.right = const [],
  });
  final int id, position;
  final ExerciseItemType type;
  final String prompt;
  final String? hint;
  final List<ExerciseOption> options, left, right;
  final List<String> tokens;
}

final class ExerciseAnswer {
  ExerciseAnswer({
    this.text = '',
    List<int> order = const [],
    Map<String, String> pairs = const {},
  }) : order = List.unmodifiable(order),
       pairs = Map.unmodifiable(pairs);
  final String text;
  final List<int> order;
  final Map<String, String> pairs;

  String encode(ExerciseItem item) => switch (item.type) {
    ExerciseItemType.ordering => order.map((i) => item.tokens[i]).join(' '),
    ExerciseItemType.matching =>
      item.left
          .where((o) => pairs.containsKey(o.key))
          .map((o) => '${o.key}-${pairs[o.key]}')
          .join(','),
    _ => text,
  };

  bool complete(ExerciseItem item, ExerciseSkill skill) {
    final valid = switch (item.type) {
      ExerciseItemType.multipleChoice => item.options.any((o) => o.key == text),
      ExerciseItemType.trueFalse => {
        'TRUE',
        'FALSE',
        if (skill == ExerciseSkill.reading) 'NOT_GIVEN',
      }.contains(text),
      ExerciseItemType.fillBlank ||
      ExerciseItemType.errorCorrection => text.trim().isNotEmpty,
      ExerciseItemType.ordering =>
        item.tokens.isNotEmpty &&
            order.length == item.tokens.length &&
            order.toSet().length == order.length &&
            order.every((i) => i >= 0 && i < item.tokens.length),
      ExerciseItemType.matching =>
        item.left.isNotEmpty &&
            pairs.length == item.left.length &&
            pairs.values.toSet().length == pairs.length &&
            item.left.every(
              (o) => item.right.any((r) => r.key == pairs[o.key]),
            ),
    };
    return valid && encode(item).length <= 500;
  }
}

final class ExerciseAttempt {
  ExerciseAttempt({
    required this.id,
    required this.exerciseId,
    required this.number,
    required this.startedAt,
    required this.skill,
    required this.title,
    required this.cefr,
    required List<ExerciseItem> items,
    this.passage,
    this.topic,
    this.grammarPoint,
    this.audioUrl,
    this.audioSeconds,
    this.maxListens,
    this.minutes,
  }) : items = List.unmodifiable(items);
  final int id, exerciseId, number;
  final DateTime startedAt;
  final ExerciseSkill skill;
  final String title, cefr;
  final String? passage, topic, grammarPoint, audioUrl;
  final int? audioSeconds, maxListens, minutes;
  final List<ExerciseItem> items;

  bool sameContentAs(ExerciseAttempt other) {
    if (id != other.id ||
        skill != other.skill ||
        passage != other.passage ||
        audioUrl != other.audioUrl ||
        items.length != other.items.length) {
      return false;
    }
    for (var n = 0; n < items.length; n++) {
      final a = items[n], b = other.items[n];
      if (a.id != b.id ||
          a.type != b.type ||
          a.prompt != b.prompt ||
          a.hint != b.hint ||
          a.tokens.length != b.tokens.length) {
        return false;
      }
      for (var i = 0; i < a.tokens.length; i++) {
        if (a.tokens[i] != b.tokens[i]) return false;
      }
      for (final pair in [
        (a.options, b.options),
        (a.left, b.left),
        (a.right, b.right),
      ]) {
        if (pair.$1.length != pair.$2.length) return false;
        for (var i = 0; i < pair.$1.length; i++) {
          if (pair.$1[i].key != pair.$2[i].key ||
              pair.$1[i].text != pair.$2[i].text) {
            return false;
          }
        }
      }
    }
    return true;
  }
}

final class ExerciseSummary {
  const ExerciseSummary({
    required this.id,
    required this.skill,
    required this.title,
    required this.cefr,
    this.minutes,
    this.topic,
    this.grammarPoint,
    this.bestScore,
    this.lastSubmittedAt,
    this.attemptId,
    this.score,
  });
  final int id;
  final ExerciseSkill skill;
  final String title, cefr;
  final int? minutes, bestScore, attemptId, score;
  final String? topic, grammarPoint;
  final DateTime? lastSubmittedAt;
}

final class ExercisePage {
  ExercisePage(this.page, this.totalPages, List<ExerciseSummary> items)
    : items = List.unmodifiable(items);
  final int page, totalPages;
  final List<ExerciseSummary> items;
  bool get hasMore => page + 1 < totalPages;
}

final class GrammarPoint {
  const GrammarPoint(this.id, this.nameVi, this.nameEn);
  final int id;
  final String nameVi, nameEn;
}

final class ExerciseItemResult {
  const ExerciseItemResult(
    this.item,
    this.answer,
    this.expected,
    this.correct,
    this.explanation,
  );
  final ExerciseItem item;
  final String answer, expected;
  final bool correct;
  final String? explanation;
}

final class ExerciseResult {
  ExerciseResult({
    required this.attemptId,
    required this.exerciseId,
    required this.skill,
    required this.title,
    required this.score,
    required this.correctCount,
    required this.totalCount,
    required this.seconds,
    required this.submittedAt,
    required List<ExerciseItemResult> items,
    this.transcript,
    this.passage,
  }) : items = List.unmodifiable(items);
  final int attemptId, exerciseId, score, correctCount, totalCount, seconds;
  final ExerciseSkill skill;
  final String title;
  final DateTime submittedAt;
  final List<ExerciseItemResult> items;
  final String? transcript, passage;
}

final class ExerciseSubmission {
  ExerciseSubmission(
    this.attemptId,
    Map<int, String> answers, {
    this.listenCount,
  }) : answers = Map.unmodifiable(answers);
  final int attemptId;
  final Map<int, String> answers;
  final int? listenCount;
}

final class ExerciseAssignment {
  const ExerciseAssignment(this.courseId, this.assignmentId, {this.createdAt});
  final int courseId, assignmentId;
  final DateTime? createdAt;
}

final class ExerciseFailure {
  const ExerciseFailure(this.code);
  final int code;
  bool get invalidatesAttempt =>
      code == 9208 || code == 9205 || code == 9201 || code == 9202;
}
