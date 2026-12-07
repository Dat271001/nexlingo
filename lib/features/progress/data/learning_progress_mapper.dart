import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import '../domain/learning_progress.dart';

abstract final class LearningProgressMapper {
  static LearningProgressSummary summary(Object? data) {
    final j = _object(data);
    final streak = _optionalObject(j['streak']);
    final changes = _optionalObject(j['changes']);
    return LearningProgressSummary(
      cefr: j['cefr'] as String?,
      overallMastery: _score(j['overallMastery']),
      streak: _count(streak['current']),
      studiedToday: streak['studiedToday'] as bool?,
      todayMinutes: _count(_optionalObject(j['today'])['totalMinutes']),
      comparedWith: _date(changes['comparedWith']),
      focusSkills: List.unmodifiable(_list(j['focusSkills']).map(skill)),
      changes: List.unmodifiable(
        _list(changes['skills']).map((v) {
          final c = _object(v);
          return SkillChange(
            skill(c['skill']),
            _score(c['from']),
            _score(c['to']),
            _number(c['delta']),
          );
        }),
      ),
      nextMilestone: j['nextMilestone'] == null
          ? null
          : milestone(j['nextMilestone']),
    );
  }

  static LearningProgressHistory history(Object? data, ProgressRange range) {
    final j = _object(data);
    if (j['range'] != range.apiValue ||
        j['timezone'] is! String ||
        j['days'] is! List) {
      throw const FormatException('Invalid progress history');
    }
    DateTime? previous;
    final days = _list(j['days']).map((v) {
      final d = _object(v);
      final date = _date(d['date']);
      if (date == null || (previous != null && !date.isAfter(previous!))) {
        throw const FormatException('Invalid progress dates');
      }
      previous = date;
      return LearningProgressDay(
        date: date,
        studied: d['studied'] as bool?,
        minutes: _count(d['totalMinutes']),
        activities: _count(d['activityCount']),
        mastery: _score(d['overallMastery']),
      );
    }).toList();
    return LearningProgressHistory(
      range: range,
      timezone: j['timezone'] as String,
      days: List.unmodifiable(days),
    );
  }

  static LearningMilestones milestones(Object? data) {
    final j = _object(data);
    return LearningMilestones(
      achieved: List.unmodifiable(_list(j['achieved']).map(milestone)),
      upcoming: List.unmodifiable(_list(j['upcoming']).map(milestone)),
    );
  }

  static LearningMilestone milestone(Object? data) {
    final j = _object(data);
    return LearningMilestone(
      type: j['type'] as String? ?? '',
      key: j['key'] as String? ?? '',
      current: _number(j['current']),
      target: _number(j['target']),
      percent: _score(j['progressPercent']),
      achievedAt: _date(j['achievedAt']),
    );
  }

  static LearnerSkillType skill(Object? value) => switch (value) {
    'VOCABULARY' => LearnerSkillType.vocabulary,
    'PRONUNCIATION' => LearnerSkillType.pronunciation,
    'SPEAKING' => LearnerSkillType.speaking,
    'READING' => LearnerSkillType.reading,
    'LISTENING' => LearnerSkillType.listening,
    'GRAMMAR' => LearnerSkillType.grammar,
    'WRITING' => LearnerSkillType.writing,
    'COMMUNICATION' => LearnerSkillType.speaking,
    _ => LearnerSkillType.unknown,
  };
  static Map<String, dynamic> _object(Object? v) => v is Map<String, dynamic>
      ? v
      : throw const FormatException('Expected object');
  static Map<String, dynamic> _optionalObject(Object? v) =>
      v == null ? const {} : _object(v);
  static List<dynamic> _list(Object? v) =>
      v == null ? const [] : v as List<dynamic>;
  static double? _number(Object? v) =>
      v is num && v.isFinite ? v.toDouble() : null;
  static double? _score(Object? v) {
    final n = _number(v);
    return n != null && n >= 0 && n <= 100 ? n : null;
  }

  static int? _count(Object? v) => v is int && v >= 0 ? v : null;
  static DateTime? _date(Object? v) =>
      v is String ? DateTime.tryParse(v) : null;
}
