// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_detail_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PronunciationDetailEvent {

 String get attemptId;
/// Create a copy of PronunciationDetailEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDetailEventCopyWith<PronunciationDetailEvent> get copyWith => _$PronunciationDetailEventCopyWithImpl<PronunciationDetailEvent>(this as PronunciationDetailEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDetailEvent&&(identical(other.attemptId, attemptId) || other.attemptId == attemptId));
}


@override
int get hashCode => Object.hash(runtimeType,attemptId);

@override
String toString() {
  return 'PronunciationDetailEvent(attemptId: $attemptId)';
}


}

/// @nodoc
abstract mixin class $PronunciationDetailEventCopyWith<$Res>  {
  factory $PronunciationDetailEventCopyWith(PronunciationDetailEvent value, $Res Function(PronunciationDetailEvent) _then) = _$PronunciationDetailEventCopyWithImpl;
@useResult
$Res call({
 String attemptId
});




}
/// @nodoc
class _$PronunciationDetailEventCopyWithImpl<$Res>
    implements $PronunciationDetailEventCopyWith<$Res> {
  _$PronunciationDetailEventCopyWithImpl(this._self, this._then);

  final PronunciationDetailEvent _self;
  final $Res Function(PronunciationDetailEvent) _then;

/// Create a copy of PronunciationDetailEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attemptId = null,}) {
  return _then(_self.copyWith(
attemptId: null == attemptId ? _self.attemptId : attemptId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PronunciationDetailEvent].
extension PronunciationDetailEventPatterns on PronunciationDetailEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PronunciationDetailRequested value)?  requested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PronunciationDetailRequested() when requested != null:
return requested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PronunciationDetailRequested value)  requested,}){
final _that = this;
switch (_that) {
case PronunciationDetailRequested():
return requested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PronunciationDetailRequested value)?  requested,}){
final _that = this;
switch (_that) {
case PronunciationDetailRequested() when requested != null:
return requested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String attemptId)?  requested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PronunciationDetailRequested() when requested != null:
return requested(_that.attemptId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String attemptId)  requested,}) {final _that = this;
switch (_that) {
case PronunciationDetailRequested():
return requested(_that.attemptId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String attemptId)?  requested,}) {final _that = this;
switch (_that) {
case PronunciationDetailRequested() when requested != null:
return requested(_that.attemptId);case _:
  return null;

}
}

}

/// @nodoc


class PronunciationDetailRequested implements PronunciationDetailEvent {
  const PronunciationDetailRequested(this.attemptId);
  

@override final  String attemptId;

/// Create a copy of PronunciationDetailEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDetailRequestedCopyWith<PronunciationDetailRequested> get copyWith => _$PronunciationDetailRequestedCopyWithImpl<PronunciationDetailRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDetailRequested&&(identical(other.attemptId, attemptId) || other.attemptId == attemptId));
}


@override
int get hashCode => Object.hash(runtimeType,attemptId);

@override
String toString() {
  return 'PronunciationDetailEvent.requested(attemptId: $attemptId)';
}


}

/// @nodoc
abstract mixin class $PronunciationDetailRequestedCopyWith<$Res> implements $PronunciationDetailEventCopyWith<$Res> {
  factory $PronunciationDetailRequestedCopyWith(PronunciationDetailRequested value, $Res Function(PronunciationDetailRequested) _then) = _$PronunciationDetailRequestedCopyWithImpl;
@override @useResult
$Res call({
 String attemptId
});




}
/// @nodoc
class _$PronunciationDetailRequestedCopyWithImpl<$Res>
    implements $PronunciationDetailRequestedCopyWith<$Res> {
  _$PronunciationDetailRequestedCopyWithImpl(this._self, this._then);

  final PronunciationDetailRequested _self;
  final $Res Function(PronunciationDetailRequested) _then;

/// Create a copy of PronunciationDetailEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attemptId = null,}) {
  return _then(PronunciationDetailRequested(
null == attemptId ? _self.attemptId : attemptId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
