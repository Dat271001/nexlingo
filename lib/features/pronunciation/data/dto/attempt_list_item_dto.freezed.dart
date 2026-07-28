// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attempt_list_item_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttemptListItemDto {

 String get attemptId; String get targetText; String get status; String get createdAt; String get practiceMode; DialogueContextDto? get dialogue; DialogueTurnContextDto? get dialogueTurn; String? get exerciseId; int? get score; String? get classification; double? get confidence; String? get modelVersion; String? get contentMatchStatus; String? get audioQualityStatus; String? get scoreStatus; bool? get scoreValid; int? get finalScore; bool? get detailedFeedbackAvailable; String? get detailedFeedbackVersion; String? get failureCode; String? get completedAt;
/// Create a copy of AttemptListItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttemptListItemDtoCopyWith<AttemptListItemDto> get copyWith => _$AttemptListItemDtoCopyWithImpl<AttemptListItemDto>(this as AttemptListItemDto, _$identity);

  /// Serializes this AttemptListItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttemptListItemDto&&(identical(other.attemptId, attemptId) || other.attemptId == attemptId)&&(identical(other.targetText, targetText) || other.targetText == targetText)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.practiceMode, practiceMode) || other.practiceMode == practiceMode)&&(identical(other.dialogue, dialogue) || other.dialogue == dialogue)&&(identical(other.dialogueTurn, dialogueTurn) || other.dialogueTurn == dialogueTurn)&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.score, score) || other.score == score)&&(identical(other.classification, classification) || other.classification == classification)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.modelVersion, modelVersion) || other.modelVersion == modelVersion)&&(identical(other.contentMatchStatus, contentMatchStatus) || other.contentMatchStatus == contentMatchStatus)&&(identical(other.audioQualityStatus, audioQualityStatus) || other.audioQualityStatus == audioQualityStatus)&&(identical(other.scoreStatus, scoreStatus) || other.scoreStatus == scoreStatus)&&(identical(other.scoreValid, scoreValid) || other.scoreValid == scoreValid)&&(identical(other.finalScore, finalScore) || other.finalScore == finalScore)&&(identical(other.detailedFeedbackAvailable, detailedFeedbackAvailable) || other.detailedFeedbackAvailable == detailedFeedbackAvailable)&&(identical(other.detailedFeedbackVersion, detailedFeedbackVersion) || other.detailedFeedbackVersion == detailedFeedbackVersion)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,attemptId,targetText,status,createdAt,practiceMode,dialogue,dialogueTurn,exerciseId,score,classification,confidence,modelVersion,contentMatchStatus,audioQualityStatus,scoreStatus,scoreValid,finalScore,detailedFeedbackAvailable,detailedFeedbackVersion,failureCode,completedAt]);

@override
String toString() {
  return 'AttemptListItemDto(attemptId: $attemptId, targetText: $targetText, status: $status, createdAt: $createdAt, practiceMode: $practiceMode, dialogue: $dialogue, dialogueTurn: $dialogueTurn, exerciseId: $exerciseId, score: $score, classification: $classification, confidence: $confidence, modelVersion: $modelVersion, contentMatchStatus: $contentMatchStatus, audioQualityStatus: $audioQualityStatus, scoreStatus: $scoreStatus, scoreValid: $scoreValid, finalScore: $finalScore, detailedFeedbackAvailable: $detailedFeedbackAvailable, detailedFeedbackVersion: $detailedFeedbackVersion, failureCode: $failureCode, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class $AttemptListItemDtoCopyWith<$Res>  {
  factory $AttemptListItemDtoCopyWith(AttemptListItemDto value, $Res Function(AttemptListItemDto) _then) = _$AttemptListItemDtoCopyWithImpl;
@useResult
$Res call({
 String attemptId, String targetText, String status, String createdAt, String practiceMode, DialogueContextDto? dialogue, DialogueTurnContextDto? dialogueTurn, String? exerciseId, int? score, String? classification, double? confidence, String? modelVersion, String? contentMatchStatus, String? audioQualityStatus, String? scoreStatus, bool? scoreValid, int? finalScore, bool? detailedFeedbackAvailable, String? detailedFeedbackVersion, String? failureCode, String? completedAt
});


$DialogueContextDtoCopyWith<$Res>? get dialogue;$DialogueTurnContextDtoCopyWith<$Res>? get dialogueTurn;

}
/// @nodoc
class _$AttemptListItemDtoCopyWithImpl<$Res>
    implements $AttemptListItemDtoCopyWith<$Res> {
  _$AttemptListItemDtoCopyWithImpl(this._self, this._then);

  final AttemptListItemDto _self;
  final $Res Function(AttemptListItemDto) _then;

/// Create a copy of AttemptListItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attemptId = null,Object? targetText = null,Object? status = null,Object? createdAt = null,Object? practiceMode = null,Object? dialogue = freezed,Object? dialogueTurn = freezed,Object? exerciseId = freezed,Object? score = freezed,Object? classification = freezed,Object? confidence = freezed,Object? modelVersion = freezed,Object? contentMatchStatus = freezed,Object? audioQualityStatus = freezed,Object? scoreStatus = freezed,Object? scoreValid = freezed,Object? finalScore = freezed,Object? detailedFeedbackAvailable = freezed,Object? detailedFeedbackVersion = freezed,Object? failureCode = freezed,Object? completedAt = freezed,}) {
  return _then(_self.copyWith(
attemptId: null == attemptId ? _self.attemptId : attemptId // ignore: cast_nullable_to_non_nullable
as String,targetText: null == targetText ? _self.targetText : targetText // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,practiceMode: null == practiceMode ? _self.practiceMode : practiceMode // ignore: cast_nullable_to_non_nullable
as String,dialogue: freezed == dialogue ? _self.dialogue : dialogue // ignore: cast_nullable_to_non_nullable
as DialogueContextDto?,dialogueTurn: freezed == dialogueTurn ? _self.dialogueTurn : dialogueTurn // ignore: cast_nullable_to_non_nullable
as DialogueTurnContextDto?,exerciseId: freezed == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,classification: freezed == classification ? _self.classification : classification // ignore: cast_nullable_to_non_nullable
as String?,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,modelVersion: freezed == modelVersion ? _self.modelVersion : modelVersion // ignore: cast_nullable_to_non_nullable
as String?,contentMatchStatus: freezed == contentMatchStatus ? _self.contentMatchStatus : contentMatchStatus // ignore: cast_nullable_to_non_nullable
as String?,audioQualityStatus: freezed == audioQualityStatus ? _self.audioQualityStatus : audioQualityStatus // ignore: cast_nullable_to_non_nullable
as String?,scoreStatus: freezed == scoreStatus ? _self.scoreStatus : scoreStatus // ignore: cast_nullable_to_non_nullable
as String?,scoreValid: freezed == scoreValid ? _self.scoreValid : scoreValid // ignore: cast_nullable_to_non_nullable
as bool?,finalScore: freezed == finalScore ? _self.finalScore : finalScore // ignore: cast_nullable_to_non_nullable
as int?,detailedFeedbackAvailable: freezed == detailedFeedbackAvailable ? _self.detailedFeedbackAvailable : detailedFeedbackAvailable // ignore: cast_nullable_to_non_nullable
as bool?,detailedFeedbackVersion: freezed == detailedFeedbackVersion ? _self.detailedFeedbackVersion : detailedFeedbackVersion // ignore: cast_nullable_to_non_nullable
as String?,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of AttemptListItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DialogueContextDtoCopyWith<$Res>? get dialogue {
    if (_self.dialogue == null) {
    return null;
  }

  return $DialogueContextDtoCopyWith<$Res>(_self.dialogue!, (value) {
    return _then(_self.copyWith(dialogue: value));
  });
}/// Create a copy of AttemptListItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DialogueTurnContextDtoCopyWith<$Res>? get dialogueTurn {
    if (_self.dialogueTurn == null) {
    return null;
  }

  return $DialogueTurnContextDtoCopyWith<$Res>(_self.dialogueTurn!, (value) {
    return _then(_self.copyWith(dialogueTurn: value));
  });
}
}


/// Adds pattern-matching-related methods to [AttemptListItemDto].
extension AttemptListItemDtoPatterns on AttemptListItemDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttemptListItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttemptListItemDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttemptListItemDto value)  $default,){
final _that = this;
switch (_that) {
case _AttemptListItemDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttemptListItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _AttemptListItemDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String attemptId,  String targetText,  String status,  String createdAt,  String practiceMode,  DialogueContextDto? dialogue,  DialogueTurnContextDto? dialogueTurn,  String? exerciseId,  int? score,  String? classification,  double? confidence,  String? modelVersion,  String? contentMatchStatus,  String? audioQualityStatus,  String? scoreStatus,  bool? scoreValid,  int? finalScore,  bool? detailedFeedbackAvailable,  String? detailedFeedbackVersion,  String? failureCode,  String? completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttemptListItemDto() when $default != null:
return $default(_that.attemptId,_that.targetText,_that.status,_that.createdAt,_that.practiceMode,_that.dialogue,_that.dialogueTurn,_that.exerciseId,_that.score,_that.classification,_that.confidence,_that.modelVersion,_that.contentMatchStatus,_that.audioQualityStatus,_that.scoreStatus,_that.scoreValid,_that.finalScore,_that.detailedFeedbackAvailable,_that.detailedFeedbackVersion,_that.failureCode,_that.completedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String attemptId,  String targetText,  String status,  String createdAt,  String practiceMode,  DialogueContextDto? dialogue,  DialogueTurnContextDto? dialogueTurn,  String? exerciseId,  int? score,  String? classification,  double? confidence,  String? modelVersion,  String? contentMatchStatus,  String? audioQualityStatus,  String? scoreStatus,  bool? scoreValid,  int? finalScore,  bool? detailedFeedbackAvailable,  String? detailedFeedbackVersion,  String? failureCode,  String? completedAt)  $default,) {final _that = this;
switch (_that) {
case _AttemptListItemDto():
return $default(_that.attemptId,_that.targetText,_that.status,_that.createdAt,_that.practiceMode,_that.dialogue,_that.dialogueTurn,_that.exerciseId,_that.score,_that.classification,_that.confidence,_that.modelVersion,_that.contentMatchStatus,_that.audioQualityStatus,_that.scoreStatus,_that.scoreValid,_that.finalScore,_that.detailedFeedbackAvailable,_that.detailedFeedbackVersion,_that.failureCode,_that.completedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String attemptId,  String targetText,  String status,  String createdAt,  String practiceMode,  DialogueContextDto? dialogue,  DialogueTurnContextDto? dialogueTurn,  String? exerciseId,  int? score,  String? classification,  double? confidence,  String? modelVersion,  String? contentMatchStatus,  String? audioQualityStatus,  String? scoreStatus,  bool? scoreValid,  int? finalScore,  bool? detailedFeedbackAvailable,  String? detailedFeedbackVersion,  String? failureCode,  String? completedAt)?  $default,) {final _that = this;
switch (_that) {
case _AttemptListItemDto() when $default != null:
return $default(_that.attemptId,_that.targetText,_that.status,_that.createdAt,_that.practiceMode,_that.dialogue,_that.dialogueTurn,_that.exerciseId,_that.score,_that.classification,_that.confidence,_that.modelVersion,_that.contentMatchStatus,_that.audioQualityStatus,_that.scoreStatus,_that.scoreValid,_that.finalScore,_that.detailedFeedbackAvailable,_that.detailedFeedbackVersion,_that.failureCode,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttemptListItemDto extends AttemptListItemDto {
  const _AttemptListItemDto({required this.attemptId, required this.targetText, required this.status, required this.createdAt, this.practiceMode = 'SENTENCE', this.dialogue, this.dialogueTurn, this.exerciseId, this.score, this.classification, this.confidence, this.modelVersion, this.contentMatchStatus, this.audioQualityStatus, this.scoreStatus, this.scoreValid, this.finalScore, this.detailedFeedbackAvailable, this.detailedFeedbackVersion, this.failureCode, this.completedAt}): super._();
  factory _AttemptListItemDto.fromJson(Map<String, dynamic> json) => _$AttemptListItemDtoFromJson(json);

@override final  String attemptId;
@override final  String targetText;
@override final  String status;
@override final  String createdAt;
@override@JsonKey() final  String practiceMode;
@override final  DialogueContextDto? dialogue;
@override final  DialogueTurnContextDto? dialogueTurn;
@override final  String? exerciseId;
@override final  int? score;
@override final  String? classification;
@override final  double? confidence;
@override final  String? modelVersion;
@override final  String? contentMatchStatus;
@override final  String? audioQualityStatus;
@override final  String? scoreStatus;
@override final  bool? scoreValid;
@override final  int? finalScore;
@override final  bool? detailedFeedbackAvailable;
@override final  String? detailedFeedbackVersion;
@override final  String? failureCode;
@override final  String? completedAt;

/// Create a copy of AttemptListItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttemptListItemDtoCopyWith<_AttemptListItemDto> get copyWith => __$AttemptListItemDtoCopyWithImpl<_AttemptListItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttemptListItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttemptListItemDto&&(identical(other.attemptId, attemptId) || other.attemptId == attemptId)&&(identical(other.targetText, targetText) || other.targetText == targetText)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.practiceMode, practiceMode) || other.practiceMode == practiceMode)&&(identical(other.dialogue, dialogue) || other.dialogue == dialogue)&&(identical(other.dialogueTurn, dialogueTurn) || other.dialogueTurn == dialogueTurn)&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.score, score) || other.score == score)&&(identical(other.classification, classification) || other.classification == classification)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.modelVersion, modelVersion) || other.modelVersion == modelVersion)&&(identical(other.contentMatchStatus, contentMatchStatus) || other.contentMatchStatus == contentMatchStatus)&&(identical(other.audioQualityStatus, audioQualityStatus) || other.audioQualityStatus == audioQualityStatus)&&(identical(other.scoreStatus, scoreStatus) || other.scoreStatus == scoreStatus)&&(identical(other.scoreValid, scoreValid) || other.scoreValid == scoreValid)&&(identical(other.finalScore, finalScore) || other.finalScore == finalScore)&&(identical(other.detailedFeedbackAvailable, detailedFeedbackAvailable) || other.detailedFeedbackAvailable == detailedFeedbackAvailable)&&(identical(other.detailedFeedbackVersion, detailedFeedbackVersion) || other.detailedFeedbackVersion == detailedFeedbackVersion)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,attemptId,targetText,status,createdAt,practiceMode,dialogue,dialogueTurn,exerciseId,score,classification,confidence,modelVersion,contentMatchStatus,audioQualityStatus,scoreStatus,scoreValid,finalScore,detailedFeedbackAvailable,detailedFeedbackVersion,failureCode,completedAt]);

@override
String toString() {
  return 'AttemptListItemDto(attemptId: $attemptId, targetText: $targetText, status: $status, createdAt: $createdAt, practiceMode: $practiceMode, dialogue: $dialogue, dialogueTurn: $dialogueTurn, exerciseId: $exerciseId, score: $score, classification: $classification, confidence: $confidence, modelVersion: $modelVersion, contentMatchStatus: $contentMatchStatus, audioQualityStatus: $audioQualityStatus, scoreStatus: $scoreStatus, scoreValid: $scoreValid, finalScore: $finalScore, detailedFeedbackAvailable: $detailedFeedbackAvailable, detailedFeedbackVersion: $detailedFeedbackVersion, failureCode: $failureCode, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$AttemptListItemDtoCopyWith<$Res> implements $AttemptListItemDtoCopyWith<$Res> {
  factory _$AttemptListItemDtoCopyWith(_AttemptListItemDto value, $Res Function(_AttemptListItemDto) _then) = __$AttemptListItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String attemptId, String targetText, String status, String createdAt, String practiceMode, DialogueContextDto? dialogue, DialogueTurnContextDto? dialogueTurn, String? exerciseId, int? score, String? classification, double? confidence, String? modelVersion, String? contentMatchStatus, String? audioQualityStatus, String? scoreStatus, bool? scoreValid, int? finalScore, bool? detailedFeedbackAvailable, String? detailedFeedbackVersion, String? failureCode, String? completedAt
});


@override $DialogueContextDtoCopyWith<$Res>? get dialogue;@override $DialogueTurnContextDtoCopyWith<$Res>? get dialogueTurn;

}
/// @nodoc
class __$AttemptListItemDtoCopyWithImpl<$Res>
    implements _$AttemptListItemDtoCopyWith<$Res> {
  __$AttemptListItemDtoCopyWithImpl(this._self, this._then);

  final _AttemptListItemDto _self;
  final $Res Function(_AttemptListItemDto) _then;

/// Create a copy of AttemptListItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attemptId = null,Object? targetText = null,Object? status = null,Object? createdAt = null,Object? practiceMode = null,Object? dialogue = freezed,Object? dialogueTurn = freezed,Object? exerciseId = freezed,Object? score = freezed,Object? classification = freezed,Object? confidence = freezed,Object? modelVersion = freezed,Object? contentMatchStatus = freezed,Object? audioQualityStatus = freezed,Object? scoreStatus = freezed,Object? scoreValid = freezed,Object? finalScore = freezed,Object? detailedFeedbackAvailable = freezed,Object? detailedFeedbackVersion = freezed,Object? failureCode = freezed,Object? completedAt = freezed,}) {
  return _then(_AttemptListItemDto(
attemptId: null == attemptId ? _self.attemptId : attemptId // ignore: cast_nullable_to_non_nullable
as String,targetText: null == targetText ? _self.targetText : targetText // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,practiceMode: null == practiceMode ? _self.practiceMode : practiceMode // ignore: cast_nullable_to_non_nullable
as String,dialogue: freezed == dialogue ? _self.dialogue : dialogue // ignore: cast_nullable_to_non_nullable
as DialogueContextDto?,dialogueTurn: freezed == dialogueTurn ? _self.dialogueTurn : dialogueTurn // ignore: cast_nullable_to_non_nullable
as DialogueTurnContextDto?,exerciseId: freezed == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,classification: freezed == classification ? _self.classification : classification // ignore: cast_nullable_to_non_nullable
as String?,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,modelVersion: freezed == modelVersion ? _self.modelVersion : modelVersion // ignore: cast_nullable_to_non_nullable
as String?,contentMatchStatus: freezed == contentMatchStatus ? _self.contentMatchStatus : contentMatchStatus // ignore: cast_nullable_to_non_nullable
as String?,audioQualityStatus: freezed == audioQualityStatus ? _self.audioQualityStatus : audioQualityStatus // ignore: cast_nullable_to_non_nullable
as String?,scoreStatus: freezed == scoreStatus ? _self.scoreStatus : scoreStatus // ignore: cast_nullable_to_non_nullable
as String?,scoreValid: freezed == scoreValid ? _self.scoreValid : scoreValid // ignore: cast_nullable_to_non_nullable
as bool?,finalScore: freezed == finalScore ? _self.finalScore : finalScore // ignore: cast_nullable_to_non_nullable
as int?,detailedFeedbackAvailable: freezed == detailedFeedbackAvailable ? _self.detailedFeedbackAvailable : detailedFeedbackAvailable // ignore: cast_nullable_to_non_nullable
as bool?,detailedFeedbackVersion: freezed == detailedFeedbackVersion ? _self.detailedFeedbackVersion : detailedFeedbackVersion // ignore: cast_nullable_to_non_nullable
as String?,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of AttemptListItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DialogueContextDtoCopyWith<$Res>? get dialogue {
    if (_self.dialogue == null) {
    return null;
  }

  return $DialogueContextDtoCopyWith<$Res>(_self.dialogue!, (value) {
    return _then(_self.copyWith(dialogue: value));
  });
}/// Create a copy of AttemptListItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DialogueTurnContextDtoCopyWith<$Res>? get dialogueTurn {
    if (_self.dialogueTurn == null) {
    return null;
  }

  return $DialogueTurnContextDtoCopyWith<$Res>(_self.dialogueTurn!, (value) {
    return _then(_self.copyWith(dialogueTurn: value));
  });
}
}

// dart format on
