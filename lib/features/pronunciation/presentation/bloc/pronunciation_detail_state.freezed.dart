// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PronunciationDetailState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDetailState()';
}


}

/// @nodoc
class $PronunciationDetailStateCopyWith<$Res>  {
$PronunciationDetailStateCopyWith(PronunciationDetailState _, $Res Function(PronunciationDetailState) __);
}


/// Adds pattern-matching-related methods to [PronunciationDetailState].
extension PronunciationDetailStatePatterns on PronunciationDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PronunciationDetailInitial value)?  initial,TResult Function( PronunciationDetailLoading value)?  loading,TResult Function( PronunciationDetailLoaded value)?  loaded,TResult Function( PronunciationDetailNotFound value)?  notFound,TResult Function( PronunciationDetailFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PronunciationDetailInitial() when initial != null:
return initial(_that);case PronunciationDetailLoading() when loading != null:
return loading(_that);case PronunciationDetailLoaded() when loaded != null:
return loaded(_that);case PronunciationDetailNotFound() when notFound != null:
return notFound(_that);case PronunciationDetailFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PronunciationDetailInitial value)  initial,required TResult Function( PronunciationDetailLoading value)  loading,required TResult Function( PronunciationDetailLoaded value)  loaded,required TResult Function( PronunciationDetailNotFound value)  notFound,required TResult Function( PronunciationDetailFailure value)  failure,}){
final _that = this;
switch (_that) {
case PronunciationDetailInitial():
return initial(_that);case PronunciationDetailLoading():
return loading(_that);case PronunciationDetailLoaded():
return loaded(_that);case PronunciationDetailNotFound():
return notFound(_that);case PronunciationDetailFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PronunciationDetailInitial value)?  initial,TResult? Function( PronunciationDetailLoading value)?  loading,TResult? Function( PronunciationDetailLoaded value)?  loaded,TResult? Function( PronunciationDetailNotFound value)?  notFound,TResult? Function( PronunciationDetailFailure value)?  failure,}){
final _that = this;
switch (_that) {
case PronunciationDetailInitial() when initial != null:
return initial(_that);case PronunciationDetailLoading() when loading != null:
return loading(_that);case PronunciationDetailLoaded() when loaded != null:
return loaded(_that);case PronunciationDetailNotFound() when notFound != null:
return notFound(_that);case PronunciationDetailFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( PronunciationAttemptDetail detail)?  loaded,TResult Function()?  notFound,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PronunciationDetailInitial() when initial != null:
return initial();case PronunciationDetailLoading() when loading != null:
return loading();case PronunciationDetailLoaded() when loaded != null:
return loaded(_that.detail);case PronunciationDetailNotFound() when notFound != null:
return notFound();case PronunciationDetailFailure() when failure != null:
return failure(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( PronunciationAttemptDetail detail)  loaded,required TResult Function()  notFound,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case PronunciationDetailInitial():
return initial();case PronunciationDetailLoading():
return loading();case PronunciationDetailLoaded():
return loaded(_that.detail);case PronunciationDetailNotFound():
return notFound();case PronunciationDetailFailure():
return failure(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( PronunciationAttemptDetail detail)?  loaded,TResult? Function()?  notFound,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case PronunciationDetailInitial() when initial != null:
return initial();case PronunciationDetailLoading() when loading != null:
return loading();case PronunciationDetailLoaded() when loaded != null:
return loaded(_that.detail);case PronunciationDetailNotFound() when notFound != null:
return notFound();case PronunciationDetailFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class PronunciationDetailInitial implements PronunciationDetailState {
  const PronunciationDetailInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDetailInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDetailState.initial()';
}


}




/// @nodoc


class PronunciationDetailLoading implements PronunciationDetailState {
  const PronunciationDetailLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDetailState.loading()';
}


}




/// @nodoc


class PronunciationDetailLoaded implements PronunciationDetailState {
  const PronunciationDetailLoaded(this.detail);
  

 final  PronunciationAttemptDetail detail;

/// Create a copy of PronunciationDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDetailLoadedCopyWith<PronunciationDetailLoaded> get copyWith => _$PronunciationDetailLoadedCopyWithImpl<PronunciationDetailLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDetailLoaded&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode => Object.hash(runtimeType,detail);

@override
String toString() {
  return 'PronunciationDetailState.loaded(detail: $detail)';
}


}

/// @nodoc
abstract mixin class $PronunciationDetailLoadedCopyWith<$Res> implements $PronunciationDetailStateCopyWith<$Res> {
  factory $PronunciationDetailLoadedCopyWith(PronunciationDetailLoaded value, $Res Function(PronunciationDetailLoaded) _then) = _$PronunciationDetailLoadedCopyWithImpl;
@useResult
$Res call({
 PronunciationAttemptDetail detail
});




}
/// @nodoc
class _$PronunciationDetailLoadedCopyWithImpl<$Res>
    implements $PronunciationDetailLoadedCopyWith<$Res> {
  _$PronunciationDetailLoadedCopyWithImpl(this._self, this._then);

  final PronunciationDetailLoaded _self;
  final $Res Function(PronunciationDetailLoaded) _then;

/// Create a copy of PronunciationDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? detail = null,}) {
  return _then(PronunciationDetailLoaded(
null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as PronunciationAttemptDetail,
  ));
}


}

/// @nodoc


class PronunciationDetailNotFound implements PronunciationDetailState {
  const PronunciationDetailNotFound();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDetailNotFound);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDetailState.notFound()';
}


}




/// @nodoc


class PronunciationDetailFailure implements PronunciationDetailState {
  const PronunciationDetailFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of PronunciationDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDetailFailureCopyWith<PronunciationDetailFailure> get copyWith => _$PronunciationDetailFailureCopyWithImpl<PronunciationDetailFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDetailFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'PronunciationDetailState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PronunciationDetailFailureCopyWith<$Res> implements $PronunciationDetailStateCopyWith<$Res> {
  factory $PronunciationDetailFailureCopyWith(PronunciationDetailFailure value, $Res Function(PronunciationDetailFailure) _then) = _$PronunciationDetailFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$PronunciationDetailFailureCopyWithImpl<$Res>
    implements $PronunciationDetailFailureCopyWith<$Res> {
  _$PronunciationDetailFailureCopyWithImpl(this._self, this._then);

  final PronunciationDetailFailure _self;
  final $Res Function(PronunciationDetailFailure) _then;

/// Create a copy of PronunciationDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(PronunciationDetailFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
