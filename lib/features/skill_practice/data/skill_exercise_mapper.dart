import '../domain/skill_exercise.dart';
import '../domain/skill_exercise_repository.dart';

abstract final class SkillExerciseMapper {
  static Map<String, dynamic> object(Object? value) =>
      value is Map<String, dynamic>
      ? value
      : throw const FormatException('Expected exercise object');
  static List<dynamic> list(Object? value) => value is List<dynamic>
      ? value
      : throw const FormatException('Expected exercise list');
  static int integer(Object? value, {int min = 0, int? max}) {
    if (value is! int || value < min || (max != null && value > max)) {
      throw const FormatException('Invalid exercise number');
    }
    return value;
  }

  static String text(Object? value) =>
      value is String && value.trim().isNotEmpty
      ? value
      : throw const FormatException('Missing exercise text');
  static ExerciseSkill skill(Object? value) => switch (value) {
    'READING' => ExerciseSkill.reading,
    'LISTENING' => ExerciseSkill.listening,
    'GRAMMAR' => ExerciseSkill.grammar,
    _ => throw const FormatException('Unsupported skill'),
  };
  static const types = {
    'MULTIPLE_CHOICE': ExerciseItemType.multipleChoice,
    'TRUE_FALSE_NG': ExerciseItemType.trueFalse,
    'FILL_BLANK': ExerciseItemType.fillBlank,
    'ERROR_CORRECTION': ExerciseItemType.errorCorrection,
    'ORDERING': ExerciseItemType.ordering,
    'MATCHING': ExerciseItemType.matching,
  };
  static List<ExerciseOption> options(Object? value) {
    if (value == null) return const [];
    final result = list(value).map((v) {
      final j = object(v);
      return ExerciseOption(text(j['key']), text(j['text']));
    }).toList();
    if (result.map((o) => o.key).toSet().length != result.length) {
      throw const FormatException('Duplicate option keys');
    }
    return List.unmodifiable(result);
  }

  static ExerciseItem item(Object? value) {
    final j = object(value), p = object(object(value)['prompt']);
    final type = types[j['itemType']];
    if (type == null) throw const FormatException('Unsupported question type');
    final item = ExerciseItem(
      id: integer(j['id'], min: 1),
      position: integer(j['position'], min: 1),
      type: type,
      prompt:
          (p['question'] ?? p['statement'] ?? p['sentence'] ?? '') as String,
      hint: p['hint'] as String?,
      options: options(j['options']),
      tokens: p['tokens'] == null
          ? const []
          : List.unmodifiable(list(p['tokens']).map(text)),
      left: options(p['left']),
      right: options(p['right']),
    );
    if ((type == ExerciseItemType.ordering && item.tokens.isEmpty) ||
        (type == ExerciseItemType.multipleChoice && item.options.isEmpty) ||
        (type == ExerciseItemType.matching &&
            (item.left.isEmpty || item.right.length < item.left.length))) {
      throw const FormatException('Incomplete question content');
    }
    return item;
  }

  static ExerciseAttempt attempt(Object? value) {
    final j = object(value);
    final items = list(j['items']).map(item).toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    if (items.isEmpty ||
        items.length > 8 ||
        items.map((i) => i.id).toSet().length != items.length) {
      throw const FormatException('Invalid exercise items');
    }
    return ExerciseAttempt(
      id: integer(j['attemptId'], min: 1),
      exerciseId: integer(j['exerciseId'], min: 1),
      number: integer(j['attemptNo'], min: 1),
      startedAt: DateTime.parse(text(j['startedAt'])),
      skill: skill(j['skill']),
      title: text(j['title']),
      cefr: text(j['cefrLevel']),
      items: items,
      passage: j['passage'] as String?,
      topic: j['topicName'] as String?,
      grammarPoint: j['grammarPointName'] as String?,
      audioUrl: j['audioUrl'] as String?,
      audioSeconds: j['audioDurationSeconds'] as int?,
      maxListens: j['maxListens'] as int?,
      minutes: j['estimatedMinutes'] as int?,
    );
  }

  static ExercisePage page(Object? value, {bool history = false}) {
    final j = object(value);
    return ExercisePage(
      integer(j['currentPage']),
      integer(j['totalPages']),
      list(j['content']).map((v) {
        final s = object(v);
        return ExerciseSummary(
          id: integer(s[history ? 'exerciseId' : 'id'], min: 1),
          skill: skill(s['skill']),
          title: text(s['title']),
          cefr: text(s['cefrLevel']),
          minutes: s['estimatedMinutes'] as int?,
          topic: s['topicName'] as String?,
          grammarPoint: s['grammarPointName'] as String?,
          bestScore: s['bestScore'] as int?,
          attemptId: history ? integer(s['attemptId'], min: 1) : null,
          score: history ? integer(s['score'], max: 100) : null,
          lastSubmittedAt: DateTime.tryParse(
            (s[history ? 'submittedAt' : 'lastSubmittedAt'] as String?) ?? '',
          ),
        );
      }).toList(),
    );
  }

  static ExerciseResult result(Object? value) {
    final j = object(value);
    final items = list(j['items']).map((v) {
      final r = object(v);
      return ExerciseItemResult(
        item(r),
        (r['answer'] as String?) ?? '',
        text(r['expectedAnswer']),
        r['correct'] as bool,
        r['explanationVi'] as String?,
      );
    }).toList()..sort((a, b) => a.item.position.compareTo(b.item.position));
    final total = integer(j['totalCount'], min: 1, max: 8);
    if (items.length != total ||
        items.map((i) => i.item.id).toSet().length != total) {
      throw const FormatException('Incomplete exercise result');
    }
    return ExerciseResult(
      attemptId: integer(j['attemptId'], min: 1),
      exerciseId: integer(j['exerciseId'], min: 1),
      skill: skill(j['skill']),
      title: text(j['title']),
      score: integer(j['score'], max: 100),
      correctCount: integer(j['correctCount'], max: total),
      totalCount: total,
      seconds: integer(j['durationSeconds']),
      submittedAt: DateTime.parse(text(j['submittedAt'])),
      items: items,
      transcript: j['transcript'] as String?,
      passage: j['passage'] as String?,
    );
  }

  static Map<String, dynamic> submission(ExerciseSubmission s) => {
    'answers': [
      for (final a in s.answers.entries) {'itemId': a.key, 'answer': a.value},
    ],
    if (s.listenCount != null) 'listenCount': s.listenCount,
  };

  // Allowlist the open content: grading fields are never retained in a draft.
  static Map<String, dynamic> attemptJson(ExerciseAttempt a) => {
    'attemptId': a.id,
    'exerciseId': a.exerciseId,
    'attemptNo': a.number,
    'startedAt': a.startedAt.toIso8601String(),
    'skill': a.skill.apiValue,
    'title': a.title,
    'cefrLevel': a.cefr,
    'passage': a.passage,
    'topicName': a.topic,
    'grammarPointName': a.grammarPoint,
    'audioUrl': a.audioUrl,
    'audioDurationSeconds': a.audioSeconds,
    'maxListens': a.maxListens,
    'estimatedMinutes': a.minutes,
    'items': [
      for (final i in a.items)
        {
          'id': i.id,
          'position': i.position,
          'itemType': types.entries.firstWhere((e) => e.value == i.type).key,
          'prompt': {
            'question': i.prompt,
            'hint': i.hint,
            'tokens': i.tokens,
            'left': optionJson(i.left),
            'right': optionJson(i.right),
          },
          'options': optionJson(i.options),
        },
    ],
  };
  static List<Map<String, String>> optionJson(List<ExerciseOption> options) => [
    for (final o in options) {'key': o.key, 'text': o.text},
  ];
  static Map<String, dynamic> draftJson(ExerciseDraft d) => {
    'attempt': attemptJson(d.attempt),
    'listenCount': d.listenCount,
    'answers': {
      for (final e in d.answers.entries)
        '${e.key}': {
          'text': e.value.text,
          'order': e.value.order,
          'pairs': e.value.pairs,
        },
    },
    if (d.frozen != null) 'frozen': submission(d.frozen!),
    'submitted': d.submitted,
    if (d.assignment case final a?)
      'assignment': {
        'courseId': a.courseId,
        'assignmentId': a.assignmentId,
        'createdAt': a.createdAt?.toIso8601String(),
      },
  };
  static ExerciseDraft draft(Object? value) {
    final j = object(value), a = attempt(j['attempt']);
    final frozen = j['frozen'] == null ? null : object(j['frozen']);
    final assignment = j['assignment'] == null ? null : object(j['assignment']);
    return ExerciseDraft(
      attempt: a,
      answers: object(j['answers']).map((k, v) {
        final answer = object(v);
        final id = int.parse(k);
        final question = a.items.where((i) => i.id == id).firstOrNull;
        final order = list(answer['order']).cast<int>();
        final pairs = object(answer['pairs']).cast<String, String>();
        if (question == null ||
            order.any((i) => i < 0 || i >= question.tokens.length) ||
            order.toSet().length != order.length ||
            pairs.entries.any(
              (p) =>
                  !question.left.any((o) => o.key == p.key) ||
                  !question.right.any((o) => o.key == p.value),
            )) {
          throw const FormatException('Invalid saved answer');
        }
        return MapEntry(
          id,
          ExerciseAnswer(
            text: answer['text'] as String,
            order: order,
            pairs: pairs,
          ),
        );
      }),
      listenCount: integer(j['listenCount'], max: 100),
      submitted: j['submitted'] == true,
      frozen: frozen == null
          ? null
          : ExerciseSubmission(a.id, {
              for (final v in list(frozen['answers']))
                integer(object(v)['itemId'], min: 1):
                    object(v)['answer'] as String,
            }, listenCount: frozen['listenCount'] as int?),
      assignment: assignment == null
          ? null
          : ExerciseAssignment(
              integer(assignment['courseId'], min: 1),
              integer(assignment['assignmentId'], min: 1),
              createdAt: DateTime.tryParse(
                (assignment['createdAt'] as String?) ?? '',
              ),
            ),
    );
  }
}
