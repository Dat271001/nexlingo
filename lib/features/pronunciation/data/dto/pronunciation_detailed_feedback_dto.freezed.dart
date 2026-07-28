// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_detailed_feedback_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DetailedFeedbackErrorResponseDto {

 String get code; String get message;
/// Create a copy of DetailedFeedbackErrorResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DetailedFeedbackErrorResponseDtoCopyWith<DetailedFeedbackErrorResponseDto> get copyWith => _$DetailedFeedbackErrorResponseDtoCopyWithImpl<DetailedFeedbackErrorResponseDto>(this as DetailedFeedbackErrorResponseDto, _$identity);

  /// Serializes this DetailedFeedbackErrorResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DetailedFeedbackErrorResponseDto&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,message);

@override
String toString() {
  return 'DetailedFeedbackErrorResponseDto(code: $code, message: $message)';
}


}

/// @nodoc
abstract mixin class $DetailedFeedbackErrorResponseDtoCopyWith<$Res>  {
  factory $DetailedFeedbackErrorResponseDtoCopyWith(DetailedFeedbackErrorResponseDto value, $Res Function(DetailedFeedbackErrorResponseDto) _then) = _$DetailedFeedbackErrorResponseDtoCopyWithImpl;
@useResult
$Res call({
 String code, String message
});




}
/// @nodoc
class _$DetailedFeedbackErrorResponseDtoCopyWithImpl<$Res>
    implements $DetailedFeedbackErrorResponseDtoCopyWith<$Res> {
  _$DetailedFeedbackErrorResponseDtoCopyWithImpl(this._self, this._then);

  final DetailedFeedbackErrorResponseDto _self;
  final $Res Function(DetailedFeedbackErrorResponseDto) _then;

/// Create a copy of DetailedFeedbackErrorResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? message = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DetailedFeedbackErrorResponseDto].
extension DetailedFeedbackErrorResponseDtoPatterns on DetailedFeedbackErrorResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DetailedFeedbackErrorResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DetailedFeedbackErrorResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DetailedFeedbackErrorResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _DetailedFeedbackErrorResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DetailedFeedbackErrorResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _DetailedFeedbackErrorResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DetailedFeedbackErrorResponseDto() when $default != null:
return $default(_that.code,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String message)  $default,) {final _that = this;
switch (_that) {
case _DetailedFeedbackErrorResponseDto():
return $default(_that.code,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String message)?  $default,) {final _that = this;
switch (_that) {
case _DetailedFeedbackErrorResponseDto() when $default != null:
return $default(_that.code,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DetailedFeedbackErrorResponseDto extends DetailedFeedbackErrorResponseDto {
  const _DetailedFeedbackErrorResponseDto({required this.code, required this.message}): super._();
  factory _DetailedFeedbackErrorResponseDto.fromJson(Map<String, dynamic> json) => _$DetailedFeedbackErrorResponseDtoFromJson(json);

@override final  String code;
@override final  String message;

/// Create a copy of DetailedFeedbackErrorResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DetailedFeedbackErrorResponseDtoCopyWith<_DetailedFeedbackErrorResponseDto> get copyWith => __$DetailedFeedbackErrorResponseDtoCopyWithImpl<_DetailedFeedbackErrorResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DetailedFeedbackErrorResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DetailedFeedbackErrorResponseDto&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,message);

@override
String toString() {
  return 'DetailedFeedbackErrorResponseDto(code: $code, message: $message)';
}


}

/// @nodoc
abstract mixin class _$DetailedFeedbackErrorResponseDtoCopyWith<$Res> implements $DetailedFeedbackErrorResponseDtoCopyWith<$Res> {
  factory _$DetailedFeedbackErrorResponseDtoCopyWith(_DetailedFeedbackErrorResponseDto value, $Res Function(_DetailedFeedbackErrorResponseDto) _then) = __$DetailedFeedbackErrorResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String code, String message
});




}
/// @nodoc
class __$DetailedFeedbackErrorResponseDtoCopyWithImpl<$Res>
    implements _$DetailedFeedbackErrorResponseDtoCopyWith<$Res> {
  __$DetailedFeedbackErrorResponseDtoCopyWithImpl(this._self, this._then);

  final _DetailedFeedbackErrorResponseDto _self;
  final $Res Function(_DetailedFeedbackErrorResponseDto) _then;

/// Create a copy of DetailedFeedbackErrorResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? message = null,}) {
  return _then(_DetailedFeedbackErrorResponseDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AlignmentResponseDto {

 String get status; double? get confidence; String? get modelName; String? get modelVersion;
/// Create a copy of AlignmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlignmentResponseDtoCopyWith<AlignmentResponseDto> get copyWith => _$AlignmentResponseDtoCopyWithImpl<AlignmentResponseDto>(this as AlignmentResponseDto, _$identity);

  /// Serializes this AlignmentResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlignmentResponseDto&&(identical(other.status, status) || other.status == status)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.modelName, modelName) || other.modelName == modelName)&&(identical(other.modelVersion, modelVersion) || other.modelVersion == modelVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,confidence,modelName,modelVersion);

@override
String toString() {
  return 'AlignmentResponseDto(status: $status, confidence: $confidence, modelName: $modelName, modelVersion: $modelVersion)';
}


}

/// @nodoc
abstract mixin class $AlignmentResponseDtoCopyWith<$Res>  {
  factory $AlignmentResponseDtoCopyWith(AlignmentResponseDto value, $Res Function(AlignmentResponseDto) _then) = _$AlignmentResponseDtoCopyWithImpl;
@useResult
$Res call({
 String status, double? confidence, String? modelName, String? modelVersion
});




}
/// @nodoc
class _$AlignmentResponseDtoCopyWithImpl<$Res>
    implements $AlignmentResponseDtoCopyWith<$Res> {
  _$AlignmentResponseDtoCopyWithImpl(this._self, this._then);

  final AlignmentResponseDto _self;
  final $Res Function(AlignmentResponseDto) _then;

/// Create a copy of AlignmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? confidence = freezed,Object? modelName = freezed,Object? modelVersion = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,modelVersion: freezed == modelVersion ? _self.modelVersion : modelVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AlignmentResponseDto].
extension AlignmentResponseDtoPatterns on AlignmentResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlignmentResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlignmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlignmentResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _AlignmentResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlignmentResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _AlignmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  double? confidence,  String? modelName,  String? modelVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlignmentResponseDto() when $default != null:
return $default(_that.status,_that.confidence,_that.modelName,_that.modelVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  double? confidence,  String? modelName,  String? modelVersion)  $default,) {final _that = this;
switch (_that) {
case _AlignmentResponseDto():
return $default(_that.status,_that.confidence,_that.modelName,_that.modelVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  double? confidence,  String? modelName,  String? modelVersion)?  $default,) {final _that = this;
switch (_that) {
case _AlignmentResponseDto() when $default != null:
return $default(_that.status,_that.confidence,_that.modelName,_that.modelVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AlignmentResponseDto extends AlignmentResponseDto {
  const _AlignmentResponseDto({required this.status, this.confidence, this.modelName, this.modelVersion}): super._();
  factory _AlignmentResponseDto.fromJson(Map<String, dynamic> json) => _$AlignmentResponseDtoFromJson(json);

@override final  String status;
@override final  double? confidence;
@override final  String? modelName;
@override final  String? modelVersion;

/// Create a copy of AlignmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlignmentResponseDtoCopyWith<_AlignmentResponseDto> get copyWith => __$AlignmentResponseDtoCopyWithImpl<_AlignmentResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AlignmentResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlignmentResponseDto&&(identical(other.status, status) || other.status == status)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.modelName, modelName) || other.modelName == modelName)&&(identical(other.modelVersion, modelVersion) || other.modelVersion == modelVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,confidence,modelName,modelVersion);

@override
String toString() {
  return 'AlignmentResponseDto(status: $status, confidence: $confidence, modelName: $modelName, modelVersion: $modelVersion)';
}


}

/// @nodoc
abstract mixin class _$AlignmentResponseDtoCopyWith<$Res> implements $AlignmentResponseDtoCopyWith<$Res> {
  factory _$AlignmentResponseDtoCopyWith(_AlignmentResponseDto value, $Res Function(_AlignmentResponseDto) _then) = __$AlignmentResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String status, double? confidence, String? modelName, String? modelVersion
});




}
/// @nodoc
class __$AlignmentResponseDtoCopyWithImpl<$Res>
    implements _$AlignmentResponseDtoCopyWith<$Res> {
  __$AlignmentResponseDtoCopyWithImpl(this._self, this._then);

  final _AlignmentResponseDto _self;
  final $Res Function(_AlignmentResponseDto) _then;

/// Create a copy of AlignmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? confidence = freezed,Object? modelName = freezed,Object? modelVersion = freezed,}) {
  return _then(_AlignmentResponseDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,modelVersion: freezed == modelVersion ? _self.modelVersion : modelVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PhonemeAssessmentResponseDto {

 bool? get available; String? get method; String? get reason; String? get phonemeModelVersion; String? get alignmentVersion; String? get lexiconVersion; String? get calibrationVersion; String? get phoneInventoryVersion;
/// Create a copy of PhonemeAssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhonemeAssessmentResponseDtoCopyWith<PhonemeAssessmentResponseDto> get copyWith => _$PhonemeAssessmentResponseDtoCopyWithImpl<PhonemeAssessmentResponseDto>(this as PhonemeAssessmentResponseDto, _$identity);

  /// Serializes this PhonemeAssessmentResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhonemeAssessmentResponseDto&&(identical(other.available, available) || other.available == available)&&(identical(other.method, method) || other.method == method)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.phonemeModelVersion, phonemeModelVersion) || other.phonemeModelVersion == phonemeModelVersion)&&(identical(other.alignmentVersion, alignmentVersion) || other.alignmentVersion == alignmentVersion)&&(identical(other.lexiconVersion, lexiconVersion) || other.lexiconVersion == lexiconVersion)&&(identical(other.calibrationVersion, calibrationVersion) || other.calibrationVersion == calibrationVersion)&&(identical(other.phoneInventoryVersion, phoneInventoryVersion) || other.phoneInventoryVersion == phoneInventoryVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,available,method,reason,phonemeModelVersion,alignmentVersion,lexiconVersion,calibrationVersion,phoneInventoryVersion);

@override
String toString() {
  return 'PhonemeAssessmentResponseDto(available: $available, method: $method, reason: $reason, phonemeModelVersion: $phonemeModelVersion, alignmentVersion: $alignmentVersion, lexiconVersion: $lexiconVersion, calibrationVersion: $calibrationVersion, phoneInventoryVersion: $phoneInventoryVersion)';
}


}

/// @nodoc
abstract mixin class $PhonemeAssessmentResponseDtoCopyWith<$Res>  {
  factory $PhonemeAssessmentResponseDtoCopyWith(PhonemeAssessmentResponseDto value, $Res Function(PhonemeAssessmentResponseDto) _then) = _$PhonemeAssessmentResponseDtoCopyWithImpl;
@useResult
$Res call({
 bool? available, String? method, String? reason, String? phonemeModelVersion, String? alignmentVersion, String? lexiconVersion, String? calibrationVersion, String? phoneInventoryVersion
});




}
/// @nodoc
class _$PhonemeAssessmentResponseDtoCopyWithImpl<$Res>
    implements $PhonemeAssessmentResponseDtoCopyWith<$Res> {
  _$PhonemeAssessmentResponseDtoCopyWithImpl(this._self, this._then);

  final PhonemeAssessmentResponseDto _self;
  final $Res Function(PhonemeAssessmentResponseDto) _then;

/// Create a copy of PhonemeAssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? available = freezed,Object? method = freezed,Object? reason = freezed,Object? phonemeModelVersion = freezed,Object? alignmentVersion = freezed,Object? lexiconVersion = freezed,Object? calibrationVersion = freezed,Object? phoneInventoryVersion = freezed,}) {
  return _then(_self.copyWith(
available: freezed == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool?,method: freezed == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,phonemeModelVersion: freezed == phonemeModelVersion ? _self.phonemeModelVersion : phonemeModelVersion // ignore: cast_nullable_to_non_nullable
as String?,alignmentVersion: freezed == alignmentVersion ? _self.alignmentVersion : alignmentVersion // ignore: cast_nullable_to_non_nullable
as String?,lexiconVersion: freezed == lexiconVersion ? _self.lexiconVersion : lexiconVersion // ignore: cast_nullable_to_non_nullable
as String?,calibrationVersion: freezed == calibrationVersion ? _self.calibrationVersion : calibrationVersion // ignore: cast_nullable_to_non_nullable
as String?,phoneInventoryVersion: freezed == phoneInventoryVersion ? _self.phoneInventoryVersion : phoneInventoryVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PhonemeAssessmentResponseDto].
extension PhonemeAssessmentResponseDtoPatterns on PhonemeAssessmentResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhonemeAssessmentResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhonemeAssessmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhonemeAssessmentResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _PhonemeAssessmentResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhonemeAssessmentResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _PhonemeAssessmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? available,  String? method,  String? reason,  String? phonemeModelVersion,  String? alignmentVersion,  String? lexiconVersion,  String? calibrationVersion,  String? phoneInventoryVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhonemeAssessmentResponseDto() when $default != null:
return $default(_that.available,_that.method,_that.reason,_that.phonemeModelVersion,_that.alignmentVersion,_that.lexiconVersion,_that.calibrationVersion,_that.phoneInventoryVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? available,  String? method,  String? reason,  String? phonemeModelVersion,  String? alignmentVersion,  String? lexiconVersion,  String? calibrationVersion,  String? phoneInventoryVersion)  $default,) {final _that = this;
switch (_that) {
case _PhonemeAssessmentResponseDto():
return $default(_that.available,_that.method,_that.reason,_that.phonemeModelVersion,_that.alignmentVersion,_that.lexiconVersion,_that.calibrationVersion,_that.phoneInventoryVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? available,  String? method,  String? reason,  String? phonemeModelVersion,  String? alignmentVersion,  String? lexiconVersion,  String? calibrationVersion,  String? phoneInventoryVersion)?  $default,) {final _that = this;
switch (_that) {
case _PhonemeAssessmentResponseDto() when $default != null:
return $default(_that.available,_that.method,_that.reason,_that.phonemeModelVersion,_that.alignmentVersion,_that.lexiconVersion,_that.calibrationVersion,_that.phoneInventoryVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PhonemeAssessmentResponseDto extends PhonemeAssessmentResponseDto {
  const _PhonemeAssessmentResponseDto({this.available, this.method, this.reason, this.phonemeModelVersion, this.alignmentVersion, this.lexiconVersion, this.calibrationVersion, this.phoneInventoryVersion}): super._();
  factory _PhonemeAssessmentResponseDto.fromJson(Map<String, dynamic> json) => _$PhonemeAssessmentResponseDtoFromJson(json);

@override final  bool? available;
@override final  String? method;
@override final  String? reason;
@override final  String? phonemeModelVersion;
@override final  String? alignmentVersion;
@override final  String? lexiconVersion;
@override final  String? calibrationVersion;
@override final  String? phoneInventoryVersion;

/// Create a copy of PhonemeAssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhonemeAssessmentResponseDtoCopyWith<_PhonemeAssessmentResponseDto> get copyWith => __$PhonemeAssessmentResponseDtoCopyWithImpl<_PhonemeAssessmentResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhonemeAssessmentResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhonemeAssessmentResponseDto&&(identical(other.available, available) || other.available == available)&&(identical(other.method, method) || other.method == method)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.phonemeModelVersion, phonemeModelVersion) || other.phonemeModelVersion == phonemeModelVersion)&&(identical(other.alignmentVersion, alignmentVersion) || other.alignmentVersion == alignmentVersion)&&(identical(other.lexiconVersion, lexiconVersion) || other.lexiconVersion == lexiconVersion)&&(identical(other.calibrationVersion, calibrationVersion) || other.calibrationVersion == calibrationVersion)&&(identical(other.phoneInventoryVersion, phoneInventoryVersion) || other.phoneInventoryVersion == phoneInventoryVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,available,method,reason,phonemeModelVersion,alignmentVersion,lexiconVersion,calibrationVersion,phoneInventoryVersion);

@override
String toString() {
  return 'PhonemeAssessmentResponseDto(available: $available, method: $method, reason: $reason, phonemeModelVersion: $phonemeModelVersion, alignmentVersion: $alignmentVersion, lexiconVersion: $lexiconVersion, calibrationVersion: $calibrationVersion, phoneInventoryVersion: $phoneInventoryVersion)';
}


}

/// @nodoc
abstract mixin class _$PhonemeAssessmentResponseDtoCopyWith<$Res> implements $PhonemeAssessmentResponseDtoCopyWith<$Res> {
  factory _$PhonemeAssessmentResponseDtoCopyWith(_PhonemeAssessmentResponseDto value, $Res Function(_PhonemeAssessmentResponseDto) _then) = __$PhonemeAssessmentResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 bool? available, String? method, String? reason, String? phonemeModelVersion, String? alignmentVersion, String? lexiconVersion, String? calibrationVersion, String? phoneInventoryVersion
});




}
/// @nodoc
class __$PhonemeAssessmentResponseDtoCopyWithImpl<$Res>
    implements _$PhonemeAssessmentResponseDtoCopyWith<$Res> {
  __$PhonemeAssessmentResponseDtoCopyWithImpl(this._self, this._then);

  final _PhonemeAssessmentResponseDto _self;
  final $Res Function(_PhonemeAssessmentResponseDto) _then;

/// Create a copy of PhonemeAssessmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? available = freezed,Object? method = freezed,Object? reason = freezed,Object? phonemeModelVersion = freezed,Object? alignmentVersion = freezed,Object? lexiconVersion = freezed,Object? calibrationVersion = freezed,Object? phoneInventoryVersion = freezed,}) {
  return _then(_PhonemeAssessmentResponseDto(
available: freezed == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool?,method: freezed == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,phonemeModelVersion: freezed == phonemeModelVersion ? _self.phonemeModelVersion : phonemeModelVersion // ignore: cast_nullable_to_non_nullable
as String?,alignmentVersion: freezed == alignmentVersion ? _self.alignmentVersion : alignmentVersion // ignore: cast_nullable_to_non_nullable
as String?,lexiconVersion: freezed == lexiconVersion ? _self.lexiconVersion : lexiconVersion // ignore: cast_nullable_to_non_nullable
as String?,calibrationVersion: freezed == calibrationVersion ? _self.calibrationVersion : calibrationVersion // ignore: cast_nullable_to_non_nullable
as String?,phoneInventoryVersion: freezed == phoneInventoryVersion ? _self.phoneInventoryVersion : phoneInventoryVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$WordFeedbackResponseDto {

 int? get index; String? get text; int? get startMs; int? get endMs; int? get score; String? get status; double? get alignmentConfidence; List<PhonemeResponseDto> get phonemes; List<DisplaySegmentResponseDto> get displaySegments;
/// Create a copy of WordFeedbackResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WordFeedbackResponseDtoCopyWith<WordFeedbackResponseDto> get copyWith => _$WordFeedbackResponseDtoCopyWithImpl<WordFeedbackResponseDto>(this as WordFeedbackResponseDto, _$identity);

  /// Serializes this WordFeedbackResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WordFeedbackResponseDto&&(identical(other.index, index) || other.index == index)&&(identical(other.text, text) || other.text == text)&&(identical(other.startMs, startMs) || other.startMs == startMs)&&(identical(other.endMs, endMs) || other.endMs == endMs)&&(identical(other.score, score) || other.score == score)&&(identical(other.status, status) || other.status == status)&&(identical(other.alignmentConfidence, alignmentConfidence) || other.alignmentConfidence == alignmentConfidence)&&const DeepCollectionEquality().equals(other.phonemes, phonemes)&&const DeepCollectionEquality().equals(other.displaySegments, displaySegments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,text,startMs,endMs,score,status,alignmentConfidence,const DeepCollectionEquality().hash(phonemes),const DeepCollectionEquality().hash(displaySegments));

@override
String toString() {
  return 'WordFeedbackResponseDto(index: $index, text: $text, startMs: $startMs, endMs: $endMs, score: $score, status: $status, alignmentConfidence: $alignmentConfidence, phonemes: $phonemes, displaySegments: $displaySegments)';
}


}

/// @nodoc
abstract mixin class $WordFeedbackResponseDtoCopyWith<$Res>  {
  factory $WordFeedbackResponseDtoCopyWith(WordFeedbackResponseDto value, $Res Function(WordFeedbackResponseDto) _then) = _$WordFeedbackResponseDtoCopyWithImpl;
@useResult
$Res call({
 int? index, String? text, int? startMs, int? endMs, int? score, String? status, double? alignmentConfidence, List<PhonemeResponseDto> phonemes, List<DisplaySegmentResponseDto> displaySegments
});




}
/// @nodoc
class _$WordFeedbackResponseDtoCopyWithImpl<$Res>
    implements $WordFeedbackResponseDtoCopyWith<$Res> {
  _$WordFeedbackResponseDtoCopyWithImpl(this._self, this._then);

  final WordFeedbackResponseDto _self;
  final $Res Function(WordFeedbackResponseDto) _then;

/// Create a copy of WordFeedbackResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? index = freezed,Object? text = freezed,Object? startMs = freezed,Object? endMs = freezed,Object? score = freezed,Object? status = freezed,Object? alignmentConfidence = freezed,Object? phonemes = null,Object? displaySegments = null,}) {
  return _then(_self.copyWith(
index: freezed == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,startMs: freezed == startMs ? _self.startMs : startMs // ignore: cast_nullable_to_non_nullable
as int?,endMs: freezed == endMs ? _self.endMs : endMs // ignore: cast_nullable_to_non_nullable
as int?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,alignmentConfidence: freezed == alignmentConfidence ? _self.alignmentConfidence : alignmentConfidence // ignore: cast_nullable_to_non_nullable
as double?,phonemes: null == phonemes ? _self.phonemes : phonemes // ignore: cast_nullable_to_non_nullable
as List<PhonemeResponseDto>,displaySegments: null == displaySegments ? _self.displaySegments : displaySegments // ignore: cast_nullable_to_non_nullable
as List<DisplaySegmentResponseDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [WordFeedbackResponseDto].
extension WordFeedbackResponseDtoPatterns on WordFeedbackResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WordFeedbackResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WordFeedbackResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WordFeedbackResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _WordFeedbackResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WordFeedbackResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _WordFeedbackResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? index,  String? text,  int? startMs,  int? endMs,  int? score,  String? status,  double? alignmentConfidence,  List<PhonemeResponseDto> phonemes,  List<DisplaySegmentResponseDto> displaySegments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WordFeedbackResponseDto() when $default != null:
return $default(_that.index,_that.text,_that.startMs,_that.endMs,_that.score,_that.status,_that.alignmentConfidence,_that.phonemes,_that.displaySegments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? index,  String? text,  int? startMs,  int? endMs,  int? score,  String? status,  double? alignmentConfidence,  List<PhonemeResponseDto> phonemes,  List<DisplaySegmentResponseDto> displaySegments)  $default,) {final _that = this;
switch (_that) {
case _WordFeedbackResponseDto():
return $default(_that.index,_that.text,_that.startMs,_that.endMs,_that.score,_that.status,_that.alignmentConfidence,_that.phonemes,_that.displaySegments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? index,  String? text,  int? startMs,  int? endMs,  int? score,  String? status,  double? alignmentConfidence,  List<PhonemeResponseDto> phonemes,  List<DisplaySegmentResponseDto> displaySegments)?  $default,) {final _that = this;
switch (_that) {
case _WordFeedbackResponseDto() when $default != null:
return $default(_that.index,_that.text,_that.startMs,_that.endMs,_that.score,_that.status,_that.alignmentConfidence,_that.phonemes,_that.displaySegments);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WordFeedbackResponseDto extends WordFeedbackResponseDto {
  const _WordFeedbackResponseDto({this.index, this.text, this.startMs, this.endMs, this.score, this.status, this.alignmentConfidence, final  List<PhonemeResponseDto> phonemes = const <PhonemeResponseDto>[], final  List<DisplaySegmentResponseDto> displaySegments = const <DisplaySegmentResponseDto>[]}): _phonemes = phonemes,_displaySegments = displaySegments,super._();
  factory _WordFeedbackResponseDto.fromJson(Map<String, dynamic> json) => _$WordFeedbackResponseDtoFromJson(json);

@override final  int? index;
@override final  String? text;
@override final  int? startMs;
@override final  int? endMs;
@override final  int? score;
@override final  String? status;
@override final  double? alignmentConfidence;
 final  List<PhonemeResponseDto> _phonemes;
@override@JsonKey() List<PhonemeResponseDto> get phonemes {
  if (_phonemes is EqualUnmodifiableListView) return _phonemes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phonemes);
}

 final  List<DisplaySegmentResponseDto> _displaySegments;
@override@JsonKey() List<DisplaySegmentResponseDto> get displaySegments {
  if (_displaySegments is EqualUnmodifiableListView) return _displaySegments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_displaySegments);
}


/// Create a copy of WordFeedbackResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WordFeedbackResponseDtoCopyWith<_WordFeedbackResponseDto> get copyWith => __$WordFeedbackResponseDtoCopyWithImpl<_WordFeedbackResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WordFeedbackResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WordFeedbackResponseDto&&(identical(other.index, index) || other.index == index)&&(identical(other.text, text) || other.text == text)&&(identical(other.startMs, startMs) || other.startMs == startMs)&&(identical(other.endMs, endMs) || other.endMs == endMs)&&(identical(other.score, score) || other.score == score)&&(identical(other.status, status) || other.status == status)&&(identical(other.alignmentConfidence, alignmentConfidence) || other.alignmentConfidence == alignmentConfidence)&&const DeepCollectionEquality().equals(other._phonemes, _phonemes)&&const DeepCollectionEquality().equals(other._displaySegments, _displaySegments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,text,startMs,endMs,score,status,alignmentConfidence,const DeepCollectionEquality().hash(_phonemes),const DeepCollectionEquality().hash(_displaySegments));

@override
String toString() {
  return 'WordFeedbackResponseDto(index: $index, text: $text, startMs: $startMs, endMs: $endMs, score: $score, status: $status, alignmentConfidence: $alignmentConfidence, phonemes: $phonemes, displaySegments: $displaySegments)';
}


}

/// @nodoc
abstract mixin class _$WordFeedbackResponseDtoCopyWith<$Res> implements $WordFeedbackResponseDtoCopyWith<$Res> {
  factory _$WordFeedbackResponseDtoCopyWith(_WordFeedbackResponseDto value, $Res Function(_WordFeedbackResponseDto) _then) = __$WordFeedbackResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int? index, String? text, int? startMs, int? endMs, int? score, String? status, double? alignmentConfidence, List<PhonemeResponseDto> phonemes, List<DisplaySegmentResponseDto> displaySegments
});




}
/// @nodoc
class __$WordFeedbackResponseDtoCopyWithImpl<$Res>
    implements _$WordFeedbackResponseDtoCopyWith<$Res> {
  __$WordFeedbackResponseDtoCopyWithImpl(this._self, this._then);

  final _WordFeedbackResponseDto _self;
  final $Res Function(_WordFeedbackResponseDto) _then;

/// Create a copy of WordFeedbackResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? index = freezed,Object? text = freezed,Object? startMs = freezed,Object? endMs = freezed,Object? score = freezed,Object? status = freezed,Object? alignmentConfidence = freezed,Object? phonemes = null,Object? displaySegments = null,}) {
  return _then(_WordFeedbackResponseDto(
index: freezed == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,startMs: freezed == startMs ? _self.startMs : startMs // ignore: cast_nullable_to_non_nullable
as int?,endMs: freezed == endMs ? _self.endMs : endMs // ignore: cast_nullable_to_non_nullable
as int?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,alignmentConfidence: freezed == alignmentConfidence ? _self.alignmentConfidence : alignmentConfidence // ignore: cast_nullable_to_non_nullable
as double?,phonemes: null == phonemes ? _self._phonemes : phonemes // ignore: cast_nullable_to_non_nullable
as List<PhonemeResponseDto>,displaySegments: null == displaySegments ? _self._displaySegments : displaySegments // ignore: cast_nullable_to_non_nullable
as List<DisplaySegmentResponseDto>,
  ));
}


}


/// @nodoc
mixin _$PhonemeResponseDto {

 int? get index; String? get symbol; int? get startMs; int? get endMs; int? get score; String? get status; double? get confidence; double? get rawScore; double? get alignmentConfidence; String? get likelyPronouncedAs;
/// Create a copy of PhonemeResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhonemeResponseDtoCopyWith<PhonemeResponseDto> get copyWith => _$PhonemeResponseDtoCopyWithImpl<PhonemeResponseDto>(this as PhonemeResponseDto, _$identity);

  /// Serializes this PhonemeResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhonemeResponseDto&&(identical(other.index, index) || other.index == index)&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.startMs, startMs) || other.startMs == startMs)&&(identical(other.endMs, endMs) || other.endMs == endMs)&&(identical(other.score, score) || other.score == score)&&(identical(other.status, status) || other.status == status)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.rawScore, rawScore) || other.rawScore == rawScore)&&(identical(other.alignmentConfidence, alignmentConfidence) || other.alignmentConfidence == alignmentConfidence)&&(identical(other.likelyPronouncedAs, likelyPronouncedAs) || other.likelyPronouncedAs == likelyPronouncedAs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,symbol,startMs,endMs,score,status,confidence,rawScore,alignmentConfidence,likelyPronouncedAs);

@override
String toString() {
  return 'PhonemeResponseDto(index: $index, symbol: $symbol, startMs: $startMs, endMs: $endMs, score: $score, status: $status, confidence: $confidence, rawScore: $rawScore, alignmentConfidence: $alignmentConfidence, likelyPronouncedAs: $likelyPronouncedAs)';
}


}

/// @nodoc
abstract mixin class $PhonemeResponseDtoCopyWith<$Res>  {
  factory $PhonemeResponseDtoCopyWith(PhonemeResponseDto value, $Res Function(PhonemeResponseDto) _then) = _$PhonemeResponseDtoCopyWithImpl;
@useResult
$Res call({
 int? index, String? symbol, int? startMs, int? endMs, int? score, String? status, double? confidence, double? rawScore, double? alignmentConfidence, String? likelyPronouncedAs
});




}
/// @nodoc
class _$PhonemeResponseDtoCopyWithImpl<$Res>
    implements $PhonemeResponseDtoCopyWith<$Res> {
  _$PhonemeResponseDtoCopyWithImpl(this._self, this._then);

  final PhonemeResponseDto _self;
  final $Res Function(PhonemeResponseDto) _then;

/// Create a copy of PhonemeResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? index = freezed,Object? symbol = freezed,Object? startMs = freezed,Object? endMs = freezed,Object? score = freezed,Object? status = freezed,Object? confidence = freezed,Object? rawScore = freezed,Object? alignmentConfidence = freezed,Object? likelyPronouncedAs = freezed,}) {
  return _then(_self.copyWith(
index: freezed == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int?,symbol: freezed == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String?,startMs: freezed == startMs ? _self.startMs : startMs // ignore: cast_nullable_to_non_nullable
as int?,endMs: freezed == endMs ? _self.endMs : endMs // ignore: cast_nullable_to_non_nullable
as int?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,rawScore: freezed == rawScore ? _self.rawScore : rawScore // ignore: cast_nullable_to_non_nullable
as double?,alignmentConfidence: freezed == alignmentConfidence ? _self.alignmentConfidence : alignmentConfidence // ignore: cast_nullable_to_non_nullable
as double?,likelyPronouncedAs: freezed == likelyPronouncedAs ? _self.likelyPronouncedAs : likelyPronouncedAs // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PhonemeResponseDto].
extension PhonemeResponseDtoPatterns on PhonemeResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhonemeResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhonemeResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhonemeResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _PhonemeResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhonemeResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _PhonemeResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? index,  String? symbol,  int? startMs,  int? endMs,  int? score,  String? status,  double? confidence,  double? rawScore,  double? alignmentConfidence,  String? likelyPronouncedAs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhonemeResponseDto() when $default != null:
return $default(_that.index,_that.symbol,_that.startMs,_that.endMs,_that.score,_that.status,_that.confidence,_that.rawScore,_that.alignmentConfidence,_that.likelyPronouncedAs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? index,  String? symbol,  int? startMs,  int? endMs,  int? score,  String? status,  double? confidence,  double? rawScore,  double? alignmentConfidence,  String? likelyPronouncedAs)  $default,) {final _that = this;
switch (_that) {
case _PhonemeResponseDto():
return $default(_that.index,_that.symbol,_that.startMs,_that.endMs,_that.score,_that.status,_that.confidence,_that.rawScore,_that.alignmentConfidence,_that.likelyPronouncedAs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? index,  String? symbol,  int? startMs,  int? endMs,  int? score,  String? status,  double? confidence,  double? rawScore,  double? alignmentConfidence,  String? likelyPronouncedAs)?  $default,) {final _that = this;
switch (_that) {
case _PhonemeResponseDto() when $default != null:
return $default(_that.index,_that.symbol,_that.startMs,_that.endMs,_that.score,_that.status,_that.confidence,_that.rawScore,_that.alignmentConfidence,_that.likelyPronouncedAs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PhonemeResponseDto extends PhonemeResponseDto {
  const _PhonemeResponseDto({this.index, this.symbol, this.startMs, this.endMs, this.score, this.status, this.confidence, this.rawScore, this.alignmentConfidence, this.likelyPronouncedAs}): super._();
  factory _PhonemeResponseDto.fromJson(Map<String, dynamic> json) => _$PhonemeResponseDtoFromJson(json);

@override final  int? index;
@override final  String? symbol;
@override final  int? startMs;
@override final  int? endMs;
@override final  int? score;
@override final  String? status;
@override final  double? confidence;
@override final  double? rawScore;
@override final  double? alignmentConfidence;
@override final  String? likelyPronouncedAs;

/// Create a copy of PhonemeResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhonemeResponseDtoCopyWith<_PhonemeResponseDto> get copyWith => __$PhonemeResponseDtoCopyWithImpl<_PhonemeResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhonemeResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhonemeResponseDto&&(identical(other.index, index) || other.index == index)&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.startMs, startMs) || other.startMs == startMs)&&(identical(other.endMs, endMs) || other.endMs == endMs)&&(identical(other.score, score) || other.score == score)&&(identical(other.status, status) || other.status == status)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.rawScore, rawScore) || other.rawScore == rawScore)&&(identical(other.alignmentConfidence, alignmentConfidence) || other.alignmentConfidence == alignmentConfidence)&&(identical(other.likelyPronouncedAs, likelyPronouncedAs) || other.likelyPronouncedAs == likelyPronouncedAs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,symbol,startMs,endMs,score,status,confidence,rawScore,alignmentConfidence,likelyPronouncedAs);

@override
String toString() {
  return 'PhonemeResponseDto(index: $index, symbol: $symbol, startMs: $startMs, endMs: $endMs, score: $score, status: $status, confidence: $confidence, rawScore: $rawScore, alignmentConfidence: $alignmentConfidence, likelyPronouncedAs: $likelyPronouncedAs)';
}


}

/// @nodoc
abstract mixin class _$PhonemeResponseDtoCopyWith<$Res> implements $PhonemeResponseDtoCopyWith<$Res> {
  factory _$PhonemeResponseDtoCopyWith(_PhonemeResponseDto value, $Res Function(_PhonemeResponseDto) _then) = __$PhonemeResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int? index, String? symbol, int? startMs, int? endMs, int? score, String? status, double? confidence, double? rawScore, double? alignmentConfidence, String? likelyPronouncedAs
});




}
/// @nodoc
class __$PhonemeResponseDtoCopyWithImpl<$Res>
    implements _$PhonemeResponseDtoCopyWith<$Res> {
  __$PhonemeResponseDtoCopyWithImpl(this._self, this._then);

  final _PhonemeResponseDto _self;
  final $Res Function(_PhonemeResponseDto) _then;

/// Create a copy of PhonemeResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? index = freezed,Object? symbol = freezed,Object? startMs = freezed,Object? endMs = freezed,Object? score = freezed,Object? status = freezed,Object? confidence = freezed,Object? rawScore = freezed,Object? alignmentConfidence = freezed,Object? likelyPronouncedAs = freezed,}) {
  return _then(_PhonemeResponseDto(
index: freezed == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int?,symbol: freezed == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String?,startMs: freezed == startMs ? _self.startMs : startMs // ignore: cast_nullable_to_non_nullable
as int?,endMs: freezed == endMs ? _self.endMs : endMs // ignore: cast_nullable_to_non_nullable
as int?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,rawScore: freezed == rawScore ? _self.rawScore : rawScore // ignore: cast_nullable_to_non_nullable
as double?,alignmentConfidence: freezed == alignmentConfidence ? _self.alignmentConfidence : alignmentConfidence // ignore: cast_nullable_to_non_nullable
as double?,likelyPronouncedAs: freezed == likelyPronouncedAs ? _self.likelyPronouncedAs : likelyPronouncedAs // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DisplaySegmentResponseDto {

 String? get text; int? get startChar; int? get endChar; int? get score; String? get status; List<int> get phonemeIndexes;
/// Create a copy of DisplaySegmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DisplaySegmentResponseDtoCopyWith<DisplaySegmentResponseDto> get copyWith => _$DisplaySegmentResponseDtoCopyWithImpl<DisplaySegmentResponseDto>(this as DisplaySegmentResponseDto, _$identity);

  /// Serializes this DisplaySegmentResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DisplaySegmentResponseDto&&(identical(other.text, text) || other.text == text)&&(identical(other.startChar, startChar) || other.startChar == startChar)&&(identical(other.endChar, endChar) || other.endChar == endChar)&&(identical(other.score, score) || other.score == score)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.phonemeIndexes, phonemeIndexes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,startChar,endChar,score,status,const DeepCollectionEquality().hash(phonemeIndexes));

@override
String toString() {
  return 'DisplaySegmentResponseDto(text: $text, startChar: $startChar, endChar: $endChar, score: $score, status: $status, phonemeIndexes: $phonemeIndexes)';
}


}

/// @nodoc
abstract mixin class $DisplaySegmentResponseDtoCopyWith<$Res>  {
  factory $DisplaySegmentResponseDtoCopyWith(DisplaySegmentResponseDto value, $Res Function(DisplaySegmentResponseDto) _then) = _$DisplaySegmentResponseDtoCopyWithImpl;
@useResult
$Res call({
 String? text, int? startChar, int? endChar, int? score, String? status, List<int> phonemeIndexes
});




}
/// @nodoc
class _$DisplaySegmentResponseDtoCopyWithImpl<$Res>
    implements $DisplaySegmentResponseDtoCopyWith<$Res> {
  _$DisplaySegmentResponseDtoCopyWithImpl(this._self, this._then);

  final DisplaySegmentResponseDto _self;
  final $Res Function(DisplaySegmentResponseDto) _then;

/// Create a copy of DisplaySegmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = freezed,Object? startChar = freezed,Object? endChar = freezed,Object? score = freezed,Object? status = freezed,Object? phonemeIndexes = null,}) {
  return _then(_self.copyWith(
text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,startChar: freezed == startChar ? _self.startChar : startChar // ignore: cast_nullable_to_non_nullable
as int?,endChar: freezed == endChar ? _self.endChar : endChar // ignore: cast_nullable_to_non_nullable
as int?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,phonemeIndexes: null == phonemeIndexes ? _self.phonemeIndexes : phonemeIndexes // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [DisplaySegmentResponseDto].
extension DisplaySegmentResponseDtoPatterns on DisplaySegmentResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DisplaySegmentResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DisplaySegmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DisplaySegmentResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _DisplaySegmentResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DisplaySegmentResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _DisplaySegmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? text,  int? startChar,  int? endChar,  int? score,  String? status,  List<int> phonemeIndexes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DisplaySegmentResponseDto() when $default != null:
return $default(_that.text,_that.startChar,_that.endChar,_that.score,_that.status,_that.phonemeIndexes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? text,  int? startChar,  int? endChar,  int? score,  String? status,  List<int> phonemeIndexes)  $default,) {final _that = this;
switch (_that) {
case _DisplaySegmentResponseDto():
return $default(_that.text,_that.startChar,_that.endChar,_that.score,_that.status,_that.phonemeIndexes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? text,  int? startChar,  int? endChar,  int? score,  String? status,  List<int> phonemeIndexes)?  $default,) {final _that = this;
switch (_that) {
case _DisplaySegmentResponseDto() when $default != null:
return $default(_that.text,_that.startChar,_that.endChar,_that.score,_that.status,_that.phonemeIndexes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DisplaySegmentResponseDto extends DisplaySegmentResponseDto {
  const _DisplaySegmentResponseDto({this.text, this.startChar, this.endChar, this.score, this.status, final  List<int> phonemeIndexes = const <int>[]}): _phonemeIndexes = phonemeIndexes,super._();
  factory _DisplaySegmentResponseDto.fromJson(Map<String, dynamic> json) => _$DisplaySegmentResponseDtoFromJson(json);

@override final  String? text;
@override final  int? startChar;
@override final  int? endChar;
@override final  int? score;
@override final  String? status;
 final  List<int> _phonemeIndexes;
@override@JsonKey() List<int> get phonemeIndexes {
  if (_phonemeIndexes is EqualUnmodifiableListView) return _phonemeIndexes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phonemeIndexes);
}


/// Create a copy of DisplaySegmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DisplaySegmentResponseDtoCopyWith<_DisplaySegmentResponseDto> get copyWith => __$DisplaySegmentResponseDtoCopyWithImpl<_DisplaySegmentResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DisplaySegmentResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DisplaySegmentResponseDto&&(identical(other.text, text) || other.text == text)&&(identical(other.startChar, startChar) || other.startChar == startChar)&&(identical(other.endChar, endChar) || other.endChar == endChar)&&(identical(other.score, score) || other.score == score)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._phonemeIndexes, _phonemeIndexes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,startChar,endChar,score,status,const DeepCollectionEquality().hash(_phonemeIndexes));

@override
String toString() {
  return 'DisplaySegmentResponseDto(text: $text, startChar: $startChar, endChar: $endChar, score: $score, status: $status, phonemeIndexes: $phonemeIndexes)';
}


}

/// @nodoc
abstract mixin class _$DisplaySegmentResponseDtoCopyWith<$Res> implements $DisplaySegmentResponseDtoCopyWith<$Res> {
  factory _$DisplaySegmentResponseDtoCopyWith(_DisplaySegmentResponseDto value, $Res Function(_DisplaySegmentResponseDto) _then) = __$DisplaySegmentResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String? text, int? startChar, int? endChar, int? score, String? status, List<int> phonemeIndexes
});




}
/// @nodoc
class __$DisplaySegmentResponseDtoCopyWithImpl<$Res>
    implements _$DisplaySegmentResponseDtoCopyWith<$Res> {
  __$DisplaySegmentResponseDtoCopyWithImpl(this._self, this._then);

  final _DisplaySegmentResponseDto _self;
  final $Res Function(_DisplaySegmentResponseDto) _then;

/// Create a copy of DisplaySegmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = freezed,Object? startChar = freezed,Object? endChar = freezed,Object? score = freezed,Object? status = freezed,Object? phonemeIndexes = null,}) {
  return _then(_DisplaySegmentResponseDto(
text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,startChar: freezed == startChar ? _self.startChar : startChar // ignore: cast_nullable_to_non_nullable
as int?,endChar: freezed == endChar ? _self.endChar : endChar // ignore: cast_nullable_to_non_nullable
as int?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,phonemeIndexes: null == phonemeIndexes ? _self._phonemeIndexes : phonemeIndexes // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

// dart format on
