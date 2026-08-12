// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_history_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PronunciationHistoryEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationHistoryEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationHistoryEvent()';
}


}

/// @nodoc
class $PronunciationHistoryEventCopyWith<$Res>  {
$PronunciationHistoryEventCopyWith(PronunciationHistoryEvent _, $Res Function(PronunciationHistoryEvent) __);
}


/// Adds pattern-matching-related methods to [PronunciationHistoryEvent].
extension PronunciationHistoryEventPatterns on PronunciationHistoryEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PronunciationHistoryRequested value)?  requested,TResult Function( PronunciationHistoryRefreshed value)?  refreshed,TResult Function( PronunciationHistoryNextPageRequested value)?  nextPageRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PronunciationHistoryRequested() when requested != null:
return requested(_that);case PronunciationHistoryRefreshed() when refreshed != null:
return refreshed(_that);case PronunciationHistoryNextPageRequested() when nextPageRequested != null:
return nextPageRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PronunciationHistoryRequested value)  requested,required TResult Function( PronunciationHistoryRefreshed value)  refreshed,required TResult Function( PronunciationHistoryNextPageRequested value)  nextPageRequested,}){
final _that = this;
switch (_that) {
case PronunciationHistoryRequested():
return requested(_that);case PronunciationHistoryRefreshed():
return refreshed(_that);case PronunciationHistoryNextPageRequested():
return nextPageRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PronunciationHistoryRequested value)?  requested,TResult? Function( PronunciationHistoryRefreshed value)?  refreshed,TResult? Function( PronunciationHistoryNextPageRequested value)?  nextPageRequested,}){
final _that = this;
switch (_that) {
case PronunciationHistoryRequested() when requested != null:
return requested(_that);case PronunciationHistoryRefreshed() when refreshed != null:
return refreshed(_that);case PronunciationHistoryNextPageRequested() when nextPageRequested != null:
return nextPageRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  requested,TResult Function()?  refreshed,TResult Function()?  nextPageRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PronunciationHistoryRequested() when requested != null:
return requested();case PronunciationHistoryRefreshed() when refreshed != null:
return refreshed();case PronunciationHistoryNextPageRequested() when nextPageRequested != null:
return nextPageRequested();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  requested,required TResult Function()  refreshed,required TResult Function()  nextPageRequested,}) {final _that = this;
switch (_that) {
case PronunciationHistoryRequested():
return requested();case PronunciationHistoryRefreshed():
return refreshed();case PronunciationHistoryNextPageRequested():
return nextPageRequested();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  requested,TResult? Function()?  refreshed,TResult? Function()?  nextPageRequested,}) {final _that = this;
switch (_that) {
case PronunciationHistoryRequested() when requested != null:
return requested();case PronunciationHistoryRefreshed() when refreshed != null:
return refreshed();case PronunciationHistoryNextPageRequested() when nextPageRequested != null:
return nextPageRequested();case _:
  return null;

}
}

}

/// @nodoc


class PronunciationHistoryRequested implements PronunciationHistoryEvent {
  const PronunciationHistoryRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationHistoryRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationHistoryEvent.requested()';
}


}




/// @nodoc


class PronunciationHistoryRefreshed implements PronunciationHistoryEvent {
  const PronunciationHistoryRefreshed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationHistoryRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationHistoryEvent.refreshed()';
}


}




/// @nodoc


class PronunciationHistoryNextPageRequested implements PronunciationHistoryEvent {
  const PronunciationHistoryNextPageRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationHistoryNextPageRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationHistoryEvent.nextPageRequested()';
}


}




// dart format on
