// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_dialogue_list_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PronunciationDialogueListEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueListEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueListEvent()';
}


}

/// @nodoc
class $PronunciationDialogueListEventCopyWith<$Res>  {
$PronunciationDialogueListEventCopyWith(PronunciationDialogueListEvent _, $Res Function(PronunciationDialogueListEvent) __);
}


/// Adds pattern-matching-related methods to [PronunciationDialogueListEvent].
extension PronunciationDialogueListEventPatterns on PronunciationDialogueListEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PronunciationDialogueListStarted value)?  started,TResult Function( PronunciationDialogueListRefreshed value)?  refreshed,TResult Function( PronunciationDialogueListLoadMoreRequested value)?  loadMoreRequested,TResult Function( PronunciationDialogueDifficultyChanged value)?  difficultyChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PronunciationDialogueListStarted() when started != null:
return started(_that);case PronunciationDialogueListRefreshed() when refreshed != null:
return refreshed(_that);case PronunciationDialogueListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case PronunciationDialogueDifficultyChanged() when difficultyChanged != null:
return difficultyChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PronunciationDialogueListStarted value)  started,required TResult Function( PronunciationDialogueListRefreshed value)  refreshed,required TResult Function( PronunciationDialogueListLoadMoreRequested value)  loadMoreRequested,required TResult Function( PronunciationDialogueDifficultyChanged value)  difficultyChanged,}){
final _that = this;
switch (_that) {
case PronunciationDialogueListStarted():
return started(_that);case PronunciationDialogueListRefreshed():
return refreshed(_that);case PronunciationDialogueListLoadMoreRequested():
return loadMoreRequested(_that);case PronunciationDialogueDifficultyChanged():
return difficultyChanged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PronunciationDialogueListStarted value)?  started,TResult? Function( PronunciationDialogueListRefreshed value)?  refreshed,TResult? Function( PronunciationDialogueListLoadMoreRequested value)?  loadMoreRequested,TResult? Function( PronunciationDialogueDifficultyChanged value)?  difficultyChanged,}){
final _that = this;
switch (_that) {
case PronunciationDialogueListStarted() when started != null:
return started(_that);case PronunciationDialogueListRefreshed() when refreshed != null:
return refreshed(_that);case PronunciationDialogueListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case PronunciationDialogueDifficultyChanged() when difficultyChanged != null:
return difficultyChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshed,TResult Function()?  loadMoreRequested,TResult Function( String? difficulty)?  difficultyChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PronunciationDialogueListStarted() when started != null:
return started();case PronunciationDialogueListRefreshed() when refreshed != null:
return refreshed();case PronunciationDialogueListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case PronunciationDialogueDifficultyChanged() when difficultyChanged != null:
return difficultyChanged(_that.difficulty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshed,required TResult Function()  loadMoreRequested,required TResult Function( String? difficulty)  difficultyChanged,}) {final _that = this;
switch (_that) {
case PronunciationDialogueListStarted():
return started();case PronunciationDialogueListRefreshed():
return refreshed();case PronunciationDialogueListLoadMoreRequested():
return loadMoreRequested();case PronunciationDialogueDifficultyChanged():
return difficultyChanged(_that.difficulty);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshed,TResult? Function()?  loadMoreRequested,TResult? Function( String? difficulty)?  difficultyChanged,}) {final _that = this;
switch (_that) {
case PronunciationDialogueListStarted() when started != null:
return started();case PronunciationDialogueListRefreshed() when refreshed != null:
return refreshed();case PronunciationDialogueListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case PronunciationDialogueDifficultyChanged() when difficultyChanged != null:
return difficultyChanged(_that.difficulty);case _:
  return null;

}
}

}

/// @nodoc


class PronunciationDialogueListStarted implements PronunciationDialogueListEvent {
  const PronunciationDialogueListStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueListStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueListEvent.started()';
}


}




/// @nodoc


class PronunciationDialogueListRefreshed implements PronunciationDialogueListEvent {
  const PronunciationDialogueListRefreshed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueListRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueListEvent.refreshed()';
}


}




/// @nodoc


class PronunciationDialogueListLoadMoreRequested implements PronunciationDialogueListEvent {
  const PronunciationDialogueListLoadMoreRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueListLoadMoreRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueListEvent.loadMoreRequested()';
}


}




/// @nodoc


class PronunciationDialogueDifficultyChanged implements PronunciationDialogueListEvent {
  const PronunciationDialogueDifficultyChanged(this.difficulty);
  

 final  String? difficulty;

/// Create a copy of PronunciationDialogueListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueDifficultyChangedCopyWith<PronunciationDialogueDifficultyChanged> get copyWith => _$PronunciationDialogueDifficultyChangedCopyWithImpl<PronunciationDialogueDifficultyChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueDifficultyChanged&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty));
}


@override
int get hashCode => Object.hash(runtimeType,difficulty);

@override
String toString() {
  return 'PronunciationDialogueListEvent.difficultyChanged(difficulty: $difficulty)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueDifficultyChangedCopyWith<$Res> implements $PronunciationDialogueListEventCopyWith<$Res> {
  factory $PronunciationDialogueDifficultyChangedCopyWith(PronunciationDialogueDifficultyChanged value, $Res Function(PronunciationDialogueDifficultyChanged) _then) = _$PronunciationDialogueDifficultyChangedCopyWithImpl;
@useResult
$Res call({
 String? difficulty
});




}
/// @nodoc
class _$PronunciationDialogueDifficultyChangedCopyWithImpl<$Res>
    implements $PronunciationDialogueDifficultyChangedCopyWith<$Res> {
  _$PronunciationDialogueDifficultyChangedCopyWithImpl(this._self, this._then);

  final PronunciationDialogueDifficultyChanged _self;
  final $Res Function(PronunciationDialogueDifficultyChanged) _then;

/// Create a copy of PronunciationDialogueListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? difficulty = freezed,}) {
  return _then(PronunciationDialogueDifficultyChanged(
freezed == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
