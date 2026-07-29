// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pronunciation_dialogue_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DialogueListResponseDto _$DialogueListResponseDtoFromJson(
  Map<String, dynamic> json,
) => _DialogueListResponseDto(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => DialogueListItemDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DialogueListItemDto>[],
  page: (json['page'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
  total: (json['total'] as num).toInt(),
);

Map<String, dynamic> _$DialogueListResponseDtoToJson(
  _DialogueListResponseDto instance,
) => <String, dynamic>{
  'items': instance.items,
  'page': instance.page,
  'pageSize': instance.pageSize,
  'total': instance.total,
};

_DialogueListItemDto _$DialogueListItemDtoFromJson(Map<String, dynamic> json) =>
    _DialogueListItemDto(
      id: json['id'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      scenarioContext: json['scenarioContext'] as String?,
      learnerRoleName: json['learnerRoleName'] as String?,
      partnerRoleName: json['partnerRoleName'] as String?,
      partnerDisplayName: json['partnerDisplayName'] as String?,
      coverKey: json['coverKey'] as String?,
      objectives:
          (json['objectives'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      usefulPhrases:
          (json['usefulPhrases'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      topic: json['topic'] as String,
      difficulty: json['difficulty'] as String,
      estimatedMinutes: (json['estimatedMinutes'] as num).toInt(),
      turnCount: (json['turnCount'] as num).toInt(),
      conversationTurnCount: (json['conversationTurnCount'] as num?)?.toInt(),
      assessableTurnCount: (json['assessableTurnCount'] as num?)?.toInt(),
      completedTurnCount: (json['completedTurnCount'] as num).toInt(),
      progressPercent: (json['progressPercent'] as num).toDouble(),
      isCompleted: json['isCompleted'] as bool,
      lastPracticedAt: json['lastPracticedAt'] as String?,
    );

Map<String, dynamic> _$DialogueListItemDtoToJson(
  _DialogueListItemDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'slug': instance.slug,
  'title': instance.title,
  'description': instance.description,
  'scenarioContext': instance.scenarioContext,
  'learnerRoleName': instance.learnerRoleName,
  'partnerRoleName': instance.partnerRoleName,
  'partnerDisplayName': instance.partnerDisplayName,
  'coverKey': instance.coverKey,
  'objectives': instance.objectives,
  'usefulPhrases': instance.usefulPhrases,
  'topic': instance.topic,
  'difficulty': instance.difficulty,
  'estimatedMinutes': instance.estimatedMinutes,
  'turnCount': instance.turnCount,
  'conversationTurnCount': instance.conversationTurnCount,
  'assessableTurnCount': instance.assessableTurnCount,
  'completedTurnCount': instance.completedTurnCount,
  'progressPercent': instance.progressPercent,
  'isCompleted': instance.isCompleted,
  'lastPracticedAt': instance.lastPracticedAt,
};

_DialogueDetailResponseDto _$DialogueDetailResponseDtoFromJson(
  Map<String, dynamic> json,
) => _DialogueDetailResponseDto(
  id: json['id'] as String,
  slug: json['slug'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  scenarioContext: json['scenarioContext'] as String?,
  learnerRoleName: json['learnerRoleName'] as String?,
  partnerRoleName: json['partnerRoleName'] as String?,
  partnerDisplayName: json['partnerDisplayName'] as String?,
  coverKey: json['coverKey'] as String?,
  objectives:
      (json['objectives'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  usefulPhrases:
      (json['usefulPhrases'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  topic: json['topic'] as String,
  difficulty: json['difficulty'] as String,
  estimatedMinutes: (json['estimatedMinutes'] as num).toInt(),
  conversationTurnCount: (json['conversationTurnCount'] as num?)?.toInt(),
  assessableTurnCount: (json['assessableTurnCount'] as num?)?.toInt(),
  completedTurnCount: (json['completedTurnCount'] as num).toInt(),
  totalTurnCount: (json['totalTurnCount'] as num).toInt(),
  progressPercent: (json['progressPercent'] as num).toDouble(),
  isCompleted: json['isCompleted'] as bool,
  lastPracticedAt: json['lastPracticedAt'] as String?,
  completionSummary: json['completionSummary'] == null
      ? null
      : DialogueCompletionSummaryDto.fromJson(
          json['completionSummary'] as Map<String, dynamic>,
        ),
  turns:
      (json['turns'] as List<dynamic>?)
          ?.map((e) => DialogueTurnDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DialogueTurnDto>[],
);

Map<String, dynamic> _$DialogueDetailResponseDtoToJson(
  _DialogueDetailResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'slug': instance.slug,
  'title': instance.title,
  'description': instance.description,
  'scenarioContext': instance.scenarioContext,
  'learnerRoleName': instance.learnerRoleName,
  'partnerRoleName': instance.partnerRoleName,
  'partnerDisplayName': instance.partnerDisplayName,
  'coverKey': instance.coverKey,
  'objectives': instance.objectives,
  'usefulPhrases': instance.usefulPhrases,
  'topic': instance.topic,
  'difficulty': instance.difficulty,
  'estimatedMinutes': instance.estimatedMinutes,
  'conversationTurnCount': instance.conversationTurnCount,
  'assessableTurnCount': instance.assessableTurnCount,
  'completedTurnCount': instance.completedTurnCount,
  'totalTurnCount': instance.totalTurnCount,
  'progressPercent': instance.progressPercent,
  'isCompleted': instance.isCompleted,
  'lastPracticedAt': instance.lastPracticedAt,
  'completionSummary': instance.completionSummary,
  'turns': instance.turns,
};

_DialogueCompletionSummaryDto _$DialogueCompletionSummaryDtoFromJson(
  Map<String, dynamic> json,
) => _DialogueCompletionSummaryDto(
  isCompleted: json['isCompleted'] as bool,
  completedTurnCount: (json['completedTurnCount'] as num).toInt(),
  totalTurnCount: (json['totalTurnCount'] as num).toInt(),
  averageBestScore: (json['averageBestScore'] as num?)?.toDouble(),
  strongestTurns:
      (json['strongestTurns'] as List<dynamic>?)
          ?.map(
            (e) =>
                DialogueCompletionTurnDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <DialogueCompletionTurnDto>[],
  needsPracticeTurns:
      (json['needsPracticeTurns'] as List<dynamic>?)
          ?.map(
            (e) =>
                DialogueCompletionTurnDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <DialogueCompletionTurnDto>[],
);

Map<String, dynamic> _$DialogueCompletionSummaryDtoToJson(
  _DialogueCompletionSummaryDto instance,
) => <String, dynamic>{
  'isCompleted': instance.isCompleted,
  'completedTurnCount': instance.completedTurnCount,
  'totalTurnCount': instance.totalTurnCount,
  'averageBestScore': instance.averageBestScore,
  'strongestTurns': instance.strongestTurns,
  'needsPracticeTurns': instance.needsPracticeTurns,
};

_DialogueCompletionTurnDto _$DialogueCompletionTurnDtoFromJson(
  Map<String, dynamic> json,
) => _DialogueCompletionTurnDto(
  turnId: json['turnId'] as String,
  orderIndex: (json['orderIndex'] as num).toInt(),
  targetText: json['targetText'] as String,
  bestScore: (json['bestScore'] as num?)?.toInt(),
  bestClassification: json['bestClassification'] as String?,
);

Map<String, dynamic> _$DialogueCompletionTurnDtoToJson(
  _DialogueCompletionTurnDto instance,
) => <String, dynamic>{
  'turnId': instance.turnId,
  'orderIndex': instance.orderIndex,
  'targetText': instance.targetText,
  'bestScore': instance.bestScore,
  'bestClassification': instance.bestClassification,
};

_DialogueTurnDto _$DialogueTurnDtoFromJson(Map<String, dynamic> json) =>
    _DialogueTurnDto(
      id: json['id'] as String,
      orderIndex: (json['orderIndex'] as num).toInt(),
      turnRole: json['turnRole'] as String? ?? 'LEARNER',
      speakerKey: json['speakerKey'] as String,
      speakerDisplayName: json['speakerDisplayName'] as String,
      targetText: json['targetText'] as String,
      attemptCount: (json['attemptCount'] as num).toInt(),
      isAssessable: json['isAssessable'] as bool? ?? true,
      isCompleted: json['isCompleted'] as bool,
      totalTurnCount: (json['totalTurnCount'] as num).toInt(),
      translation: json['translation'] as String?,
      optionalHint: json['optionalHint'] as String?,
      bestScore: (json['bestScore'] as num?)?.toInt(),
      bestClassification: json['bestClassification'] as String?,
      bestAttemptId: json['bestAttemptId'] as String?,
      lastAttemptId: json['lastAttemptId'] as String?,
      lastPracticedAt: json['lastPracticedAt'] as String?,
    );

Map<String, dynamic> _$DialogueTurnDtoToJson(_DialogueTurnDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderIndex': instance.orderIndex,
      'turnRole': instance.turnRole,
      'speakerKey': instance.speakerKey,
      'speakerDisplayName': instance.speakerDisplayName,
      'targetText': instance.targetText,
      'attemptCount': instance.attemptCount,
      'isAssessable': instance.isAssessable,
      'isCompleted': instance.isCompleted,
      'totalTurnCount': instance.totalTurnCount,
      'translation': instance.translation,
      'optionalHint': instance.optionalHint,
      'bestScore': instance.bestScore,
      'bestClassification': instance.bestClassification,
      'bestAttemptId': instance.bestAttemptId,
      'lastAttemptId': instance.lastAttemptId,
      'lastPracticedAt': instance.lastPracticedAt,
    };
