// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_dialogue_session_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DialogueTurnAssessmentSummary {

 String get attemptId; DialogueAssessmentDisplayStatus get status; String get label; int? get score; String? get message; bool get advancesDialogue;
/// Create a copy of DialogueTurnAssessmentSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DialogueTurnAssessmentSummaryCopyWith<DialogueTurnAssessmentSummary> get copyWith => _$DialogueTurnAssessmentSummaryCopyWithImpl<DialogueTurnAssessmentSummary>(this as DialogueTurnAssessmentSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueTurnAssessmentSummary&&(identical(other.attemptId, attemptId) || other.attemptId == attemptId)&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.score, score) || other.score == score)&&(identical(other.message, message) || other.message == message)&&(identical(other.advancesDialogue, advancesDialogue) || other.advancesDialogue == advancesDialogue));
}


@override
int get hashCode => Object.hash(runtimeType,attemptId,status,label,score,message,advancesDialogue);

@override
String toString() {
  return 'DialogueTurnAssessmentSummary(attemptId: $attemptId, status: $status, label: $label, score: $score, message: $message, advancesDialogue: $advancesDialogue)';
}


}

/// @nodoc
abstract mixin class $DialogueTurnAssessmentSummaryCopyWith<$Res>  {
  factory $DialogueTurnAssessmentSummaryCopyWith(DialogueTurnAssessmentSummary value, $Res Function(DialogueTurnAssessmentSummary) _then) = _$DialogueTurnAssessmentSummaryCopyWithImpl;
@useResult
$Res call({
 String attemptId, DialogueAssessmentDisplayStatus status, String label, int? score, String? message, bool advancesDialogue
});




}
/// @nodoc
class _$DialogueTurnAssessmentSummaryCopyWithImpl<$Res>
    implements $DialogueTurnAssessmentSummaryCopyWith<$Res> {
  _$DialogueTurnAssessmentSummaryCopyWithImpl(this._self, this._then);

  final DialogueTurnAssessmentSummary _self;
  final $Res Function(DialogueTurnAssessmentSummary) _then;

/// Create a copy of DialogueTurnAssessmentSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attemptId = null,Object? status = null,Object? label = null,Object? score = freezed,Object? message = freezed,Object? advancesDialogue = null,}) {
  return _then(_self.copyWith(
attemptId: null == attemptId ? _self.attemptId : attemptId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DialogueAssessmentDisplayStatus,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,advancesDialogue: null == advancesDialogue ? _self.advancesDialogue : advancesDialogue // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DialogueTurnAssessmentSummary].
extension DialogueTurnAssessmentSummaryPatterns on DialogueTurnAssessmentSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DialogueTurnAssessmentSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DialogueTurnAssessmentSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DialogueTurnAssessmentSummary value)  $default,){
final _that = this;
switch (_that) {
case _DialogueTurnAssessmentSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DialogueTurnAssessmentSummary value)?  $default,){
final _that = this;
switch (_that) {
case _DialogueTurnAssessmentSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String attemptId,  DialogueAssessmentDisplayStatus status,  String label,  int? score,  String? message,  bool advancesDialogue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DialogueTurnAssessmentSummary() when $default != null:
return $default(_that.attemptId,_that.status,_that.label,_that.score,_that.message,_that.advancesDialogue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String attemptId,  DialogueAssessmentDisplayStatus status,  String label,  int? score,  String? message,  bool advancesDialogue)  $default,) {final _that = this;
switch (_that) {
case _DialogueTurnAssessmentSummary():
return $default(_that.attemptId,_that.status,_that.label,_that.score,_that.message,_that.advancesDialogue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String attemptId,  DialogueAssessmentDisplayStatus status,  String label,  int? score,  String? message,  bool advancesDialogue)?  $default,) {final _that = this;
switch (_that) {
case _DialogueTurnAssessmentSummary() when $default != null:
return $default(_that.attemptId,_that.status,_that.label,_that.score,_that.message,_that.advancesDialogue);case _:
  return null;

}
}

}

/// @nodoc


class _DialogueTurnAssessmentSummary extends DialogueTurnAssessmentSummary {
  const _DialogueTurnAssessmentSummary({required this.attemptId, required this.status, required this.label, this.score, this.message, this.advancesDialogue = false}): super._();
  

@override final  String attemptId;
@override final  DialogueAssessmentDisplayStatus status;
@override final  String label;
@override final  int? score;
@override final  String? message;
@override@JsonKey() final  bool advancesDialogue;

/// Create a copy of DialogueTurnAssessmentSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DialogueTurnAssessmentSummaryCopyWith<_DialogueTurnAssessmentSummary> get copyWith => __$DialogueTurnAssessmentSummaryCopyWithImpl<_DialogueTurnAssessmentSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DialogueTurnAssessmentSummary&&(identical(other.attemptId, attemptId) || other.attemptId == attemptId)&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.score, score) || other.score == score)&&(identical(other.message, message) || other.message == message)&&(identical(other.advancesDialogue, advancesDialogue) || other.advancesDialogue == advancesDialogue));
}


@override
int get hashCode => Object.hash(runtimeType,attemptId,status,label,score,message,advancesDialogue);

@override
String toString() {
  return 'DialogueTurnAssessmentSummary(attemptId: $attemptId, status: $status, label: $label, score: $score, message: $message, advancesDialogue: $advancesDialogue)';
}


}

/// @nodoc
abstract mixin class _$DialogueTurnAssessmentSummaryCopyWith<$Res> implements $DialogueTurnAssessmentSummaryCopyWith<$Res> {
  factory _$DialogueTurnAssessmentSummaryCopyWith(_DialogueTurnAssessmentSummary value, $Res Function(_DialogueTurnAssessmentSummary) _then) = __$DialogueTurnAssessmentSummaryCopyWithImpl;
@override @useResult
$Res call({
 String attemptId, DialogueAssessmentDisplayStatus status, String label, int? score, String? message, bool advancesDialogue
});




}
/// @nodoc
class __$DialogueTurnAssessmentSummaryCopyWithImpl<$Res>
    implements _$DialogueTurnAssessmentSummaryCopyWith<$Res> {
  __$DialogueTurnAssessmentSummaryCopyWithImpl(this._self, this._then);

  final _DialogueTurnAssessmentSummary _self;
  final $Res Function(_DialogueTurnAssessmentSummary) _then;

/// Create a copy of DialogueTurnAssessmentSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attemptId = null,Object? status = null,Object? label = null,Object? score = freezed,Object? message = freezed,Object? advancesDialogue = null,}) {
  return _then(_DialogueTurnAssessmentSummary(
attemptId: null == attemptId ? _self.attemptId : attemptId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DialogueAssessmentDisplayStatus,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,advancesDialogue: null == advancesDialogue ? _self.advancesDialogue : advancesDialogue // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$PronunciationDialogueSessionState {

 DialogueSessionPhase get phase; PronunciationDialogueDetail? get detail; List<String> get visibleTurnIds; int get currentConversationIndex; String? get activeLearnerTurnId; String? get currentPartnerTurnId; AssessmentResult? get latestAssessment; Map<String, String> get attemptIdByLearnerTurn; Map<String, DialogueTurnAssessmentSummary> get assessmentSummaryByLearnerTurn; DialoguePartnerSpeechState get partnerSpeechState; double? get dialogueProgress; PronunciationDialogueCompletionSummary? get completionSummary; AppFailure? get sessionError;
/// Create a copy of PronunciationDialogueSessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueSessionStateCopyWith<PronunciationDialogueSessionState> get copyWith => _$PronunciationDialogueSessionStateCopyWithImpl<PronunciationDialogueSessionState>(this as PronunciationDialogueSessionState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueSessionState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.detail, detail) || other.detail == detail)&&const DeepCollectionEquality().equals(other.visibleTurnIds, visibleTurnIds)&&(identical(other.currentConversationIndex, currentConversationIndex) || other.currentConversationIndex == currentConversationIndex)&&(identical(other.activeLearnerTurnId, activeLearnerTurnId) || other.activeLearnerTurnId == activeLearnerTurnId)&&(identical(other.currentPartnerTurnId, currentPartnerTurnId) || other.currentPartnerTurnId == currentPartnerTurnId)&&(identical(other.latestAssessment, latestAssessment) || other.latestAssessment == latestAssessment)&&const DeepCollectionEquality().equals(other.attemptIdByLearnerTurn, attemptIdByLearnerTurn)&&const DeepCollectionEquality().equals(other.assessmentSummaryByLearnerTurn, assessmentSummaryByLearnerTurn)&&(identical(other.partnerSpeechState, partnerSpeechState) || other.partnerSpeechState == partnerSpeechState)&&(identical(other.dialogueProgress, dialogueProgress) || other.dialogueProgress == dialogueProgress)&&(identical(other.completionSummary, completionSummary) || other.completionSummary == completionSummary)&&(identical(other.sessionError, sessionError) || other.sessionError == sessionError));
}


@override
int get hashCode => Object.hash(runtimeType,phase,detail,const DeepCollectionEquality().hash(visibleTurnIds),currentConversationIndex,activeLearnerTurnId,currentPartnerTurnId,latestAssessment,const DeepCollectionEquality().hash(attemptIdByLearnerTurn),const DeepCollectionEquality().hash(assessmentSummaryByLearnerTurn),partnerSpeechState,dialogueProgress,completionSummary,sessionError);

@override
String toString() {
  return 'PronunciationDialogueSessionState(phase: $phase, detail: $detail, visibleTurnIds: $visibleTurnIds, currentConversationIndex: $currentConversationIndex, activeLearnerTurnId: $activeLearnerTurnId, currentPartnerTurnId: $currentPartnerTurnId, latestAssessment: $latestAssessment, attemptIdByLearnerTurn: $attemptIdByLearnerTurn, assessmentSummaryByLearnerTurn: $assessmentSummaryByLearnerTurn, partnerSpeechState: $partnerSpeechState, dialogueProgress: $dialogueProgress, completionSummary: $completionSummary, sessionError: $sessionError)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueSessionStateCopyWith<$Res>  {
  factory $PronunciationDialogueSessionStateCopyWith(PronunciationDialogueSessionState value, $Res Function(PronunciationDialogueSessionState) _then) = _$PronunciationDialogueSessionStateCopyWithImpl;
@useResult
$Res call({
 DialogueSessionPhase phase, PronunciationDialogueDetail? detail, List<String> visibleTurnIds, int currentConversationIndex, String? activeLearnerTurnId, String? currentPartnerTurnId, AssessmentResult? latestAssessment, Map<String, String> attemptIdByLearnerTurn, Map<String, DialogueTurnAssessmentSummary> assessmentSummaryByLearnerTurn, DialoguePartnerSpeechState partnerSpeechState, double? dialogueProgress, PronunciationDialogueCompletionSummary? completionSummary, AppFailure? sessionError
});




}
/// @nodoc
class _$PronunciationDialogueSessionStateCopyWithImpl<$Res>
    implements $PronunciationDialogueSessionStateCopyWith<$Res> {
  _$PronunciationDialogueSessionStateCopyWithImpl(this._self, this._then);

  final PronunciationDialogueSessionState _self;
  final $Res Function(PronunciationDialogueSessionState) _then;

/// Create a copy of PronunciationDialogueSessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? detail = freezed,Object? visibleTurnIds = null,Object? currentConversationIndex = null,Object? activeLearnerTurnId = freezed,Object? currentPartnerTurnId = freezed,Object? latestAssessment = freezed,Object? attemptIdByLearnerTurn = null,Object? assessmentSummaryByLearnerTurn = null,Object? partnerSpeechState = null,Object? dialogueProgress = freezed,Object? completionSummary = freezed,Object? sessionError = freezed,}) {
  return _then(_self.copyWith(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as DialogueSessionPhase,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as PronunciationDialogueDetail?,visibleTurnIds: null == visibleTurnIds ? _self.visibleTurnIds : visibleTurnIds // ignore: cast_nullable_to_non_nullable
as List<String>,currentConversationIndex: null == currentConversationIndex ? _self.currentConversationIndex : currentConversationIndex // ignore: cast_nullable_to_non_nullable
as int,activeLearnerTurnId: freezed == activeLearnerTurnId ? _self.activeLearnerTurnId : activeLearnerTurnId // ignore: cast_nullable_to_non_nullable
as String?,currentPartnerTurnId: freezed == currentPartnerTurnId ? _self.currentPartnerTurnId : currentPartnerTurnId // ignore: cast_nullable_to_non_nullable
as String?,latestAssessment: freezed == latestAssessment ? _self.latestAssessment : latestAssessment // ignore: cast_nullable_to_non_nullable
as AssessmentResult?,attemptIdByLearnerTurn: null == attemptIdByLearnerTurn ? _self.attemptIdByLearnerTurn : attemptIdByLearnerTurn // ignore: cast_nullable_to_non_nullable
as Map<String, String>,assessmentSummaryByLearnerTurn: null == assessmentSummaryByLearnerTurn ? _self.assessmentSummaryByLearnerTurn : assessmentSummaryByLearnerTurn // ignore: cast_nullable_to_non_nullable
as Map<String, DialogueTurnAssessmentSummary>,partnerSpeechState: null == partnerSpeechState ? _self.partnerSpeechState : partnerSpeechState // ignore: cast_nullable_to_non_nullable
as DialoguePartnerSpeechState,dialogueProgress: freezed == dialogueProgress ? _self.dialogueProgress : dialogueProgress // ignore: cast_nullable_to_non_nullable
as double?,completionSummary: freezed == completionSummary ? _self.completionSummary : completionSummary // ignore: cast_nullable_to_non_nullable
as PronunciationDialogueCompletionSummary?,sessionError: freezed == sessionError ? _self.sessionError : sessionError // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [PronunciationDialogueSessionState].
extension PronunciationDialogueSessionStatePatterns on PronunciationDialogueSessionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PronunciationDialogueSessionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PronunciationDialogueSessionState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PronunciationDialogueSessionState value)  $default,){
final _that = this;
switch (_that) {
case _PronunciationDialogueSessionState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PronunciationDialogueSessionState value)?  $default,){
final _that = this;
switch (_that) {
case _PronunciationDialogueSessionState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DialogueSessionPhase phase,  PronunciationDialogueDetail? detail,  List<String> visibleTurnIds,  int currentConversationIndex,  String? activeLearnerTurnId,  String? currentPartnerTurnId,  AssessmentResult? latestAssessment,  Map<String, String> attemptIdByLearnerTurn,  Map<String, DialogueTurnAssessmentSummary> assessmentSummaryByLearnerTurn,  DialoguePartnerSpeechState partnerSpeechState,  double? dialogueProgress,  PronunciationDialogueCompletionSummary? completionSummary,  AppFailure? sessionError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PronunciationDialogueSessionState() when $default != null:
return $default(_that.phase,_that.detail,_that.visibleTurnIds,_that.currentConversationIndex,_that.activeLearnerTurnId,_that.currentPartnerTurnId,_that.latestAssessment,_that.attemptIdByLearnerTurn,_that.assessmentSummaryByLearnerTurn,_that.partnerSpeechState,_that.dialogueProgress,_that.completionSummary,_that.sessionError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DialogueSessionPhase phase,  PronunciationDialogueDetail? detail,  List<String> visibleTurnIds,  int currentConversationIndex,  String? activeLearnerTurnId,  String? currentPartnerTurnId,  AssessmentResult? latestAssessment,  Map<String, String> attemptIdByLearnerTurn,  Map<String, DialogueTurnAssessmentSummary> assessmentSummaryByLearnerTurn,  DialoguePartnerSpeechState partnerSpeechState,  double? dialogueProgress,  PronunciationDialogueCompletionSummary? completionSummary,  AppFailure? sessionError)  $default,) {final _that = this;
switch (_that) {
case _PronunciationDialogueSessionState():
return $default(_that.phase,_that.detail,_that.visibleTurnIds,_that.currentConversationIndex,_that.activeLearnerTurnId,_that.currentPartnerTurnId,_that.latestAssessment,_that.attemptIdByLearnerTurn,_that.assessmentSummaryByLearnerTurn,_that.partnerSpeechState,_that.dialogueProgress,_that.completionSummary,_that.sessionError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DialogueSessionPhase phase,  PronunciationDialogueDetail? detail,  List<String> visibleTurnIds,  int currentConversationIndex,  String? activeLearnerTurnId,  String? currentPartnerTurnId,  AssessmentResult? latestAssessment,  Map<String, String> attemptIdByLearnerTurn,  Map<String, DialogueTurnAssessmentSummary> assessmentSummaryByLearnerTurn,  DialoguePartnerSpeechState partnerSpeechState,  double? dialogueProgress,  PronunciationDialogueCompletionSummary? completionSummary,  AppFailure? sessionError)?  $default,) {final _that = this;
switch (_that) {
case _PronunciationDialogueSessionState() when $default != null:
return $default(_that.phase,_that.detail,_that.visibleTurnIds,_that.currentConversationIndex,_that.activeLearnerTurnId,_that.currentPartnerTurnId,_that.latestAssessment,_that.attemptIdByLearnerTurn,_that.assessmentSummaryByLearnerTurn,_that.partnerSpeechState,_that.dialogueProgress,_that.completionSummary,_that.sessionError);case _:
  return null;

}
}

}

/// @nodoc


class _PronunciationDialogueSessionState extends PronunciationDialogueSessionState {
  const _PronunciationDialogueSessionState({this.phase = DialogueSessionPhase.loading, this.detail, final  List<String> visibleTurnIds = const <String>[], this.currentConversationIndex = 0, this.activeLearnerTurnId, this.currentPartnerTurnId, this.latestAssessment, final  Map<String, String> attemptIdByLearnerTurn = const <String, String>{}, final  Map<String, DialogueTurnAssessmentSummary> assessmentSummaryByLearnerTurn = const <String, DialogueTurnAssessmentSummary>{}, this.partnerSpeechState = DialoguePartnerSpeechState.idle, this.dialogueProgress, this.completionSummary, this.sessionError}): _visibleTurnIds = visibleTurnIds,_attemptIdByLearnerTurn = attemptIdByLearnerTurn,_assessmentSummaryByLearnerTurn = assessmentSummaryByLearnerTurn,super._();
  

@override@JsonKey() final  DialogueSessionPhase phase;
@override final  PronunciationDialogueDetail? detail;
 final  List<String> _visibleTurnIds;
@override@JsonKey() List<String> get visibleTurnIds {
  if (_visibleTurnIds is EqualUnmodifiableListView) return _visibleTurnIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_visibleTurnIds);
}

@override@JsonKey() final  int currentConversationIndex;
@override final  String? activeLearnerTurnId;
@override final  String? currentPartnerTurnId;
@override final  AssessmentResult? latestAssessment;
 final  Map<String, String> _attemptIdByLearnerTurn;
@override@JsonKey() Map<String, String> get attemptIdByLearnerTurn {
  if (_attemptIdByLearnerTurn is EqualUnmodifiableMapView) return _attemptIdByLearnerTurn;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_attemptIdByLearnerTurn);
}

 final  Map<String, DialogueTurnAssessmentSummary> _assessmentSummaryByLearnerTurn;
@override@JsonKey() Map<String, DialogueTurnAssessmentSummary> get assessmentSummaryByLearnerTurn {
  if (_assessmentSummaryByLearnerTurn is EqualUnmodifiableMapView) return _assessmentSummaryByLearnerTurn;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_assessmentSummaryByLearnerTurn);
}

@override@JsonKey() final  DialoguePartnerSpeechState partnerSpeechState;
@override final  double? dialogueProgress;
@override final  PronunciationDialogueCompletionSummary? completionSummary;
@override final  AppFailure? sessionError;

/// Create a copy of PronunciationDialogueSessionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PronunciationDialogueSessionStateCopyWith<_PronunciationDialogueSessionState> get copyWith => __$PronunciationDialogueSessionStateCopyWithImpl<_PronunciationDialogueSessionState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PronunciationDialogueSessionState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.detail, detail) || other.detail == detail)&&const DeepCollectionEquality().equals(other._visibleTurnIds, _visibleTurnIds)&&(identical(other.currentConversationIndex, currentConversationIndex) || other.currentConversationIndex == currentConversationIndex)&&(identical(other.activeLearnerTurnId, activeLearnerTurnId) || other.activeLearnerTurnId == activeLearnerTurnId)&&(identical(other.currentPartnerTurnId, currentPartnerTurnId) || other.currentPartnerTurnId == currentPartnerTurnId)&&(identical(other.latestAssessment, latestAssessment) || other.latestAssessment == latestAssessment)&&const DeepCollectionEquality().equals(other._attemptIdByLearnerTurn, _attemptIdByLearnerTurn)&&const DeepCollectionEquality().equals(other._assessmentSummaryByLearnerTurn, _assessmentSummaryByLearnerTurn)&&(identical(other.partnerSpeechState, partnerSpeechState) || other.partnerSpeechState == partnerSpeechState)&&(identical(other.dialogueProgress, dialogueProgress) || other.dialogueProgress == dialogueProgress)&&(identical(other.completionSummary, completionSummary) || other.completionSummary == completionSummary)&&(identical(other.sessionError, sessionError) || other.sessionError == sessionError));
}


@override
int get hashCode => Object.hash(runtimeType,phase,detail,const DeepCollectionEquality().hash(_visibleTurnIds),currentConversationIndex,activeLearnerTurnId,currentPartnerTurnId,latestAssessment,const DeepCollectionEquality().hash(_attemptIdByLearnerTurn),const DeepCollectionEquality().hash(_assessmentSummaryByLearnerTurn),partnerSpeechState,dialogueProgress,completionSummary,sessionError);

@override
String toString() {
  return 'PronunciationDialogueSessionState(phase: $phase, detail: $detail, visibleTurnIds: $visibleTurnIds, currentConversationIndex: $currentConversationIndex, activeLearnerTurnId: $activeLearnerTurnId, currentPartnerTurnId: $currentPartnerTurnId, latestAssessment: $latestAssessment, attemptIdByLearnerTurn: $attemptIdByLearnerTurn, assessmentSummaryByLearnerTurn: $assessmentSummaryByLearnerTurn, partnerSpeechState: $partnerSpeechState, dialogueProgress: $dialogueProgress, completionSummary: $completionSummary, sessionError: $sessionError)';
}


}

/// @nodoc
abstract mixin class _$PronunciationDialogueSessionStateCopyWith<$Res> implements $PronunciationDialogueSessionStateCopyWith<$Res> {
  factory _$PronunciationDialogueSessionStateCopyWith(_PronunciationDialogueSessionState value, $Res Function(_PronunciationDialogueSessionState) _then) = __$PronunciationDialogueSessionStateCopyWithImpl;
@override @useResult
$Res call({
 DialogueSessionPhase phase, PronunciationDialogueDetail? detail, List<String> visibleTurnIds, int currentConversationIndex, String? activeLearnerTurnId, String? currentPartnerTurnId, AssessmentResult? latestAssessment, Map<String, String> attemptIdByLearnerTurn, Map<String, DialogueTurnAssessmentSummary> assessmentSummaryByLearnerTurn, DialoguePartnerSpeechState partnerSpeechState, double? dialogueProgress, PronunciationDialogueCompletionSummary? completionSummary, AppFailure? sessionError
});




}
/// @nodoc
class __$PronunciationDialogueSessionStateCopyWithImpl<$Res>
    implements _$PronunciationDialogueSessionStateCopyWith<$Res> {
  __$PronunciationDialogueSessionStateCopyWithImpl(this._self, this._then);

  final _PronunciationDialogueSessionState _self;
  final $Res Function(_PronunciationDialogueSessionState) _then;

/// Create a copy of PronunciationDialogueSessionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? detail = freezed,Object? visibleTurnIds = null,Object? currentConversationIndex = null,Object? activeLearnerTurnId = freezed,Object? currentPartnerTurnId = freezed,Object? latestAssessment = freezed,Object? attemptIdByLearnerTurn = null,Object? assessmentSummaryByLearnerTurn = null,Object? partnerSpeechState = null,Object? dialogueProgress = freezed,Object? completionSummary = freezed,Object? sessionError = freezed,}) {
  return _then(_PronunciationDialogueSessionState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as DialogueSessionPhase,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as PronunciationDialogueDetail?,visibleTurnIds: null == visibleTurnIds ? _self._visibleTurnIds : visibleTurnIds // ignore: cast_nullable_to_non_nullable
as List<String>,currentConversationIndex: null == currentConversationIndex ? _self.currentConversationIndex : currentConversationIndex // ignore: cast_nullable_to_non_nullable
as int,activeLearnerTurnId: freezed == activeLearnerTurnId ? _self.activeLearnerTurnId : activeLearnerTurnId // ignore: cast_nullable_to_non_nullable
as String?,currentPartnerTurnId: freezed == currentPartnerTurnId ? _self.currentPartnerTurnId : currentPartnerTurnId // ignore: cast_nullable_to_non_nullable
as String?,latestAssessment: freezed == latestAssessment ? _self.latestAssessment : latestAssessment // ignore: cast_nullable_to_non_nullable
as AssessmentResult?,attemptIdByLearnerTurn: null == attemptIdByLearnerTurn ? _self._attemptIdByLearnerTurn : attemptIdByLearnerTurn // ignore: cast_nullable_to_non_nullable
as Map<String, String>,assessmentSummaryByLearnerTurn: null == assessmentSummaryByLearnerTurn ? _self._assessmentSummaryByLearnerTurn : assessmentSummaryByLearnerTurn // ignore: cast_nullable_to_non_nullable
as Map<String, DialogueTurnAssessmentSummary>,partnerSpeechState: null == partnerSpeechState ? _self.partnerSpeechState : partnerSpeechState // ignore: cast_nullable_to_non_nullable
as DialoguePartnerSpeechState,dialogueProgress: freezed == dialogueProgress ? _self.dialogueProgress : dialogueProgress // ignore: cast_nullable_to_non_nullable
as double?,completionSummary: freezed == completionSummary ? _self.completionSummary : completionSummary // ignore: cast_nullable_to_non_nullable
as PronunciationDialogueCompletionSummary?,sessionError: freezed == sessionError ? _self.sessionError : sessionError // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

// dart format on
