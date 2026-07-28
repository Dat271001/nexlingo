// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'probabilities_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProbabilitiesResponseDto {

@JsonKey(name: 'WRONG') double get wrong;@JsonKey(name: 'NEARLY_CORRECT') double get nearlyCorrect;@JsonKey(name: 'CORRECT') double get correct;
/// Create a copy of ProbabilitiesResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProbabilitiesResponseDtoCopyWith<ProbabilitiesResponseDto> get copyWith => _$ProbabilitiesResponseDtoCopyWithImpl<ProbabilitiesResponseDto>(this as ProbabilitiesResponseDto, _$identity);

  /// Serializes this ProbabilitiesResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProbabilitiesResponseDto&&(identical(other.wrong, wrong) || other.wrong == wrong)&&(identical(other.nearlyCorrect, nearlyCorrect) || other.nearlyCorrect == nearlyCorrect)&&(identical(other.correct, correct) || other.correct == correct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,wrong,nearlyCorrect,correct);

@override
String toString() {
  return 'ProbabilitiesResponseDto(wrong: $wrong, nearlyCorrect: $nearlyCorrect, correct: $correct)';
}


}

/// @nodoc
abstract mixin class $ProbabilitiesResponseDtoCopyWith<$Res>  {
  factory $ProbabilitiesResponseDtoCopyWith(ProbabilitiesResponseDto value, $Res Function(ProbabilitiesResponseDto) _then) = _$ProbabilitiesResponseDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'WRONG') double wrong,@JsonKey(name: 'NEARLY_CORRECT') double nearlyCorrect,@JsonKey(name: 'CORRECT') double correct
});




}
/// @nodoc
class _$ProbabilitiesResponseDtoCopyWithImpl<$Res>
    implements $ProbabilitiesResponseDtoCopyWith<$Res> {
  _$ProbabilitiesResponseDtoCopyWithImpl(this._self, this._then);

  final ProbabilitiesResponseDto _self;
  final $Res Function(ProbabilitiesResponseDto) _then;

/// Create a copy of ProbabilitiesResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? wrong = null,Object? nearlyCorrect = null,Object? correct = null,}) {
  return _then(_self.copyWith(
wrong: null == wrong ? _self.wrong : wrong // ignore: cast_nullable_to_non_nullable
as double,nearlyCorrect: null == nearlyCorrect ? _self.nearlyCorrect : nearlyCorrect // ignore: cast_nullable_to_non_nullable
as double,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ProbabilitiesResponseDto].
extension ProbabilitiesResponseDtoPatterns on ProbabilitiesResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProbabilitiesResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProbabilitiesResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProbabilitiesResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _ProbabilitiesResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProbabilitiesResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProbabilitiesResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'WRONG')  double wrong, @JsonKey(name: 'NEARLY_CORRECT')  double nearlyCorrect, @JsonKey(name: 'CORRECT')  double correct)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProbabilitiesResponseDto() when $default != null:
return $default(_that.wrong,_that.nearlyCorrect,_that.correct);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'WRONG')  double wrong, @JsonKey(name: 'NEARLY_CORRECT')  double nearlyCorrect, @JsonKey(name: 'CORRECT')  double correct)  $default,) {final _that = this;
switch (_that) {
case _ProbabilitiesResponseDto():
return $default(_that.wrong,_that.nearlyCorrect,_that.correct);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'WRONG')  double wrong, @JsonKey(name: 'NEARLY_CORRECT')  double nearlyCorrect, @JsonKey(name: 'CORRECT')  double correct)?  $default,) {final _that = this;
switch (_that) {
case _ProbabilitiesResponseDto() when $default != null:
return $default(_that.wrong,_that.nearlyCorrect,_that.correct);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProbabilitiesResponseDto extends ProbabilitiesResponseDto {
  const _ProbabilitiesResponseDto({@JsonKey(name: 'WRONG') required this.wrong, @JsonKey(name: 'NEARLY_CORRECT') required this.nearlyCorrect, @JsonKey(name: 'CORRECT') required this.correct}): super._();
  factory _ProbabilitiesResponseDto.fromJson(Map<String, dynamic> json) => _$ProbabilitiesResponseDtoFromJson(json);

@override@JsonKey(name: 'WRONG') final  double wrong;
@override@JsonKey(name: 'NEARLY_CORRECT') final  double nearlyCorrect;
@override@JsonKey(name: 'CORRECT') final  double correct;

/// Create a copy of ProbabilitiesResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProbabilitiesResponseDtoCopyWith<_ProbabilitiesResponseDto> get copyWith => __$ProbabilitiesResponseDtoCopyWithImpl<_ProbabilitiesResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProbabilitiesResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProbabilitiesResponseDto&&(identical(other.wrong, wrong) || other.wrong == wrong)&&(identical(other.nearlyCorrect, nearlyCorrect) || other.nearlyCorrect == nearlyCorrect)&&(identical(other.correct, correct) || other.correct == correct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,wrong,nearlyCorrect,correct);

@override
String toString() {
  return 'ProbabilitiesResponseDto(wrong: $wrong, nearlyCorrect: $nearlyCorrect, correct: $correct)';
}


}

/// @nodoc
abstract mixin class _$ProbabilitiesResponseDtoCopyWith<$Res> implements $ProbabilitiesResponseDtoCopyWith<$Res> {
  factory _$ProbabilitiesResponseDtoCopyWith(_ProbabilitiesResponseDto value, $Res Function(_ProbabilitiesResponseDto) _then) = __$ProbabilitiesResponseDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'WRONG') double wrong,@JsonKey(name: 'NEARLY_CORRECT') double nearlyCorrect,@JsonKey(name: 'CORRECT') double correct
});




}
/// @nodoc
class __$ProbabilitiesResponseDtoCopyWithImpl<$Res>
    implements _$ProbabilitiesResponseDtoCopyWith<$Res> {
  __$ProbabilitiesResponseDtoCopyWithImpl(this._self, this._then);

  final _ProbabilitiesResponseDto _self;
  final $Res Function(_ProbabilitiesResponseDto) _then;

/// Create a copy of ProbabilitiesResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? wrong = null,Object? nearlyCorrect = null,Object? correct = null,}) {
  return _then(_ProbabilitiesResponseDto(
wrong: null == wrong ? _self.wrong : wrong // ignore: cast_nullable_to_non_nullable
as double,nearlyCorrect: null == nearlyCorrect ? _self.nearlyCorrect : nearlyCorrect // ignore: cast_nullable_to_non_nullable
as double,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
