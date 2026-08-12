// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_dialogue_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PronunciationDialogueListState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueListState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueListState()';
}


}

/// @nodoc
class $PronunciationDialogueListStateCopyWith<$Res>  {
$PronunciationDialogueListStateCopyWith(PronunciationDialogueListState _, $Res Function(PronunciationDialogueListState) __);
}


/// Adds pattern-matching-related methods to [PronunciationDialogueListState].
extension PronunciationDialogueListStatePatterns on PronunciationDialogueListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PronunciationDialogueListInitial value)?  initial,TResult Function( PronunciationDialogueListLoading value)?  loading,TResult Function( PronunciationDialogueListData value)?  data,TResult Function( PronunciationDialogueListEmpty value)?  empty,TResult Function( PronunciationDialogueListFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PronunciationDialogueListInitial() when initial != null:
return initial(_that);case PronunciationDialogueListLoading() when loading != null:
return loading(_that);case PronunciationDialogueListData() when data != null:
return data(_that);case PronunciationDialogueListEmpty() when empty != null:
return empty(_that);case PronunciationDialogueListFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PronunciationDialogueListInitial value)  initial,required TResult Function( PronunciationDialogueListLoading value)  loading,required TResult Function( PronunciationDialogueListData value)  data,required TResult Function( PronunciationDialogueListEmpty value)  empty,required TResult Function( PronunciationDialogueListFailure value)  failure,}){
final _that = this;
switch (_that) {
case PronunciationDialogueListInitial():
return initial(_that);case PronunciationDialogueListLoading():
return loading(_that);case PronunciationDialogueListData():
return data(_that);case PronunciationDialogueListEmpty():
return empty(_that);case PronunciationDialogueListFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PronunciationDialogueListInitial value)?  initial,TResult? Function( PronunciationDialogueListLoading value)?  loading,TResult? Function( PronunciationDialogueListData value)?  data,TResult? Function( PronunciationDialogueListEmpty value)?  empty,TResult? Function( PronunciationDialogueListFailure value)?  failure,}){
final _that = this;
switch (_that) {
case PronunciationDialogueListInitial() when initial != null:
return initial(_that);case PronunciationDialogueListLoading() when loading != null:
return loading(_that);case PronunciationDialogueListData() when data != null:
return data(_that);case PronunciationDialogueListEmpty() when empty != null:
return empty(_that);case PronunciationDialogueListFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( PronunciationDialoguePage page,  bool isRefreshing,  bool isLoadingMore,  String? selectedDifficulty)?  data,TResult Function( String? selectedDifficulty)?  empty,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PronunciationDialogueListInitial() when initial != null:
return initial();case PronunciationDialogueListLoading() when loading != null:
return loading();case PronunciationDialogueListData() when data != null:
return data(_that.page,_that.isRefreshing,_that.isLoadingMore,_that.selectedDifficulty);case PronunciationDialogueListEmpty() when empty != null:
return empty(_that.selectedDifficulty);case PronunciationDialogueListFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( PronunciationDialoguePage page,  bool isRefreshing,  bool isLoadingMore,  String? selectedDifficulty)  data,required TResult Function( String? selectedDifficulty)  empty,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case PronunciationDialogueListInitial():
return initial();case PronunciationDialogueListLoading():
return loading();case PronunciationDialogueListData():
return data(_that.page,_that.isRefreshing,_that.isLoadingMore,_that.selectedDifficulty);case PronunciationDialogueListEmpty():
return empty(_that.selectedDifficulty);case PronunciationDialogueListFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( PronunciationDialoguePage page,  bool isRefreshing,  bool isLoadingMore,  String? selectedDifficulty)?  data,TResult? Function( String? selectedDifficulty)?  empty,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case PronunciationDialogueListInitial() when initial != null:
return initial();case PronunciationDialogueListLoading() when loading != null:
return loading();case PronunciationDialogueListData() when data != null:
return data(_that.page,_that.isRefreshing,_that.isLoadingMore,_that.selectedDifficulty);case PronunciationDialogueListEmpty() when empty != null:
return empty(_that.selectedDifficulty);case PronunciationDialogueListFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class PronunciationDialogueListInitial implements PronunciationDialogueListState {
  const PronunciationDialogueListInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueListInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueListState.initial()';
}


}




/// @nodoc


class PronunciationDialogueListLoading implements PronunciationDialogueListState {
  const PronunciationDialogueListLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueListLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PronunciationDialogueListState.loading()';
}


}




/// @nodoc


class PronunciationDialogueListData implements PronunciationDialogueListState {
  const PronunciationDialogueListData({required this.page, this.isRefreshing = false, this.isLoadingMore = false, this.selectedDifficulty});
  

 final  PronunciationDialoguePage page;
@JsonKey() final  bool isRefreshing;
@JsonKey() final  bool isLoadingMore;
 final  String? selectedDifficulty;

/// Create a copy of PronunciationDialogueListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueListDataCopyWith<PronunciationDialogueListData> get copyWith => _$PronunciationDialogueListDataCopyWithImpl<PronunciationDialogueListData>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueListData&&(identical(other.page, page) || other.page == page)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.selectedDifficulty, selectedDifficulty) || other.selectedDifficulty == selectedDifficulty));
}


@override
int get hashCode => Object.hash(runtimeType,page,isRefreshing,isLoadingMore,selectedDifficulty);

@override
String toString() {
  return 'PronunciationDialogueListState.data(page: $page, isRefreshing: $isRefreshing, isLoadingMore: $isLoadingMore, selectedDifficulty: $selectedDifficulty)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueListDataCopyWith<$Res> implements $PronunciationDialogueListStateCopyWith<$Res> {
  factory $PronunciationDialogueListDataCopyWith(PronunciationDialogueListData value, $Res Function(PronunciationDialogueListData) _then) = _$PronunciationDialogueListDataCopyWithImpl;
@useResult
$Res call({
 PronunciationDialoguePage page, bool isRefreshing, bool isLoadingMore, String? selectedDifficulty
});




}
/// @nodoc
class _$PronunciationDialogueListDataCopyWithImpl<$Res>
    implements $PronunciationDialogueListDataCopyWith<$Res> {
  _$PronunciationDialogueListDataCopyWithImpl(this._self, this._then);

  final PronunciationDialogueListData _self;
  final $Res Function(PronunciationDialogueListData) _then;

/// Create a copy of PronunciationDialogueListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? page = null,Object? isRefreshing = null,Object? isLoadingMore = null,Object? selectedDifficulty = freezed,}) {
  return _then(PronunciationDialogueListData(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as PronunciationDialoguePage,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,selectedDifficulty: freezed == selectedDifficulty ? _self.selectedDifficulty : selectedDifficulty // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class PronunciationDialogueListEmpty implements PronunciationDialogueListState {
  const PronunciationDialogueListEmpty({this.selectedDifficulty});
  

 final  String? selectedDifficulty;

/// Create a copy of PronunciationDialogueListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueListEmptyCopyWith<PronunciationDialogueListEmpty> get copyWith => _$PronunciationDialogueListEmptyCopyWithImpl<PronunciationDialogueListEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueListEmpty&&(identical(other.selectedDifficulty, selectedDifficulty) || other.selectedDifficulty == selectedDifficulty));
}


@override
int get hashCode => Object.hash(runtimeType,selectedDifficulty);

@override
String toString() {
  return 'PronunciationDialogueListState.empty(selectedDifficulty: $selectedDifficulty)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueListEmptyCopyWith<$Res> implements $PronunciationDialogueListStateCopyWith<$Res> {
  factory $PronunciationDialogueListEmptyCopyWith(PronunciationDialogueListEmpty value, $Res Function(PronunciationDialogueListEmpty) _then) = _$PronunciationDialogueListEmptyCopyWithImpl;
@useResult
$Res call({
 String? selectedDifficulty
});




}
/// @nodoc
class _$PronunciationDialogueListEmptyCopyWithImpl<$Res>
    implements $PronunciationDialogueListEmptyCopyWith<$Res> {
  _$PronunciationDialogueListEmptyCopyWithImpl(this._self, this._then);

  final PronunciationDialogueListEmpty _self;
  final $Res Function(PronunciationDialogueListEmpty) _then;

/// Create a copy of PronunciationDialogueListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? selectedDifficulty = freezed,}) {
  return _then(PronunciationDialogueListEmpty(
selectedDifficulty: freezed == selectedDifficulty ? _self.selectedDifficulty : selectedDifficulty // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class PronunciationDialogueListFailure implements PronunciationDialogueListState {
  const PronunciationDialogueListFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of PronunciationDialogueListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PronunciationDialogueListFailureCopyWith<PronunciationDialogueListFailure> get copyWith => _$PronunciationDialogueListFailureCopyWithImpl<PronunciationDialogueListFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PronunciationDialogueListFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'PronunciationDialogueListState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PronunciationDialogueListFailureCopyWith<$Res> implements $PronunciationDialogueListStateCopyWith<$Res> {
  factory $PronunciationDialogueListFailureCopyWith(PronunciationDialogueListFailure value, $Res Function(PronunciationDialogueListFailure) _then) = _$PronunciationDialogueListFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$PronunciationDialogueListFailureCopyWithImpl<$Res>
    implements $PronunciationDialogueListFailureCopyWith<$Res> {
  _$PronunciationDialogueListFailureCopyWithImpl(this._self, this._then);

  final PronunciationDialogueListFailure _self;
  final $Res Function(PronunciationDialogueListFailure) _then;

/// Create a copy of PronunciationDialogueListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(PronunciationDialogueListFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
