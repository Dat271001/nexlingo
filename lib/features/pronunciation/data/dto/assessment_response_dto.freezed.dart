// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'assessment_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AssessmentResponseDto {

 String get attemptId; String get targetText; AssessmentModelDto get model; String get createdAt; int? get score; String? get classification; double? get confidence; ProbabilitiesResponseDto? get probabilities; ContentMatchResponseDto? get contentMatch; AudioQualityResponseDto? get audioQuality; int? get rawPronunciationScore; String? get rawPronunciationClassification; double? get rawPronunciationConfidence; ProbabilitiesResponseDto? get rawPronunciationProbabilities; int? get finalScore; String? get finalClassification; bool? get scoreValid; String? get scoreStatus; bool? get detailedFeedbackAvailable; String? get detailedFeedbackVersion; String? get detailedStatusThresholdVersion; DetailedFeedbackErrorResponseDto? get detailedFeedbackError; AlignmentResponseDto? get alignment; PhonemeAssessmentResponseDto? get phonemeAssessment; PracticeContextDto? get practiceContext; List<WordFeedbackResponseDto> get words;
/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssessmentResponseDtoCopyWith<AssessmentResponseDto> get copyWith => _$AssessmentResponseDtoCopyWithImpl<AssessmentResponseDto>(this as AssessmentResponseDto, _$identity);

  /// Serializes this AssessmentResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssessmentResponseDto&&(identical(other.attemptId, attemptId) || other.attemptId == attemptId)&&(identical(other.targetText, targetText) || other.targetText == targetText)&&(identical(other.model, model) || other.model == model)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.score, score) || other.score == score)&&(identical(other.classification, classification) || other.classification == classification)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.probabilities, probabilities) || other.probabilities == probabilities)&&(identical(other.contentMatch, contentMatch) || other.contentMatch == contentMatch)&&(identical(other.audioQuality, audioQuality) || other.audioQuality == audioQuality)&&(identical(other.rawPronunciationScore, rawPronunciationScore) || other.rawPronunciationScore == rawPronunciationScore)&&(identical(other.rawPronunciationClassification, rawPronunciationClassification) || other.rawPronunciationClassification == rawPronunciationClassification)&&(identical(other.rawPronunciationConfidence, rawPronunciationConfidence) || other.rawPronunciationConfidence == rawPronunciationConfidence)&&(identical(other.rawPronunciationProbabilities, rawPronunciationProbabilities) || other.rawPronunciationProbabilities == rawPronunciationProbabilities)&&(identical(other.finalScore, finalScore) || other.finalScore == finalScore)&&(identical(other.finalClassification, finalClassification) || other.finalClassification == finalClassification)&&(identical(other.scoreValid, scoreValid) || other.scoreValid == scoreValid)&&(identical(other.scoreStatus, scoreStatus) || other.scoreStatus == scoreStatus)&&(identical(other.detailedFeedbackAvailable, detailedFeedbackAvailable) || other.detailedFeedbackAvailable == detailedFeedbackAvailable)&&(identical(other.detailedFeedbackVersion, detailedFeedbackVersion) || other.detailedFeedbackVersion == detailedFeedbackVersion)&&(identical(other.detailedStatusThresholdVersion, detailedStatusThresholdVersion) || other.detailedStatusThresholdVersion == detailedStatusThresholdVersion)&&(identical(other.detailedFeedbackError, detailedFeedbackError) || other.detailedFeedbackError == detailedFeedbackError)&&(identical(other.alignment, alignment) || other.alignment == alignment)&&(identical(other.phonemeAssessment, phonemeAssessment) || other.phonemeAssessment == phonemeAssessment)&&(identical(other.practiceContext, practiceContext) || other.practiceContext == practiceContext)&&const DeepCollectionEquality().equals(other.words, words));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,attemptId,targetText,model,createdAt,score,classification,confidence,probabilities,contentMatch,audioQuality,rawPronunciationScore,rawPronunciationClassification,rawPronunciationConfidence,rawPronunciationProbabilities,finalScore,finalClassification,scoreValid,scoreStatus,detailedFeedbackAvailable,detailedFeedbackVersion,detailedStatusThresholdVersion,detailedFeedbackError,alignment,phonemeAssessment,practiceContext,const DeepCollectionEquality().hash(words)]);

@override
String toString() {
  return 'AssessmentResponseDto(attemptId: $attemptId, targetText: $targetText, model: $model, createdAt: $createdAt, score: $score, classification: $classification, confidence: $confidence, probabilities: $probabilities, contentMatch: $contentMatch, audioQuality: $audioQuality, rawPronunciationScore: $rawPronunciationScore, rawPronunciationClassification: $rawPronunciationClassification, rawPronunciationConfidence: $rawPronunciationConfidence, rawPronunciationProbabilities: $rawPronunciationProbabilities, finalScore: $finalScore, finalClassification: $finalClassification, scoreValid: $scoreValid, scoreStatus: $scoreStatus, detailedFeedbackAvailable: $detailedFeedbackAvailable, detailedFeedbackVersion: $detailedFeedbackVersion, detailedStatusThresholdVersion: $detailedStatusThresholdVersion, detailedFeedbackError: $detailedFeedbackError, alignment: $alignment, phonemeAssessment: $phonemeAssessment, practiceContext: $practiceContext, words: $words)';
}


}

/// @nodoc
abstract mixin class $AssessmentResponseDtoCopyWith<$Res>  {
  factory $AssessmentResponseDtoCopyWith(AssessmentResponseDto value, $Res Function(AssessmentResponseDto) _then) = _$AssessmentResponseDtoCopyWithImpl;
@useResult
$Res call({
 String attemptId, String targetText, AssessmentModelDto model, String createdAt, int? score, String? classification, double? confidence, ProbabilitiesResponseDto? probabilities, ContentMatchResponseDto? contentMatch, AudioQualityResponseDto? audioQuality, int? rawPronunciationScore, String? rawPronunciationClassification, double? rawPronunciationConfidence, ProbabilitiesResponseDto? rawPronunciationProbabilities, int? finalScore, String? finalClassification, bool? scoreValid, String? scoreStatus, bool? detailedFeedbackAvailable, String? detailedFeedbackVersion, String? detailedStatusThresholdVersion, DetailedFeedbackErrorResponseDto? detailedFeedbackError, AlignmentResponseDto? alignment, PhonemeAssessmentResponseDto? phonemeAssessment, PracticeContextDto? practiceContext, List<WordFeedbackResponseDto> words
});


$AssessmentModelDtoCopyWith<$Res> get model;$ProbabilitiesResponseDtoCopyWith<$Res>? get probabilities;$ContentMatchResponseDtoCopyWith<$Res>? get contentMatch;$AudioQualityResponseDtoCopyWith<$Res>? get audioQuality;$ProbabilitiesResponseDtoCopyWith<$Res>? get rawPronunciationProbabilities;$DetailedFeedbackErrorResponseDtoCopyWith<$Res>? get detailedFeedbackError;$AlignmentResponseDtoCopyWith<$Res>? get alignment;$PhonemeAssessmentResponseDtoCopyWith<$Res>? get phonemeAssessment;$PracticeContextDtoCopyWith<$Res>? get practiceContext;

}
/// @nodoc
class _$AssessmentResponseDtoCopyWithImpl<$Res>
    implements $AssessmentResponseDtoCopyWith<$Res> {
  _$AssessmentResponseDtoCopyWithImpl(this._self, this._then);

  final AssessmentResponseDto _self;
  final $Res Function(AssessmentResponseDto) _then;

/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attemptId = null,Object? targetText = null,Object? model = null,Object? createdAt = null,Object? score = freezed,Object? classification = freezed,Object? confidence = freezed,Object? probabilities = freezed,Object? contentMatch = freezed,Object? audioQuality = freezed,Object? rawPronunciationScore = freezed,Object? rawPronunciationClassification = freezed,Object? rawPronunciationConfidence = freezed,Object? rawPronunciationProbabilities = freezed,Object? finalScore = freezed,Object? finalClassification = freezed,Object? scoreValid = freezed,Object? scoreStatus = freezed,Object? detailedFeedbackAvailable = freezed,Object? detailedFeedbackVersion = freezed,Object? detailedStatusThresholdVersion = freezed,Object? detailedFeedbackError = freezed,Object? alignment = freezed,Object? phonemeAssessment = freezed,Object? practiceContext = freezed,Object? words = null,}) {
  return _then(_self.copyWith(
attemptId: null == attemptId ? _self.attemptId : attemptId // ignore: cast_nullable_to_non_nullable
as String,targetText: null == targetText ? _self.targetText : targetText // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as AssessmentModelDto,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,classification: freezed == classification ? _self.classification : classification // ignore: cast_nullable_to_non_nullable
as String?,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,probabilities: freezed == probabilities ? _self.probabilities : probabilities // ignore: cast_nullable_to_non_nullable
as ProbabilitiesResponseDto?,contentMatch: freezed == contentMatch ? _self.contentMatch : contentMatch // ignore: cast_nullable_to_non_nullable
as ContentMatchResponseDto?,audioQuality: freezed == audioQuality ? _self.audioQuality : audioQuality // ignore: cast_nullable_to_non_nullable
as AudioQualityResponseDto?,rawPronunciationScore: freezed == rawPronunciationScore ? _self.rawPronunciationScore : rawPronunciationScore // ignore: cast_nullable_to_non_nullable
as int?,rawPronunciationClassification: freezed == rawPronunciationClassification ? _self.rawPronunciationClassification : rawPronunciationClassification // ignore: cast_nullable_to_non_nullable
as String?,rawPronunciationConfidence: freezed == rawPronunciationConfidence ? _self.rawPronunciationConfidence : rawPronunciationConfidence // ignore: cast_nullable_to_non_nullable
as double?,rawPronunciationProbabilities: freezed == rawPronunciationProbabilities ? _self.rawPronunciationProbabilities : rawPronunciationProbabilities // ignore: cast_nullable_to_non_nullable
as ProbabilitiesResponseDto?,finalScore: freezed == finalScore ? _self.finalScore : finalScore // ignore: cast_nullable_to_non_nullable
as int?,finalClassification: freezed == finalClassification ? _self.finalClassification : finalClassification // ignore: cast_nullable_to_non_nullable
as String?,scoreValid: freezed == scoreValid ? _self.scoreValid : scoreValid // ignore: cast_nullable_to_non_nullable
as bool?,scoreStatus: freezed == scoreStatus ? _self.scoreStatus : scoreStatus // ignore: cast_nullable_to_non_nullable
as String?,detailedFeedbackAvailable: freezed == detailedFeedbackAvailable ? _self.detailedFeedbackAvailable : detailedFeedbackAvailable // ignore: cast_nullable_to_non_nullable
as bool?,detailedFeedbackVersion: freezed == detailedFeedbackVersion ? _self.detailedFeedbackVersion : detailedFeedbackVersion // ignore: cast_nullable_to_non_nullable
as String?,detailedStatusThresholdVersion: freezed == detailedStatusThresholdVersion ? _self.detailedStatusThresholdVersion : detailedStatusThresholdVersion // ignore: cast_nullable_to_non_nullable
as String?,detailedFeedbackError: freezed == detailedFeedbackError ? _self.detailedFeedbackError : detailedFeedbackError // ignore: cast_nullable_to_non_nullable
as DetailedFeedbackErrorResponseDto?,alignment: freezed == alignment ? _self.alignment : alignment // ignore: cast_nullable_to_non_nullable
as AlignmentResponseDto?,phonemeAssessment: freezed == phonemeAssessment ? _self.phonemeAssessment : phonemeAssessment // ignore: cast_nullable_to_non_nullable
as PhonemeAssessmentResponseDto?,practiceContext: freezed == practiceContext ? _self.practiceContext : practiceContext // ignore: cast_nullable_to_non_nullable
as PracticeContextDto?,words: null == words ? _self.words : words // ignore: cast_nullable_to_non_nullable
as List<WordFeedbackResponseDto>,
  ));
}
/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssessmentModelDtoCopyWith<$Res> get model {
  
  return $AssessmentModelDtoCopyWith<$Res>(_self.model, (value) {
    return _then(_self.copyWith(model: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProbabilitiesResponseDtoCopyWith<$Res>? get probabilities {
    if (_self.probabilities == null) {
    return null;
  }

  return $ProbabilitiesResponseDtoCopyWith<$Res>(_self.probabilities!, (value) {
    return _then(_self.copyWith(probabilities: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContentMatchResponseDtoCopyWith<$Res>? get contentMatch {
    if (_self.contentMatch == null) {
    return null;
  }

  return $ContentMatchResponseDtoCopyWith<$Res>(_self.contentMatch!, (value) {
    return _then(_self.copyWith(contentMatch: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AudioQualityResponseDtoCopyWith<$Res>? get audioQuality {
    if (_self.audioQuality == null) {
    return null;
  }

  return $AudioQualityResponseDtoCopyWith<$Res>(_self.audioQuality!, (value) {
    return _then(_self.copyWith(audioQuality: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProbabilitiesResponseDtoCopyWith<$Res>? get rawPronunciationProbabilities {
    if (_self.rawPronunciationProbabilities == null) {
    return null;
  }

  return $ProbabilitiesResponseDtoCopyWith<$Res>(_self.rawPronunciationProbabilities!, (value) {
    return _then(_self.copyWith(rawPronunciationProbabilities: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DetailedFeedbackErrorResponseDtoCopyWith<$Res>? get detailedFeedbackError {
    if (_self.detailedFeedbackError == null) {
    return null;
  }

  return $DetailedFeedbackErrorResponseDtoCopyWith<$Res>(_self.detailedFeedbackError!, (value) {
    return _then(_self.copyWith(detailedFeedbackError: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlignmentResponseDtoCopyWith<$Res>? get alignment {
    if (_self.alignment == null) {
    return null;
  }

  return $AlignmentResponseDtoCopyWith<$Res>(_self.alignment!, (value) {
    return _then(_self.copyWith(alignment: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhonemeAssessmentResponseDtoCopyWith<$Res>? get phonemeAssessment {
    if (_self.phonemeAssessment == null) {
    return null;
  }

  return $PhonemeAssessmentResponseDtoCopyWith<$Res>(_self.phonemeAssessment!, (value) {
    return _then(_self.copyWith(phonemeAssessment: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PracticeContextDtoCopyWith<$Res>? get practiceContext {
    if (_self.practiceContext == null) {
    return null;
  }

  return $PracticeContextDtoCopyWith<$Res>(_self.practiceContext!, (value) {
    return _then(_self.copyWith(practiceContext: value));
  });
}
}


/// Adds pattern-matching-related methods to [AssessmentResponseDto].
extension AssessmentResponseDtoPatterns on AssessmentResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssessmentResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssessmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssessmentResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _AssessmentResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssessmentResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _AssessmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String attemptId,  String targetText,  AssessmentModelDto model,  String createdAt,  int? score,  String? classification,  double? confidence,  ProbabilitiesResponseDto? probabilities,  ContentMatchResponseDto? contentMatch,  AudioQualityResponseDto? audioQuality,  int? rawPronunciationScore,  String? rawPronunciationClassification,  double? rawPronunciationConfidence,  ProbabilitiesResponseDto? rawPronunciationProbabilities,  int? finalScore,  String? finalClassification,  bool? scoreValid,  String? scoreStatus,  bool? detailedFeedbackAvailable,  String? detailedFeedbackVersion,  String? detailedStatusThresholdVersion,  DetailedFeedbackErrorResponseDto? detailedFeedbackError,  AlignmentResponseDto? alignment,  PhonemeAssessmentResponseDto? phonemeAssessment,  PracticeContextDto? practiceContext,  List<WordFeedbackResponseDto> words)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssessmentResponseDto() when $default != null:
return $default(_that.attemptId,_that.targetText,_that.model,_that.createdAt,_that.score,_that.classification,_that.confidence,_that.probabilities,_that.contentMatch,_that.audioQuality,_that.rawPronunciationScore,_that.rawPronunciationClassification,_that.rawPronunciationConfidence,_that.rawPronunciationProbabilities,_that.finalScore,_that.finalClassification,_that.scoreValid,_that.scoreStatus,_that.detailedFeedbackAvailable,_that.detailedFeedbackVersion,_that.detailedStatusThresholdVersion,_that.detailedFeedbackError,_that.alignment,_that.phonemeAssessment,_that.practiceContext,_that.words);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String attemptId,  String targetText,  AssessmentModelDto model,  String createdAt,  int? score,  String? classification,  double? confidence,  ProbabilitiesResponseDto? probabilities,  ContentMatchResponseDto? contentMatch,  AudioQualityResponseDto? audioQuality,  int? rawPronunciationScore,  String? rawPronunciationClassification,  double? rawPronunciationConfidence,  ProbabilitiesResponseDto? rawPronunciationProbabilities,  int? finalScore,  String? finalClassification,  bool? scoreValid,  String? scoreStatus,  bool? detailedFeedbackAvailable,  String? detailedFeedbackVersion,  String? detailedStatusThresholdVersion,  DetailedFeedbackErrorResponseDto? detailedFeedbackError,  AlignmentResponseDto? alignment,  PhonemeAssessmentResponseDto? phonemeAssessment,  PracticeContextDto? practiceContext,  List<WordFeedbackResponseDto> words)  $default,) {final _that = this;
switch (_that) {
case _AssessmentResponseDto():
return $default(_that.attemptId,_that.targetText,_that.model,_that.createdAt,_that.score,_that.classification,_that.confidence,_that.probabilities,_that.contentMatch,_that.audioQuality,_that.rawPronunciationScore,_that.rawPronunciationClassification,_that.rawPronunciationConfidence,_that.rawPronunciationProbabilities,_that.finalScore,_that.finalClassification,_that.scoreValid,_that.scoreStatus,_that.detailedFeedbackAvailable,_that.detailedFeedbackVersion,_that.detailedStatusThresholdVersion,_that.detailedFeedbackError,_that.alignment,_that.phonemeAssessment,_that.practiceContext,_that.words);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String attemptId,  String targetText,  AssessmentModelDto model,  String createdAt,  int? score,  String? classification,  double? confidence,  ProbabilitiesResponseDto? probabilities,  ContentMatchResponseDto? contentMatch,  AudioQualityResponseDto? audioQuality,  int? rawPronunciationScore,  String? rawPronunciationClassification,  double? rawPronunciationConfidence,  ProbabilitiesResponseDto? rawPronunciationProbabilities,  int? finalScore,  String? finalClassification,  bool? scoreValid,  String? scoreStatus,  bool? detailedFeedbackAvailable,  String? detailedFeedbackVersion,  String? detailedStatusThresholdVersion,  DetailedFeedbackErrorResponseDto? detailedFeedbackError,  AlignmentResponseDto? alignment,  PhonemeAssessmentResponseDto? phonemeAssessment,  PracticeContextDto? practiceContext,  List<WordFeedbackResponseDto> words)?  $default,) {final _that = this;
switch (_that) {
case _AssessmentResponseDto() when $default != null:
return $default(_that.attemptId,_that.targetText,_that.model,_that.createdAt,_that.score,_that.classification,_that.confidence,_that.probabilities,_that.contentMatch,_that.audioQuality,_that.rawPronunciationScore,_that.rawPronunciationClassification,_that.rawPronunciationConfidence,_that.rawPronunciationProbabilities,_that.finalScore,_that.finalClassification,_that.scoreValid,_that.scoreStatus,_that.detailedFeedbackAvailable,_that.detailedFeedbackVersion,_that.detailedStatusThresholdVersion,_that.detailedFeedbackError,_that.alignment,_that.phonemeAssessment,_that.practiceContext,_that.words);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssessmentResponseDto extends AssessmentResponseDto {
  const _AssessmentResponseDto({required this.attemptId, required this.targetText, required this.model, required this.createdAt, this.score, this.classification, this.confidence, this.probabilities, this.contentMatch, this.audioQuality, this.rawPronunciationScore, this.rawPronunciationClassification, this.rawPronunciationConfidence, this.rawPronunciationProbabilities, this.finalScore, this.finalClassification, this.scoreValid, this.scoreStatus, this.detailedFeedbackAvailable, this.detailedFeedbackVersion, this.detailedStatusThresholdVersion, this.detailedFeedbackError, this.alignment, this.phonemeAssessment, this.practiceContext, final  List<WordFeedbackResponseDto> words = const <WordFeedbackResponseDto>[]}): _words = words,super._();
  factory _AssessmentResponseDto.fromJson(Map<String, dynamic> json) => _$AssessmentResponseDtoFromJson(json);

@override final  String attemptId;
@override final  String targetText;
@override final  AssessmentModelDto model;
@override final  String createdAt;
@override final  int? score;
@override final  String? classification;
@override final  double? confidence;
@override final  ProbabilitiesResponseDto? probabilities;
@override final  ContentMatchResponseDto? contentMatch;
@override final  AudioQualityResponseDto? audioQuality;
@override final  int? rawPronunciationScore;
@override final  String? rawPronunciationClassification;
@override final  double? rawPronunciationConfidence;
@override final  ProbabilitiesResponseDto? rawPronunciationProbabilities;
@override final  int? finalScore;
@override final  String? finalClassification;
@override final  bool? scoreValid;
@override final  String? scoreStatus;
@override final  bool? detailedFeedbackAvailable;
@override final  String? detailedFeedbackVersion;
@override final  String? detailedStatusThresholdVersion;
@override final  DetailedFeedbackErrorResponseDto? detailedFeedbackError;
@override final  AlignmentResponseDto? alignment;
@override final  PhonemeAssessmentResponseDto? phonemeAssessment;
@override final  PracticeContextDto? practiceContext;
 final  List<WordFeedbackResponseDto> _words;
@override@JsonKey() List<WordFeedbackResponseDto> get words {
  if (_words is EqualUnmodifiableListView) return _words;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_words);
}


/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssessmentResponseDtoCopyWith<_AssessmentResponseDto> get copyWith => __$AssessmentResponseDtoCopyWithImpl<_AssessmentResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssessmentResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssessmentResponseDto&&(identical(other.attemptId, attemptId) || other.attemptId == attemptId)&&(identical(other.targetText, targetText) || other.targetText == targetText)&&(identical(other.model, model) || other.model == model)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.score, score) || other.score == score)&&(identical(other.classification, classification) || other.classification == classification)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.probabilities, probabilities) || other.probabilities == probabilities)&&(identical(other.contentMatch, contentMatch) || other.contentMatch == contentMatch)&&(identical(other.audioQuality, audioQuality) || other.audioQuality == audioQuality)&&(identical(other.rawPronunciationScore, rawPronunciationScore) || other.rawPronunciationScore == rawPronunciationScore)&&(identical(other.rawPronunciationClassification, rawPronunciationClassification) || other.rawPronunciationClassification == rawPronunciationClassification)&&(identical(other.rawPronunciationConfidence, rawPronunciationConfidence) || other.rawPronunciationConfidence == rawPronunciationConfidence)&&(identical(other.rawPronunciationProbabilities, rawPronunciationProbabilities) || other.rawPronunciationProbabilities == rawPronunciationProbabilities)&&(identical(other.finalScore, finalScore) || other.finalScore == finalScore)&&(identical(other.finalClassification, finalClassification) || other.finalClassification == finalClassification)&&(identical(other.scoreValid, scoreValid) || other.scoreValid == scoreValid)&&(identical(other.scoreStatus, scoreStatus) || other.scoreStatus == scoreStatus)&&(identical(other.detailedFeedbackAvailable, detailedFeedbackAvailable) || other.detailedFeedbackAvailable == detailedFeedbackAvailable)&&(identical(other.detailedFeedbackVersion, detailedFeedbackVersion) || other.detailedFeedbackVersion == detailedFeedbackVersion)&&(identical(other.detailedStatusThresholdVersion, detailedStatusThresholdVersion) || other.detailedStatusThresholdVersion == detailedStatusThresholdVersion)&&(identical(other.detailedFeedbackError, detailedFeedbackError) || other.detailedFeedbackError == detailedFeedbackError)&&(identical(other.alignment, alignment) || other.alignment == alignment)&&(identical(other.phonemeAssessment, phonemeAssessment) || other.phonemeAssessment == phonemeAssessment)&&(identical(other.practiceContext, practiceContext) || other.practiceContext == practiceContext)&&const DeepCollectionEquality().equals(other._words, _words));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,attemptId,targetText,model,createdAt,score,classification,confidence,probabilities,contentMatch,audioQuality,rawPronunciationScore,rawPronunciationClassification,rawPronunciationConfidence,rawPronunciationProbabilities,finalScore,finalClassification,scoreValid,scoreStatus,detailedFeedbackAvailable,detailedFeedbackVersion,detailedStatusThresholdVersion,detailedFeedbackError,alignment,phonemeAssessment,practiceContext,const DeepCollectionEquality().hash(_words)]);

@override
String toString() {
  return 'AssessmentResponseDto(attemptId: $attemptId, targetText: $targetText, model: $model, createdAt: $createdAt, score: $score, classification: $classification, confidence: $confidence, probabilities: $probabilities, contentMatch: $contentMatch, audioQuality: $audioQuality, rawPronunciationScore: $rawPronunciationScore, rawPronunciationClassification: $rawPronunciationClassification, rawPronunciationConfidence: $rawPronunciationConfidence, rawPronunciationProbabilities: $rawPronunciationProbabilities, finalScore: $finalScore, finalClassification: $finalClassification, scoreValid: $scoreValid, scoreStatus: $scoreStatus, detailedFeedbackAvailable: $detailedFeedbackAvailable, detailedFeedbackVersion: $detailedFeedbackVersion, detailedStatusThresholdVersion: $detailedStatusThresholdVersion, detailedFeedbackError: $detailedFeedbackError, alignment: $alignment, phonemeAssessment: $phonemeAssessment, practiceContext: $practiceContext, words: $words)';
}


}

/// @nodoc
abstract mixin class _$AssessmentResponseDtoCopyWith<$Res> implements $AssessmentResponseDtoCopyWith<$Res> {
  factory _$AssessmentResponseDtoCopyWith(_AssessmentResponseDto value, $Res Function(_AssessmentResponseDto) _then) = __$AssessmentResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String attemptId, String targetText, AssessmentModelDto model, String createdAt, int? score, String? classification, double? confidence, ProbabilitiesResponseDto? probabilities, ContentMatchResponseDto? contentMatch, AudioQualityResponseDto? audioQuality, int? rawPronunciationScore, String? rawPronunciationClassification, double? rawPronunciationConfidence, ProbabilitiesResponseDto? rawPronunciationProbabilities, int? finalScore, String? finalClassification, bool? scoreValid, String? scoreStatus, bool? detailedFeedbackAvailable, String? detailedFeedbackVersion, String? detailedStatusThresholdVersion, DetailedFeedbackErrorResponseDto? detailedFeedbackError, AlignmentResponseDto? alignment, PhonemeAssessmentResponseDto? phonemeAssessment, PracticeContextDto? practiceContext, List<WordFeedbackResponseDto> words
});


@override $AssessmentModelDtoCopyWith<$Res> get model;@override $ProbabilitiesResponseDtoCopyWith<$Res>? get probabilities;@override $ContentMatchResponseDtoCopyWith<$Res>? get contentMatch;@override $AudioQualityResponseDtoCopyWith<$Res>? get audioQuality;@override $ProbabilitiesResponseDtoCopyWith<$Res>? get rawPronunciationProbabilities;@override $DetailedFeedbackErrorResponseDtoCopyWith<$Res>? get detailedFeedbackError;@override $AlignmentResponseDtoCopyWith<$Res>? get alignment;@override $PhonemeAssessmentResponseDtoCopyWith<$Res>? get phonemeAssessment;@override $PracticeContextDtoCopyWith<$Res>? get practiceContext;

}
/// @nodoc
class __$AssessmentResponseDtoCopyWithImpl<$Res>
    implements _$AssessmentResponseDtoCopyWith<$Res> {
  __$AssessmentResponseDtoCopyWithImpl(this._self, this._then);

  final _AssessmentResponseDto _self;
  final $Res Function(_AssessmentResponseDto) _then;

/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attemptId = null,Object? targetText = null,Object? model = null,Object? createdAt = null,Object? score = freezed,Object? classification = freezed,Object? confidence = freezed,Object? probabilities = freezed,Object? contentMatch = freezed,Object? audioQuality = freezed,Object? rawPronunciationScore = freezed,Object? rawPronunciationClassification = freezed,Object? rawPronunciationConfidence = freezed,Object? rawPronunciationProbabilities = freezed,Object? finalScore = freezed,Object? finalClassification = freezed,Object? scoreValid = freezed,Object? scoreStatus = freezed,Object? detailedFeedbackAvailable = freezed,Object? detailedFeedbackVersion = freezed,Object? detailedStatusThresholdVersion = freezed,Object? detailedFeedbackError = freezed,Object? alignment = freezed,Object? phonemeAssessment = freezed,Object? practiceContext = freezed,Object? words = null,}) {
  return _then(_AssessmentResponseDto(
attemptId: null == attemptId ? _self.attemptId : attemptId // ignore: cast_nullable_to_non_nullable
as String,targetText: null == targetText ? _self.targetText : targetText // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as AssessmentModelDto,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,classification: freezed == classification ? _self.classification : classification // ignore: cast_nullable_to_non_nullable
as String?,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,probabilities: freezed == probabilities ? _self.probabilities : probabilities // ignore: cast_nullable_to_non_nullable
as ProbabilitiesResponseDto?,contentMatch: freezed == contentMatch ? _self.contentMatch : contentMatch // ignore: cast_nullable_to_non_nullable
as ContentMatchResponseDto?,audioQuality: freezed == audioQuality ? _self.audioQuality : audioQuality // ignore: cast_nullable_to_non_nullable
as AudioQualityResponseDto?,rawPronunciationScore: freezed == rawPronunciationScore ? _self.rawPronunciationScore : rawPronunciationScore // ignore: cast_nullable_to_non_nullable
as int?,rawPronunciationClassification: freezed == rawPronunciationClassification ? _self.rawPronunciationClassification : rawPronunciationClassification // ignore: cast_nullable_to_non_nullable
as String?,rawPronunciationConfidence: freezed == rawPronunciationConfidence ? _self.rawPronunciationConfidence : rawPronunciationConfidence // ignore: cast_nullable_to_non_nullable
as double?,rawPronunciationProbabilities: freezed == rawPronunciationProbabilities ? _self.rawPronunciationProbabilities : rawPronunciationProbabilities // ignore: cast_nullable_to_non_nullable
as ProbabilitiesResponseDto?,finalScore: freezed == finalScore ? _self.finalScore : finalScore // ignore: cast_nullable_to_non_nullable
as int?,finalClassification: freezed == finalClassification ? _self.finalClassification : finalClassification // ignore: cast_nullable_to_non_nullable
as String?,scoreValid: freezed == scoreValid ? _self.scoreValid : scoreValid // ignore: cast_nullable_to_non_nullable
as bool?,scoreStatus: freezed == scoreStatus ? _self.scoreStatus : scoreStatus // ignore: cast_nullable_to_non_nullable
as String?,detailedFeedbackAvailable: freezed == detailedFeedbackAvailable ? _self.detailedFeedbackAvailable : detailedFeedbackAvailable // ignore: cast_nullable_to_non_nullable
as bool?,detailedFeedbackVersion: freezed == detailedFeedbackVersion ? _self.detailedFeedbackVersion : detailedFeedbackVersion // ignore: cast_nullable_to_non_nullable
as String?,detailedStatusThresholdVersion: freezed == detailedStatusThresholdVersion ? _self.detailedStatusThresholdVersion : detailedStatusThresholdVersion // ignore: cast_nullable_to_non_nullable
as String?,detailedFeedbackError: freezed == detailedFeedbackError ? _self.detailedFeedbackError : detailedFeedbackError // ignore: cast_nullable_to_non_nullable
as DetailedFeedbackErrorResponseDto?,alignment: freezed == alignment ? _self.alignment : alignment // ignore: cast_nullable_to_non_nullable
as AlignmentResponseDto?,phonemeAssessment: freezed == phonemeAssessment ? _self.phonemeAssessment : phonemeAssessment // ignore: cast_nullable_to_non_nullable
as PhonemeAssessmentResponseDto?,practiceContext: freezed == practiceContext ? _self.practiceContext : practiceContext // ignore: cast_nullable_to_non_nullable
as PracticeContextDto?,words: null == words ? _self._words : words // ignore: cast_nullable_to_non_nullable
as List<WordFeedbackResponseDto>,
  ));
}

/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssessmentModelDtoCopyWith<$Res> get model {
  
  return $AssessmentModelDtoCopyWith<$Res>(_self.model, (value) {
    return _then(_self.copyWith(model: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProbabilitiesResponseDtoCopyWith<$Res>? get probabilities {
    if (_self.probabilities == null) {
    return null;
  }

  return $ProbabilitiesResponseDtoCopyWith<$Res>(_self.probabilities!, (value) {
    return _then(_self.copyWith(probabilities: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContentMatchResponseDtoCopyWith<$Res>? get contentMatch {
    if (_self.contentMatch == null) {
    return null;
  }

  return $ContentMatchResponseDtoCopyWith<$Res>(_self.contentMatch!, (value) {
    return _then(_self.copyWith(contentMatch: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AudioQualityResponseDtoCopyWith<$Res>? get audioQuality {
    if (_self.audioQuality == null) {
    return null;
  }

  return $AudioQualityResponseDtoCopyWith<$Res>(_self.audioQuality!, (value) {
    return _then(_self.copyWith(audioQuality: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProbabilitiesResponseDtoCopyWith<$Res>? get rawPronunciationProbabilities {
    if (_self.rawPronunciationProbabilities == null) {
    return null;
  }

  return $ProbabilitiesResponseDtoCopyWith<$Res>(_self.rawPronunciationProbabilities!, (value) {
    return _then(_self.copyWith(rawPronunciationProbabilities: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DetailedFeedbackErrorResponseDtoCopyWith<$Res>? get detailedFeedbackError {
    if (_self.detailedFeedbackError == null) {
    return null;
  }

  return $DetailedFeedbackErrorResponseDtoCopyWith<$Res>(_self.detailedFeedbackError!, (value) {
    return _then(_self.copyWith(detailedFeedbackError: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlignmentResponseDtoCopyWith<$Res>? get alignment {
    if (_self.alignment == null) {
    return null;
  }

  return $AlignmentResponseDtoCopyWith<$Res>(_self.alignment!, (value) {
    return _then(_self.copyWith(alignment: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhonemeAssessmentResponseDtoCopyWith<$Res>? get phonemeAssessment {
    if (_self.phonemeAssessment == null) {
    return null;
  }

  return $PhonemeAssessmentResponseDtoCopyWith<$Res>(_self.phonemeAssessment!, (value) {
    return _then(_self.copyWith(phonemeAssessment: value));
  });
}/// Create a copy of AssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PracticeContextDtoCopyWith<$Res>? get practiceContext {
    if (_self.practiceContext == null) {
    return null;
  }

  return $PracticeContextDtoCopyWith<$Res>(_self.practiceContext!, (value) {
    return _then(_self.copyWith(practiceContext: value));
  });
}
}

// dart format on
