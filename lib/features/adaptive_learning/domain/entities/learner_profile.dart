import 'today_plan.dart';

enum LearnerEvidenceSource { placement, practice, unknown }

enum LearnerTrend { up, down, stable, unknown }

final class LearnerProfile {
  LearnerProfile({
    this.cefr,
    required this.cefrSource,
    this.cefrAssessedAt,
    this.overallMastery,
    this.profileVersion,
    this.totalActivities,
    required List<LearnerSkill> skills,
  }) : skills = List.unmodifiable(skills);
  final String? cefr;
  final LearnerEvidenceSource cefrSource;
  final DateTime? cefrAssessedAt;
  final double? overallMastery;
  final int? profileVersion, totalActivities;
  final List<LearnerSkill> skills;
}

final class LearnerSkill {
  const LearnerSkill({
    required this.skill,
    this.cefrLevel,
    required this.source,
    this.mastery,
    this.recentScore,
    this.confidence,
    required this.trend,
    this.evidenceCount,
    this.lastPracticedAt,
  });
  final LearnerSkillType skill;
  final String? cefrLevel;
  final LearnerEvidenceSource source;
  final double? mastery, recentScore, confidence;
  final LearnerTrend trend;
  final int? evidenceCount;
  final DateTime? lastPracticedAt;
}
