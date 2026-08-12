// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_dialogue_session_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PronunciationDialogueSessionEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueSessionEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueSessionEvent()';
}


}

/// @nodoc
class $PronunciationDialogueSessionEventCopyWith<$Res>  {
$PronunciationDialogueSessionEventCopyWith(PronunciationDialogueSessionEvent _, $Res Function(PronunciationDialogueSessionEvent) __);
}


/// Adds pattern-matching-related methods to [PronunciationDialogueSessionEvent].
extension PronunciationDialogueSessionEventPatterns on PronunciationDialogueSessionEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PronunciationDialogueSessionStarted value)?  started,TResult Function( PronunciationDialogueSessionResumed value)?  resumed,TResult Function( PartnerTurnPresented value)?  partnerTurnPresented,TResult Function( PartnerSpeechRequested value)?  partnerSpeechRequested,TResult Function( PartnerSpeechCompleted value)?  partnerSpeechCompleted,TResult Function( PartnerSpeechFailed value)?  partnerSpeechFailed,TResult Function( LearnerTurnActivated value)?  learnerTurnActivated,TResult Function( DialogueRecordingStarted value)?  recordingStarted,TResult Function( DialogueRecordingStopped value)?  recordingStopped,TResult Function( DialogueRecordingCancelled value)?  recordingCancelled,TResult Function( DialogueAssessmentSubmitted value)?  assessmentSubmitted,TResult Function( PronunciationDialogueSessionAssessmentSucceeded value)?  assessmentSucceeded,TResult Function( DialogueAssessmentFailed value)?  assessmentFailed,TResult Function( QuickFeedbackDetailsRequested value)?  quickFeedbackDetailsRequested,TResult Function( RetryCurrentTurnRequested value)?  retryCurrentTurnRequested,TResult Function( ContinueRequested value)?  continueRequested,TResult Function( RestartDialogueRequested value)?  restartDialogueRequested,TResult Function( WeakTurnSelected value)?  weakTurnSelected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PronunciationDialogueSessionStarted() when started != null:
return started(_that);case PronunciationDialogueSessionResumed() when resumed != null:
return resumed(_that);case PartnerTurnPresented() when partnerTurnPresented != null:
return partnerTurnPresented(_that);case PartnerSpeechRequested() when partnerSpeechRequested != null:
return partnerSpeechRequested(_that);case PartnerSpeechCompleted() when partnerSpeechCompleted != null:
return partnerSpeechCompleted(_that);case PartnerSpeechFailed() when partnerSpeechFailed != null:
return partnerSpeechFailed(_that);case LearnerTurnActivated() when learnerTurnActivated != null:
return learnerTurnActivated(_that);case DialogueRecordingStarted() when recordingStarted != null:
return recordingStarted(_that);case DialogueRecordingStopped() when recordingStopped != null:
return recordingStopped(_that);case DialogueRecordingCancelled() when recordingCancelled != null:
return recordingCancelled(_that);case DialogueAssessmentSubmitted() when assessmentSubmitted != null:
return assessmentSubmitted(_that);case PronunciationDialogueSessionAssessmentSucceeded() when assessmentSucceeded != null:
return assessmentSucceeded(_that);case DialogueAssessmentFailed() when assessmentFailed != null:
return assessmentFailed(_that);case QuickFeedbackDetailsRequested() when quickFeedbackDetailsRequested != null:
return quickFeedbackDetailsRequested(_that);case RetryCurrentTurnRequested() when retryCurrentTurnRequested != null:
return retryCurrentTurnRequested(_that);case ContinueRequested() when continueRequested != null:
return continueRequested(_that);case RestartDialogueRequested() when restartDialogueRequested != null:
return restartDialogueRequested(_that);case WeakTurnSelected() when weakTurnSelected != null:
return weakTurnSelected(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PronunciationDialogueSessionStarted value)  started,required TResult Function( PronunciationDialogueSessionResumed value)  resumed,required TResult Function( PartnerTurnPresented value)  partnerTurnPresented,required TResult Function( PartnerSpeechRequested value)  partnerSpeechRequested,required TResult Function( PartnerSpeechCompleted value)  partnerSpeechCompleted,required TResult Function( PartnerSpeechFailed value)  partnerSpeechFailed,required TResult Function( LearnerTurnActivated value)  learnerTurnActivated,required TResult Function( DialogueRecordingStarted value)  recordingStarted,required TResult Function( DialogueRecordingStopped value)  recordingStopped,required TResult Function( DialogueRecordingCancelled value)  recordingCancelled,required TResult Function( DialogueAssessmentSubmitted value)  assessmentSubmitted,required TResult Function( PronunciationDialogueSessionAssessmentSucceeded value)  assessmentSucceeded,required TResult Function( DialogueAssessmentFailed value)  assessmentFailed,required TResult Function( QuickFeedbackDetailsRequested value)  quickFeedbackDetailsRequested,required TResult Function( RetryCurrentTurnRequested value)  retryCurrentTurnRequested,required TResult Function( ContinueRequested value)  continueRequested,required TResult Function( RestartDialogueRequested value)  restartDialogueRequested,required TResult Function( WeakTurnSelected value)  weakTurnSelected,}){
final _that = this;
switch (_that) {
case PronunciationDialogueSessionStarted():
return started(_that);case PronunciationDialogueSessionResumed():
return resumed(_that);case PartnerTurnPresented():
return partnerTurnPresented(_that);case PartnerSpeechRequested():
return partnerSpeechRequested(_that);case PartnerSpeechCompleted():
return partnerSpeechCompleted(_that);case PartnerSpeechFailed():
return partnerSpeechFailed(_that);case LearnerTurnActivated():
return learnerTurnActivated(_that);case DialogueRecordingStarted():
return recordingStarted(_that);case DialogueRecordingStopped():
return recordingStopped(_that);case DialogueRecordingCancelled():
return recordingCancelled(_that);case DialogueAssessmentSubmitted():
return assessmentSubmitted(_that);case PronunciationDialogueSessionAssessmentSucceeded():
return assessmentSucceeded(_that);case DialogueAssessmentFailed():
return assessmentFailed(_that);case QuickFeedbackDetailsRequested():
return quickFeedbackDetailsRequested(_that);case RetryCurrentTurnRequested():
return retryCurrentTurnRequested(_that);case ContinueRequested():
return continueRequested(_that);case RestartDialogueRequested():
return restartDialogueRequested(_that);case WeakTurnSelected():
return weakTurnSelected(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PronunciationDialogueSessionStarted value)?  started,TResult? Function( PronunciationDialogueSessionResumed value)?  resumed,TResult? Function( PartnerTurnPresented value)?  partnerTurnPresented,TResult? Function( PartnerSpeechRequested value)?  partnerSpeechRequested,TResult? Function( PartnerSpeechCompleted value)?  partnerSpeechCompleted,TResult? Function( PartnerSpeechFailed value)?  partnerSpeechFailed,TResult? Function( LearnerTurnActivated value)?  learnerTurnActivated,TResult? Function( DialogueRecordingStarted value)?  recordingStarted,TResult? Function( DialogueRecordingStopped value)?  recordingStopped,TResult? Function( DialogueRecordingCancelled value)?  recordingCancelled,TResult? Function( DialogueAssessmentSubmitted value)?  assessmentSubmitted,TResult? Function( PronunciationDialogueSessionAssessmentSucceeded value)?  assessmentSucceeded,TResult? Function( DialogueAssessmentFailed value)?  assessmentFailed,TResult? Function( QuickFeedbackDetailsRequested value)?  quickFeedbackDetailsRequested,TResult? Function( RetryCurrentTurnRequested value)?  retryCurrentTurnRequested,TResult? Function( ContinueRequested value)?  continueRequested,TResult? Function( RestartDialogueRequested value)?  restartDialogueRequested,TResult? Function( WeakTurnSelected value)?  weakTurnSelected,}){
final _that = this;
switch (_that) {
case PronunciationDialogueSessionStarted() when started != null:
return started(_that);case PronunciationDialogueSessionResumed() when resumed != null:
return resumed(_that);case PartnerTurnPresented() when partnerTurnPresented != null:
return partnerTurnPresented(_that);case PartnerSpeechRequested() when partnerSpeechRequested != null:
return partnerSpeechRequested(_that);case PartnerSpeechCompleted() when partnerSpeechCompleted != null:
return partnerSpeechCompleted(_that);case PartnerSpeechFailed() when partnerSpeechFailed != null:
return partnerSpeechFailed(_that);case LearnerTurnActivated() when learnerTurnActivated != null:
return learnerTurnActivated(_that);case DialogueRecordingStarted() when recordingStarted != null:
return recordingStarted(_that);case DialogueRecordingStopped() when recordingStopped != null:
return recordingStopped(_that);case DialogueRecordingCancelled() when recordingCancelled != null:
return recordingCancelled(_that);case DialogueAssessmentSubmitted() when assessmentSubmitted != null:
return assessmentSubmitted(_that);case PronunciationDialogueSessionAssessmentSucceeded() when assessmentSucceeded != null:
return assessmentSucceeded(_that);case DialogueAssessmentFailed() when assessmentFailed != null:
return assessmentFailed(_that);case QuickFeedbackDetailsRequested() when quickFeedbackDetailsRequested != null:
return quickFeedbackDetailsRequested(_that);case RetryCurrentTurnRequested() when retryCurrentTurnRequested != null:
return retryCurrentTurnRequested(_that);case ContinueRequested() when continueRequested != null:
return continueRequested(_that);case RestartDialogueRequested() when restartDialogueRequested != null:
return restartDialogueRequested(_that);case WeakTurnSelected() when weakTurnSelected != null:
return weakTurnSelected(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String dialogueId)?  started,TResult Function( String dialogueId)?  resumed,TResult Function( String turnId)?  partnerTurnPresented,TResult Function( String turnId)?  partnerSpeechRequested,TResult Function( String turnId)?  partnerSpeechCompleted,TResult Function( String turnId)?  partnerSpeechFailed,TResult Function( String turnId)?  learnerTurnActivated,TResult Function()?  recordingStarted,TResult Function()?  recordingStopped,TResult Function()?  recordingCancelled,TResult Function()?  assessmentSubmitted,TResult Function( AssessmentResult assessment)?  assessmentSucceeded,TResult Function( AppFailure error)?  assessmentFailed,TResult Function()?  quickFeedbackDetailsRequested,TResult Function()?  retryCurrentTurnRequested,TResult Function()?  continueRequested,TResult Function()?  restartDialogueRequested,TResult Function( String turnId)?  weakTurnSelected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PronunciationDialogueSessionStarted() when started != null:
return started(_that.dialogueId);case PronunciationDialogueSessionResumed() when resumed != null:
return resumed(_that.dialogueId);case PartnerTurnPresented() when partnerTurnPresented != null:
return partnerTurnPresented(_that.turnId);case PartnerSpeechRequested() when partnerSpeechRequested != null:
return partnerSpeechRequested(_that.turnId);case PartnerSpeechCompleted() when partnerSpeechCompleted != null:
return partnerSpeechCompleted(_that.turnId);case PartnerSpeechFailed() when partnerSpeechFailed != null:
return partnerSpeechFailed(_that.turnId);case LearnerTurnActivated() when learnerTurnActivated != null:
return learnerTurnActivated(_that.turnId);case DialogueRecordingStarted() when recordingStarted != null:
return recordingStarted();case DialogueRecordingStopped() when recordingStopped != null:
return recordingStopped();case DialogueRecordingCancelled() when recordingCancelled != null:
return recordingCancelled();case DialogueAssessmentSubmitted() when assessmentSubmitted != null:
return assessmentSubmitted();case PronunciationDialogueSessionAssessmentSucceeded() when assessmentSucceeded != null:
return assessmentSucceeded(_that.assessment);case DialogueAssessmentFailed() when assessmentFailed != null:
return assessmentFailed(_that.error);case QuickFeedbackDetailsRequested() when quickFeedbackDetailsRequested != null:
return quickFeedbackDetailsRequested();case RetryCurrentTurnRequested() when retryCurrentTurnRequested != null:
return retryCurrentTurnRequested();case ContinueRequested() when continueRequested != null:
return continueRequested();case RestartDialogueRequested() when restartDialogueRequested != null:
return restartDialogueRequested();case WeakTurnSelected() when weakTurnSelected != null:
return weakTurnSelected(_that.turnId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String dialogueId)  started,required TResult Function( String dialogueId)  resumed,required TResult Function( String turnId)  partnerTurnPresented,required TResult Function( String turnId)  partnerSpeechRequested,required TResult Function( String turnId)  partnerSpeechCompleted,required TResult Function( String turnId)  partnerSpeechFailed,required TResult Function( String turnId)  learnerTurnActivated,required TResult Function()  recordingStarted,required TResult Function()  recordingStopped,required TResult Function()  recordingCancelled,required TResult Function()  assessmentSubmitted,required TResult Function( AssessmentResult assessment)  assessmentSucceeded,required TResult Function( AppFailure error)  assessmentFailed,required TResult Function()  quickFeedbackDetailsRequested,required TResult Function()  retryCurrentTurnRequested,required TResult Function()  continueRequested,required TResult Function()  restartDialogueRequested,required TResult Function( String turnId)  weakTurnSelected,}) {final _that = this;
switch (_that) {
case PronunciationDialogueSessionStarted():
return started(_that.dialogueId);case PronunciationDialogueSessionResumed():
return resumed(_that.dialogueId);case PartnerTurnPresented():
return partnerTurnPresented(_that.turnId);case PartnerSpeechRequested():
return partnerSpeechRequested(_that.turnId);case PartnerSpeechCompleted():
return partnerSpeechCompleted(_that.turnId);case PartnerSpeechFailed():
return partnerSpeechFailed(_that.turnId);case LearnerTurnActivated():
return learnerTurnActivated(_that.turnId);case DialogueRecordingStarted():
return recordingStarted();case DialogueRecordingStopped():
return recordingStopped();case DialogueRecordingCancelled():
return recordingCancelled();case DialogueAssessmentSubmitted():
return assessmentSubmitted();case PronunciationDialogueSessionAssessmentSucceeded():
return assessmentSucceeded(_that.assessment);case DialogueAssessmentFailed():
return assessmentFailed(_that.error);case QuickFeedbackDetailsRequested():
return quickFeedbackDetailsRequested();case RetryCurrentTurnRequested():
return retryCurrentTurnRequested();case ContinueRequested():
return continueRequested();case RestartDialogueRequested():
return restartDialogueRequested();case WeakTurnSelected():
return weakTurnSelected(_that.turnId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String dialogueId)?  started,TResult? Function( String dialogueId)?  resumed,TResult? Function( String turnId)?  partnerTurnPresented,TResult? Function( String turnId)?  partnerSpeechRequested,TResult? Function( String turnId)?  partnerSpeechCompleted,TResult? Function( String turnId)?  partnerSpeechFailed,TResult? Function( String turnId)?  learnerTurnActivated,TResult? Function()?  recordingStarted,TResult? Function()?  recordingStopped,TResult? Function()?  recordingCancelled,TResult? Function()?  assessmentSubmitted,TResult? Function( AssessmentResult assessment)?  assessmentSucceeded,TResult? Function( AppFailure error)?  assessmentFailed,TResult? Function()?  quickFeedbackDetailsRequested,TResult? Function()?  retryCurrentTurnRequested,TResult? Function()?  continueRequested,TResult? Function()?  restartDialogueRequested,TResult? Function( String turnId)?  weakTurnSelected,}) {final _that = this;
switch (_that) {
case PronunciationDialogueSessionStarted() when started != null:
return started(_that.dialogueId);case PronunciationDialogueSessionResumed() when resumed != null:
return resumed(_that.dialogueId);case PartnerTurnPresented() when partnerTurnPresented != null:
return partnerTurnPresented(_that.turnId);case PartnerSpeechRequested() when partnerSpeechRequested != null:
return partnerSpeechRequested(_that.turnId);case PartnerSpeechCompleted() when partnerSpeechCompleted != null:
return partnerSpeechCompleted(_that.turnId);case PartnerSpeechFailed() when partnerSpeechFailed != null:
return partnerSpeechFailed(_that.turnId);case LearnerTurnActivated() when learnerTurnActivated != null:
return learnerTurnActivated(_that.turnId);case DialogueRecordingStarted() when recordingStarted != null:
return recordingStarted();case DialogueRecordingStopped() when recordingStopped != null:
return recordingStopped();case DialogueRecordingCancelled() when recordingCancelled != null:
return recordingCancelled();case DialogueAssessmentSubmitted() when assessmentSubmitted != null:
return assessmentSubmitted();case PronunciationDialogueSessionAssessmentSucceeded() when assessmentSucceeded != null:
return assessmentSucceeded(_that.assessment);case DialogueAssessmentFailed() when assessmentFailed != null:
return assessmentFailed(_that.error);case QuickFeedbackDetailsRequested() when quickFeedbackDetailsRequested != null:
return quickFeedbackDetailsRequested();case RetryCurrentTurnRequested() when retryCurrentTurnRequested != null:
return retryCurrentTurnRequested();case ContinueRequested() when continueRequested != null:
return continueRequested();case RestartDialogueRequested() when restartDialogueRequested != null:
return restartDialogueRequested();case WeakTurnSelected() when weakTurnSelected != null:
return weakTurnSelected(_that.turnId);case _:
  return null;

}
}

}

/// @nodoc


class PronunciationDialogueSessionStarted implements PronunciationDialogueSessionEvent {
  const PronunciationDialogueSessionStarted(this.dialogueId);
  

 final  String dialogueId;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueSessionStartedCopyWith<PronunciationDialogueSessionStarted> get copyWith => _$PronunciationDialogueSessionStartedCopyWithImpl<PronunciationDialogueSessionStarted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueSessionStarted&&(identical(other.dialogueId, dialogueId) || other.dialogueId == dialogueId));
}


@override
int get hashCode => Object.hash(runtimeType,dialogueId);

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.started(dialogueId: $dialogueId)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueSessionStartedCopyWith<$Res> implements $PronunciationDialogueSessionEventCopyWith<$Res> {
  factory $PronunciationDialogueSessionStartedCopyWith(PronunciationDialogueSessionStarted value, $Res Function(PronunciationDialogueSessionStarted) _then) = _$PronunciationDialogueSessionStartedCopyWithImpl;
@useResult
$Res call({
 String dialogueId
});




}
/// @nodoc
class _$PronunciationDialogueSessionStartedCopyWithImpl<$Res>
    implements $PronunciationDialogueSessionStartedCopyWith<$Res> {
  _$PronunciationDialogueSessionStartedCopyWithImpl(this._self, this._then);

  final PronunciationDialogueSessionStarted _self;
  final $Res Function(PronunciationDialogueSessionStarted) _then;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? dialogueId = null,}) {
  return _then(PronunciationDialogueSessionStarted(
null == dialogueId ? _self.dialogueId : dialogueId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PronunciationDialogueSessionResumed implements PronunciationDialogueSessionEvent {
  const PronunciationDialogueSessionResumed(this.dialogueId);
  

 final  String dialogueId;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueSessionResumedCopyWith<PronunciationDialogueSessionResumed> get copyWith => _$PronunciationDialogueSessionResumedCopyWithImpl<PronunciationDialogueSessionResumed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueSessionResumed&&(identical(other.dialogueId, dialogueId) || other.dialogueId == dialogueId));
}


@override
int get hashCode => Object.hash(runtimeType,dialogueId);

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.resumed(dialogueId: $dialogueId)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueSessionResumedCopyWith<$Res> implements $PronunciationDialogueSessionEventCopyWith<$Res> {
  factory $PronunciationDialogueSessionResumedCopyWith(PronunciationDialogueSessionResumed value, $Res Function(PronunciationDialogueSessionResumed) _then) = _$PronunciationDialogueSessionResumedCopyWithImpl;
@useResult
$Res call({
 String dialogueId
});




}
/// @nodoc
class _$PronunciationDialogueSessionResumedCopyWithImpl<$Res>
    implements $PronunciationDialogueSessionResumedCopyWith<$Res> {
  _$PronunciationDialogueSessionResumedCopyWithImpl(this._self, this._then);

  final PronunciationDialogueSessionResumed _self;
  final $Res Function(PronunciationDialogueSessionResumed) _then;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? dialogueId = null,}) {
  return _then(PronunciationDialogueSessionResumed(
null == dialogueId ? _self.dialogueId : dialogueId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PartnerTurnPresented implements PronunciationDialogueSessionEvent {
  const PartnerTurnPresented(this.turnId);
  

 final  String turnId;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerTurnPresentedCopyWith<PartnerTurnPresented> get copyWith => _$PartnerTurnPresentedCopyWithImpl<PartnerTurnPresented>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerTurnPresented&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode => Object.hash(runtimeType,turnId);

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.partnerTurnPresented(turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $PartnerTurnPresentedCopyWith<$Res> implements $PronunciationDialogueSessionEventCopyWith<$Res> {
  factory $PartnerTurnPresentedCopyWith(PartnerTurnPresented value, $Res Function(PartnerTurnPresented) _then) = _$PartnerTurnPresentedCopyWithImpl;
@useResult
$Res call({
 String turnId
});




}
/// @nodoc
class _$PartnerTurnPresentedCopyWithImpl<$Res>
    implements $PartnerTurnPresentedCopyWith<$Res> {
  _$PartnerTurnPresentedCopyWithImpl(this._self, this._then);

  final PartnerTurnPresented _self;
  final $Res Function(PartnerTurnPresented) _then;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? turnId = null,}) {
  return _then(PartnerTurnPresented(
null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PartnerSpeechRequested implements PronunciationDialogueSessionEvent {
  const PartnerSpeechRequested(this.turnId);
  

 final  String turnId;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerSpeechRequestedCopyWith<PartnerSpeechRequested> get copyWith => _$PartnerSpeechRequestedCopyWithImpl<PartnerSpeechRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerSpeechRequested&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode => Object.hash(runtimeType,turnId);

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.partnerSpeechRequested(turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $PartnerSpeechRequestedCopyWith<$Res> implements $PronunciationDialogueSessionEventCopyWith<$Res> {
  factory $PartnerSpeechRequestedCopyWith(PartnerSpeechRequested value, $Res Function(PartnerSpeechRequested) _then) = _$PartnerSpeechRequestedCopyWithImpl;
@useResult
$Res call({
 String turnId
});




}
/// @nodoc
class _$PartnerSpeechRequestedCopyWithImpl<$Res>
    implements $PartnerSpeechRequestedCopyWith<$Res> {
  _$PartnerSpeechRequestedCopyWithImpl(this._self, this._then);

  final PartnerSpeechRequested _self;
  final $Res Function(PartnerSpeechRequested) _then;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? turnId = null,}) {
  return _then(PartnerSpeechRequested(
null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PartnerSpeechCompleted implements PronunciationDialogueSessionEvent {
  const PartnerSpeechCompleted(this.turnId);
  

 final  String turnId;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerSpeechCompletedCopyWith<PartnerSpeechCompleted> get copyWith => _$PartnerSpeechCompletedCopyWithImpl<PartnerSpeechCompleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerSpeechCompleted&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode => Object.hash(runtimeType,turnId);

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.partnerSpeechCompleted(turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $PartnerSpeechCompletedCopyWith<$Res> implements $PronunciationDialogueSessionEventCopyWith<$Res> {
  factory $PartnerSpeechCompletedCopyWith(PartnerSpeechCompleted value, $Res Function(PartnerSpeechCompleted) _then) = _$PartnerSpeechCompletedCopyWithImpl;
@useResult
$Res call({
 String turnId
});




}
/// @nodoc
class _$PartnerSpeechCompletedCopyWithImpl<$Res>
    implements $PartnerSpeechCompletedCopyWith<$Res> {
  _$PartnerSpeechCompletedCopyWithImpl(this._self, this._then);

  final PartnerSpeechCompleted _self;
  final $Res Function(PartnerSpeechCompleted) _then;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? turnId = null,}) {
  return _then(PartnerSpeechCompleted(
null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PartnerSpeechFailed implements PronunciationDialogueSessionEvent {
  const PartnerSpeechFailed(this.turnId);
  

 final  String turnId;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerSpeechFailedCopyWith<PartnerSpeechFailed> get copyWith => _$PartnerSpeechFailedCopyWithImpl<PartnerSpeechFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerSpeechFailed&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode => Object.hash(runtimeType,turnId);

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.partnerSpeechFailed(turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $PartnerSpeechFailedCopyWith<$Res> implements $PronunciationDialogueSessionEventCopyWith<$Res> {
  factory $PartnerSpeechFailedCopyWith(PartnerSpeechFailed value, $Res Function(PartnerSpeechFailed) _then) = _$PartnerSpeechFailedCopyWithImpl;
@useResult
$Res call({
 String turnId
});




}
/// @nodoc
class _$PartnerSpeechFailedCopyWithImpl<$Res>
    implements $PartnerSpeechFailedCopyWith<$Res> {
  _$PartnerSpeechFailedCopyWithImpl(this._self, this._then);

  final PartnerSpeechFailed _self;
  final $Res Function(PartnerSpeechFailed) _then;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? turnId = null,}) {
  return _then(PartnerSpeechFailed(
null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class LearnerTurnActivated implements PronunciationDialogueSessionEvent {
  const LearnerTurnActivated(this.turnId);
  

 final  String turnId;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LearnerTurnActivatedCopyWith<LearnerTurnActivated> get copyWith => _$LearnerTurnActivatedCopyWithImpl<LearnerTurnActivated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LearnerTurnActivated&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode => Object.hash(runtimeType,turnId);

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.learnerTurnActivated(turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $LearnerTurnActivatedCopyWith<$Res> implements $PronunciationDialogueSessionEventCopyWith<$Res> {
  factory $LearnerTurnActivatedCopyWith(LearnerTurnActivated value, $Res Function(LearnerTurnActivated) _then) = _$LearnerTurnActivatedCopyWithImpl;
@useResult
$Res call({
 String turnId
});




}
/// @nodoc
class _$LearnerTurnActivatedCopyWithImpl<$Res>
    implements $LearnerTurnActivatedCopyWith<$Res> {
  _$LearnerTurnActivatedCopyWithImpl(this._self, this._then);

  final LearnerTurnActivated _self;
  final $Res Function(LearnerTurnActivated) _then;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? turnId = null,}) {
  return _then(LearnerTurnActivated(
null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class DialogueRecordingStarted implements PronunciationDialogueSessionEvent {
  const DialogueRecordingStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueRecordingStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.recordingStarted()';
}


}




/// @nodoc


class DialogueRecordingStopped implements PronunciationDialogueSessionEvent {
  const DialogueRecordingStopped();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueRecordingStopped);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.recordingStopped()';
}


}




/// @nodoc


class DialogueRecordingCancelled implements PronunciationDialogueSessionEvent {
  const DialogueRecordingCancelled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueRecordingCancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.recordingCancelled()';
}


}




/// @nodoc


class DialogueAssessmentSubmitted implements PronunciationDialogueSessionEvent {
  const DialogueAssessmentSubmitted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueAssessmentSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.assessmentSubmitted()';
}


}




/// @nodoc


class PronunciationDialogueSessionAssessmentSucceeded implements PronunciationDialogueSessionEvent {
  const PronunciationDialogueSessionAssessmentSucceeded(this.assessment);
  

 final  AssessmentResult assessment;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueSessionAssessmentSucceededCopyWith<PronunciationDialogueSessionAssessmentSucceeded> get copyWith => _$PronunciationDialogueSessionAssessmentSucceededCopyWithImpl<PronunciationDialogueSessionAssessmentSucceeded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueSessionAssessmentSucceeded&&(identical(other.assessment, assessment) || other.assessment == assessment));
}


@override
int get hashCode => Object.hash(runtimeType,assessment);

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.assessmentSucceeded(assessment: $assessment)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueSessionAssessmentSucceededCopyWith<$Res> implements $PronunciationDialogueSessionEventCopyWith<$Res> {
  factory $PronunciationDialogueSessionAssessmentSucceededCopyWith(PronunciationDialogueSessionAssessmentSucceeded value, $Res Function(PronunciationDialogueSessionAssessmentSucceeded) _then) = _$PronunciationDialogueSessionAssessmentSucceededCopyWithImpl;
@useResult
$Res call({
 AssessmentResult assessment
});




}
/// @nodoc
class _$PronunciationDialogueSessionAssessmentSucceededCopyWithImpl<$Res>
    implements $PronunciationDialogueSessionAssessmentSucceededCopyWith<$Res> {
  _$PronunciationDialogueSessionAssessmentSucceededCopyWithImpl(this._self, this._then);

  final PronunciationDialogueSessionAssessmentSucceeded _self;
  final $Res Function(PronunciationDialogueSessionAssessmentSucceeded) _then;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? assessment = null,}) {
  return _then(PronunciationDialogueSessionAssessmentSucceeded(
null == assessment ? _self.assessment : assessment // ignore: cast_nullable_to_non_nullable
as AssessmentResult,
  ));
}


}

/// @nodoc


class DialogueAssessmentFailed implements PronunciationDialogueSessionEvent {
  const DialogueAssessmentFailed(this.error);
  

 final  AppFailure error;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DialogueAssessmentFailedCopyWith<DialogueAssessmentFailed> get copyWith => _$DialogueAssessmentFailedCopyWithImpl<DialogueAssessmentFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueAssessmentFailed&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,error);

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.assessmentFailed(error: $error)';
}


}

/// @nodoc
abstract mixin class $DialogueAssessmentFailedCopyWith<$Res> implements $PronunciationDialogueSessionEventCopyWith<$Res> {
  factory $DialogueAssessmentFailedCopyWith(DialogueAssessmentFailed value, $Res Function(DialogueAssessmentFailed) _then) = _$DialogueAssessmentFailedCopyWithImpl;
@useResult
$Res call({
 AppFailure error
});




}
/// @nodoc
class _$DialogueAssessmentFailedCopyWithImpl<$Res>
    implements $DialogueAssessmentFailedCopyWith<$Res> {
  _$DialogueAssessmentFailedCopyWithImpl(this._self, this._then);

  final DialogueAssessmentFailed _self;
  final $Res Function(DialogueAssessmentFailed) _then;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(DialogueAssessmentFailed(
null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class QuickFeedbackDetailsRequested implements PronunciationDialogueSessionEvent {
  const QuickFeedbackDetailsRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuickFeedbackDetailsRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.quickFeedbackDetailsRequested()';
}


}




/// @nodoc


class RetryCurrentTurnRequested implements PronunciationDialogueSessionEvent {
  const RetryCurrentTurnRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RetryCurrentTurnRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.retryCurrentTurnRequested()';
}


}




/// @nodoc


class ContinueRequested implements PronunciationDialogueSessionEvent {
  const ContinueRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContinueRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.continueRequested()';
}


}




/// @nodoc


class RestartDialogueRequested implements PronunciationDialogueSessionEvent {
  const RestartDialogueRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestartDialogueRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.restartDialogueRequested()';
}


}




/// @nodoc


class WeakTurnSelected implements PronunciationDialogueSessionEvent {
  const WeakTurnSelected(this.turnId);
  

 final  String turnId;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeakTurnSelectedCopyWith<WeakTurnSelected> get copyWith => _$WeakTurnSelectedCopyWithImpl<WeakTurnSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeakTurnSelected&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode => Object.hash(runtimeType,turnId);

@override
String toString() {
  return 'PronunciationDialogueSessionEvent.weakTurnSelected(turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $WeakTurnSelectedCopyWith<$Res> implements $PronunciationDialogueSessionEventCopyWith<$Res> {
  factory $WeakTurnSelectedCopyWith(WeakTurnSelected value, $Res Function(WeakTurnSelected) _then) = _$WeakTurnSelectedCopyWithImpl;
@useResult
$Res call({
 String turnId
});




}
/// @nodoc
class _$WeakTurnSelectedCopyWithImpl<$Res>
    implements $WeakTurnSelectedCopyWith<$Res> {
  _$WeakTurnSelectedCopyWithImpl(this._self, this._then);

  final WeakTurnSelected _self;
  final $Res Function(WeakTurnSelected) _then;

/// Create a copy of PronunciationDialogueSessionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? turnId = null,}) {
  return _then(WeakTurnSelected(
null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
