// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_practice_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PronunciationPracticeState {

 PronunciationPracticeStatus get status; PronunciationExercise? get exercise; PronunciationPracticeTarget? get practiceTarget; RecordedAudio? get recordedAudio; AssessmentResult? get assessmentResult; Duration? get recordingDuration; double? get amplitude; double? get uploadProgress; AppFailure? get failure; MicrophonePermissionStatus? get permissionStatus; PronunciationSubmissionSession? get submissionSession; PronunciationFailureDetails? get failureDetails; bool get uploadCanBeCancelled; int get operationVersion;
/// Create a copy of PronunciationPracticeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationPracticeStateCopyWith<PronunciationPracticeState> get copyWith => _$PronunciationPracticeStateCopyWithImpl<PronunciationPracticeState>(this as PronunciationPracticeState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationPracticeState&&(identical(other.status, status) || other.status == status)&&(identical(other.exercise, exercise) || other.exercise == exercise)&&(identical(other.practiceTarget, practiceTarget) || other.practiceTarget == practiceTarget)&&(identical(other.recordedAudio, recordedAudio) || other.recordedAudio == recordedAudio)&&(identical(other.assessmentResult, assessmentResult) || other.assessmentResult == assessmentResult)&&(identical(other.recordingDuration, recordingDuration) || other.recordingDuration == recordingDuration)&&(identical(other.amplitude, amplitude) || other.amplitude == amplitude)&&(identical(other.uploadProgress, uploadProgress) || other.uploadProgress == uploadProgress)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.permissionStatus, permissionStatus) || other.permissionStatus == permissionStatus)&&(identical(other.submissionSession, submissionSession) || other.submissionSession == submissionSession)&&(identical(other.failureDetails, failureDetails) || other.failureDetails == failureDetails)&&(identical(other.uploadCanBeCancelled, uploadCanBeCancelled) || other.uploadCanBeCancelled == uploadCanBeCancelled)&&(identical(other.operationVersion, operationVersion) || other.operationVersion == operationVersion));
}


@override
int get hashCode => Object.hash(runtimeType,status,exercise,practiceTarget,recordedAudio,assessmentResult,recordingDuration,amplitude,uploadProgress,failure,permissionStatus,submissionSession,failureDetails,uploadCanBeCancelled,operationVersion);

@override
String toString() {
  return 'PronunciationPracticeState(status: $status, exercise: $exercise, practiceTarget: $practiceTarget, recordedAudio: $recordedAudio, assessmentResult: $assessmentResult, recordingDuration: $recordingDuration, amplitude: $amplitude, uploadProgress: $uploadProgress, failure: $failure, permissionStatus: $permissionStatus, submissionSession: $submissionSession, failureDetails: $failureDetails, uploadCanBeCancelled: $uploadCanBeCancelled, operationVersion: $operationVersion)';
}


}

/// @nodoc
abstract mixin class $PronunciationPracticeStateCopyWith<$Res>  {
  factory $PronunciationPracticeStateCopyWith(PronunciationPracticeState value, $Res Function(PronunciationPracticeState) _then) = _$PronunciationPracticeStateCopyWithImpl;
@useResult
$Res call({
 PronunciationPracticeStatus status, PronunciationExercise? exercise, PronunciationPracticeTarget? practiceTarget, RecordedAudio? recordedAudio, AssessmentResult? assessmentResult, Duration? recordingDuration, double? amplitude, double? uploadProgress, AppFailure? failure, MicrophonePermissionStatus? permissionStatus, PronunciationSubmissionSession? submissionSession, PronunciationFailureDetails? failureDetails, bool uploadCanBeCancelled, int operationVersion
});




}
/// @nodoc
class _$PronunciationPracticeStateCopyWithImpl<$Res>
    implements $PronunciationPracticeStateCopyWith<$Res> {
  _$PronunciationPracticeStateCopyWithImpl(this._self, this._then);

  final PronunciationPracticeState _self;
  final $Res Function(PronunciationPracticeState) _then;

/// Create a copy of PronunciationPracticeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? exercise = freezed,Object? practiceTarget = freezed,Object? recordedAudio = freezed,Object? assessmentResult = freezed,Object? recordingDuration = freezed,Object? amplitude = freezed,Object? uploadProgress = freezed,Object? failure = freezed,Object? permissionStatus = freezed,Object? submissionSession = freezed,Object? failureDetails = freezed,Object? uploadCanBeCancelled = null,Object? operationVersion = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PronunciationPracticeStatus,exercise: freezed == exercise ? _self.exercise : exercise // ignore: cast_nullable_to_non_nullable
as PronunciationExercise?,practiceTarget: freezed == practiceTarget ? _self.practiceTarget : practiceTarget // ignore: cast_nullable_to_non_nullable
as PronunciationPracticeTarget?,recordedAudio: freezed == recordedAudio ? _self.recordedAudio : recordedAudio // ignore: cast_nullable_to_non_nullable
as RecordedAudio?,assessmentResult: freezed == assessmentResult ? _self.assessmentResult : assessmentResult // ignore: cast_nullable_to_non_nullable
as AssessmentResult?,recordingDuration: freezed == recordingDuration ? _self.recordingDuration : recordingDuration // ignore: cast_nullable_to_non_nullable
as Duration?,amplitude: freezed == amplitude ? _self.amplitude : amplitude // ignore: cast_nullable_to_non_nullable
as double?,uploadProgress: freezed == uploadProgress ? _self.uploadProgress : uploadProgress // ignore: cast_nullable_to_non_nullable
as double?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,permissionStatus: freezed == permissionStatus ? _self.permissionStatus : permissionStatus // ignore: cast_nullable_to_non_nullable
as MicrophonePermissionStatus?,submissionSession: freezed == submissionSession ? _self.submissionSession : submissionSession // ignore: cast_nullable_to_non_nullable
as PronunciationSubmissionSession?,failureDetails: freezed == failureDetails ? _self.failureDetails : failureDetails // ignore: cast_nullable_to_non_nullable
as PronunciationFailureDetails?,uploadCanBeCancelled: null == uploadCanBeCancelled ? _self.uploadCanBeCancelled : uploadCanBeCancelled // ignore: cast_nullable_to_non_nullable
as bool,operationVersion: null == operationVersion ? _self.operationVersion : operationVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PronunciationPracticeState].
extension PronunciationPracticeStatePatterns on PronunciationPracticeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PronunciationPracticeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PronunciationPracticeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PronunciationPracticeState value)  $default,){
final _that = this;
switch (_that) {
case _PronunciationPracticeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PronunciationPracticeState value)?  $default,){
final _that = this;
switch (_that) {
case _PronunciationPracticeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PronunciationPracticeStatus status,  PronunciationExercise? exercise,  PronunciationPracticeTarget? practiceTarget,  RecordedAudio? recordedAudio,  AssessmentResult? assessmentResult,  Duration? recordingDuration,  double? amplitude,  double? uploadProgress,  AppFailure? failure,  MicrophonePermissionStatus? permissionStatus,  PronunciationSubmissionSession? submissionSession,  PronunciationFailureDetails? failureDetails,  bool uploadCanBeCancelled,  int operationVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PronunciationPracticeState() when $default != null:
return $default(_that.status,_that.exercise,_that.practiceTarget,_that.recordedAudio,_that.assessmentResult,_that.recordingDuration,_that.amplitude,_that.uploadProgress,_that.failure,_that.permissionStatus,_that.submissionSession,_that.failureDetails,_that.uploadCanBeCancelled,_that.operationVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PronunciationPracticeStatus status,  PronunciationExercise? exercise,  PronunciationPracticeTarget? practiceTarget,  RecordedAudio? recordedAudio,  AssessmentResult? assessmentResult,  Duration? recordingDuration,  double? amplitude,  double? uploadProgress,  AppFailure? failure,  MicrophonePermissionStatus? permissionStatus,  PronunciationSubmissionSession? submissionSession,  PronunciationFailureDetails? failureDetails,  bool uploadCanBeCancelled,  int operationVersion)  $default,) {final _that = this;
switch (_that) {
case _PronunciationPracticeState():
return $default(_that.status,_that.exercise,_that.practiceTarget,_that.recordedAudio,_that.assessmentResult,_that.recordingDuration,_that.amplitude,_that.uploadProgress,_that.failure,_that.permissionStatus,_that.submissionSession,_that.failureDetails,_that.uploadCanBeCancelled,_that.operationVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PronunciationPracticeStatus status,  PronunciationExercise? exercise,  PronunciationPracticeTarget? practiceTarget,  RecordedAudio? recordedAudio,  AssessmentResult? assessmentResult,  Duration? recordingDuration,  double? amplitude,  double? uploadProgress,  AppFailure? failure,  MicrophonePermissionStatus? permissionStatus,  PronunciationSubmissionSession? submissionSession,  PronunciationFailureDetails? failureDetails,  bool uploadCanBeCancelled,  int operationVersion)?  $default,) {final _that = this;
switch (_that) {
case _PronunciationPracticeState() when $default != null:
return $default(_that.status,_that.exercise,_that.practiceTarget,_that.recordedAudio,_that.assessmentResult,_that.recordingDuration,_that.amplitude,_that.uploadProgress,_that.failure,_that.permissionStatus,_that.submissionSession,_that.failureDetails,_that.uploadCanBeCancelled,_that.operationVersion);case _:
  return null;

}
}

}

/// @nodoc


class _PronunciationPracticeState extends PronunciationPracticeState {
  const _PronunciationPracticeState({this.status = PronunciationPracticeStatus.initial, this.exercise, this.practiceTarget, this.recordedAudio, this.assessmentResult, this.recordingDuration, this.amplitude, this.uploadProgress, this.failure, this.permissionStatus, this.submissionSession, this.failureDetails, this.uploadCanBeCancelled = false, this.operationVersion = 0}): super._();
  

@override@JsonKey() final  PronunciationPracticeStatus status;
@override final  PronunciationExercise? exercise;
@override final  PronunciationPracticeTarget? practiceTarget;
@override final  RecordedAudio? recordedAudio;
@override final  AssessmentResult? assessmentResult;
@override final  Duration? recordingDuration;
@override final  double? amplitude;
@override final  double? uploadProgress;
@override final  AppFailure? failure;
@override final  MicrophonePermissionStatus? permissionStatus;
@override final  PronunciationSubmissionSession? submissionSession;
@override final  PronunciationFailureDetails? failureDetails;
@override@JsonKey() final  bool uploadCanBeCancelled;
@override@JsonKey() final  int operationVersion;

/// Create a copy of PronunciationPracticeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PronunciationPracticeStateCopyWith<_PronunciationPracticeState> get copyWith => __$PronunciationPracticeStateCopyWithImpl<_PronunciationPracticeState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PronunciationPracticeState&&(identical(other.status, status) || other.status == status)&&(identical(other.exercise, exercise) || other.exercise == exercise)&&(identical(other.practiceTarget, practiceTarget) || other.practiceTarget == practiceTarget)&&(identical(other.recordedAudio, recordedAudio) || other.recordedAudio == recordedAudio)&&(identical(other.assessmentResult, assessmentResult) || other.assessmentResult == assessmentResult)&&(identical(other.recordingDuration, recordingDuration) || other.recordingDuration == recordingDuration)&&(identical(other.amplitude, amplitude) || other.amplitude == amplitude)&&(identical(other.uploadProgress, uploadProgress) || other.uploadProgress == uploadProgress)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.permissionStatus, permissionStatus) || other.permissionStatus == permissionStatus)&&(identical(other.submissionSession, submissionSession) || other.submissionSession == submissionSession)&&(identical(other.failureDetails, failureDetails) || other.failureDetails == failureDetails)&&(identical(other.uploadCanBeCancelled, uploadCanBeCancelled) || other.uploadCanBeCancelled == uploadCanBeCancelled)&&(identical(other.operationVersion, operationVersion) || other.operationVersion == operationVersion));
}


@override
int get hashCode => Object.hash(runtimeType,status,exercise,practiceTarget,recordedAudio,assessmentResult,recordingDuration,amplitude,uploadProgress,failure,permissionStatus,submissionSession,failureDetails,uploadCanBeCancelled,operationVersion);

@override
String toString() {
  return 'PronunciationPracticeState(status: $status, exercise: $exercise, practiceTarget: $practiceTarget, recordedAudio: $recordedAudio, assessmentResult: $assessmentResult, recordingDuration: $recordingDuration, amplitude: $amplitude, uploadProgress: $uploadProgress, failure: $failure, permissionStatus: $permissionStatus, submissionSession: $submissionSession, failureDetails: $failureDetails, uploadCanBeCancelled: $uploadCanBeCancelled, operationVersion: $operationVersion)';
}


}

/// @nodoc
abstract mixin class _$PronunciationPracticeStateCopyWith<$Res> implements $PronunciationPracticeStateCopyWith<$Res> {
  factory _$PronunciationPracticeStateCopyWith(_PronunciationPracticeState value, $Res Function(_PronunciationPracticeState) _then) = __$PronunciationPracticeStateCopyWithImpl;
@override @useResult
$Res call({
 PronunciationPracticeStatus status, PronunciationExercise? exercise, PronunciationPracticeTarget? practiceTarget, RecordedAudio? recordedAudio, AssessmentResult? assessmentResult, Duration? recordingDuration, double? amplitude, double? uploadProgress, AppFailure? failure, MicrophonePermissionStatus? permissionStatus, PronunciationSubmissionSession? submissionSession, PronunciationFailureDetails? failureDetails, bool uploadCanBeCancelled, int operationVersion
});




}
/// @nodoc
class __$PronunciationPracticeStateCopyWithImpl<$Res>
    implements _$PronunciationPracticeStateCopyWith<$Res> {
  __$PronunciationPracticeStateCopyWithImpl(this._self, this._then);

  final _PronunciationPracticeState _self;
  final $Res Function(_PronunciationPracticeState) _then;

/// Create a copy of PronunciationPracticeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? exercise = freezed,Object? practiceTarget = freezed,Object? recordedAudio = freezed,Object? assessmentResult = freezed,Object? recordingDuration = freezed,Object? amplitude = freezed,Object? uploadProgress = freezed,Object? failure = freezed,Object? permissionStatus = freezed,Object? submissionSession = freezed,Object? failureDetails = freezed,Object? uploadCanBeCancelled = null,Object? operationVersion = null,}) {
  return _then(_PronunciationPracticeState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PronunciationPracticeStatus,exercise: freezed == exercise ? _self.exercise : exercise // ignore: cast_nullable_to_non_nullable
as PronunciationExercise?,practiceTarget: freezed == practiceTarget ? _self.practiceTarget : practiceTarget // ignore: cast_nullable_to_non_nullable
as PronunciationPracticeTarget?,recordedAudio: freezed == recordedAudio ? _self.recordedAudio : recordedAudio // ignore: cast_nullable_to_non_nullable
as RecordedAudio?,assessmentResult: freezed == assessmentResult ? _self.assessmentResult : assessmentResult // ignore: cast_nullable_to_non_nullable
as AssessmentResult?,recordingDuration: freezed == recordingDuration ? _self.recordingDuration : recordingDuration // ignore: cast_nullable_to_non_nullable
as Duration?,amplitude: freezed == amplitude ? _self.amplitude : amplitude // ignore: cast_nullable_to_non_nullable
as double?,uploadProgress: freezed == uploadProgress ? _self.uploadProgress : uploadProgress // ignore: cast_nullable_to_non_nullable
as double?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,permissionStatus: freezed == permissionStatus ? _self.permissionStatus : permissionStatus // ignore: cast_nullable_to_non_nullable
as MicrophonePermissionStatus?,submissionSession: freezed == submissionSession ? _self.submissionSession : submissionSession // ignore: cast_nullable_to_non_nullable
as PronunciationSubmissionSession?,failureDetails: freezed == failureDetails ? _self.failureDetails : failureDetails // ignore: cast_nullable_to_non_nullable
as PronunciationFailureDetails?,uploadCanBeCancelled: null == uploadCanBeCancelled ? _self.uploadCanBeCancelled : uploadCanBeCancelled // ignore: cast_nullable_to_non_nullable
as bool,operationVersion: null == operationVersion ? _self.operationVersion : operationVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
