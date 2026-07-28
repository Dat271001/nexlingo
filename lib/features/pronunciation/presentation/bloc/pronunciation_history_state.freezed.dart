// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_history_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PronunciationHistoryState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationHistoryState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationHistoryState()';
}


}

/// @nodoc
class $PronunciationHistoryStateCopyWith<$Res>  {
$PronunciationHistoryStateCopyWith(PronunciationHistoryState _, $Res Function(PronunciationHistoryState) __);
}


/// Adds pattern-matching-related methods to [PronunciationHistoryState].
extension PronunciationHistoryStatePatterns on PronunciationHistoryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PronunciationHistoryInitial value)?  initial,TResult Function( PronunciationHistoryLoading value)?  loading,TResult Function( PronunciationHistoryLoaded value)?  loaded,TResult Function( PronunciationHistoryEmpty value)?  empty,TResult Function( PronunciationHistoryFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PronunciationHistoryInitial() when initial != null:
return initial(_that);case PronunciationHistoryLoading() when loading != null:
return loading(_that);case PronunciationHistoryLoaded() when loaded != null:
return loaded(_that);case PronunciationHistoryEmpty() when empty != null:
return empty(_that);case PronunciationHistoryFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PronunciationHistoryInitial value)  initial,required TResult Function( PronunciationHistoryLoading value)  loading,required TResult Function( PronunciationHistoryLoaded value)  loaded,required TResult Function( PronunciationHistoryEmpty value)  empty,required TResult Function( PronunciationHistoryFailure value)  failure,}){
final _that = this;
switch (_that) {
case PronunciationHistoryInitial():
return initial(_that);case PronunciationHistoryLoading():
return loading(_that);case PronunciationHistoryLoaded():
return loaded(_that);case PronunciationHistoryEmpty():
return empty(_that);case PronunciationHistoryFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PronunciationHistoryInitial value)?  initial,TResult? Function( PronunciationHistoryLoading value)?  loading,TResult? Function( PronunciationHistoryLoaded value)?  loaded,TResult? Function( PronunciationHistoryEmpty value)?  empty,TResult? Function( PronunciationHistoryFailure value)?  failure,}){
final _that = this;
switch (_that) {
case PronunciationHistoryInitial() when initial != null:
return initial(_that);case PronunciationHistoryLoading() when loading != null:
return loading(_that);case PronunciationHistoryLoaded() when loaded != null:
return loaded(_that);case PronunciationHistoryEmpty() when empty != null:
return empty(_that);case PronunciationHistoryFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( PronunciationAttemptPage page)?  loaded,TResult Function()?  empty,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PronunciationHistoryInitial() when initial != null:
return initial();case PronunciationHistoryLoading() when loading != null:
return loading();case PronunciationHistoryLoaded() when loaded != null:
return loaded(_that.page);case PronunciationHistoryEmpty() when empty != null:
return empty();case PronunciationHistoryFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( PronunciationAttemptPage page)  loaded,required TResult Function()  empty,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case PronunciationHistoryInitial():
return initial();case PronunciationHistoryLoading():
return loading();case PronunciationHistoryLoaded():
return loaded(_that.page);case PronunciationHistoryEmpty():
return empty();case PronunciationHistoryFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( PronunciationAttemptPage page)?  loaded,TResult? Function()?  empty,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case PronunciationHistoryInitial() when initial != null:
return initial();case PronunciationHistoryLoading() when loading != null:
return loading();case PronunciationHistoryLoaded() when loaded != null:
return loaded(_that.page);case PronunciationHistoryEmpty() when empty != null:
return empty();case PronunciationHistoryFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class PronunciationHistoryInitial implements PronunciationHistoryState {
  const PronunciationHistoryInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationHistoryInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationHistoryState.initial()';
}


}




/// @nodoc


class PronunciationHistoryLoading implements PronunciationHistoryState {
  const PronunciationHistoryLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationHistoryLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationHistoryState.loading()';
}


}




/// @nodoc


class PronunciationHistoryLoaded implements PronunciationHistoryState {
  const PronunciationHistoryLoaded({required this.page});
  

 final  PronunciationAttemptPage page;

/// Create a copy of PronunciationHistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationHistoryLoadedCopyWith<PronunciationHistoryLoaded> get copyWith => _$PronunciationHistoryLoadedCopyWithImpl<PronunciationHistoryLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationHistoryLoaded&&(identical(other.page, page) || other.page == page));
}


@override
int get hashCode => Object.hash(runtimeType,page);

@override
String toString() {
  return 'PronunciationHistoryState.loaded(page: $page)';
}


}

/// @nodoc
abstract mixin class $PronunciationHistoryLoadedCopyWith<$Res> implements $PronunciationHistoryStateCopyWith<$Res> {
  factory $PronunciationHistoryLoadedCopyWith(PronunciationHistoryLoaded value, $Res Function(PronunciationHistoryLoaded) _then) = _$PronunciationHistoryLoadedCopyWithImpl;
@useResult
$Res call({
 PronunciationAttemptPage page
});




}
/// @nodoc
class _$PronunciationHistoryLoadedCopyWithImpl<$Res>
    implements $PronunciationHistoryLoadedCopyWith<$Res> {
  _$PronunciationHistoryLoadedCopyWithImpl(this._self, this._then);

  final PronunciationHistoryLoaded _self;
  final $Res Function(PronunciationHistoryLoaded) _then;

/// Create a copy of PronunciationHistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? page = null,}) {
  return _then(PronunciationHistoryLoaded(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as PronunciationAttemptPage,
  ));
}


}

/// @nodoc


class PronunciationHistoryEmpty implements PronunciationHistoryState {
  const PronunciationHistoryEmpty();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationHistoryEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationHistoryState.empty()';
}


}




/// @nodoc


class PronunciationHistoryFailure implements PronunciationHistoryState {
  const PronunciationHistoryFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of PronunciationHistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationHistoryFailureCopyWith<PronunciationHistoryFailure> get copyWith => _$PronunciationHistoryFailureCopyWithImpl<PronunciationHistoryFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationHistoryFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'PronunciationHistoryState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PronunciationHistoryFailureCopyWith<$Res> implements $PronunciationHistoryStateCopyWith<$Res> {
  factory $PronunciationHistoryFailureCopyWith(PronunciationHistoryFailure value, $Res Function(PronunciationHistoryFailure) _then) = _$PronunciationHistoryFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$PronunciationHistoryFailureCopyWithImpl<$Res>
    implements $PronunciationHistoryFailureCopyWith<$Res> {
  _$PronunciationHistoryFailureCopyWithImpl(this._self, this._then);

  final PronunciationHistoryFailure _self;
  final $Res Function(PronunciationHistoryFailure) _then;

/// Create a copy of PronunciationHistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(PronunciationHistoryFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
