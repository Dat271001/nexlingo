// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attempt_list_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttemptListResponseDto {

 List<AttemptListItemDto> get items; int get page; int get pageSize; int get totalItems; int get totalPages;
/// Create a copy of AttemptListResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttemptListResponseDtoCopyWith<AttemptListResponseDto> get copyWith => _$AttemptListResponseDtoCopyWithImpl<AttemptListResponseDto>(this as AttemptListResponseDto, _$identity);

  /// Serializes this AttemptListResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttemptListResponseDto&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.totalItems, totalItems) || other.totalItems == totalItems)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),page,pageSize,totalItems,totalPages);

@override
String toString() {
  return 'AttemptListResponseDto(items: $items, page: $page, pageSize: $pageSize, totalItems: $totalItems, totalPages: $totalPages)';
}


}

/// @nodoc
abstract mixin class $AttemptListResponseDtoCopyWith<$Res>  {
  factory $AttemptListResponseDtoCopyWith(AttemptListResponseDto value, $Res Function(AttemptListResponseDto) _then) = _$AttemptListResponseDtoCopyWithImpl;
@useResult
$Res call({
 List<AttemptListItemDto> items, int page, int pageSize, int totalItems, int totalPages
});




}
/// @nodoc
class _$AttemptListResponseDtoCopyWithImpl<$Res>
    implements $AttemptListResponseDtoCopyWith<$Res> {
  _$AttemptListResponseDtoCopyWithImpl(this._self, this._then);

  final AttemptListResponseDto _self;
  final $Res Function(AttemptListResponseDto) _then;

/// Create a copy of AttemptListResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? pageSize = null,Object? totalItems = null,Object? totalPages = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<AttemptListItemDto>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AttemptListResponseDto].
extension AttemptListResponseDtoPatterns on AttemptListResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttemptListResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttemptListResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttemptListResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _AttemptListResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttemptListResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _AttemptListResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AttemptListItemDto> items,  int page,  int pageSize,  int totalItems,  int totalPages)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttemptListResponseDto() when $default != null:
return $default(_that.items,_that.page,_that.pageSize,_that.totalItems,_that.totalPages);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AttemptListItemDto> items,  int page,  int pageSize,  int totalItems,  int totalPages)  $default,) {final _that = this;
switch (_that) {
case _AttemptListResponseDto():
return $default(_that.items,_that.page,_that.pageSize,_that.totalItems,_that.totalPages);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AttemptListItemDto> items,  int page,  int pageSize,  int totalItems,  int totalPages)?  $default,) {final _that = this;
switch (_that) {
case _AttemptListResponseDto() when $default != null:
return $default(_that.items,_that.page,_that.pageSize,_that.totalItems,_that.totalPages);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttemptListResponseDto extends AttemptListResponseDto {
  const _AttemptListResponseDto({final  List<AttemptListItemDto> items = const <AttemptListItemDto>[], required this.page, required this.pageSize, required this.totalItems, required this.totalPages}): _items = items,super._();
  factory _AttemptListResponseDto.fromJson(Map<String, dynamic> json) => _$AttemptListResponseDtoFromJson(json);

 final  List<AttemptListItemDto> _items;
@override@JsonKey() List<AttemptListItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int pageSize;
@override final  int totalItems;
@override final  int totalPages;

/// Create a copy of AttemptListResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttemptListResponseDtoCopyWith<_AttemptListResponseDto> get copyWith => __$AttemptListResponseDtoCopyWithImpl<_AttemptListResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttemptListResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttemptListResponseDto&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.totalItems, totalItems) || other.totalItems == totalItems)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,pageSize,totalItems,totalPages);

@override
String toString() {
  return 'AttemptListResponseDto(items: $items, page: $page, pageSize: $pageSize, totalItems: $totalItems, totalPages: $totalPages)';
}


}

/// @nodoc
abstract mixin class _$AttemptListResponseDtoCopyWith<$Res> implements $AttemptListResponseDtoCopyWith<$Res> {
  factory _$AttemptListResponseDtoCopyWith(_AttemptListResponseDto value, $Res Function(_AttemptListResponseDto) _then) = __$AttemptListResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 List<AttemptListItemDto> items, int page, int pageSize, int totalItems, int totalPages
});




}
/// @nodoc
class __$AttemptListResponseDtoCopyWithImpl<$Res>
    implements _$AttemptListResponseDtoCopyWith<$Res> {
  __$AttemptListResponseDtoCopyWithImpl(this._self, this._then);

  final _AttemptListResponseDto _self;
  final $Res Function(_AttemptListResponseDto) _then;

/// Create a copy of AttemptListResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? pageSize = null,Object? totalItems = null,Object? totalPages = null,}) {
  return _then(_AttemptListResponseDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<AttemptListItemDto>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
