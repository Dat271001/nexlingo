import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';

enum ProgressRange {
  week('7d', 7),
  month('30d', 30),
  quarter('90d', 90);

  const ProgressRange(this.apiValue, this.days);
  final String apiValue;
  final int days;
}

final class LearningProgressSummary {
  const LearningProgressSummary({
    this.cefr,
    this.overallMastery,
    this.streak,
    this.studiedToday,
    this.todayMinutes,
    this.comparedWith,
    this.focusSkills = const [],
    this.changes = const [],
    this.nextMilestone,
  });
  final String? cefr;
  final double? overallMastery;
  final int? streak;
  final bool? studiedToday;
  final int? todayMinutes;
  final DateTime? comparedWith;
  final List<LearnerSkillType> focusSkills;
  final List<SkillChange> changes;
  final LearningMilestone? nextMilestone;
}

final class SkillChange {
  const SkillChange(this.skill, this.from, this.to, this.delta);
  final LearnerSkillType skill;
  final double? from, to, delta;
}

final class LearningProgressHistory {
  const LearningProgressHistory({
    required this.range,
    required this.timezone,
    required this.days,
  });
  final ProgressRange range;
  final String timezone;
  final List<LearningProgressDay> days;
}

final class LearningProgressDay {
  const LearningProgressDay({
    required this.date,
    this.studied,
    this.minutes,
    this.activities,
    this.mastery,
  });
  final DateTime date;
  final bool? studied;
  final int? minutes, activities;
  final double? mastery;
}

final class LearningMilestone {
  const LearningMilestone({
    required this.type,
    required this.key,
    this.current,
    this.target,
    this.percent,
    this.achievedAt,
  });
  final String type, key;
  final double? current, target, percent;
  final DateTime? achievedAt;
}

final class LearningMilestones {
  const LearningMilestones({
    this.achieved = const [],
    this.upcoming = const [],
  });
  final List<LearningMilestone> achieved, upcoming;
}

/// Backend business code, independent of HTTP/Dio in presentation.
final class ProgressFailureDetails {
  const ProgressFailureDetails(this.code);
  final int code;
}

abstract interface class LearningProgressRepository {
  Future<Result<LearnerProfile>> profile();
  Future<Result<LearningProgressSummary>> summary();
  Future<Result<LearningProgressHistory>> history(ProgressRange range);
  Future<Result<LearningMilestones>> milestones();
}

/// Account-scoped snapshots for immediate display while reads revalidate.
abstract interface class ProgressSnapshotRepository {
  T? cached<T extends Object>(String section);
}
