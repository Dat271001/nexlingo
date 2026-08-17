// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_practice_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PronunciationPracticeEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationPracticeEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent()';
}


}

/// @nodoc
class $PronunciationPracticeEventCopyWith<$Res>  {
$PronunciationPracticeEventCopyWith(PronunciationPracticeEvent _, $Res Function(PronunciationPracticeEvent) __);
}


/// Adds pattern-matching-related methods to [PronunciationPracticeEvent].
extension PronunciationPracticeEventPatterns on PronunciationPracticeEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LoadExercise value)?  loadExercise,TResult Function( LoadDialogueTurn value)?  loadDialogueTurn,TResult Function( RequestMicrophonePermission value)?  requestMicrophonePermission,TResult Function( OpenAppSettings value)?  openAppSettings,TResult Function( StartRecording value)?  startRecording,TResult Function( StopRecording value)?  stopRecording,TResult Function( CancelRecording value)?  cancelRecording,TResult Function( PlayReferenceAudio value)?  playReferenceAudio,TResult Function( PlayRecording value)?  playRecording,TResult Function( PausePlayback value)?  pausePlayback,TResult Function( StopAudio value)?  stopAudio,TResult Function( PlaybackCompleted value)?  playbackCompleted,TResult Function( DiscardRecording value)?  discardRecording,TResult Function( RetakeRecording value)?  retakeRecording,TResult Function( SubmitAssessment value)?  submitAssessment,TResult Function( CancelUpload value)?  cancelUpload,TResult Function( RetryUpload value)?  retryUpload,TResult Function( StartNewAssessmentAfterFailure value)?  startNewAssessmentAfterFailure,TResult Function( UpdateRecordingDuration value)?  updateRecordingDuration,TResult Function( UpdateAmplitude value)?  updateAmplitude,TResult Function( UpdateUploadProgress value)?  updateUploadProgress,TResult Function( CompleteUpload value)?  completeUpload,TResult Function( AnalysisUpdated value)?  analysisUpdated,TResult Function( AnalysisFailed value)?  analysisFailed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LoadExercise() when loadExercise != null:
return loadExercise(_that);case LoadDialogueTurn() when loadDialogueTurn != null:
return loadDialogueTurn(_that);case RequestMicrophonePermission() when requestMicrophonePermission != null:
return requestMicrophonePermission(_that);case OpenAppSettings() when openAppSettings != null:
return openAppSettings(_that);case StartRecording() when startRecording != null:
return startRecording(_that);case StopRecording() when stopRecording != null:
return stopRecording(_that);case CancelRecording() when cancelRecording != null:
return cancelRecording(_that);case PlayReferenceAudio() when playReferenceAudio != null:
return playReferenceAudio(_that);case PlayRecording() when playRecording != null:
return playRecording(_that);case PausePlayback() when pausePlayback != null:
return pausePlayback(_that);case StopAudio() when stopAudio != null:
return stopAudio(_that);case PlaybackCompleted() when playbackCompleted != null:
return playbackCompleted(_that);case DiscardRecording() when discardRecording != null:
return discardRecording(_that);case RetakeRecording() when retakeRecording != null:
return retakeRecording(_that);case SubmitAssessment() when submitAssessment != null:
return submitAssessment(_that);case CancelUpload() when cancelUpload != null:
return cancelUpload(_that);case RetryUpload() when retryUpload != null:
return retryUpload(_that);case StartNewAssessmentAfterFailure() when startNewAssessmentAfterFailure != null:
return startNewAssessmentAfterFailure(_that);case UpdateRecordingDuration() when updateRecordingDuration != null:
return updateRecordingDuration(_that);case UpdateAmplitude() when updateAmplitude != null:
return updateAmplitude(_that);case UpdateUploadProgress() when updateUploadProgress != null:
return updateUploadProgress(_that);case CompleteUpload() when completeUpload != null:
return completeUpload(_that);case AnalysisUpdated() when analysisUpdated != null:
return analysisUpdated(_that);case AnalysisFailed() when analysisFailed != null:
return analysisFailed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LoadExercise value)  loadExercise,required TResult Function( LoadDialogueTurn value)  loadDialogueTurn,required TResult Function( RequestMicrophonePermission value)  requestMicrophonePermission,required TResult Function( OpenAppSettings value)  openAppSettings,required TResult Function( StartRecording value)  startRecording,required TResult Function( StopRecording value)  stopRecording,required TResult Function( CancelRecording value)  cancelRecording,required TResult Function( PlayReferenceAudio value)  playReferenceAudio,required TResult Function( PlayRecording value)  playRecording,required TResult Function( PausePlayback value)  pausePlayback,required TResult Function( StopAudio value)  stopAudio,required TResult Function( PlaybackCompleted value)  playbackCompleted,required TResult Function( DiscardRecording value)  discardRecording,required TResult Function( RetakeRecording value)  retakeRecording,required TResult Function( SubmitAssessment value)  submitAssessment,required TResult Function( CancelUpload value)  cancelUpload,required TResult Function( RetryUpload value)  retryUpload,required TResult Function( StartNewAssessmentAfterFailure value)  startNewAssessmentAfterFailure,required TResult Function( UpdateRecordingDuration value)  updateRecordingDuration,required TResult Function( UpdateAmplitude value)  updateAmplitude,required TResult Function( UpdateUploadProgress value)  updateUploadProgress,required TResult Function( CompleteUpload value)  completeUpload,required TResult Function( AnalysisUpdated value)  analysisUpdated,required TResult Function( AnalysisFailed value)  analysisFailed,}){
final _that = this;
switch (_that) {
case LoadExercise():
return loadExercise(_that);case LoadDialogueTurn():
return loadDialogueTurn(_that);case RequestMicrophonePermission():
return requestMicrophonePermission(_that);case OpenAppSettings():
return openAppSettings(_that);case StartRecording():
return startRecording(_that);case StopRecording():
return stopRecording(_that);case CancelRecording():
return cancelRecording(_that);case PlayReferenceAudio():
return playReferenceAudio(_that);case PlayRecording():
return playRecording(_that);case PausePlayback():
return pausePlayback(_that);case StopAudio():
return stopAudio(_that);case PlaybackCompleted():
return playbackCompleted(_that);case DiscardRecording():
return discardRecording(_that);case RetakeRecording():
return retakeRecording(_that);case SubmitAssessment():
return submitAssessment(_that);case CancelUpload():
return cancelUpload(_that);case RetryUpload():
return retryUpload(_that);case StartNewAssessmentAfterFailure():
return startNewAssessmentAfterFailure(_that);case UpdateRecordingDuration():
return updateRecordingDuration(_that);case UpdateAmplitude():
return updateAmplitude(_that);case UpdateUploadProgress():
return updateUploadProgress(_that);case CompleteUpload():
return completeUpload(_that);case AnalysisUpdated():
return analysisUpdated(_that);case AnalysisFailed():
return analysisFailed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LoadExercise value)?  loadExercise,TResult? Function( LoadDialogueTurn value)?  loadDialogueTurn,TResult? Function( RequestMicrophonePermission value)?  requestMicrophonePermission,TResult? Function( OpenAppSettings value)?  openAppSettings,TResult? Function( StartRecording value)?  startRecording,TResult? Function( StopRecording value)?  stopRecording,TResult? Function( CancelRecording value)?  cancelRecording,TResult? Function( PlayReferenceAudio value)?  playReferenceAudio,TResult? Function( PlayRecording value)?  playRecording,TResult? Function( PausePlayback value)?  pausePlayback,TResult? Function( StopAudio value)?  stopAudio,TResult? Function( PlaybackCompleted value)?  playbackCompleted,TResult? Function( DiscardRecording value)?  discardRecording,TResult? Function( RetakeRecording value)?  retakeRecording,TResult? Function( SubmitAssessment value)?  submitAssessment,TResult? Function( CancelUpload value)?  cancelUpload,TResult? Function( RetryUpload value)?  retryUpload,TResult? Function( StartNewAssessmentAfterFailure value)?  startNewAssessmentAfterFailure,TResult? Function( UpdateRecordingDuration value)?  updateRecordingDuration,TResult? Function( UpdateAmplitude value)?  updateAmplitude,TResult? Function( UpdateUploadProgress value)?  updateUploadProgress,TResult? Function( CompleteUpload value)?  completeUpload,TResult? Function( AnalysisUpdated value)?  analysisUpdated,TResult? Function( AnalysisFailed value)?  analysisFailed,}){
final _that = this;
switch (_that) {
case LoadExercise() when loadExercise != null:
return loadExercise(_that);case LoadDialogueTurn() when loadDialogueTurn != null:
return loadDialogueTurn(_that);case RequestMicrophonePermission() when requestMicrophonePermission != null:
return requestMicrophonePermission(_that);case OpenAppSettings() when openAppSettings != null:
return openAppSettings(_that);case StartRecording() when startRecording != null:
return startRecording(_that);case StopRecording() when stopRecording != null:
return stopRecording(_that);case CancelRecording() when cancelRecording != null:
return cancelRecording(_that);case PlayReferenceAudio() when playReferenceAudio != null:
return playReferenceAudio(_that);case PlayRecording() when playRecording != null:
return playRecording(_that);case PausePlayback() when pausePlayback != null:
return pausePlayback(_that);case StopAudio() when stopAudio != null:
return stopAudio(_that);case PlaybackCompleted() when playbackCompleted != null:
return playbackCompleted(_that);case DiscardRecording() when discardRecording != null:
return discardRecording(_that);case RetakeRecording() when retakeRecording != null:
return retakeRecording(_that);case SubmitAssessment() when submitAssessment != null:
return submitAssessment(_that);case CancelUpload() when cancelUpload != null:
return cancelUpload(_that);case RetryUpload() when retryUpload != null:
return retryUpload(_that);case StartNewAssessmentAfterFailure() when startNewAssessmentAfterFailure != null:
return startNewAssessmentAfterFailure(_that);case UpdateRecordingDuration() when updateRecordingDuration != null:
return updateRecordingDuration(_that);case UpdateAmplitude() when updateAmplitude != null:
return updateAmplitude(_that);case UpdateUploadProgress() when updateUploadProgress != null:
return updateUploadProgress(_that);case CompleteUpload() when completeUpload != null:
return completeUpload(_that);case AnalysisUpdated() when analysisUpdated != null:
return analysisUpdated(_that);case AnalysisFailed() when analysisFailed != null:
return analysisFailed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String exerciseId)?  loadExercise,TResult Function( String dialogueId,  String turnId)?  loadDialogueTurn,TResult Function()?  requestMicrophonePermission,TResult Function()?  openAppSettings,TResult Function()?  startRecording,TResult Function()?  stopRecording,TResult Function()?  cancelRecording,TResult Function()?  playReferenceAudio,TResult Function()?  playRecording,TResult Function()?  pausePlayback,TResult Function()?  stopAudio,TResult Function()?  playbackCompleted,TResult Function()?  discardRecording,TResult Function()?  retakeRecording,TResult Function()?  submitAssessment,TResult Function()?  cancelUpload,TResult Function()?  retryUpload,TResult Function()?  startNewAssessmentAfterFailure,TResult Function( Duration duration)?  updateRecordingDuration,TResult Function( double amplitude)?  updateAmplitude,TResult Function( int operationVersion,  double progress)?  updateUploadProgress,TResult Function( int operationVersion,  Result<AssessmentResult> result)?  completeUpload,TResult Function( AssessmentResult assessmentResult)?  analysisUpdated,TResult Function( String attemptId,  AppFailure failure)?  analysisFailed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LoadExercise() when loadExercise != null:
return loadExercise(_that.exerciseId);case LoadDialogueTurn() when loadDialogueTurn != null:
return loadDialogueTurn(_that.dialogueId,_that.turnId);case RequestMicrophonePermission() when requestMicrophonePermission != null:
return requestMicrophonePermission();case OpenAppSettings() when openAppSettings != null:
return openAppSettings();case StartRecording() when startRecording != null:
return startRecording();case StopRecording() when stopRecording != null:
return stopRecording();case CancelRecording() when cancelRecording != null:
return cancelRecording();case PlayReferenceAudio() when playReferenceAudio != null:
return playReferenceAudio();case PlayRecording() when playRecording != null:
return playRecording();case PausePlayback() when pausePlayback != null:
return pausePlayback();case StopAudio() when stopAudio != null:
return stopAudio();case PlaybackCompleted() when playbackCompleted != null:
return playbackCompleted();case DiscardRecording() when discardRecording != null:
return discardRecording();case RetakeRecording() when retakeRecording != null:
return retakeRecording();case SubmitAssessment() when submitAssessment != null:
return submitAssessment();case CancelUpload() when cancelUpload != null:
return cancelUpload();case RetryUpload() when retryUpload != null:
return retryUpload();case StartNewAssessmentAfterFailure() when startNewAssessmentAfterFailure != null:
return startNewAssessmentAfterFailure();case UpdateRecordingDuration() when updateRecordingDuration != null:
return updateRecordingDuration(_that.duration);case UpdateAmplitude() when updateAmplitude != null:
return updateAmplitude(_that.amplitude);case UpdateUploadProgress() when updateUploadProgress != null:
return updateUploadProgress(_that.operationVersion,_that.progress);case CompleteUpload() when completeUpload != null:
return completeUpload(_that.operationVersion,_that.result);case AnalysisUpdated() when analysisUpdated != null:
return analysisUpdated(_that.assessmentResult);case AnalysisFailed() when analysisFailed != null:
return analysisFailed(_that.attemptId,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String exerciseId)  loadExercise,required TResult Function( String dialogueId,  String turnId)  loadDialogueTurn,required TResult Function()  requestMicrophonePermission,required TResult Function()  openAppSettings,required TResult Function()  startRecording,required TResult Function()  stopRecording,required TResult Function()  cancelRecording,required TResult Function()  playReferenceAudio,required TResult Function()  playRecording,required TResult Function()  pausePlayback,required TResult Function()  stopAudio,required TResult Function()  playbackCompleted,required TResult Function()  discardRecording,required TResult Function()  retakeRecording,required TResult Function()  submitAssessment,required TResult Function()  cancelUpload,required TResult Function()  retryUpload,required TResult Function()  startNewAssessmentAfterFailure,required TResult Function( Duration duration)  updateRecordingDuration,required TResult Function( double amplitude)  updateAmplitude,required TResult Function( int operationVersion,  double progress)  updateUploadProgress,required TResult Function( int operationVersion,  Result<AssessmentResult> result)  completeUpload,required TResult Function( AssessmentResult assessmentResult)  analysisUpdated,required TResult Function( String attemptId,  AppFailure failure)  analysisFailed,}) {final _that = this;
switch (_that) {
case LoadExercise():
return loadExercise(_that.exerciseId);case LoadDialogueTurn():
return loadDialogueTurn(_that.dialogueId,_that.turnId);case RequestMicrophonePermission():
return requestMicrophonePermission();case OpenAppSettings():
return openAppSettings();case StartRecording():
return startRecording();case StopRecording():
return stopRecording();case CancelRecording():
return cancelRecording();case PlayReferenceAudio():
return playReferenceAudio();case PlayRecording():
return playRecording();case PausePlayback():
return pausePlayback();case StopAudio():
return stopAudio();case PlaybackCompleted():
return playbackCompleted();case DiscardRecording():
return discardRecording();case RetakeRecording():
return retakeRecording();case SubmitAssessment():
return submitAssessment();case CancelUpload():
return cancelUpload();case RetryUpload():
return retryUpload();case StartNewAssessmentAfterFailure():
return startNewAssessmentAfterFailure();case UpdateRecordingDuration():
return updateRecordingDuration(_that.duration);case UpdateAmplitude():
return updateAmplitude(_that.amplitude);case UpdateUploadProgress():
return updateUploadProgress(_that.operationVersion,_that.progress);case CompleteUpload():
return completeUpload(_that.operationVersion,_that.result);case AnalysisUpdated():
return analysisUpdated(_that.assessmentResult);case AnalysisFailed():
return analysisFailed(_that.attemptId,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String exerciseId)?  loadExercise,TResult? Function( String dialogueId,  String turnId)?  loadDialogueTurn,TResult? Function()?  requestMicrophonePermission,TResult? Function()?  openAppSettings,TResult? Function()?  startRecording,TResult? Function()?  stopRecording,TResult? Function()?  cancelRecording,TResult? Function()?  playReferenceAudio,TResult? Function()?  playRecording,TResult? Function()?  pausePlayback,TResult? Function()?  stopAudio,TResult? Function()?  playbackCompleted,TResult? Function()?  discardRecording,TResult? Function()?  retakeRecording,TResult? Function()?  submitAssessment,TResult? Function()?  cancelUpload,TResult? Function()?  retryUpload,TResult? Function()?  startNewAssessmentAfterFailure,TResult? Function( Duration duration)?  updateRecordingDuration,TResult? Function( double amplitude)?  updateAmplitude,TResult? Function( int operationVersion,  double progress)?  updateUploadProgress,TResult? Function( int operationVersion,  Result<AssessmentResult> result)?  completeUpload,TResult? Function( AssessmentResult assessmentResult)?  analysisUpdated,TResult? Function( String attemptId,  AppFailure failure)?  analysisFailed,}) {final _that = this;
switch (_that) {
case LoadExercise() when loadExercise != null:
return loadExercise(_that.exerciseId);case LoadDialogueTurn() when loadDialogueTurn != null:
return loadDialogueTurn(_that.dialogueId,_that.turnId);case RequestMicrophonePermission() when requestMicrophonePermission != null:
return requestMicrophonePermission();case OpenAppSettings() when openAppSettings != null:
return openAppSettings();case StartRecording() when startRecording != null:
return startRecording();case StopRecording() when stopRecording != null:
return stopRecording();case CancelRecording() when cancelRecording != null:
return cancelRecording();case PlayReferenceAudio() when playReferenceAudio != null:
return playReferenceAudio();case PlayRecording() when playRecording != null:
return playRecording();case PausePlayback() when pausePlayback != null:
return pausePlayback();case StopAudio() when stopAudio != null:
return stopAudio();case PlaybackCompleted() when playbackCompleted != null:
return playbackCompleted();case DiscardRecording() when discardRecording != null:
return discardRecording();case RetakeRecording() when retakeRecording != null:
return retakeRecording();case SubmitAssessment() when submitAssessment != null:
return submitAssessment();case CancelUpload() when cancelUpload != null:
return cancelUpload();case RetryUpload() when retryUpload != null:
return retryUpload();case StartNewAssessmentAfterFailure() when startNewAssessmentAfterFailure != null:
return startNewAssessmentAfterFailure();case UpdateRecordingDuration() when updateRecordingDuration != null:
return updateRecordingDuration(_that.duration);case UpdateAmplitude() when updateAmplitude != null:
return updateAmplitude(_that.amplitude);case UpdateUploadProgress() when updateUploadProgress != null:
return updateUploadProgress(_that.operationVersion,_that.progress);case CompleteUpload() when completeUpload != null:
return completeUpload(_that.operationVersion,_that.result);case AnalysisUpdated() when analysisUpdated != null:
return analysisUpdated(_that.assessmentResult);case AnalysisFailed() when analysisFailed != null:
return analysisFailed(_that.attemptId,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class LoadExercise implements PronunciationPracticeEvent {
  const LoadExercise(this.exerciseId);
  

 final  String exerciseId;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadExerciseCopyWith<LoadExercise> get copyWith => _$LoadExerciseCopyWithImpl<LoadExercise>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadExercise&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId));
}


@override
int get hashCode => Object.hash(runtimeType,exerciseId);

@override
String toString() {
  return 'PronunciationPracticeEvent.loadExercise(exerciseId: $exerciseId)';
}


}

/// @nodoc
abstract mixin class $LoadExerciseCopyWith<$Res> implements $PronunciationPracticeEventCopyWith<$Res> {
  factory $LoadExerciseCopyWith(LoadExercise value, $Res Function(LoadExercise) _then) = _$LoadExerciseCopyWithImpl;
@useResult
$Res call({
 String exerciseId
});




}
/// @nodoc
class _$LoadExerciseCopyWithImpl<$Res>
    implements $LoadExerciseCopyWith<$Res> {
  _$LoadExerciseCopyWithImpl(this._self, this._then);

  final LoadExercise _self;
  final $Res Function(LoadExercise) _then;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? exerciseId = null,}) {
  return _then(LoadExercise(
null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class LoadDialogueTurn implements PronunciationPracticeEvent {
  const LoadDialogueTurn({required this.dialogueId, required this.turnId});
  

 final  String dialogueId;
 final  String turnId;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadDialogueTurnCopyWith<LoadDialogueTurn> get copyWith => _$LoadDialogueTurnCopyWithImpl<LoadDialogueTurn>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadDialogueTurn&&(identical(other.dialogueId, dialogueId) || other.dialogueId == dialogueId)&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode => Object.hash(runtimeType,dialogueId,turnId);

@override
String toString() {
  return 'PronunciationPracticeEvent.loadDialogueTurn(dialogueId: $dialogueId, turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $LoadDialogueTurnCopyWith<$Res> implements $PronunciationPracticeEventCopyWith<$Res> {
  factory $LoadDialogueTurnCopyWith(LoadDialogueTurn value, $Res Function(LoadDialogueTurn) _then) = _$LoadDialogueTurnCopyWithImpl;
@useResult
$Res call({
 String dialogueId, String turnId
});




}
/// @nodoc
class _$LoadDialogueTurnCopyWithImpl<$Res>
    implements $LoadDialogueTurnCopyWith<$Res> {
  _$LoadDialogueTurnCopyWithImpl(this._self, this._then);

  final LoadDialogueTurn _self;
  final $Res Function(LoadDialogueTurn) _then;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? dialogueId = null,Object? turnId = null,}) {
  return _then(LoadDialogueTurn(
dialogueId: null == dialogueId ? _self.dialogueId : dialogueId // ignore: cast_nullable_to_non_nullable
as String,turnId: null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class RequestMicrophonePermission implements PronunciationPracticeEvent {
  const RequestMicrophonePermission();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestMicrophonePermission);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.requestMicrophonePermission()';
}


}




/// @nodoc


class OpenAppSettings implements PronunciationPracticeEvent {
  const OpenAppSettings();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenAppSettings);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.openAppSettings()';
}


}




/// @nodoc


class StartRecording implements PronunciationPracticeEvent {
  const StartRecording();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StartRecording);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.startRecording()';
}


}




/// @nodoc


class StopRecording implements PronunciationPracticeEvent {
  const StopRecording();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StopRecording);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.stopRecording()';
}


}




/// @nodoc


class CancelRecording implements PronunciationPracticeEvent {
  const CancelRecording();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelRecording);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.cancelRecording()';
}


}




/// @nodoc


class PlayReferenceAudio implements PronunciationPracticeEvent {
  const PlayReferenceAudio();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayReferenceAudio);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.playReferenceAudio()';
}


}




/// @nodoc


class PlayRecording implements PronunciationPracticeEvent {
  const PlayRecording();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayRecording);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.playRecording()';
}


}




/// @nodoc


class PausePlayback implements PronunciationPracticeEvent {
  const PausePlayback();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PausePlayback);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.pausePlayback()';
}


}




/// @nodoc


class StopAudio implements PronunciationPracticeEvent {
  const StopAudio();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StopAudio);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.stopAudio()';
}


}




/// @nodoc


class PlaybackCompleted implements PronunciationPracticeEvent {
  const PlaybackCompleted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaybackCompleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.playbackCompleted()';
}


}




/// @nodoc


class DiscardRecording implements PronunciationPracticeEvent {
  const DiscardRecording();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscardRecording);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.discardRecording()';
}


}




/// @nodoc


class RetakeRecording implements PronunciationPracticeEvent {
  const RetakeRecording();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RetakeRecording);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.retakeRecording()';
}


}




/// @nodoc


class SubmitAssessment implements PronunciationPracticeEvent {
  const SubmitAssessment();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitAssessment);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.submitAssessment()';
}


}




/// @nodoc


class CancelUpload implements PronunciationPracticeEvent {
  const CancelUpload();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelUpload);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.cancelUpload()';
}


}




/// @nodoc


class RetryUpload implements PronunciationPracticeEvent {
  const RetryUpload();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RetryUpload);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.retryUpload()';
}


}




/// @nodoc


class StartNewAssessmentAfterFailure implements PronunciationPracticeEvent {
  const StartNewAssessmentAfterFailure();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StartNewAssessmentAfterFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationPracticeEvent.startNewAssessmentAfterFailure()';
}


}




/// @nodoc


class UpdateRecordingDuration implements PronunciationPracticeEvent {
  const UpdateRecordingDuration(this.duration);
  

 final  Duration duration;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateRecordingDurationCopyWith<UpdateRecordingDuration> get copyWith => _$UpdateRecordingDurationCopyWithImpl<UpdateRecordingDuration>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateRecordingDuration&&(identical(other.duration, duration) || other.duration == duration));
}


@override
int get hashCode => Object.hash(runtimeType,duration);

@override
String toString() {
  return 'PronunciationPracticeEvent.updateRecordingDuration(duration: $duration)';
}


}

/// @nodoc
abstract mixin class $UpdateRecordingDurationCopyWith<$Res> implements $PronunciationPracticeEventCopyWith<$Res> {
  factory $UpdateRecordingDurationCopyWith(UpdateRecordingDuration value, $Res Function(UpdateRecordingDuration) _then) = _$UpdateRecordingDurationCopyWithImpl;
@useResult
$Res call({
 Duration duration
});




}
/// @nodoc
class _$UpdateRecordingDurationCopyWithImpl<$Res>
    implements $UpdateRecordingDurationCopyWith<$Res> {
  _$UpdateRecordingDurationCopyWithImpl(this._self, this._then);

  final UpdateRecordingDuration _self;
  final $Res Function(UpdateRecordingDuration) _then;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? duration = null,}) {
  return _then(UpdateRecordingDuration(
null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc


class UpdateAmplitude implements PronunciationPracticeEvent {
  const UpdateAmplitude(this.amplitude);
  

 final  double amplitude;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateAmplitudeCopyWith<UpdateAmplitude> get copyWith => _$UpdateAmplitudeCopyWithImpl<UpdateAmplitude>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateAmplitude&&(identical(other.amplitude, amplitude) || other.amplitude == amplitude));
}


@override
int get hashCode => Object.hash(runtimeType,amplitude);

@override
String toString() {
  return 'PronunciationPracticeEvent.updateAmplitude(amplitude: $amplitude)';
}


}

/// @nodoc
abstract mixin class $UpdateAmplitudeCopyWith<$Res> implements $PronunciationPracticeEventCopyWith<$Res> {
  factory $UpdateAmplitudeCopyWith(UpdateAmplitude value, $Res Function(UpdateAmplitude) _then) = _$UpdateAmplitudeCopyWithImpl;
@useResult
$Res call({
 double amplitude
});




}
/// @nodoc
class _$UpdateAmplitudeCopyWithImpl<$Res>
    implements $UpdateAmplitudeCopyWith<$Res> {
  _$UpdateAmplitudeCopyWithImpl(this._self, this._then);

  final UpdateAmplitude _self;
  final $Res Function(UpdateAmplitude) _then;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? amplitude = null,}) {
  return _then(UpdateAmplitude(
null == amplitude ? _self.amplitude : amplitude // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class UpdateUploadProgress implements PronunciationPracticeEvent {
  const UpdateUploadProgress(this.operationVersion, this.progress);
  

 final  int operationVersion;
 final  double progress;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateUploadProgressCopyWith<UpdateUploadProgress> get copyWith => _$UpdateUploadProgressCopyWithImpl<UpdateUploadProgress>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateUploadProgress&&(identical(other.operationVersion, operationVersion) || other.operationVersion == operationVersion)&&(identical(other.progress, progress) || other.progress == progress));
}


@override
int get hashCode => Object.hash(runtimeType,operationVersion,progress);

@override
String toString() {
  return 'PronunciationPracticeEvent.updateUploadProgress(operationVersion: $operationVersion, progress: $progress)';
}


}

/// @nodoc
abstract mixin class $UpdateUploadProgressCopyWith<$Res> implements $PronunciationPracticeEventCopyWith<$Res> {
  factory $UpdateUploadProgressCopyWith(UpdateUploadProgress value, $Res Function(UpdateUploadProgress) _then) = _$UpdateUploadProgressCopyWithImpl;
@useResult
$Res call({
 int operationVersion, double progress
});




}
/// @nodoc
class _$UpdateUploadProgressCopyWithImpl<$Res>
    implements $UpdateUploadProgressCopyWith<$Res> {
  _$UpdateUploadProgressCopyWithImpl(this._self, this._then);

  final UpdateUploadProgress _self;
  final $Res Function(UpdateUploadProgress) _then;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? operationVersion = null,Object? progress = null,}) {
  return _then(UpdateUploadProgress(
null == operationVersion ? _self.operationVersion : operationVersion // ignore: cast_nullable_to_non_nullable
as int,null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class CompleteUpload implements PronunciationPracticeEvent {
  const CompleteUpload(this.operationVersion, this.result);
  

 final  int operationVersion;
 final  Result<AssessmentResult> result;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompleteUploadCopyWith<CompleteUpload> get copyWith => _$CompleteUploadCopyWithImpl<CompleteUpload>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompleteUpload&&(identical(other.operationVersion, operationVersion) || other.operationVersion == operationVersion)&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode => Object.hash(runtimeType,operationVersion,result);

@override
String toString() {
  return 'PronunciationPracticeEvent.completeUpload(operationVersion: $operationVersion, result: $result)';
}


}

/// @nodoc
abstract mixin class $CompleteUploadCopyWith<$Res> implements $PronunciationPracticeEventCopyWith<$Res> {
  factory $CompleteUploadCopyWith(CompleteUpload value, $Res Function(CompleteUpload) _then) = _$CompleteUploadCopyWithImpl;
@useResult
$Res call({
 int operationVersion, Result<AssessmentResult> result
});




}
/// @nodoc
class _$CompleteUploadCopyWithImpl<$Res>
    implements $CompleteUploadCopyWith<$Res> {
  _$CompleteUploadCopyWithImpl(this._self, this._then);

  final CompleteUpload _self;
  final $Res Function(CompleteUpload) _then;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? operationVersion = null,Object? result = null,}) {
  return _then(CompleteUpload(
null == operationVersion ? _self.operationVersion : operationVersion // ignore: cast_nullable_to_non_nullable
as int,null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as Result<AssessmentResult>,
  ));
}


}

/// @nodoc


class AnalysisUpdated implements PronunciationPracticeEvent {
  const AnalysisUpdated(this.assessmentResult);
  

 final  AssessmentResult assessmentResult;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnalysisUpdatedCopyWith<AnalysisUpdated> get copyWith => _$AnalysisUpdatedCopyWithImpl<AnalysisUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnalysisUpdated&&(identical(other.assessmentResult, assessmentResult) || other.assessmentResult == assessmentResult));
}


@override
int get hashCode => Object.hash(runtimeType,assessmentResult);

@override
String toString() {
  return 'PronunciationPracticeEvent.analysisUpdated(assessmentResult: $assessmentResult)';
}


}

/// @nodoc
abstract mixin class $AnalysisUpdatedCopyWith<$Res> implements $PronunciationPracticeEventCopyWith<$Res> {
  factory $AnalysisUpdatedCopyWith(AnalysisUpdated value, $Res Function(AnalysisUpdated) _then) = _$AnalysisUpdatedCopyWithImpl;
@useResult
$Res call({
 AssessmentResult assessmentResult
});




}
/// @nodoc
class _$AnalysisUpdatedCopyWithImpl<$Res>
    implements $AnalysisUpdatedCopyWith<$Res> {
  _$AnalysisUpdatedCopyWithImpl(this._self, this._then);

  final AnalysisUpdated _self;
  final $Res Function(AnalysisUpdated) _then;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? assessmentResult = null,}) {
  return _then(AnalysisUpdated(
null == assessmentResult ? _self.assessmentResult : assessmentResult // ignore: cast_nullable_to_non_nullable
as AssessmentResult,
  ));
}


}

/// @nodoc


class AnalysisFailed implements PronunciationPracticeEvent {
  const AnalysisFailed({required this.attemptId, required this.failure});
  

 final  String attemptId;
 final  AppFailure failure;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnalysisFailedCopyWith<AnalysisFailed> get copyWith => _$AnalysisFailedCopyWithImpl<AnalysisFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnalysisFailed&&(identical(other.attemptId, attemptId) || other.attemptId == attemptId)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,attemptId,failure);

@override
String toString() {
  return 'PronunciationPracticeEvent.analysisFailed(attemptId: $attemptId, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $AnalysisFailedCopyWith<$Res> implements $PronunciationPracticeEventCopyWith<$Res> {
  factory $AnalysisFailedCopyWith(AnalysisFailed value, $Res Function(AnalysisFailed) _then) = _$AnalysisFailedCopyWithImpl;
@useResult
$Res call({
 String attemptId, AppFailure failure
});




}
/// @nodoc
class _$AnalysisFailedCopyWithImpl<$Res>
    implements $AnalysisFailedCopyWith<$Res> {
  _$AnalysisFailedCopyWithImpl(this._self, this._then);

  final AnalysisFailed _self;
  final $Res Function(AnalysisFailed) _then;

/// Create a copy of PronunciationPracticeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? attemptId = null,Object? failure = null,}) {
  return _then(AnalysisFailed(
attemptId: null == attemptId ? _self.attemptId : attemptId // ignore: cast_nullable_to_non_nullable
as String,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
