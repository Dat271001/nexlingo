// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'assessment_model_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AssessmentModelDto {

 String get name; String get version; String get dataFreezeVersion; String get scoreMappingVersion;
/// Create a copy of AssessmentModelDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssessmentModelDtoCopyWith<AssessmentModelDto> get copyWith => _$AssessmentModelDtoCopyWithImpl<AssessmentModelDto>(this as AssessmentModelDto, _$identity);

  /// Serializes this AssessmentModelDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssessmentModelDto&&(identical(other.name, name) || other.name == name)&&(identical(other.version, version) || other.version == version)&&(identical(other.dataFreezeVersion, dataFreezeVersion) || other.dataFreezeVersion == dataFreezeVersion)&&(identical(other.scoreMappingVersion, scoreMappingVersion) || other.scoreMappingVersion == scoreMappingVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,version,dataFreezeVersion,scoreMappingVersion);

@override
String toString() {
  return 'AssessmentModelDto(name: $name, version: $version, dataFreezeVersion: $dataFreezeVersion, scoreMappingVersion: $scoreMappingVersion)';
}


}

/// @nodoc
abstract mixin class $AssessmentModelDtoCopyWith<$Res>  {
  factory $AssessmentModelDtoCopyWith(AssessmentModelDto value, $Res Function(AssessmentModelDto) _then) = _$AssessmentModelDtoCopyWithImpl;
@useResult
$Res call({
 String name, String version, String dataFreezeVersion, String scoreMappingVersion
});




}
/// @nodoc
class _$AssessmentModelDtoCopyWithImpl<$Res>
    implements $AssessmentModelDtoCopyWith<$Res> {
  _$AssessmentModelDtoCopyWithImpl(this._self, this._then);

  final AssessmentModelDto _self;
  final $Res Function(AssessmentModelDto) _then;

/// Create a copy of AssessmentModelDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? version = null,Object? dataFreezeVersion = null,Object? scoreMappingVersion = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,dataFreezeVersion: null == dataFreezeVersion ? _self.dataFreezeVersion : dataFreezeVersion // ignore: cast_nullable_to_non_nullable
as String,scoreMappingVersion: null == scoreMappingVersion ? _self.scoreMappingVersion : scoreMappingVersion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AssessmentModelDto].
extension AssessmentModelDtoPatterns on AssessmentModelDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssessmentModelDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssessmentModelDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssessmentModelDto value)  $default,){
final _that = this;
switch (_that) {
case _AssessmentModelDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssessmentModelDto value)?  $default,){
final _that = this;
switch (_that) {
case _AssessmentModelDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String version,  String dataFreezeVersion,  String scoreMappingVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssessmentModelDto() when $default != null:
return $default(_that.name,_that.version,_that.dataFreezeVersion,_that.scoreMappingVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String version,  String dataFreezeVersion,  String scoreMappingVersion)  $default,) {final _that = this;
switch (_that) {
case _AssessmentModelDto():
return $default(_that.name,_that.version,_that.dataFreezeVersion,_that.scoreMappingVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String version,  String dataFreezeVersion,  String scoreMappingVersion)?  $default,) {final _that = this;
switch (_that) {
case _AssessmentModelDto() when $default != null:
return $default(_that.name,_that.version,_that.dataFreezeVersion,_that.scoreMappingVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssessmentModelDto extends AssessmentModelDto {
  const _AssessmentModelDto({required this.name, required this.version, required this.dataFreezeVersion, required this.scoreMappingVersion}): super._();
  factory _AssessmentModelDto.fromJson(Map<String, dynamic> json) => _$AssessmentModelDtoFromJson(json);

@override final  String name;
@override final  String version;
@override final  String dataFreezeVersion;
@override final  String scoreMappingVersion;

/// Create a copy of AssessmentModelDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssessmentModelDtoCopyWith<_AssessmentModelDto> get copyWith => __$AssessmentModelDtoCopyWithImpl<_AssessmentModelDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssessmentModelDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssessmentModelDto&&(identical(other.name, name) || other.name == name)&&(identical(other.version, version) || other.version == version)&&(identical(other.dataFreezeVersion, dataFreezeVersion) || other.dataFreezeVersion == dataFreezeVersion)&&(identical(other.scoreMappingVersion, scoreMappingVersion) || other.scoreMappingVersion == scoreMappingVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,version,dataFreezeVersion,scoreMappingVersion);

@override
String toString() {
  return 'AssessmentModelDto(name: $name, version: $version, dataFreezeVersion: $dataFreezeVersion, scoreMappingVersion: $scoreMappingVersion)';
}


}

/// @nodoc
abstract mixin class _$AssessmentModelDtoCopyWith<$Res> implements $AssessmentModelDtoCopyWith<$Res> {
  factory _$AssessmentModelDtoCopyWith(_AssessmentModelDto value, $Res Function(_AssessmentModelDto) _then) = __$AssessmentModelDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, String version, String dataFreezeVersion, String scoreMappingVersion
});




}
/// @nodoc
class __$AssessmentModelDtoCopyWithImpl<$Res>
    implements _$AssessmentModelDtoCopyWith<$Res> {
  __$AssessmentModelDtoCopyWithImpl(this._self, this._then);

  final _AssessmentModelDto _self;
  final $Res Function(_AssessmentModelDto) _then;

/// Create a copy of AssessmentModelDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? version = null,Object? dataFreezeVersion = null,Object? scoreMappingVersion = null,}) {
  return _then(_AssessmentModelDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,dataFreezeVersion: null == dataFreezeVersion ? _self.dataFreezeVersion : dataFreezeVersion // ignore: cast_nullable_to_non_nullable
as String,scoreMappingVersion: null == scoreMappingVersion ? _self.scoreMappingVersion : scoreMappingVersion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
