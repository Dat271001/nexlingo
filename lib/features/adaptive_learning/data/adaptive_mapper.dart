import '../domain/entities/learner_profile.dart';
import '../domain/entities/today_plan.dart';
import 'dto/adaptive_dtos.dart';

TodayPlan mapTodayPlan(TodayPlanDto dto) {
  final date = DateTime.tryParse(dto.date ?? '');
  if (date == null ||
      dto.date !=
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}' ||
      _text(dto.timezone) == null ||
      dto.isCompleted == null ||
      dto.activities == null) {
    throw const FormatException('Invalid Today Plan envelope.');
  }
  final ids = <String>{};
  final activities = dto.activities!.map((item) {
    final id = _text(item.recommendationId);
    if (id == null || !ids.add(id)) {
      throw const FormatException('Invalid recommendation identity.');
    }
    final type = _type(item.type);
    final reason = _object(item.reasonParams);
    return TodayPlanActivity(
      recommendationId: id,
      type: type,
      status: _status(item.status),
      skill: _skill(item.skill),
      reasonCode: _reason(item.reasonCode),
      navigation: mapPlanDestination(type, item.navigation, item.target),
      target: _target(item.target),
      isCompleted: item.isCompleted == true,
      title: _text(item.title),
      estimatedMinutes: item.estimatedMinutes,
      reasonParams: PlanReasonParams(
        phonemeId: _id(reason['phonemeId']),
        avgScore: reason['avgScore'] is num
            ? (reason['avgScore'] as num).toDouble()
            : null,
      ),
      priority: item.priority == null
          ? null
          : switch (item.priority) {
              'P0' => PlanPriority.p0,
              'P1' => PlanPriority.p1,
              _ => PlanPriority.unknown,
            },
      completedUnits: item.completedUnits,
      totalUnits: item.totalUnits,
      progressPercent: item.progressPercent,
      completedAt: _date(item.completedAt),
    );
  }).toList();
  return TodayPlan(
    date: date,
    timezone: dto.timezone!,
    isCompleted: dto.isCompleted!,
    activities: activities,
    revision: dto.revision,
    generatedAt: _date(dto.generatedAt),
    expiresAt: _date(dto.expiresAt),
    profileVersion: dto.profileVersion,
    rulesVersion: dto.rulesVersion,
    budgetMinutes: dto.budgetMinutes,
    estimatedMinutes: dto.estimatedMinutes,
    completedMinutes: dto.completedMinutes,
    progressPercent: dto.progressPercent,
    nextRecommendationId: dto.nextRecommendationId,
    emptyReason: dto.emptyReason,
  );
}

TodayPlanDestination mapPlanDestination(
  PlanActivityType type,
  Object? navigation,
  Object? target,
) {
  final nav = _object(navigation);
  final t = _object(target);
  // The route and IDs must be explicit. Conflicting target/navigation cannot open another activity.
  bool matches(List<String> keys) =>
      keys.every((key) => !t.containsKey(key) || t[key] == nav[key]);
  return switch ((type, nav['route'])) {
    (PlanActivityType.vocabularyReview, 'VOCABULARY_REVIEW')
        when _text(nav['mode']) != null && matches(['mode']) =>
      VocabularyReviewDestination(_text(nav['mode'])!),
    (PlanActivityType.roadmapModule, 'ROADMAP_MODULE')
        when _id(nav['roadmapVersion']) != null &&
            _text(nav['moduleKey']) != null &&
            matches(['roadmapVersion', 'moduleKey']) =>
      RoadmapModuleDestination(
        _id(nav['roadmapVersion'])!,
        _text(nav['moduleKey'])!,
      ),
    (PlanActivityType.pronunciation, 'IPA_PHONEME')
        when _id(nav['phonemeId']) != null && matches(['phonemeId']) =>
      IpaPhonemeDestination(_id(nav['phonemeId'])!),
    (PlanActivityType.speaking, 'SPEAKING_SESSION')
        when _id(nav['scenarioId']) != null && matches(['scenarioId']) =>
      SpeakingSessionDestination(_id(nav['scenarioId'])!),
    (PlanActivityType.assignment, 'ASSIGNMENT')
        when _id(nav['courseId']) != null &&
            _id(nav['assignmentId']) != null &&
            matches(['courseId', 'assignmentId']) =>
      AssignmentDestination(_id(nav['courseId'])!, _id(nav['assignmentId'])!),
    (PlanActivityType.vocabularyTopic, 'VOCABULARY_TOPIC')
        when _id(nav['topicId']) != null && matches(['topicId']) =>
      VocabularyTopicDestination(_id(nav['topicId'])!),
    _ => const UnsupportedDestination(),
  };
}

LearnerProfile mapLearnerProfile(LearnerProfileDto dto) => LearnerProfile(
  cefr: dto.cefr,
  cefrSource: _source(dto.cefrSource),
  cefrAssessedAt: _date(dto.cefrAssessedAt),
  overallMastery: dto.overallMastery,
  profileVersion: dto.profileVersion,
  totalActivities: dto.totalActivities,
  skills: (dto.skills ?? [])
      .map(
        (s) => LearnerSkill(
          skill: _skill(s.skill),
          cefrLevel: s.cefrLevel,
          source: _source(s.source),
          mastery: s.mastery,
          recentScore: s.recentScore,
          confidence: s.confidence,
          trend: switch (s.trend) {
            'UP' => LearnerTrend.up,
            'DOWN' => LearnerTrend.down,
            'STABLE' => LearnerTrend.stable,
            _ => LearnerTrend.unknown,
          },
          evidenceCount: s.evidenceCount,
          lastPracticedAt: _date(s.lastPracticedAt),
        ),
      )
      .toList(),
);

Map<String, dynamic> _object(Object? value) =>
    value is Map<String, dynamic> ? value : const {};
String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;
int? _id(Object? value) => value is int && value > 0 ? value : null;
DateTime? _date(String? value) =>
    value == null ? null : DateTime.tryParse(value);
TodayPlanTarget _target(Object? value) {
  final t = _object(value);
  return TodayPlanTarget(
    mode: _text(t['mode']),
    roadmapVersion: _id(t['roadmapVersion']),
    moduleKey: _text(t['moduleKey']),
    phonemeId: _id(t['phonemeId']),
    scenarioId: _id(t['scenarioId']),
    courseId: _id(t['courseId']),
    assignmentId: _id(t['assignmentId']),
    topicId: _id(t['topicId']),
  );
}

PlanActivityType _type(String? s) => switch (s) {
  'VOCABULARY_REVIEW' => PlanActivityType.vocabularyReview,
  'ROADMAP_MODULE' => PlanActivityType.roadmapModule,
  'PRONUNCIATION' => PlanActivityType.pronunciation,
  'SPEAKING' => PlanActivityType.speaking,
  'ASSIGNMENT' => PlanActivityType.assignment,
  'VOCABULARY_TOPIC' => PlanActivityType.vocabularyTopic,
  _ => PlanActivityType.unknown,
};
PlanActivityStatus _status(String? s) => switch (s) {
  'TODO' => PlanActivityStatus.todo,
  'IN_PROGRESS' => PlanActivityStatus.inProgress,
  'COMPLETED' => PlanActivityStatus.completed,
  'REMOVED' => PlanActivityStatus.removed,
  _ => PlanActivityStatus.unknown,
};
LearnerSkillType _skill(String? s) => switch (s) {
  'VOCABULARY' => LearnerSkillType.vocabulary,
  'SPEAKING' => LearnerSkillType.speaking,
  'PRONUNCIATION' => LearnerSkillType.pronunciation,
  'READING' => LearnerSkillType.reading,
  'LISTENING' => LearnerSkillType.listening,
  'GRAMMAR' => LearnerSkillType.grammar,
  _ => LearnerSkillType.unknown,
};
LearnerEvidenceSource _source(String? s) => switch (s) {
  'PLACEMENT' => LearnerEvidenceSource.placement,
  'PRACTICE' => LearnerEvidenceSource.practice,
  _ => LearnerEvidenceSource.unknown,
};
PlanReason _reason(String? s) => switch (s) {
  'SRS_DUE' => PlanReason.srsDue,
  'ROADMAP_NEXT' => PlanReason.roadmapNext,
  'WEAK_PHONEME' => PlanReason.weakPhoneme,
  'WEAK_SKILL' => PlanReason.weakSkill,
  'GOAL_FOCUS' => PlanReason.goalFocus,
  'ASSIGNMENT_OVERDUE' => PlanReason.assignmentOverdue,
  'ASSIGNMENT_DUE' => PlanReason.assignmentDue,
  'CLASS_SYLLABUS' => PlanReason.classSyllabus,
  'KEEP_STREAK' => PlanReason.keepStreak,
  _ => PlanReason.unknown,
};
