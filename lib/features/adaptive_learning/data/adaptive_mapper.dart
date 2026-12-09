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
      rawType: item.type,
      status: _status(item.status),
      skill: _skill(item.skill),
      reasonCode: _reason(item.reasonCode),
      navigation: mapPlanDestination(type, item.navigation, item.target),
      target: _target(item.target),
      isCompleted: item.isCompleted == true,
      title: _text(item.title),
      description: _text(item.description),
      estimatedMinutes: item.estimatedMinutes,
      reasonParams: PlanReasonParams(
        courseId: _id(reason['courseId']),
        phonemeId: _id(reason['phonemeId']),
        week: _id(reason['week']),
        day: _id(reason['day']),
        stalledDay: _id(reason['stalledDay']),
        recallPct: _percent(reason['recallPct']),
        need: _percent(reason['need']),
        masteryPct: _percent(reason['masteryPct']),
        predictedCorrectPct: _percent(reason['predictedCorrectPct']),
        grammarCode: _text(reason['grammarCode']),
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
  final destination = _object(nav['destination']);
  // Target owns identity; navigation supplies the route and optional metadata.
  int? id(String key) => _id(t[key]) ?? _id(destination[key]) ?? _id(nav[key]);
  int? identityId(String key) => _id(t[key]) ?? id(key);
  int? aliasId(String key, String alias) =>
      identityId(key) ?? _id(destination[alias]) ?? _id(nav[alias]);
  String? text(String key) => key == 'moduleKey'
      ? _text(t[key]) ?? _text(destination[key]) ?? _text(nav[key])
      : _text(destination[key]) ?? _text(nav[key]) ?? _text(t[key]);
  final route =
      _text(destination['route'])?.toUpperCase() ??
      _text(nav['route'])?.toUpperCase() ??
      (nav.isEmpty ? _legacyRoute(type) : null);
  List<int> ids(String key) => _idsFrom(destination, nav, t, key) ?? const [];
  List<int>? remainingIds() =>
      _idsFrom(destination, nav, t, 'remainingContentItemIds');
  // A new recommendation type may reuse an existing, validated destination.
  // Known type/route mismatches still fail closed.
  final effectiveType =
      destination.isNotEmpty || type == PlanActivityType.unknown
      ? _navigationTypes[route] ?? type
      : type;
  final exerciseId = identityId('exerciseId');
  return switch ((effectiveType, route)) {
    (PlanActivityType.skillExercise, 'SKILL_EXERCISE')
        when exerciseId != null =>
      SkillExerciseDestination(exerciseId),
    (PlanActivityType.vocabularyReview, 'VOCABULARY_REVIEW')
        when text('mode') != null =>
      VocabularyReviewDestination(text('mode')!),
    (PlanActivityType.roadmapModule, 'ROADMAP_MODULE')
        when text('moduleKey') != null =>
      exerciseId == null
          ? RoadmapModuleDestination(
              moduleKey: text('moduleKey')!,
              roadmapVersion: identityId('roadmapVersion'),
              week: identityId('week'),
              day: aliasId('day', 'dayNumber'),
              topicId: id('topicId'),
              moduleType: text('moduleType'),
              contentItemIds: ids('contentItemIds'),
              remainingContentItemIds: remainingIds(),
            )
          : SkillExerciseDestination(exerciseId),
    (PlanActivityType.pronunciation, 'IPA_PHONEME')
        when id('phonemeId') != null =>
      IpaPhonemeDestination(id('phonemeId')!, phonemeIds: ids('phonemeIds')),
    (PlanActivityType.speaking, 'SPEAKING_SESSION')
        when id('scenarioId') != null =>
      SpeakingSessionDestination(id('scenarioId')!),
    (PlanActivityType.assignment, 'ASSIGNMENT')
        when id('courseId') != null && id('assignmentId') != null =>
      AssignmentDestination(id('courseId')!, id('assignmentId')!),
    (PlanActivityType.vocabularyTopic, 'VOCABULARY_TOPIC')
        when id('topicId') != null || ids('vocabularyIds').isNotEmpty =>
      VocabularyTopicDestination(
        id('topicId'),
        vocabularyIds: ids('vocabularyIds'),
      ),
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
double? _percent(Object? value) =>
    value is num && value.isFinite && value >= 0 && value <= 100
    ? value.toDouble()
    : null;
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
    week: _id(t['week']),
    day: _id(t['day']),
    phonemeId: _id(t['phonemeId']),
    scenarioId: _id(t['scenarioId']),
    courseId: _id(t['courseId']),
    assignmentId: _id(t['assignmentId']),
    topicId: _id(t['topicId']),
  );
}

List<int>? _idsFrom(
  Map<String, dynamic> destination,
  Map<String, dynamic> navigation,
  Map<String, dynamic> target,
  String key,
) {
  final source = destination.containsKey(key)
      ? destination
      : navigation.containsKey(key)
      ? navigation
      : target;
  if (!source.containsKey(key)) return null;
  final value = source[key];
  if (value is! List) return null;
  return List.unmodifiable(
    value
        .whereType<num>()
        .map((item) => item.toInt())
        .where((item) => item > 0),
  );
}

String? _legacyRoute(PlanActivityType type) => switch (type) {
  PlanActivityType.vocabularyReview => 'VOCABULARY_REVIEW',
  PlanActivityType.roadmapModule => 'ROADMAP_MODULE',
  PlanActivityType.pronunciation => 'IPA_PHONEME',
  PlanActivityType.speaking => 'SPEAKING_SESSION',
  PlanActivityType.assignment => 'ASSIGNMENT',
  PlanActivityType.vocabularyTopic => 'VOCABULARY_TOPIC',
  PlanActivityType.skillExercise => 'SKILL_EXERCISE',
  PlanActivityType.unknown => null,
};

const _activityTypes = <String, PlanActivityType>{
  'SKILL_EXERCISE': PlanActivityType.skillExercise,
  'VOCABULARY_REVIEW': PlanActivityType.vocabularyReview,
  'ROADMAP_MODULE': PlanActivityType.roadmapModule,
  'PRONUNCIATION': PlanActivityType.pronunciation,
  'SPEAKING': PlanActivityType.speaking,
  'ASSIGNMENT': PlanActivityType.assignment,
  'VOCABULARY_TOPIC': PlanActivityType.vocabularyTopic,
};
const _navigationTypes = <String, PlanActivityType>{
  ..._activityTypes,
  'IPA_PHONEME': PlanActivityType.pronunciation,
  'SPEAKING_SESSION': PlanActivityType.speaking,
};
PlanActivityType _type(String? s) =>
    _activityTypes[s?.trim().toUpperCase()] ?? PlanActivityType.unknown;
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
  'WRITING' => LearnerSkillType.writing,
  'COMMUNICATION' => LearnerSkillType.speaking,
  _ => LearnerSkillType.unknown,
};
LearnerEvidenceSource _source(String? s) => switch (s) {
  'PLACEMENT' => LearnerEvidenceSource.placement,
  'PRACTICE' => LearnerEvidenceSource.practice,
  _ => LearnerEvidenceSource.unknown,
};
PlanReason _reason(Object? s) => switch (s) {
  'SRS_DUE' => PlanReason.srsDue,
  'ROADMAP_NEXT' => PlanReason.roadmapNext,
  'WEAK_PHONEME' => PlanReason.weakPhoneme,
  'WEAK_SKILL' => PlanReason.weakSkill,
  'GOAL_FOCUS' => PlanReason.goalFocus,
  'ASSIGNMENT_OVERDUE' => PlanReason.assignmentOverdue,
  'ASSIGNMENT_DUE' => PlanReason.assignmentDue,
  'COURSE_SYLLABUS' || 'CLASS_SYLLABUS' => PlanReason.courseSyllabus,
  'KEEP_STREAK' => PlanReason.keepStreak,
  'SKILL_REFRESH' => PlanReason.skillRefresh,
  _ => PlanReason.unknown,
};
