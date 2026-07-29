// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_dialogue_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PronunciationDialogueDetailState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueDetailState()';
}


}

/// @nodoc
class $PronunciationDialogueDetailStateCopyWith<$Res>  {
$PronunciationDialogueDetailStateCopyWith(PronunciationDialogueDetailState _, $Res Function(PronunciationDialogueDetailState) __);
}


/// Adds pattern-matching-related methods to [PronunciationDialogueDetailState].
extension PronunciationDialogueDetailStatePatterns on PronunciationDialogueDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PronunciationDialogueDetailInitial value)?  initial,TResult Function( PronunciationDialogueDetailLoading value)?  loading,TResult Function( PronunciationDialogueDetailData value)?  data,TResult Function( PronunciationDialogueDetailFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PronunciationDialogueDetailInitial() when initial != null:
return initial(_that);case PronunciationDialogueDetailLoading() when loading != null:
return loading(_that);case PronunciationDialogueDetailData() when data != null:
return data(_that);case PronunciationDialogueDetailFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PronunciationDialogueDetailInitial value)  initial,required TResult Function( PronunciationDialogueDetailLoading value)  loading,required TResult Function( PronunciationDialogueDetailData value)  data,required TResult Function( PronunciationDialogueDetailFailure value)  failure,}){
final _that = this;
switch (_that) {
case PronunciationDialogueDetailInitial():
return initial(_that);case PronunciationDialogueDetailLoading():
return loading(_that);case PronunciationDialogueDetailData():
return data(_that);case PronunciationDialogueDetailFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PronunciationDialogueDetailInitial value)?  initial,TResult? Function( PronunciationDialogueDetailLoading value)?  loading,TResult? Function( PronunciationDialogueDetailData value)?  data,TResult? Function( PronunciationDialogueDetailFailure value)?  failure,}){
final _that = this;
switch (_that) {
case PronunciationDialogueDetailInitial() when initial != null:
return initial(_that);case PronunciationDialogueDetailLoading() when loading != null:
return loading(_that);case PronunciationDialogueDetailData() when data != null:
return data(_that);case PronunciationDialogueDetailFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( PronunciationDialogueDetail detail,  String? selectedTurnId)?  data,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PronunciationDialogueDetailInitial() when initial != null:
return initial();case PronunciationDialogueDetailLoading() when loading != null:
return loading();case PronunciationDialogueDetailData() when data != null:
return data(_that.detail,_that.selectedTurnId);case PronunciationDialogueDetailFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( PronunciationDialogueDetail detail,  String? selectedTurnId)  data,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case PronunciationDialogueDetailInitial():
return initial();case PronunciationDialogueDetailLoading():
return loading();case PronunciationDialogueDetailData():
return data(_that.detail,_that.selectedTurnId);case PronunciationDialogueDetailFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( PronunciationDialogueDetail detail,  String? selectedTurnId)?  data,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case PronunciationDialogueDetailInitial() when initial != null:
return initial();case PronunciationDialogueDetailLoading() when loading != null:
return loading();case PronunciationDialogueDetailData() when data != null:
return data(_that.detail,_that.selectedTurnId);case PronunciationDialogueDetailFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class PronunciationDialogueDetailInitial implements PronunciationDialogueDetailState {
  const PronunciationDialogueDetailInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueDetailInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueDetailState.initial()';
}


}




/// @nodoc


class PronunciationDialogueDetailLoading implements PronunciationDialogueDetailState {
  const PronunciationDialogueDetailLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueDetailState.loading()';
}


}




/// @nodoc


class PronunciationDialogueDetailData implements PronunciationDialogueDetailState {
  const PronunciationDialogueDetailData({required this.detail, this.selectedTurnId});
  

 final  PronunciationDialogueDetail detail;
 final  String? selectedTurnId;

/// Create a copy of PronunciationDialogueDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueDetailDataCopyWith<PronunciationDialogueDetailData> get copyWith => _$PronunciationDialogueDetailDataCopyWithImpl<PronunciationDialogueDetailData>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueDetailData&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.selectedTurnId, selectedTurnId) || other.selectedTurnId == selectedTurnId));
}


@override
int get hashCode => Object.hash(runtimeType,detail,selectedTurnId);

@override
String toString() {
  return 'PronunciationDialogueDetailState.data(detail: $detail, selectedTurnId: $selectedTurnId)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueDetailDataCopyWith<$Res> implements $PronunciationDialogueDetailStateCopyWith<$Res> {
  factory $PronunciationDialogueDetailDataCopyWith(PronunciationDialogueDetailData value, $Res Function(PronunciationDialogueDetailData) _then) = _$PronunciationDialogueDetailDataCopyWithImpl;
@useResult
$Res call({
 PronunciationDialogueDetail detail, String? selectedTurnId
});




}
/// @nodoc
class _$PronunciationDialogueDetailDataCopyWithImpl<$Res>
    implements $PronunciationDialogueDetailDataCopyWith<$Res> {
  _$PronunciationDialogueDetailDataCopyWithImpl(this._self, this._then);

  final PronunciationDialogueDetailData _self;
  final $Res Function(PronunciationDialogueDetailData) _then;

/// Create a copy of PronunciationDialogueDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? detail = null,Object? selectedTurnId = freezed,}) {
  return _then(PronunciationDialogueDetailData(
detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as PronunciationDialogueDetail,selectedTurnId: freezed == selectedTurnId ? _self.selectedTurnId : selectedTurnId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class PronunciationDialogueDetailFailure implements PronunciationDialogueDetailState {
  const PronunciationDialogueDetailFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of PronunciationDialogueDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueDetailFailureCopyWith<PronunciationDialogueDetailFailure> get copyWith => _$PronunciationDialogueDetailFailureCopyWithImpl<PronunciationDialogueDetailFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueDetailFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'PronunciationDialogueDetailState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueDetailFailureCopyWith<$Res> implements $PronunciationDialogueDetailStateCopyWith<$Res> {
  factory $PronunciationDialogueDetailFailureCopyWith(PronunciationDialogueDetailFailure value, $Res Function(PronunciationDialogueDetailFailure) _then) = _$PronunciationDialogueDetailFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$PronunciationDialogueDetailFailureCopyWithImpl<$Res>
    implements $PronunciationDialogueDetailFailureCopyWith<$Res> {
  _$PronunciationDialogueDetailFailureCopyWithImpl(this._self, this._then);

  final PronunciationDialogueDetailFailure _self;
  final $Res Function(PronunciationDialogueDetailFailure) _then;

/// Create a copy of PronunciationDialogueDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(PronunciationDialogueDetailFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
