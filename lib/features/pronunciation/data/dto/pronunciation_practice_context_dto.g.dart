// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pronunciation_practice_context_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PracticeContextDto _$PracticeContextDtoFromJson(Map<String, dynamic> json) =>
    _PracticeContextDto(
      mode: json['mode'] as String,
      dialogueId: json['dialogueId'] as String?,
      dialogueTitle: json['dialogueTitle'] as String?,
      turnId: json['turnId'] as String?,
      turnOrder: (json['turnOrder'] as num?)?.toInt(),
      turnRole: json['turnRole'] as String?,
      speakerKey: json['speakerKey'] as String?,
      speakerDisplayName: json['speakerDisplayName'] as String?,
      completedTurnCount: (json['completedTurnCount'] as num?)?.toInt(),
      totalTurnCount: (json['totalTurnCount'] as num?)?.toInt(),
      progressPercent: (json['progressPercent'] as num?)?.toDouble(),
      isDialogueCompleted: json['isDialogueCompleted'] as bool?,
      nextTurnId: json['nextTurnId'] as String?,
      nextConversationTurnId: json['nextConversationTurnId'] as String?,
      nextLearnerTurnId: json['nextLearnerTurnId'] as String?,
    );

Map<String, dynamic> _$PracticeContextDtoToJson(_PracticeContextDto instance) =>
    <String, dynamic>{
      'mode': instance.mode,
      'dialogueId': instance.dialogueId,
      'dialogueTitle': instance.dialogueTitle,
      'turnId': instance.turnId,
      'turnOrder': instance.turnOrder,
      'turnRole': instance.turnRole,
      'speakerKey': instance.speakerKey,
      'speakerDisplayName': instance.speakerDisplayName,
      'completedTurnCount': instance.completedTurnCount,
      'totalTurnCount': instance.totalTurnCount,
      'progressPercent': instance.progressPercent,
      'isDialogueCompleted': instance.isDialogueCompleted,
      'nextTurnId': instance.nextTurnId,
      'nextConversationTurnId': instance.nextConversationTurnId,
      'nextLearnerTurnId': instance.nextLearnerTurnId,
    };

_DialogueContextDto _$DialogueContextDtoFromJson(Map<String, dynamic> json) =>
    _DialogueContextDto(
      id: json['id'] as String,
      title: json['title'] as String,
    );

Map<String, dynamic> _$DialogueContextDtoToJson(_DialogueContextDto instance) =>
    <String, dynamic>{'id': instance.id, 'title': instance.title};

_DialogueTurnContextDto _$DialogueTurnContextDtoFromJson(
  Map<String, dynamic> json,
) => _DialogueTurnContextDto(
  id: json['id'] as String,
  orderIndex: (json['orderIndex'] as num).toInt(),
  speakerDisplayName: json['speakerDisplayName'] as String,
);

Map<String, dynamic> _$DialogueTurnContextDtoToJson(
  _DialogueTurnContextDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'orderIndex': instance.orderIndex,
  'speakerDisplayName': instance.speakerDisplayName,
};
