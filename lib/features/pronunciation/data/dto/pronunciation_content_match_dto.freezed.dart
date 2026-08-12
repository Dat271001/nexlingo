// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_content_match_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ContentMatchResponseDto {

 String get version; String get status; String get recognizedText; String get normalizedTargetText; String get normalizedRecognizedText; double get asrConfidence; double get alignmentConfidence; double get wordErrorRate; double get characterErrorRate; double get targetWordCoverage; double get matchedWordRatio; double get missingWordRatio; double get substitutionRatio; double get extraWordRatio; double get speechCoverage; List<WordOperationResponseDto> get wordOperations; List<MissingWordResponseDto> get missingWords; List<SubstitutedWordResponseDto> get substitutedWords; List<ExtraWordResponseDto> get extraWords;
/// Create a copy of ContentMatchResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentMatchResponseDtoCopyWith<ContentMatchResponseDto> get copyWith => _$ContentMatchResponseDtoCopyWithImpl<ContentMatchResponseDto>(this as ContentMatchResponseDto, _$identity);

  /// Serializes this ContentMatchResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentMatchResponseDto&&(identical(other.version, version) || other.version == version)&&(identical(other.status, status) || other.status == status)&&(identical(other.recognizedText, recognizedText) || other.recognizedText == recognizedText)&&(identical(other.normalizedTargetText, normalizedTargetText) || other.normalizedTargetText == normalizedTargetText)&&(identical(other.normalizedRecognizedText, normalizedRecognizedText) || other.normalizedRecognizedText == normalizedRecognizedText)&&(identical(other.asrConfidence, asrConfidence) || other.asrConfidence == asrConfidence)&&(identical(other.alignmentConfidence, alignmentConfidence) || other.alignmentConfidence == alignmentConfidence)&&(identical(other.wordErrorRate, wordErrorRate) || other.wordErrorRate == wordErrorRate)&&(identical(other.characterErrorRate, characterErrorRate) || other.characterErrorRate == characterErrorRate)&&(identical(other.targetWordCoverage, targetWordCoverage) || other.targetWordCoverage == targetWordCoverage)&&(identical(other.matchedWordRatio, matchedWordRatio) || other.matchedWordRatio == matchedWordRatio)&&(identical(other.missingWordRatio, missingWordRatio) || other.missingWordRatio == missingWordRatio)&&(identical(other.substitutionRatio, substitutionRatio) || other.substitutionRatio == substitutionRatio)&&(identical(other.extraWordRatio, extraWordRatio) || other.extraWordRatio == extraWordRatio)&&(identical(other.speechCoverage, speechCoverage) || other.speechCoverage == speechCoverage)&&const DeepCollectionEquality().equals(other.wordOperations, wordOperations)&&const DeepCollectionEquality().equals(other.missingWords, missingWords)&&const DeepCollectionEquality().equals(other.substitutedWords, substitutedWords)&&const DeepCollectionEquality().equals(other.extraWords, extraWords));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,version,status,recognizedText,normalizedTargetText,normalizedRecognizedText,asrConfidence,alignmentConfidence,wordErrorRate,characterErrorRate,targetWordCoverage,matchedWordRatio,missingWordRatio,substitutionRatio,extraWordRatio,speechCoverage,const DeepCollectionEquality().hash(wordOperations),const DeepCollectionEquality().hash(missingWords),const DeepCollectionEquality().hash(substitutedWords),const DeepCollectionEquality().hash(extraWords)]);

@override
String toString() {
  return 'ContentMatchResponseDto(version: $version, status: $status, recognizedText: $recognizedText, normalizedTargetText: $normalizedTargetText, normalizedRecognizedText: $normalizedRecognizedText, asrConfidence: $asrConfidence, alignmentConfidence: $alignmentConfidence, wordErrorRate: $wordErrorRate, characterErrorRate: $characterErrorRate, targetWordCoverage: $targetWordCoverage, matchedWordRatio: $matchedWordRatio, missingWordRatio: $missingWordRatio, substitutionRatio: $substitutionRatio, extraWordRatio: $extraWordRatio, speechCoverage: $speechCoverage, wordOperations: $wordOperations, missingWords: $missingWords, substitutedWords: $substitutedWords, extraWords: $extraWords)';
}


}

/// @nodoc
abstract mixin class $ContentMatchResponseDtoCopyWith<$Res>  {
  factory $ContentMatchResponseDtoCopyWith(ContentMatchResponseDto value, $Res Function(ContentMatchResponseDto) _then) = _$ContentMatchResponseDtoCopyWithImpl;
@useResult
$Res call({
 String version, String status, String recognizedText, String normalizedTargetText, String normalizedRecognizedText, double asrConfidence, double alignmentConfidence, double wordErrorRate, double characterErrorRate, double targetWordCoverage, double matchedWordRatio, double missingWordRatio, double substitutionRatio, double extraWordRatio, double speechCoverage, List<WordOperationResponseDto> wordOperations, List<MissingWordResponseDto> missingWords, List<SubstitutedWordResponseDto> substitutedWords, List<ExtraWordResponseDto> extraWords
});




}
/// @nodoc
class _$ContentMatchResponseDtoCopyWithImpl<$Res>
    implements $ContentMatchResponseDtoCopyWith<$Res> {
  _$ContentMatchResponseDtoCopyWithImpl(this._self, this._then);

  final ContentMatchResponseDto _self;
  final $Res Function(ContentMatchResponseDto) _then;

/// Create a copy of ContentMatchResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? status = null,Object? recognizedText = null,Object? normalizedTargetText = null,Object? normalizedRecognizedText = null,Object? asrConfidence = null,Object? alignmentConfidence = null,Object? wordErrorRate = null,Object? characterErrorRate = null,Object? targetWordCoverage = null,Object? matchedWordRatio = null,Object? missingWordRatio = null,Object? substitutionRatio = null,Object? extraWordRatio = null,Object? speechCoverage = null,Object? wordOperations = null,Object? missingWords = null,Object? substitutedWords = null,Object? extraWords = null,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,recognizedText: null == recognizedText ? _self.recognizedText : recognizedText // ignore: cast_nullable_to_non_nullable
as String,normalizedTargetText: null == normalizedTargetText ? _self.normalizedTargetText : normalizedTargetText // ignore: cast_nullable_to_non_nullable
as String,normalizedRecognizedText: null == normalizedRecognizedText ? _self.normalizedRecognizedText : normalizedRecognizedText // ignore: cast_nullable_to_non_nullable
as String,asrConfidence: null == asrConfidence ? _self.asrConfidence : asrConfidence // ignore: cast_nullable_to_non_nullable
as double,alignmentConfidence: null == alignmentConfidence ? _self.alignmentConfidence : alignmentConfidence // ignore: cast_nullable_to_non_nullable
as double,wordErrorRate: null == wordErrorRate ? _self.wordErrorRate : wordErrorRate // ignore: cast_nullable_to_non_nullable
as double,characterErrorRate: null == characterErrorRate ? _self.characterErrorRate : characterErrorRate // ignore: cast_nullable_to_non_nullable
as double,targetWordCoverage: null == targetWordCoverage ? _self.targetWordCoverage : targetWordCoverage // ignore: cast_nullable_to_non_nullable
as double,matchedWordRatio: null == matchedWordRatio ? _self.matchedWordRatio : matchedWordRatio // ignore: cast_nullable_to_non_nullable
as double,missingWordRatio: null == missingWordRatio ? _self.missingWordRatio : missingWordRatio // ignore: cast_nullable_to_non_nullable
as double,substitutionRatio: null == substitutionRatio ? _self.substitutionRatio : substitutionRatio // ignore: cast_nullable_to_non_nullable
as double,extraWordRatio: null == extraWordRatio ? _self.extraWordRatio : extraWordRatio // ignore: cast_nullable_to_non_nullable
as double,speechCoverage: null == speechCoverage ? _self.speechCoverage : speechCoverage // ignore: cast_nullable_to_non_nullable
as double,wordOperations: null == wordOperations ? _self.wordOperations : wordOperations // ignore: cast_nullable_to_non_nullable
as List<WordOperationResponseDto>,missingWords: null == missingWords ? _self.missingWords : missingWords // ignore: cast_nullable_to_non_nullable
as List<MissingWordResponseDto>,substitutedWords: null == substitutedWords ? _self.substitutedWords : substitutedWords // ignore: cast_nullable_to_non_nullable
as List<SubstitutedWordResponseDto>,extraWords: null == extraWords ? _self.extraWords : extraWords // ignore: cast_nullable_to_non_nullable
as List<ExtraWordResponseDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentMatchResponseDto].
extension ContentMatchResponseDtoPatterns on ContentMatchResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentMatchResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentMatchResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentMatchResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _ContentMatchResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentMatchResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ContentMatchResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String version,  String status,  String recognizedText,  String normalizedTargetText,  String normalizedRecognizedText,  double asrConfidence,  double alignmentConfidence,  double wordErrorRate,  double characterErrorRate,  double targetWordCoverage,  double matchedWordRatio,  double missingWordRatio,  double substitutionRatio,  double extraWordRatio,  double speechCoverage,  List<WordOperationResponseDto> wordOperations,  List<MissingWordResponseDto> missingWords,  List<SubstitutedWordResponseDto> substitutedWords,  List<ExtraWordResponseDto> extraWords)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentMatchResponseDto() when $default != null:
return $default(_that.version,_that.status,_that.recognizedText,_that.normalizedTargetText,_that.normalizedRecognizedText,_that.asrConfidence,_that.alignmentConfidence,_that.wordErrorRate,_that.characterErrorRate,_that.targetWordCoverage,_that.matchedWordRatio,_that.missingWordRatio,_that.substitutionRatio,_that.extraWordRatio,_that.speechCoverage,_that.wordOperations,_that.missingWords,_that.substitutedWords,_that.extraWords);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String version,  String status,  String recognizedText,  String normalizedTargetText,  String normalizedRecognizedText,  double asrConfidence,  double alignmentConfidence,  double wordErrorRate,  double characterErrorRate,  double targetWordCoverage,  double matchedWordRatio,  double missingWordRatio,  double substitutionRatio,  double extraWordRatio,  double speechCoverage,  List<WordOperationResponseDto> wordOperations,  List<MissingWordResponseDto> missingWords,  List<SubstitutedWordResponseDto> substitutedWords,  List<ExtraWordResponseDto> extraWords)  $default,) {final _that = this;
switch (_that) {
case _ContentMatchResponseDto():
return $default(_that.version,_that.status,_that.recognizedText,_that.normalizedTargetText,_that.normalizedRecognizedText,_that.asrConfidence,_that.alignmentConfidence,_that.wordErrorRate,_that.characterErrorRate,_that.targetWordCoverage,_that.matchedWordRatio,_that.missingWordRatio,_that.substitutionRatio,_that.extraWordRatio,_that.speechCoverage,_that.wordOperations,_that.missingWords,_that.substitutedWords,_that.extraWords);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String version,  String status,  String recognizedText,  String normalizedTargetText,  String normalizedRecognizedText,  double asrConfidence,  double alignmentConfidence,  double wordErrorRate,  double characterErrorRate,  double targetWordCoverage,  double matchedWordRatio,  double missingWordRatio,  double substitutionRatio,  double extraWordRatio,  double speechCoverage,  List<WordOperationResponseDto> wordOperations,  List<MissingWordResponseDto> missingWords,  List<SubstitutedWordResponseDto> substitutedWords,  List<ExtraWordResponseDto> extraWords)?  $default,) {final _that = this;
switch (_that) {
case _ContentMatchResponseDto() when $default != null:
return $default(_that.version,_that.status,_that.recognizedText,_that.normalizedTargetText,_that.normalizedRecognizedText,_that.asrConfidence,_that.alignmentConfidence,_that.wordErrorRate,_that.characterErrorRate,_that.targetWordCoverage,_that.matchedWordRatio,_that.missingWordRatio,_that.substitutionRatio,_that.extraWordRatio,_that.speechCoverage,_that.wordOperations,_that.missingWords,_that.substitutedWords,_that.extraWords);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentMatchResponseDto extends ContentMatchResponseDto {
  const _ContentMatchResponseDto({required this.version, required this.status, required this.recognizedText, required this.normalizedTargetText, required this.normalizedRecognizedText, required this.asrConfidence, required this.alignmentConfidence, required this.wordErrorRate, required this.characterErrorRate, required this.targetWordCoverage, required this.matchedWordRatio, required this.missingWordRatio, required this.substitutionRatio, required this.extraWordRatio, required this.speechCoverage, final  List<WordOperationResponseDto> wordOperations = const <WordOperationResponseDto>[], final  List<MissingWordResponseDto> missingWords = const <MissingWordResponseDto>[], final  List<SubstitutedWordResponseDto> substitutedWords = const <SubstitutedWordResponseDto>[], final  List<ExtraWordResponseDto> extraWords = const <ExtraWordResponseDto>[]}): _wordOperations = wordOperations,_missingWords = missingWords,_substitutedWords = substitutedWords,_extraWords = extraWords,super._();
  factory _ContentMatchResponseDto.fromJson(Map<String, dynamic> json) => _$ContentMatchResponseDtoFromJson(json);

@override final  String version;
@override final  String status;
@override final  String recognizedText;
@override final  String normalizedTargetText;
@override final  String normalizedRecognizedText;
@override final  double asrConfidence;
@override final  double alignmentConfidence;
@override final  double wordErrorRate;
@override final  double characterErrorRate;
@override final  double targetWordCoverage;
@override final  double matchedWordRatio;
@override final  double missingWordRatio;
@override final  double substitutionRatio;
@override final  double extraWordRatio;
@override final  double speechCoverage;
 final  List<WordOperationResponseDto> _wordOperations;
@override@JsonKey() List<WordOperationResponseDto> get wordOperations {
  if (_wordOperations is EqualUnmodifiableListView) return _wordOperations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_wordOperations);
}

 final  List<MissingWordResponseDto> _missingWords;
@override@JsonKey() List<MissingWordResponseDto> get missingWords {
  if (_missingWords is EqualUnmodifiableListView) return _missingWords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingWords);
}

 final  List<SubstitutedWordResponseDto> _substitutedWords;
@override@JsonKey() List<SubstitutedWordResponseDto> get substitutedWords {
  if (_substitutedWords is EqualUnmodifiableListView) return _substitutedWords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_substitutedWords);
}

 final  List<ExtraWordResponseDto> _extraWords;
@override@JsonKey() List<ExtraWordResponseDto> get extraWords {
  if (_extraWords is EqualUnmodifiableListView) return _extraWords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_extraWords);
}


/// Create a copy of ContentMatchResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentMatchResponseDtoCopyWith<_ContentMatchResponseDto> get copyWith => __$ContentMatchResponseDtoCopyWithImpl<_ContentMatchResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentMatchResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentMatchResponseDto&&(identical(other.version, version) || other.version == version)&&(identical(other.status, status) || other.status == status)&&(identical(other.recognizedText, recognizedText) || other.recognizedText == recognizedText)&&(identical(other.normalizedTargetText, normalizedTargetText) || other.normalizedTargetText == normalizedTargetText)&&(identical(other.normalizedRecognizedText, normalizedRecognizedText) || other.normalizedRecognizedText == normalizedRecognizedText)&&(identical(other.asrConfidence, asrConfidence) || other.asrConfidence == asrConfidence)&&(identical(other.alignmentConfidence, alignmentConfidence) || other.alignmentConfidence == alignmentConfidence)&&(identical(other.wordErrorRate, wordErrorRate) || other.wordErrorRate == wordErrorRate)&&(identical(other.characterErrorRate, characterErrorRate) || other.characterErrorRate == characterErrorRate)&&(identical(other.targetWordCoverage, targetWordCoverage) || other.targetWordCoverage == targetWordCoverage)&&(identical(other.matchedWordRatio, matchedWordRatio) || other.matchedWordRatio == matchedWordRatio)&&(identical(other.missingWordRatio, missingWordRatio) || other.missingWordRatio == missingWordRatio)&&(identical(other.substitutionRatio, substitutionRatio) || other.substitutionRatio == substitutionRatio)&&(identical(other.extraWordRatio, extraWordRatio) || other.extraWordRatio == extraWordRatio)&&(identical(other.speechCoverage, speechCoverage) || other.speechCoverage == speechCoverage)&&const DeepCollectionEquality().equals(other._wordOperations, _wordOperations)&&const DeepCollectionEquality().equals(other._missingWords, _missingWords)&&const DeepCollectionEquality().equals(other._substitutedWords, _substitutedWords)&&const DeepCollectionEquality().equals(other._extraWords, _extraWords));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,version,status,recognizedText,normalizedTargetText,normalizedRecognizedText,asrConfidence,alignmentConfidence,wordErrorRate,characterErrorRate,targetWordCoverage,matchedWordRatio,missingWordRatio,substitutionRatio,extraWordRatio,speechCoverage,const DeepCollectionEquality().hash(_wordOperations),const DeepCollectionEquality().hash(_missingWords),const DeepCollectionEquality().hash(_substitutedWords),const DeepCollectionEquality().hash(_extraWords)]);

@override
String toString() {
  return 'ContentMatchResponseDto(version: $version, status: $status, recognizedText: $recognizedText, normalizedTargetText: $normalizedTargetText, normalizedRecognizedText: $normalizedRecognizedText, asrConfidence: $asrConfidence, alignmentConfidence: $alignmentConfidence, wordErrorRate: $wordErrorRate, characterErrorRate: $characterErrorRate, targetWordCoverage: $targetWordCoverage, matchedWordRatio: $matchedWordRatio, missingWordRatio: $missingWordRatio, substitutionRatio: $substitutionRatio, extraWordRatio: $extraWordRatio, speechCoverage: $speechCoverage, wordOperations: $wordOperations, missingWords: $missingWords, substitutedWords: $substitutedWords, extraWords: $extraWords)';
}


}

/// @nodoc
abstract mixin class _$ContentMatchResponseDtoCopyWith<$Res> implements $ContentMatchResponseDtoCopyWith<$Res> {
  factory _$ContentMatchResponseDtoCopyWith(_ContentMatchResponseDto value, $Res Function(_ContentMatchResponseDto) _then) = __$ContentMatchResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String version, String status, String recognizedText, String normalizedTargetText, String normalizedRecognizedText, double asrConfidence, double alignmentConfidence, double wordErrorRate, double characterErrorRate, double targetWordCoverage, double matchedWordRatio, double missingWordRatio, double substitutionRatio, double extraWordRatio, double speechCoverage, List<WordOperationResponseDto> wordOperations, List<MissingWordResponseDto> missingWords, List<SubstitutedWordResponseDto> substitutedWords, List<ExtraWordResponseDto> extraWords
});




}
/// @nodoc
class __$ContentMatchResponseDtoCopyWithImpl<$Res>
    implements _$ContentMatchResponseDtoCopyWith<$Res> {
  __$ContentMatchResponseDtoCopyWithImpl(this._self, this._then);

  final _ContentMatchResponseDto _self;
  final $Res Function(_ContentMatchResponseDto) _then;

/// Create a copy of ContentMatchResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? status = null,Object? recognizedText = null,Object? normalizedTargetText = null,Object? normalizedRecognizedText = null,Object? asrConfidence = null,Object? alignmentConfidence = null,Object? wordErrorRate = null,Object? characterErrorRate = null,Object? targetWordCoverage = null,Object? matchedWordRatio = null,Object? missingWordRatio = null,Object? substitutionRatio = null,Object? extraWordRatio = null,Object? speechCoverage = null,Object? wordOperations = null,Object? missingWords = null,Object? substitutedWords = null,Object? extraWords = null,}) {
  return _then(_ContentMatchResponseDto(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,recognizedText: null == recognizedText ? _self.recognizedText : recognizedText // ignore: cast_nullable_to_non_nullable
as String,normalizedTargetText: null == normalizedTargetText ? _self.normalizedTargetText : normalizedTargetText // ignore: cast_nullable_to_non_nullable
as String,normalizedRecognizedText: null == normalizedRecognizedText ? _self.normalizedRecognizedText : normalizedRecognizedText // ignore: cast_nullable_to_non_nullable
as String,asrConfidence: null == asrConfidence ? _self.asrConfidence : asrConfidence // ignore: cast_nullable_to_non_nullable
as double,alignmentConfidence: null == alignmentConfidence ? _self.alignmentConfidence : alignmentConfidence // ignore: cast_nullable_to_non_nullable
as double,wordErrorRate: null == wordErrorRate ? _self.wordErrorRate : wordErrorRate // ignore: cast_nullable_to_non_nullable
as double,characterErrorRate: null == characterErrorRate ? _self.characterErrorRate : characterErrorRate // ignore: cast_nullable_to_non_nullable
as double,targetWordCoverage: null == targetWordCoverage ? _self.targetWordCoverage : targetWordCoverage // ignore: cast_nullable_to_non_nullable
as double,matchedWordRatio: null == matchedWordRatio ? _self.matchedWordRatio : matchedWordRatio // ignore: cast_nullable_to_non_nullable
as double,missingWordRatio: null == missingWordRatio ? _self.missingWordRatio : missingWordRatio // ignore: cast_nullable_to_non_nullable
as double,substitutionRatio: null == substitutionRatio ? _self.substitutionRatio : substitutionRatio // ignore: cast_nullable_to_non_nullable
as double,extraWordRatio: null == extraWordRatio ? _self.extraWordRatio : extraWordRatio // ignore: cast_nullable_to_non_nullable
as double,speechCoverage: null == speechCoverage ? _self.speechCoverage : speechCoverage // ignore: cast_nullable_to_non_nullable
as double,wordOperations: null == wordOperations ? _self._wordOperations : wordOperations // ignore: cast_nullable_to_non_nullable
as List<WordOperationResponseDto>,missingWords: null == missingWords ? _self._missingWords : missingWords // ignore: cast_nullable_to_non_nullable
as List<MissingWordResponseDto>,substitutedWords: null == substitutedWords ? _self._substitutedWords : substitutedWords // ignore: cast_nullable_to_non_nullable
as List<SubstitutedWordResponseDto>,extraWords: null == extraWords ? _self._extraWords : extraWords // ignore: cast_nullable_to_non_nullable
as List<ExtraWordResponseDto>,
  ));
}


}


/// @nodoc
mixin _$WordOperationResponseDto {

 String get kind; int? get targetIndex; String? get targetWord; int? get recognizedIndex; String? get recognizedWord;
/// Create a copy of WordOperationResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WordOperationResponseDtoCopyWith<WordOperationResponseDto> get copyWith => _$WordOperationResponseDtoCopyWithImpl<WordOperationResponseDto>(this as WordOperationResponseDto, _$identity);

  /// Serializes this WordOperationResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WordOperationResponseDto&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.targetIndex, targetIndex) || other.targetIndex == targetIndex)&&(identical(other.targetWord, targetWord) || other.targetWord == targetWord)&&(identical(other.recognizedIndex, recognizedIndex) || other.recognizedIndex == recognizedIndex)&&(identical(other.recognizedWord, recognizedWord) || other.recognizedWord == recognizedWord));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,kind,targetIndex,targetWord,recognizedIndex,recognizedWord);

@override
String toString() {
  return 'WordOperationResponseDto(kind: $kind, targetIndex: $targetIndex, targetWord: $targetWord, recognizedIndex: $recognizedIndex, recognizedWord: $recognizedWord)';
}


}

/// @nodoc
abstract mixin class $WordOperationResponseDtoCopyWith<$Res>  {
  factory $WordOperationResponseDtoCopyWith(WordOperationResponseDto value, $Res Function(WordOperationResponseDto) _then) = _$WordOperationResponseDtoCopyWithImpl;
@useResult
$Res call({
 String kind, int? targetIndex, String? targetWord, int? recognizedIndex, String? recognizedWord
});




}
/// @nodoc
class _$WordOperationResponseDtoCopyWithImpl<$Res>
    implements $WordOperationResponseDtoCopyWith<$Res> {
  _$WordOperationResponseDtoCopyWithImpl(this._self, this._then);

  final WordOperationResponseDto _self;
  final $Res Function(WordOperationResponseDto) _then;

/// Create a copy of WordOperationResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? targetIndex = freezed,Object? targetWord = freezed,Object? recognizedIndex = freezed,Object? recognizedWord = freezed,}) {
  return _then(_self.copyWith(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,targetIndex: freezed == targetIndex ? _self.targetIndex : targetIndex // ignore: cast_nullable_to_non_nullable
as int?,targetWord: freezed == targetWord ? _self.targetWord : targetWord // ignore: cast_nullable_to_non_nullable
as String?,recognizedIndex: freezed == recognizedIndex ? _self.recognizedIndex : recognizedIndex // ignore: cast_nullable_to_non_nullable
as int?,recognizedWord: freezed == recognizedWord ? _self.recognizedWord : recognizedWord // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WordOperationResponseDto].
extension WordOperationResponseDtoPatterns on WordOperationResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WordOperationResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WordOperationResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WordOperationResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _WordOperationResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WordOperationResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _WordOperationResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind,  int? targetIndex,  String? targetWord,  int? recognizedIndex,  String? recognizedWord)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WordOperationResponseDto() when $default != null:
return $default(_that.kind,_that.targetIndex,_that.targetWord,_that.recognizedIndex,_that.recognizedWord);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind,  int? targetIndex,  String? targetWord,  int? recognizedIndex,  String? recognizedWord)  $default,) {final _that = this;
switch (_that) {
case _WordOperationResponseDto():
return $default(_that.kind,_that.targetIndex,_that.targetWord,_that.recognizedIndex,_that.recognizedWord);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind,  int? targetIndex,  String? targetWord,  int? recognizedIndex,  String? recognizedWord)?  $default,) {final _that = this;
switch (_that) {
case _WordOperationResponseDto() when $default != null:
return $default(_that.kind,_that.targetIndex,_that.targetWord,_that.recognizedIndex,_that.recognizedWord);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WordOperationResponseDto extends WordOperationResponseDto {
  const _WordOperationResponseDto({required this.kind, this.targetIndex, this.targetWord, this.recognizedIndex, this.recognizedWord}): super._();
  factory _WordOperationResponseDto.fromJson(Map<String, dynamic> json) => _$WordOperationResponseDtoFromJson(json);

@override final  String kind;
@override final  int? targetIndex;
@override final  String? targetWord;
@override final  int? recognizedIndex;
@override final  String? recognizedWord;

/// Create a copy of WordOperationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WordOperationResponseDtoCopyWith<_WordOperationResponseDto> get copyWith => __$WordOperationResponseDtoCopyWithImpl<_WordOperationResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WordOperationResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WordOperationResponseDto&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.targetIndex, targetIndex) || other.targetIndex == targetIndex)&&(identical(other.targetWord, targetWord) || other.targetWord == targetWord)&&(identical(other.recognizedIndex, recognizedIndex) || other.recognizedIndex == recognizedIndex)&&(identical(other.recognizedWord, recognizedWord) || other.recognizedWord == recognizedWord));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,kind,targetIndex,targetWord,recognizedIndex,recognizedWord);

@override
String toString() {
  return 'WordOperationResponseDto(kind: $kind, targetIndex: $targetIndex, targetWord: $targetWord, recognizedIndex: $recognizedIndex, recognizedWord: $recognizedWord)';
}


}

/// @nodoc
abstract mixin class _$WordOperationResponseDtoCopyWith<$Res> implements $WordOperationResponseDtoCopyWith<$Res> {
  factory _$WordOperationResponseDtoCopyWith(_WordOperationResponseDto value, $Res Function(_WordOperationResponseDto) _then) = __$WordOperationResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String kind, int? targetIndex, String? targetWord, int? recognizedIndex, String? recognizedWord
});




}
/// @nodoc
class __$WordOperationResponseDtoCopyWithImpl<$Res>
    implements _$WordOperationResponseDtoCopyWith<$Res> {
  __$WordOperationResponseDtoCopyWithImpl(this._self, this._then);

  final _WordOperationResponseDto _self;
  final $Res Function(_WordOperationResponseDto) _then;

/// Create a copy of WordOperationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? targetIndex = freezed,Object? targetWord = freezed,Object? recognizedIndex = freezed,Object? recognizedWord = freezed,}) {
  return _then(_WordOperationResponseDto(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,targetIndex: freezed == targetIndex ? _self.targetIndex : targetIndex // ignore: cast_nullable_to_non_nullable
as int?,targetWord: freezed == targetWord ? _self.targetWord : targetWord // ignore: cast_nullable_to_non_nullable
as String?,recognizedIndex: freezed == recognizedIndex ? _self.recognizedIndex : recognizedIndex // ignore: cast_nullable_to_non_nullable
as int?,recognizedWord: freezed == recognizedWord ? _self.recognizedWord : recognizedWord // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MissingWordResponseDto {

 int get targetIndex; String get word;
/// Create a copy of MissingWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MissingWordResponseDtoCopyWith<MissingWordResponseDto> get copyWith => _$MissingWordResponseDtoCopyWithImpl<MissingWordResponseDto>(this as MissingWordResponseDto, _$identity);

  /// Serializes this MissingWordResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MissingWordResponseDto&&(identical(other.targetIndex, targetIndex) || other.targetIndex == targetIndex)&&(identical(other.word, word) || other.word == word));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,targetIndex,word);

@override
String toString() {
  return 'MissingWordResponseDto(targetIndex: $targetIndex, word: $word)';
}


}

/// @nodoc
abstract mixin class $MissingWordResponseDtoCopyWith<$Res>  {
  factory $MissingWordResponseDtoCopyWith(MissingWordResponseDto value, $Res Function(MissingWordResponseDto) _then) = _$MissingWordResponseDtoCopyWithImpl;
@useResult
$Res call({
 int targetIndex, String word
});




}
/// @nodoc
class _$MissingWordResponseDtoCopyWithImpl<$Res>
    implements $MissingWordResponseDtoCopyWith<$Res> {
  _$MissingWordResponseDtoCopyWithImpl(this._self, this._then);

  final MissingWordResponseDto _self;
  final $Res Function(MissingWordResponseDto) _then;

/// Create a copy of MissingWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? targetIndex = null,Object? word = null,}) {
  return _then(_self.copyWith(
targetIndex: null == targetIndex ? _self.targetIndex : targetIndex // ignore: cast_nullable_to_non_nullable
as int,word: null == word ? _self.word : word // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MissingWordResponseDto].
extension MissingWordResponseDtoPatterns on MissingWordResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MissingWordResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MissingWordResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MissingWordResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _MissingWordResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MissingWordResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _MissingWordResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int targetIndex,  String word)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MissingWordResponseDto() when $default != null:
return $default(_that.targetIndex,_that.word);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int targetIndex,  String word)  $default,) {final _that = this;
switch (_that) {
case _MissingWordResponseDto():
return $default(_that.targetIndex,_that.word);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int targetIndex,  String word)?  $default,) {final _that = this;
switch (_that) {
case _MissingWordResponseDto() when $default != null:
return $default(_that.targetIndex,_that.word);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MissingWordResponseDto extends MissingWordResponseDto {
  const _MissingWordResponseDto({required this.targetIndex, required this.word}): super._();
  factory _MissingWordResponseDto.fromJson(Map<String, dynamic> json) => _$MissingWordResponseDtoFromJson(json);

@override final  int targetIndex;
@override final  String word;

/// Create a copy of MissingWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MissingWordResponseDtoCopyWith<_MissingWordResponseDto> get copyWith => __$MissingWordResponseDtoCopyWithImpl<_MissingWordResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MissingWordResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MissingWordResponseDto&&(identical(other.targetIndex, targetIndex) || other.targetIndex == targetIndex)&&(identical(other.word, word) || other.word == word));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,targetIndex,word);

@override
String toString() {
  return 'MissingWordResponseDto(targetIndex: $targetIndex, word: $word)';
}


}

/// @nodoc
abstract mixin class _$MissingWordResponseDtoCopyWith<$Res> implements $MissingWordResponseDtoCopyWith<$Res> {
  factory _$MissingWordResponseDtoCopyWith(_MissingWordResponseDto value, $Res Function(_MissingWordResponseDto) _then) = __$MissingWordResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int targetIndex, String word
});




}
/// @nodoc
class __$MissingWordResponseDtoCopyWithImpl<$Res>
    implements _$MissingWordResponseDtoCopyWith<$Res> {
  __$MissingWordResponseDtoCopyWithImpl(this._self, this._then);

  final _MissingWordResponseDto _self;
  final $Res Function(_MissingWordResponseDto) _then;

/// Create a copy of MissingWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? targetIndex = null,Object? word = null,}) {
  return _then(_MissingWordResponseDto(
targetIndex: null == targetIndex ? _self.targetIndex : targetIndex // ignore: cast_nullable_to_non_nullable
as int,word: null == word ? _self.word : word // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SubstitutedWordResponseDto {

 int get targetIndex; String get targetWord; int get recognizedIndex; String get recognizedWord;
/// Create a copy of SubstitutedWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubstitutedWordResponseDtoCopyWith<SubstitutedWordResponseDto> get copyWith => _$SubstitutedWordResponseDtoCopyWithImpl<SubstitutedWordResponseDto>(this as SubstitutedWordResponseDto, _$identity);

  /// Serializes this SubstitutedWordResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubstitutedWordResponseDto&&(identical(other.targetIndex, targetIndex) || other.targetIndex == targetIndex)&&(identical(other.targetWord, targetWord) || other.targetWord == targetWord)&&(identical(other.recognizedIndex, recognizedIndex) || other.recognizedIndex == recognizedIndex)&&(identical(other.recognizedWord, recognizedWord) || other.recognizedWord == recognizedWord));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,targetIndex,targetWord,recognizedIndex,recognizedWord);

@override
String toString() {
  return 'SubstitutedWordResponseDto(targetIndex: $targetIndex, targetWord: $targetWord, recognizedIndex: $recognizedIndex, recognizedWord: $recognizedWord)';
}


}

/// @nodoc
abstract mixin class $SubstitutedWordResponseDtoCopyWith<$Res>  {
  factory $SubstitutedWordResponseDtoCopyWith(SubstitutedWordResponseDto value, $Res Function(SubstitutedWordResponseDto) _then) = _$SubstitutedWordResponseDtoCopyWithImpl;
@useResult
$Res call({
 int targetIndex, String targetWord, int recognizedIndex, String recognizedWord
});




}
/// @nodoc
class _$SubstitutedWordResponseDtoCopyWithImpl<$Res>
    implements $SubstitutedWordResponseDtoCopyWith<$Res> {
  _$SubstitutedWordResponseDtoCopyWithImpl(this._self, this._then);

  final SubstitutedWordResponseDto _self;
  final $Res Function(SubstitutedWordResponseDto) _then;

/// Create a copy of SubstitutedWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? targetIndex = null,Object? targetWord = null,Object? recognizedIndex = null,Object? recognizedWord = null,}) {
  return _then(_self.copyWith(
targetIndex: null == targetIndex ? _self.targetIndex : targetIndex // ignore: cast_nullable_to_non_nullable
as int,targetWord: null == targetWord ? _self.targetWord : targetWord // ignore: cast_nullable_to_non_nullable
as String,recognizedIndex: null == recognizedIndex ? _self.recognizedIndex : recognizedIndex // ignore: cast_nullable_to_non_nullable
as int,recognizedWord: null == recognizedWord ? _self.recognizedWord : recognizedWord // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SubstitutedWordResponseDto].
extension SubstitutedWordResponseDtoPatterns on SubstitutedWordResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubstitutedWordResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubstitutedWordResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubstitutedWordResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _SubstitutedWordResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubstitutedWordResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _SubstitutedWordResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int targetIndex,  String targetWord,  int recognizedIndex,  String recognizedWord)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubstitutedWordResponseDto() when $default != null:
return $default(_that.targetIndex,_that.targetWord,_that.recognizedIndex,_that.recognizedWord);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int targetIndex,  String targetWord,  int recognizedIndex,  String recognizedWord)  $default,) {final _that = this;
switch (_that) {
case _SubstitutedWordResponseDto():
return $default(_that.targetIndex,_that.targetWord,_that.recognizedIndex,_that.recognizedWord);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int targetIndex,  String targetWord,  int recognizedIndex,  String recognizedWord)?  $default,) {final _that = this;
switch (_that) {
case _SubstitutedWordResponseDto() when $default != null:
return $default(_that.targetIndex,_that.targetWord,_that.recognizedIndex,_that.recognizedWord);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubstitutedWordResponseDto extends SubstitutedWordResponseDto {
  const _SubstitutedWordResponseDto({required this.targetIndex, required this.targetWord, required this.recognizedIndex, required this.recognizedWord}): super._();
  factory _SubstitutedWordResponseDto.fromJson(Map<String, dynamic> json) => _$SubstitutedWordResponseDtoFromJson(json);

@override final  int targetIndex;
@override final  String targetWord;
@override final  int recognizedIndex;
@override final  String recognizedWord;

/// Create a copy of SubstitutedWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubstitutedWordResponseDtoCopyWith<_SubstitutedWordResponseDto> get copyWith => __$SubstitutedWordResponseDtoCopyWithImpl<_SubstitutedWordResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubstitutedWordResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubstitutedWordResponseDto&&(identical(other.targetIndex, targetIndex) || other.targetIndex == targetIndex)&&(identical(other.targetWord, targetWord) || other.targetWord == targetWord)&&(identical(other.recognizedIndex, recognizedIndex) || other.recognizedIndex == recognizedIndex)&&(identical(other.recognizedWord, recognizedWord) || other.recognizedWord == recognizedWord));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,targetIndex,targetWord,recognizedIndex,recognizedWord);

@override
String toString() {
  return 'SubstitutedWordResponseDto(targetIndex: $targetIndex, targetWord: $targetWord, recognizedIndex: $recognizedIndex, recognizedWord: $recognizedWord)';
}


}

/// @nodoc
abstract mixin class _$SubstitutedWordResponseDtoCopyWith<$Res> implements $SubstitutedWordResponseDtoCopyWith<$Res> {
  factory _$SubstitutedWordResponseDtoCopyWith(_SubstitutedWordResponseDto value, $Res Function(_SubstitutedWordResponseDto) _then) = __$SubstitutedWordResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int targetIndex, String targetWord, int recognizedIndex, String recognizedWord
});




}
/// @nodoc
class __$SubstitutedWordResponseDtoCopyWithImpl<$Res>
    implements _$SubstitutedWordResponseDtoCopyWith<$Res> {
  __$SubstitutedWordResponseDtoCopyWithImpl(this._self, this._then);

  final _SubstitutedWordResponseDto _self;
  final $Res Function(_SubstitutedWordResponseDto) _then;

/// Create a copy of SubstitutedWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? targetIndex = null,Object? targetWord = null,Object? recognizedIndex = null,Object? recognizedWord = null,}) {
  return _then(_SubstitutedWordResponseDto(
targetIndex: null == targetIndex ? _self.targetIndex : targetIndex // ignore: cast_nullable_to_non_nullable
as int,targetWord: null == targetWord ? _self.targetWord : targetWord // ignore: cast_nullable_to_non_nullable
as String,recognizedIndex: null == recognizedIndex ? _self.recognizedIndex : recognizedIndex // ignore: cast_nullable_to_non_nullable
as int,recognizedWord: null == recognizedWord ? _self.recognizedWord : recognizedWord // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ExtraWordResponseDto {

 int get recognizedIndex; String get word;
/// Create a copy of ExtraWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExtraWordResponseDtoCopyWith<ExtraWordResponseDto> get copyWith => _$ExtraWordResponseDtoCopyWithImpl<ExtraWordResponseDto>(this as ExtraWordResponseDto, _$identity);

  /// Serializes this ExtraWordResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExtraWordResponseDto&&(identical(other.recognizedIndex, recognizedIndex) || other.recognizedIndex == recognizedIndex)&&(identical(other.word, word) || other.word == word));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,recognizedIndex,word);

@override
String toString() {
  return 'ExtraWordResponseDto(recognizedIndex: $recognizedIndex, word: $word)';
}


}

/// @nodoc
abstract mixin class $ExtraWordResponseDtoCopyWith<$Res>  {
  factory $ExtraWordResponseDtoCopyWith(ExtraWordResponseDto value, $Res Function(ExtraWordResponseDto) _then) = _$ExtraWordResponseDtoCopyWithImpl;
@useResult
$Res call({
 int recognizedIndex, String word
});




}
/// @nodoc
class _$ExtraWordResponseDtoCopyWithImpl<$Res>
    implements $ExtraWordResponseDtoCopyWith<$Res> {
  _$ExtraWordResponseDtoCopyWithImpl(this._self, this._then);

  final ExtraWordResponseDto _self;
  final $Res Function(ExtraWordResponseDto) _then;

/// Create a copy of ExtraWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? recognizedIndex = null,Object? word = null,}) {
  return _then(_self.copyWith(
recognizedIndex: null == recognizedIndex ? _self.recognizedIndex : recognizedIndex // ignore: cast_nullable_to_non_nullable
as int,word: null == word ? _self.word : word // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ExtraWordResponseDto].
extension ExtraWordResponseDtoPatterns on ExtraWordResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExtraWordResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExtraWordResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExtraWordResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _ExtraWordResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExtraWordResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ExtraWordResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int recognizedIndex,  String word)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExtraWordResponseDto() when $default != null:
return $default(_that.recognizedIndex,_that.word);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int recognizedIndex,  String word)  $default,) {final _that = this;
switch (_that) {
case _ExtraWordResponseDto():
return $default(_that.recognizedIndex,_that.word);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int recognizedIndex,  String word)?  $default,) {final _that = this;
switch (_that) {
case _ExtraWordResponseDto() when $default != null:
return $default(_that.recognizedIndex,_that.word);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExtraWordResponseDto extends ExtraWordResponseDto {
  const _ExtraWordResponseDto({required this.recognizedIndex, required this.word}): super._();
  factory _ExtraWordResponseDto.fromJson(Map<String, dynamic> json) => _$ExtraWordResponseDtoFromJson(json);

@override final  int recognizedIndex;
@override final  String word;

/// Create a copy of ExtraWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExtraWordResponseDtoCopyWith<_ExtraWordResponseDto> get copyWith => __$ExtraWordResponseDtoCopyWithImpl<_ExtraWordResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExtraWordResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExtraWordResponseDto&&(identical(other.recognizedIndex, recognizedIndex) || other.recognizedIndex == recognizedIndex)&&(identical(other.word, word) || other.word == word));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,recognizedIndex,word);

@override
String toString() {
  return 'ExtraWordResponseDto(recognizedIndex: $recognizedIndex, word: $word)';
}


}

/// @nodoc
abstract mixin class _$ExtraWordResponseDtoCopyWith<$Res> implements $ExtraWordResponseDtoCopyWith<$Res> {
  factory _$ExtraWordResponseDtoCopyWith(_ExtraWordResponseDto value, $Res Function(_ExtraWordResponseDto) _then) = __$ExtraWordResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int recognizedIndex, String word
});




}
/// @nodoc
class __$ExtraWordResponseDtoCopyWithImpl<$Res>
    implements _$ExtraWordResponseDtoCopyWith<$Res> {
  __$ExtraWordResponseDtoCopyWithImpl(this._self, this._then);

  final _ExtraWordResponseDto _self;
  final $Res Function(_ExtraWordResponseDto) _then;

/// Create a copy of ExtraWordResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? recognizedIndex = null,Object? word = null,}) {
  return _then(_ExtraWordResponseDto(
recognizedIndex: null == recognizedIndex ? _self.recognizedIndex : recognizedIndex // ignore: cast_nullable_to_non_nullable
as int,word: null == word ? _self.word : word // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
