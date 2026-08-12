// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_dialogue_detail_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PronunciationDialogueDetailEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueDetailEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueDetailEvent()';
}


}

/// @nodoc
class $PronunciationDialogueDetailEventCopyWith<$Res>  {
$PronunciationDialogueDetailEventCopyWith(PronunciationDialogueDetailEvent _, $Res Function(PronunciationDialogueDetailEvent) __);
}


/// Adds pattern-matching-related methods to [PronunciationDialogueDetailEvent].
extension PronunciationDialogueDetailEventPatterns on PronunciationDialogueDetailEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PronunciationDialogueDetailStarted value)?  started,TResult Function( PronunciationDialogueDetailRefreshed value)?  refreshed,TResult Function( PronunciationDialogueTurnSelected value)?  turnSelected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PronunciationDialogueDetailStarted() when started != null:
return started(_that);case PronunciationDialogueDetailRefreshed() when refreshed != null:
return refreshed(_that);case PronunciationDialogueTurnSelected() when turnSelected != null:
return turnSelected(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PronunciationDialogueDetailStarted value)  started,required TResult Function( PronunciationDialogueDetailRefreshed value)  refreshed,required TResult Function( PronunciationDialogueTurnSelected value)  turnSelected,}){
final _that = this;
switch (_that) {
case PronunciationDialogueDetailStarted():
return started(_that);case PronunciationDialogueDetailRefreshed():
return refreshed(_that);case PronunciationDialogueTurnSelected():
return turnSelected(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PronunciationDialogueDetailStarted value)?  started,TResult? Function( PronunciationDialogueDetailRefreshed value)?  refreshed,TResult? Function( PronunciationDialogueTurnSelected value)?  turnSelected,}){
final _that = this;
switch (_that) {
case PronunciationDialogueDetailStarted() when started != null:
return started(_that);case PronunciationDialogueDetailRefreshed() when refreshed != null:
return refreshed(_that);case PronunciationDialogueTurnSelected() when turnSelected != null:
return turnSelected(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String dialogueId)?  started,TResult Function()?  refreshed,TResult Function( String turnId)?  turnSelected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PronunciationDialogueDetailStarted() when started != null:
return started(_that.dialogueId);case PronunciationDialogueDetailRefreshed() when refreshed != null:
return refreshed();case PronunciationDialogueTurnSelected() when turnSelected != null:
return turnSelected(_that.turnId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String dialogueId)  started,required TResult Function()  refreshed,required TResult Function( String turnId)  turnSelected,}) {final _that = this;
switch (_that) {
case PronunciationDialogueDetailStarted():
return started(_that.dialogueId);case PronunciationDialogueDetailRefreshed():
return refreshed();case PronunciationDialogueTurnSelected():
return turnSelected(_that.turnId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String dialogueId)?  started,TResult? Function()?  refreshed,TResult? Function( String turnId)?  turnSelected,}) {final _that = this;
switch (_that) {
case PronunciationDialogueDetailStarted() when started != null:
return started(_that.dialogueId);case PronunciationDialogueDetailRefreshed() when refreshed != null:
return refreshed();case PronunciationDialogueTurnSelected() when turnSelected != null:
return turnSelected(_that.turnId);case _:
  return null;

}
}

}

/// @nodoc


class PronunciationDialogueDetailStarted implements PronunciationDialogueDetailEvent {
  const PronunciationDialogueDetailStarted(this.dialogueId);
  

 final  String dialogueId;

/// Create a copy of PronunciationDialogueDetailEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueDetailStartedCopyWith<PronunciationDialogueDetailStarted> get copyWith => _$PronunciationDialogueDetailStartedCopyWithImpl<PronunciationDialogueDetailStarted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueDetailStarted&&(identical(other.dialogueId, dialogueId) || other.dialogueId == dialogueId));
}


@override
int get hashCode => Object.hash(runtimeType,dialogueId);

@override
String toString() {
  return 'PronunciationDialogueDetailEvent.started(dialogueId: $dialogueId)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueDetailStartedCopyWith<$Res> implements $PronunciationDialogueDetailEventCopyWith<$Res> {
  factory $PronunciationDialogueDetailStartedCopyWith(PronunciationDialogueDetailStarted value, $Res Function(PronunciationDialogueDetailStarted) _then) = _$PronunciationDialogueDetailStartedCopyWithImpl;
@useResult
$Res call({
 String dialogueId
});




}
/// @nodoc
class _$PronunciationDialogueDetailStartedCopyWithImpl<$Res>
    implements $PronunciationDialogueDetailStartedCopyWith<$Res> {
  _$PronunciationDialogueDetailStartedCopyWithImpl(this._self, this._then);

  final PronunciationDialogueDetailStarted _self;
  final $Res Function(PronunciationDialogueDetailStarted) _then;

/// Create a copy of PronunciationDialogueDetailEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? dialogueId = null,}) {
  return _then(PronunciationDialogueDetailStarted(
null == dialogueId ? _self.dialogueId : dialogueId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PronunciationDialogueDetailRefreshed implements PronunciationDialogueDetailEvent {
  const PronunciationDialogueDetailRefreshed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueDetailRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueDetailEvent.refreshed()';
}


}




/// @nodoc


class PronunciationDialogueTurnSelected implements PronunciationDialogueDetailEvent {
  const PronunciationDialogueTurnSelected(this.turnId);
  

 final  String turnId;

/// Create a copy of PronunciationDialogueDetailEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueTurnSelectedCopyWith<PronunciationDialogueTurnSelected> get copyWith => _$PronunciationDialogueTurnSelectedCopyWithImpl<PronunciationDialogueTurnSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueTurnSelected&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode => Object.hash(runtimeType,turnId);

@override
String toString() {
  return 'PronunciationDialogueDetailEvent.turnSelected(turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueTurnSelectedCopyWith<$Res> implements $PronunciationDialogueDetailEventCopyWith<$Res> {
  factory $PronunciationDialogueTurnSelectedCopyWith(PronunciationDialogueTurnSelected value, $Res Function(PronunciationDialogueTurnSelected) _then) = _$PronunciationDialogueTurnSelectedCopyWithImpl;
@useResult
$Res call({
 String turnId
});




}
/// @nodoc
class _$PronunciationDialogueTurnSelectedCopyWithImpl<$Res>
    implements $PronunciationDialogueTurnSelectedCopyWith<$Res> {
  _$PronunciationDialogueTurnSelectedCopyWithImpl(this._self, this._then);

  final PronunciationDialogueTurnSelected _self;
  final $Res Function(PronunciationDialogueTurnSelected) _then;

/// Create a copy of PronunciationDialogueDetailEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? turnId = null,}) {
  return _then(PronunciationDialogueTurnSelected(
null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
