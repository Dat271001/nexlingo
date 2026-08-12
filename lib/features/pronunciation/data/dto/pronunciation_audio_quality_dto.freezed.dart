// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_audio_quality_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AudioQualityResponseDto {

 String get version; String get status; int get durationMs; int get sampleRate; int get sampleCount; double get peakAmplitude; double get rmsEnergy; double get nonSilentFrameRatio; double get detectedSpeechRatio; bool get speechDetected;
/// Create a copy of AudioQualityResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AudioQualityResponseDtoCopyWith<AudioQualityResponseDto> get copyWith => _$AudioQualityResponseDtoCopyWithImpl<AudioQualityResponseDto>(this as AudioQualityResponseDto, _$identity);

  /// Serializes this AudioQualityResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AudioQualityResponseDto&&(identical(other.version, version) || other.version == version)&&(identical(other.status, status) || other.status == status)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.sampleRate, sampleRate) || other.sampleRate == sampleRate)&&(identical(other.sampleCount, sampleCount) || other.sampleCount == sampleCount)&&(identical(other.peakAmplitude, peakAmplitude) || other.peakAmplitude == peakAmplitude)&&(identical(other.rmsEnergy, rmsEnergy) || other.rmsEnergy == rmsEnergy)&&(identical(other.nonSilentFrameRatio, nonSilentFrameRatio) || other.nonSilentFrameRatio == nonSilentFrameRatio)&&(identical(other.detectedSpeechRatio, detectedSpeechRatio) || other.detectedSpeechRatio == detectedSpeechRatio)&&(identical(other.speechDetected, speechDetected) || other.speechDetected == speechDetected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,status,durationMs,sampleRate,sampleCount,peakAmplitude,rmsEnergy,nonSilentFrameRatio,detectedSpeechRatio,speechDetected);

@override
String toString() {
  return 'AudioQualityResponseDto(version: $version, status: $status, durationMs: $durationMs, sampleRate: $sampleRate, sampleCount: $sampleCount, peakAmplitude: $peakAmplitude, rmsEnergy: $rmsEnergy, nonSilentFrameRatio: $nonSilentFrameRatio, detectedSpeechRatio: $detectedSpeechRatio, speechDetected: $speechDetected)';
}


}

/// @nodoc
abstract mixin class $AudioQualityResponseDtoCopyWith<$Res>  {
  factory $AudioQualityResponseDtoCopyWith(AudioQualityResponseDto value, $Res Function(AudioQualityResponseDto) _then) = _$AudioQualityResponseDtoCopyWithImpl;
@useResult
$Res call({
 String version, String status, int durationMs, int sampleRate, int sampleCount, double peakAmplitude, double rmsEnergy, double nonSilentFrameRatio, double detectedSpeechRatio, bool speechDetected
});




}
/// @nodoc
class _$AudioQualityResponseDtoCopyWithImpl<$Res>
    implements $AudioQualityResponseDtoCopyWith<$Res> {
  _$AudioQualityResponseDtoCopyWithImpl(this._self, this._then);

  final AudioQualityResponseDto _self;
  final $Res Function(AudioQualityResponseDto) _then;

/// Create a copy of AudioQualityResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? status = null,Object? durationMs = null,Object? sampleRate = null,Object? sampleCount = null,Object? peakAmplitude = null,Object? rmsEnergy = null,Object? nonSilentFrameRatio = null,Object? detectedSpeechRatio = null,Object? speechDetected = null,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,sampleRate: null == sampleRate ? _self.sampleRate : sampleRate // ignore: cast_nullable_to_non_nullable
as int,sampleCount: null == sampleCount ? _self.sampleCount : sampleCount // ignore: cast_nullable_to_non_nullable
as int,peakAmplitude: null == peakAmplitude ? _self.peakAmplitude : peakAmplitude // ignore: cast_nullable_to_non_nullable
as double,rmsEnergy: null == rmsEnergy ? _self.rmsEnergy : rmsEnergy // ignore: cast_nullable_to_non_nullable
as double,nonSilentFrameRatio: null == nonSilentFrameRatio ? _self.nonSilentFrameRatio : nonSilentFrameRatio // ignore: cast_nullable_to_non_nullable
as double,detectedSpeechRatio: null == detectedSpeechRatio ? _self.detectedSpeechRatio : detectedSpeechRatio // ignore: cast_nullable_to_non_nullable
as double,speechDetected: null == speechDetected ? _self.speechDetected : speechDetected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AudioQualityResponseDto].
extension AudioQualityResponseDtoPatterns on AudioQualityResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AudioQualityResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AudioQualityResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AudioQualityResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _AudioQualityResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AudioQualityResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _AudioQualityResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String version,  String status,  int durationMs,  int sampleRate,  int sampleCount,  double peakAmplitude,  double rmsEnergy,  double nonSilentFrameRatio,  double detectedSpeechRatio,  bool speechDetected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AudioQualityResponseDto() when $default != null:
return $default(_that.version,_that.status,_that.durationMs,_that.sampleRate,_that.sampleCount,_that.peakAmplitude,_that.rmsEnergy,_that.nonSilentFrameRatio,_that.detectedSpeechRatio,_that.speechDetected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String version,  String status,  int durationMs,  int sampleRate,  int sampleCount,  double peakAmplitude,  double rmsEnergy,  double nonSilentFrameRatio,  double detectedSpeechRatio,  bool speechDetected)  $default,) {final _that = this;
switch (_that) {
case _AudioQualityResponseDto():
return $default(_that.version,_that.status,_that.durationMs,_that.sampleRate,_that.sampleCount,_that.peakAmplitude,_that.rmsEnergy,_that.nonSilentFrameRatio,_that.detectedSpeechRatio,_that.speechDetected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String version,  String status,  int durationMs,  int sampleRate,  int sampleCount,  double peakAmplitude,  double rmsEnergy,  double nonSilentFrameRatio,  double detectedSpeechRatio,  bool speechDetected)?  $default,) {final _that = this;
switch (_that) {
case _AudioQualityResponseDto() when $default != null:
return $default(_that.version,_that.status,_that.durationMs,_that.sampleRate,_that.sampleCount,_that.peakAmplitude,_that.rmsEnergy,_that.nonSilentFrameRatio,_that.detectedSpeechRatio,_that.speechDetected);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AudioQualityResponseDto extends AudioQualityResponseDto {
  const _AudioQualityResponseDto({required this.version, required this.status, required this.durationMs, required this.sampleRate, required this.sampleCount, required this.peakAmplitude, required this.rmsEnergy, required this.nonSilentFrameRatio, required this.detectedSpeechRatio, required this.speechDetected}): super._();
  factory _AudioQualityResponseDto.fromJson(Map<String, dynamic> json) => _$AudioQualityResponseDtoFromJson(json);

@override final  String version;
@override final  String status;
@override final  int durationMs;
@override final  int sampleRate;
@override final  int sampleCount;
@override final  double peakAmplitude;
@override final  double rmsEnergy;
@override final  double nonSilentFrameRatio;
@override final  double detectedSpeechRatio;
@override final  bool speechDetected;

/// Create a copy of AudioQualityResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AudioQualityResponseDtoCopyWith<_AudioQualityResponseDto> get copyWith => __$AudioQualityResponseDtoCopyWithImpl<_AudioQualityResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AudioQualityResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AudioQualityResponseDto&&(identical(other.version, version) || other.version == version)&&(identical(other.status, status) || other.status == status)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.sampleRate, sampleRate) || other.sampleRate == sampleRate)&&(identical(other.sampleCount, sampleCount) || other.sampleCount == sampleCount)&&(identical(other.peakAmplitude, peakAmplitude) || other.peakAmplitude == peakAmplitude)&&(identical(other.rmsEnergy, rmsEnergy) || other.rmsEnergy == rmsEnergy)&&(identical(other.nonSilentFrameRatio, nonSilentFrameRatio) || other.nonSilentFrameRatio == nonSilentFrameRatio)&&(identical(other.detectedSpeechRatio, detectedSpeechRatio) || other.detectedSpeechRatio == detectedSpeechRatio)&&(identical(other.speechDetected, speechDetected) || other.speechDetected == speechDetected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,status,durationMs,sampleRate,sampleCount,peakAmplitude,rmsEnergy,nonSilentFrameRatio,detectedSpeechRatio,speechDetected);

@override
String toString() {
  return 'AudioQualityResponseDto(version: $version, status: $status, durationMs: $durationMs, sampleRate: $sampleRate, sampleCount: $sampleCount, peakAmplitude: $peakAmplitude, rmsEnergy: $rmsEnergy, nonSilentFrameRatio: $nonSilentFrameRatio, detectedSpeechRatio: $detectedSpeechRatio, speechDetected: $speechDetected)';
}


}

/// @nodoc
abstract mixin class _$AudioQualityResponseDtoCopyWith<$Res> implements $AudioQualityResponseDtoCopyWith<$Res> {
  factory _$AudioQualityResponseDtoCopyWith(_AudioQualityResponseDto value, $Res Function(_AudioQualityResponseDto) _then) = __$AudioQualityResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String version, String status, int durationMs, int sampleRate, int sampleCount, double peakAmplitude, double rmsEnergy, double nonSilentFrameRatio, double detectedSpeechRatio, bool speechDetected
});




}
/// @nodoc
class __$AudioQualityResponseDtoCopyWithImpl<$Res>
    implements _$AudioQualityResponseDtoCopyWith<$Res> {
  __$AudioQualityResponseDtoCopyWithImpl(this._self, this._then);

  final _AudioQualityResponseDto _self;
  final $Res Function(_AudioQualityResponseDto) _then;

/// Create a copy of AudioQualityResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? status = null,Object? durationMs = null,Object? sampleRate = null,Object? sampleCount = null,Object? peakAmplitude = null,Object? rmsEnergy = null,Object? nonSilentFrameRatio = null,Object? detectedSpeechRatio = null,Object? speechDetected = null,}) {
  return _then(_AudioQualityResponseDto(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,sampleRate: null == sampleRate ? _self.sampleRate : sampleRate // ignore: cast_nullable_to_non_nullable
as int,sampleCount: null == sampleCount ? _self.sampleCount : sampleCount // ignore: cast_nullable_to_non_nullable
as int,peakAmplitude: null == peakAmplitude ? _self.peakAmplitude : peakAmplitude // ignore: cast_nullable_to_non_nullable
as double,rmsEnergy: null == rmsEnergy ? _self.rmsEnergy : rmsEnergy // ignore: cast_nullable_to_non_nullable
as double,nonSilentFrameRatio: null == nonSilentFrameRatio ? _self.nonSilentFrameRatio : nonSilentFrameRatio // ignore: cast_nullable_to_non_nullable
as double,detectedSpeechRatio: null == detectedSpeechRatio ? _self.detectedSpeechRatio : detectedSpeechRatio // ignore: cast_nullable_to_non_nullable
as double,speechDetected: null == speechDetected ? _self.speechDetected : speechDetected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
