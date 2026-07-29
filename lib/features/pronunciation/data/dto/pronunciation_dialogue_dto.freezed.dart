// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_dialogue_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DialogueListResponseDto {

 List<DialogueListItemDto> get items; int get page; int get pageSize; int get total;
/// Create a copy of DialogueListResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DialogueListResponseDtoCopyWith<DialogueListResponseDto> get copyWith => _$DialogueListResponseDtoCopyWithImpl<DialogueListResponseDto>(this as DialogueListResponseDto, _$identity);

  /// Serializes this DialogueListResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueListResponseDto&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),page,pageSize,total);

@override
String toString() {
  return 'DialogueListResponseDto(items: $items, page: $page, pageSize: $pageSize, total: $total)';
}


}

/// @nodoc
abstract mixin class $DialogueListResponseDtoCopyWith<$Res>  {
  factory $DialogueListResponseDtoCopyWith(DialogueListResponseDto value, $Res Function(DialogueListResponseDto) _then) = _$DialogueListResponseDtoCopyWithImpl;
@useResult
$Res call({
 List<DialogueListItemDto> items, int page, int pageSize, int total
});




}
/// @nodoc
class _$DialogueListResponseDtoCopyWithImpl<$Res>
    implements $DialogueListResponseDtoCopyWith<$Res> {
  _$DialogueListResponseDtoCopyWithImpl(this._self, this._then);

  final DialogueListResponseDto _self;
  final $Res Function(DialogueListResponseDto) _then;

/// Create a copy of DialogueListResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? pageSize = null,Object? total = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<DialogueListItemDto>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DialogueListResponseDto].
extension DialogueListResponseDtoPatterns on DialogueListResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DialogueListResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DialogueListResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DialogueListResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _DialogueListResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DialogueListResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _DialogueListResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<DialogueListItemDto> items,  int page,  int pageSize,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DialogueListResponseDto() when $default != null:
return $default(_that.items,_that.page,_that.pageSize,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<DialogueListItemDto> items,  int page,  int pageSize,  int total)  $default,) {final _that = this;
switch (_that) {
case _DialogueListResponseDto():
return $default(_that.items,_that.page,_that.pageSize,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<DialogueListItemDto> items,  int page,  int pageSize,  int total)?  $default,) {final _that = this;
switch (_that) {
case _DialogueListResponseDto() when $default != null:
return $default(_that.items,_that.page,_that.pageSize,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DialogueListResponseDto extends DialogueListResponseDto {
  const _DialogueListResponseDto({final  List<DialogueListItemDto> items = const <DialogueListItemDto>[], required this.page, required this.pageSize, required this.total}): _items = items,super._();
  factory _DialogueListResponseDto.fromJson(Map<String, dynamic> json) => _$DialogueListResponseDtoFromJson(json);

 final  List<DialogueListItemDto> _items;
@override@JsonKey() List<DialogueListItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int pageSize;
@override final  int total;

/// Create a copy of DialogueListResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DialogueListResponseDtoCopyWith<_DialogueListResponseDto> get copyWith => __$DialogueListResponseDtoCopyWithImpl<_DialogueListResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DialogueListResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DialogueListResponseDto&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,pageSize,total);

@override
String toString() {
  return 'DialogueListResponseDto(items: $items, page: $page, pageSize: $pageSize, total: $total)';
}


}

/// @nodoc
abstract mixin class _$DialogueListResponseDtoCopyWith<$Res> implements $DialogueListResponseDtoCopyWith<$Res> {
  factory _$DialogueListResponseDtoCopyWith(_DialogueListResponseDto value, $Res Function(_DialogueListResponseDto) _then) = __$DialogueListResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 List<DialogueListItemDto> items, int page, int pageSize, int total
});




}
/// @nodoc
class __$DialogueListResponseDtoCopyWithImpl<$Res>
    implements _$DialogueListResponseDtoCopyWith<$Res> {
  __$DialogueListResponseDtoCopyWithImpl(this._self, this._then);

  final _DialogueListResponseDto _self;
  final $Res Function(_DialogueListResponseDto) _then;

/// Create a copy of DialogueListResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? pageSize = null,Object? total = null,}) {
  return _then(_DialogueListResponseDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<DialogueListItemDto>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DialogueListItemDto {

 String get id; String get slug; String get title; String get description; String? get scenarioContext; String? get learnerRoleName; String? get partnerRoleName; String? get partnerDisplayName; String? get coverKey; List<String> get objectives; List<String> get usefulPhrases; String get topic; String get difficulty; int get estimatedMinutes; int get turnCount; int? get conversationTurnCount; int? get assessableTurnCount; int get completedTurnCount; double get progressPercent; bool get isCompleted; String? get lastPracticedAt;
/// Create a copy of DialogueListItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DialogueListItemDtoCopyWith<DialogueListItemDto> get copyWith => _$DialogueListItemDtoCopyWithImpl<DialogueListItemDto>(this as DialogueListItemDto, _$identity);

  /// Serializes this DialogueListItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueListItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.scenarioContext, scenarioContext) || other.scenarioContext == scenarioContext)&&(identical(other.learnerRoleName, learnerRoleName) || other.learnerRoleName == learnerRoleName)&&(identical(other.partnerRoleName, partnerRoleName) || other.partnerRoleName == partnerRoleName)&&(identical(other.partnerDisplayName, partnerDisplayName) || other.partnerDisplayName == partnerDisplayName)&&(identical(other.coverKey, coverKey) || other.coverKey == coverKey)&&const DeepCollectionEquality().equals(other.objectives, objectives)&&const DeepCollectionEquality().equals(other.usefulPhrases, usefulPhrases)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes)&&(identical(other.turnCount, turnCount) || other.turnCount == turnCount)&&(identical(other.conversationTurnCount, conversationTurnCount) || other.conversationTurnCount == conversationTurnCount)&&(identical(other.assessableTurnCount, assessableTurnCount) || other.assessableTurnCount == assessableTurnCount)&&(identical(other.completedTurnCount, completedTurnCount) || other.completedTurnCount == completedTurnCount)&&(identical(other.progressPercent, progressPercent) || other.progressPercent == progressPercent)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.lastPracticedAt, lastPracticedAt) || other.lastPracticedAt == lastPracticedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,slug,title,description,scenarioContext,learnerRoleName,partnerRoleName,partnerDisplayName,coverKey,const DeepCollectionEquality().hash(objectives),const DeepCollectionEquality().hash(usefulPhrases),topic,difficulty,estimatedMinutes,turnCount,conversationTurnCount,assessableTurnCount,completedTurnCount,progressPercent,isCompleted,lastPracticedAt]);

@override
String toString() {
  return 'DialogueListItemDto(id: $id, slug: $slug, title: $title, description: $description, scenarioContext: $scenarioContext, learnerRoleName: $learnerRoleName, partnerRoleName: $partnerRoleName, partnerDisplayName: $partnerDisplayName, coverKey: $coverKey, objectives: $objectives, usefulPhrases: $usefulPhrases, topic: $topic, difficulty: $difficulty, estimatedMinutes: $estimatedMinutes, turnCount: $turnCount, conversationTurnCount: $conversationTurnCount, assessableTurnCount: $assessableTurnCount, completedTurnCount: $completedTurnCount, progressPercent: $progressPercent, isCompleted: $isCompleted, lastPracticedAt: $lastPracticedAt)';
}


}

/// @nodoc
abstract mixin class $DialogueListItemDtoCopyWith<$Res>  {
  factory $DialogueListItemDtoCopyWith(DialogueListItemDto value, $Res Function(DialogueListItemDto) _then) = _$DialogueListItemDtoCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String title, String description, String? scenarioContext, String? learnerRoleName, String? partnerRoleName, String? partnerDisplayName, String? coverKey, List<String> objectives, List<String> usefulPhrases, String topic, String difficulty, int estimatedMinutes, int turnCount, int? conversationTurnCount, int? assessableTurnCount, int completedTurnCount, double progressPercent, bool isCompleted, String? lastPracticedAt
});




}
/// @nodoc
class _$DialogueListItemDtoCopyWithImpl<$Res>
    implements $DialogueListItemDtoCopyWith<$Res> {
  _$DialogueListItemDtoCopyWithImpl(this._self, this._then);

  final DialogueListItemDto _self;
  final $Res Function(DialogueListItemDto) _then;

/// Create a copy of DialogueListItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? description = null,Object? scenarioContext = freezed,Object? learnerRoleName = freezed,Object? partnerRoleName = freezed,Object? partnerDisplayName = freezed,Object? coverKey = freezed,Object? objectives = null,Object? usefulPhrases = null,Object? topic = null,Object? difficulty = null,Object? estimatedMinutes = null,Object? turnCount = null,Object? conversationTurnCount = freezed,Object? assessableTurnCount = freezed,Object? completedTurnCount = null,Object? progressPercent = null,Object? isCompleted = null,Object? lastPracticedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,scenarioContext: freezed == scenarioContext ? _self.scenarioContext : scenarioContext // ignore: cast_nullable_to_non_nullable
as String?,learnerRoleName: freezed == learnerRoleName ? _self.learnerRoleName : learnerRoleName // ignore: cast_nullable_to_non_nullable
as String?,partnerRoleName: freezed == partnerRoleName ? _self.partnerRoleName : partnerRoleName // ignore: cast_nullable_to_non_nullable
as String?,partnerDisplayName: freezed == partnerDisplayName ? _self.partnerDisplayName : partnerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,coverKey: freezed == coverKey ? _self.coverKey : coverKey // ignore: cast_nullable_to_non_nullable
as String?,objectives: null == objectives ? _self.objectives : objectives // ignore: cast_nullable_to_non_nullable
as List<String>,usefulPhrases: null == usefulPhrases ? _self.usefulPhrases : usefulPhrases // ignore: cast_nullable_to_non_nullable
as List<String>,topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,estimatedMinutes: null == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int,turnCount: null == turnCount ? _self.turnCount : turnCount // ignore: cast_nullable_to_non_nullable
as int,conversationTurnCount: freezed == conversationTurnCount ? _self.conversationTurnCount : conversationTurnCount // ignore: cast_nullable_to_non_nullable
as int?,assessableTurnCount: freezed == assessableTurnCount ? _self.assessableTurnCount : assessableTurnCount // ignore: cast_nullable_to_non_nullable
as int?,completedTurnCount: null == completedTurnCount ? _self.completedTurnCount : completedTurnCount // ignore: cast_nullable_to_non_nullable
as int,progressPercent: null == progressPercent ? _self.progressPercent : progressPercent // ignore: cast_nullable_to_non_nullable
as double,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,lastPracticedAt: freezed == lastPracticedAt ? _self.lastPracticedAt : lastPracticedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DialogueListItemDto].
extension DialogueListItemDtoPatterns on DialogueListItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DialogueListItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DialogueListItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DialogueListItemDto value)  $default,){
final _that = this;
switch (_that) {
case _DialogueListItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DialogueListItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _DialogueListItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String title,  String description,  String? scenarioContext,  String? learnerRoleName,  String? partnerRoleName,  String? partnerDisplayName,  String? coverKey,  List<String> objectives,  List<String> usefulPhrases,  String topic,  String difficulty,  int estimatedMinutes,  int turnCount,  int? conversationTurnCount,  int? assessableTurnCount,  int completedTurnCount,  double progressPercent,  bool isCompleted,  String? lastPracticedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DialogueListItemDto() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.description,_that.scenarioContext,_that.learnerRoleName,_that.partnerRoleName,_that.partnerDisplayName,_that.coverKey,_that.objectives,_that.usefulPhrases,_that.topic,_that.difficulty,_that.estimatedMinutes,_that.turnCount,_that.conversationTurnCount,_that.assessableTurnCount,_that.completedTurnCount,_that.progressPercent,_that.isCompleted,_that.lastPracticedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String title,  String description,  String? scenarioContext,  String? learnerRoleName,  String? partnerRoleName,  String? partnerDisplayName,  String? coverKey,  List<String> objectives,  List<String> usefulPhrases,  String topic,  String difficulty,  int estimatedMinutes,  int turnCount,  int? conversationTurnCount,  int? assessableTurnCount,  int completedTurnCount,  double progressPercent,  bool isCompleted,  String? lastPracticedAt)  $default,) {final _that = this;
switch (_that) {
case _DialogueListItemDto():
return $default(_that.id,_that.slug,_that.title,_that.description,_that.scenarioContext,_that.learnerRoleName,_that.partnerRoleName,_that.partnerDisplayName,_that.coverKey,_that.objectives,_that.usefulPhrases,_that.topic,_that.difficulty,_that.estimatedMinutes,_that.turnCount,_that.conversationTurnCount,_that.assessableTurnCount,_that.completedTurnCount,_that.progressPercent,_that.isCompleted,_that.lastPracticedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String title,  String description,  String? scenarioContext,  String? learnerRoleName,  String? partnerRoleName,  String? partnerDisplayName,  String? coverKey,  List<String> objectives,  List<String> usefulPhrases,  String topic,  String difficulty,  int estimatedMinutes,  int turnCount,  int? conversationTurnCount,  int? assessableTurnCount,  int completedTurnCount,  double progressPercent,  bool isCompleted,  String? lastPracticedAt)?  $default,) {final _that = this;
switch (_that) {
case _DialogueListItemDto() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.description,_that.scenarioContext,_that.learnerRoleName,_that.partnerRoleName,_that.partnerDisplayName,_that.coverKey,_that.objectives,_that.usefulPhrases,_that.topic,_that.difficulty,_that.estimatedMinutes,_that.turnCount,_that.conversationTurnCount,_that.assessableTurnCount,_that.completedTurnCount,_that.progressPercent,_that.isCompleted,_that.lastPracticedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DialogueListItemDto extends DialogueListItemDto {
  const _DialogueListItemDto({required this.id, required this.slug, required this.title, required this.description, this.scenarioContext, this.learnerRoleName, this.partnerRoleName, this.partnerDisplayName, this.coverKey, final  List<String> objectives = const <String>[], final  List<String> usefulPhrases = const <String>[], required this.topic, required this.difficulty, required this.estimatedMinutes, required this.turnCount, this.conversationTurnCount, this.assessableTurnCount, required this.completedTurnCount, required this.progressPercent, required this.isCompleted, this.lastPracticedAt}): _objectives = objectives,_usefulPhrases = usefulPhrases,super._();
  factory _DialogueListItemDto.fromJson(Map<String, dynamic> json) => _$DialogueListItemDtoFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String title;
@override final  String description;
@override final  String? scenarioContext;
@override final  String? learnerRoleName;
@override final  String? partnerRoleName;
@override final  String? partnerDisplayName;
@override final  String? coverKey;
 final  List<String> _objectives;
@override@JsonKey() List<String> get objectives {
  if (_objectives is EqualUnmodifiableListView) return _objectives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_objectives);
}

 final  List<String> _usefulPhrases;
@override@JsonKey() List<String> get usefulPhrases {
  if (_usefulPhrases is EqualUnmodifiableListView) return _usefulPhrases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_usefulPhrases);
}

@override final  String topic;
@override final  String difficulty;
@override final  int estimatedMinutes;
@override final  int turnCount;
@override final  int? conversationTurnCount;
@override final  int? assessableTurnCount;
@override final  int completedTurnCount;
@override final  double progressPercent;
@override final  bool isCompleted;
@override final  String? lastPracticedAt;

/// Create a copy of DialogueListItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DialogueListItemDtoCopyWith<_DialogueListItemDto> get copyWith => __$DialogueListItemDtoCopyWithImpl<_DialogueListItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DialogueListItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DialogueListItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.scenarioContext, scenarioContext) || other.scenarioContext == scenarioContext)&&(identical(other.learnerRoleName, learnerRoleName) || other.learnerRoleName == learnerRoleName)&&(identical(other.partnerRoleName, partnerRoleName) || other.partnerRoleName == partnerRoleName)&&(identical(other.partnerDisplayName, partnerDisplayName) || other.partnerDisplayName == partnerDisplayName)&&(identical(other.coverKey, coverKey) || other.coverKey == coverKey)&&const DeepCollectionEquality().equals(other._objectives, _objectives)&&const DeepCollectionEquality().equals(other._usefulPhrases, _usefulPhrases)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes)&&(identical(other.turnCount, turnCount) || other.turnCount == turnCount)&&(identical(other.conversationTurnCount, conversationTurnCount) || other.conversationTurnCount == conversationTurnCount)&&(identical(other.assessableTurnCount, assessableTurnCount) || other.assessableTurnCount == assessableTurnCount)&&(identical(other.completedTurnCount, completedTurnCount) || other.completedTurnCount == completedTurnCount)&&(identical(other.progressPercent, progressPercent) || other.progressPercent == progressPercent)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.lastPracticedAt, lastPracticedAt) || other.lastPracticedAt == lastPracticedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,slug,title,description,scenarioContext,learnerRoleName,partnerRoleName,partnerDisplayName,coverKey,const DeepCollectionEquality().hash(_objectives),const DeepCollectionEquality().hash(_usefulPhrases),topic,difficulty,estimatedMinutes,turnCount,conversationTurnCount,assessableTurnCount,completedTurnCount,progressPercent,isCompleted,lastPracticedAt]);

@override
String toString() {
  return 'DialogueListItemDto(id: $id, slug: $slug, title: $title, description: $description, scenarioContext: $scenarioContext, learnerRoleName: $learnerRoleName, partnerRoleName: $partnerRoleName, partnerDisplayName: $partnerDisplayName, coverKey: $coverKey, objectives: $objectives, usefulPhrases: $usefulPhrases, topic: $topic, difficulty: $difficulty, estimatedMinutes: $estimatedMinutes, turnCount: $turnCount, conversationTurnCount: $conversationTurnCount, assessableTurnCount: $assessableTurnCount, completedTurnCount: $completedTurnCount, progressPercent: $progressPercent, isCompleted: $isCompleted, lastPracticedAt: $lastPracticedAt)';
}


}

/// @nodoc
abstract mixin class _$DialogueListItemDtoCopyWith<$Res> implements $DialogueListItemDtoCopyWith<$Res> {
  factory _$DialogueListItemDtoCopyWith(_DialogueListItemDto value, $Res Function(_DialogueListItemDto) _then) = __$DialogueListItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String title, String description, String? scenarioContext, String? learnerRoleName, String? partnerRoleName, String? partnerDisplayName, String? coverKey, List<String> objectives, List<String> usefulPhrases, String topic, String difficulty, int estimatedMinutes, int turnCount, int? conversationTurnCount, int? assessableTurnCount, int completedTurnCount, double progressPercent, bool isCompleted, String? lastPracticedAt
});




}
/// @nodoc
class __$DialogueListItemDtoCopyWithImpl<$Res>
    implements _$DialogueListItemDtoCopyWith<$Res> {
  __$DialogueListItemDtoCopyWithImpl(this._self, this._then);

  final _DialogueListItemDto _self;
  final $Res Function(_DialogueListItemDto) _then;

/// Create a copy of DialogueListItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? description = null,Object? scenarioContext = freezed,Object? learnerRoleName = freezed,Object? partnerRoleName = freezed,Object? partnerDisplayName = freezed,Object? coverKey = freezed,Object? objectives = null,Object? usefulPhrases = null,Object? topic = null,Object? difficulty = null,Object? estimatedMinutes = null,Object? turnCount = null,Object? conversationTurnCount = freezed,Object? assessableTurnCount = freezed,Object? completedTurnCount = null,Object? progressPercent = null,Object? isCompleted = null,Object? lastPracticedAt = freezed,}) {
  return _then(_DialogueListItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,scenarioContext: freezed == scenarioContext ? _self.scenarioContext : scenarioContext // ignore: cast_nullable_to_non_nullable
as String?,learnerRoleName: freezed == learnerRoleName ? _self.learnerRoleName : learnerRoleName // ignore: cast_nullable_to_non_nullable
as String?,partnerRoleName: freezed == partnerRoleName ? _self.partnerRoleName : partnerRoleName // ignore: cast_nullable_to_non_nullable
as String?,partnerDisplayName: freezed == partnerDisplayName ? _self.partnerDisplayName : partnerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,coverKey: freezed == coverKey ? _self.coverKey : coverKey // ignore: cast_nullable_to_non_nullable
as String?,objectives: null == objectives ? _self._objectives : objectives // ignore: cast_nullable_to_non_nullable
as List<String>,usefulPhrases: null == usefulPhrases ? _self._usefulPhrases : usefulPhrases // ignore: cast_nullable_to_non_nullable
as List<String>,topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,estimatedMinutes: null == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int,turnCount: null == turnCount ? _self.turnCount : turnCount // ignore: cast_nullable_to_non_nullable
as int,conversationTurnCount: freezed == conversationTurnCount ? _self.conversationTurnCount : conversationTurnCount // ignore: cast_nullable_to_non_nullable
as int?,assessableTurnCount: freezed == assessableTurnCount ? _self.assessableTurnCount : assessableTurnCount // ignore: cast_nullable_to_non_nullable
as int?,completedTurnCount: null == completedTurnCount ? _self.completedTurnCount : completedTurnCount // ignore: cast_nullable_to_non_nullable
as int,progressPercent: null == progressPercent ? _self.progressPercent : progressPercent // ignore: cast_nullable_to_non_nullable
as double,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,lastPracticedAt: freezed == lastPracticedAt ? _self.lastPracticedAt : lastPracticedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DialogueDetailResponseDto {

 String get id; String get slug; String get title; String get description; String? get scenarioContext; String? get learnerRoleName; String? get partnerRoleName; String? get partnerDisplayName; String? get coverKey; List<String> get objectives; List<String> get usefulPhrases; String get topic; String get difficulty; int get estimatedMinutes; int? get conversationTurnCount; int? get assessableTurnCount; int get completedTurnCount; int get totalTurnCount; double get progressPercent; bool get isCompleted; String? get lastPracticedAt; DialogueCompletionSummaryDto? get completionSummary; List<DialogueTurnDto> get turns;
/// Create a copy of DialogueDetailResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DialogueDetailResponseDtoCopyWith<DialogueDetailResponseDto> get copyWith => _$DialogueDetailResponseDtoCopyWithImpl<DialogueDetailResponseDto>(this as DialogueDetailResponseDto, _$identity);

  /// Serializes this DialogueDetailResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueDetailResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.scenarioContext, scenarioContext) || other.scenarioContext == scenarioContext)&&(identical(other.learnerRoleName, learnerRoleName) || other.learnerRoleName == learnerRoleName)&&(identical(other.partnerRoleName, partnerRoleName) || other.partnerRoleName == partnerRoleName)&&(identical(other.partnerDisplayName, partnerDisplayName) || other.partnerDisplayName == partnerDisplayName)&&(identical(other.coverKey, coverKey) || other.coverKey == coverKey)&&const DeepCollectionEquality().equals(other.objectives, objectives)&&const DeepCollectionEquality().equals(other.usefulPhrases, usefulPhrases)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes)&&(identical(other.conversationTurnCount, conversationTurnCount) || other.conversationTurnCount == conversationTurnCount)&&(identical(other.assessableTurnCount, assessableTurnCount) || other.assessableTurnCount == assessableTurnCount)&&(identical(other.completedTurnCount, completedTurnCount) || other.completedTurnCount == completedTurnCount)&&(identical(other.totalTurnCount, totalTurnCount) || other.totalTurnCount == totalTurnCount)&&(identical(other.progressPercent, progressPercent) || other.progressPercent == progressPercent)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.lastPracticedAt, lastPracticedAt) || other.lastPracticedAt == lastPracticedAt)&&(identical(other.completionSummary, completionSummary) || other.completionSummary == completionSummary)&&const DeepCollectionEquality().equals(other.turns, turns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,slug,title,description,scenarioContext,learnerRoleName,partnerRoleName,partnerDisplayName,coverKey,const DeepCollectionEquality().hash(objectives),const DeepCollectionEquality().hash(usefulPhrases),topic,difficulty,estimatedMinutes,conversationTurnCount,assessableTurnCount,completedTurnCount,totalTurnCount,progressPercent,isCompleted,lastPracticedAt,completionSummary,const DeepCollectionEquality().hash(turns)]);

@override
String toString() {
  return 'DialogueDetailResponseDto(id: $id, slug: $slug, title: $title, description: $description, scenarioContext: $scenarioContext, learnerRoleName: $learnerRoleName, partnerRoleName: $partnerRoleName, partnerDisplayName: $partnerDisplayName, coverKey: $coverKey, objectives: $objectives, usefulPhrases: $usefulPhrases, topic: $topic, difficulty: $difficulty, estimatedMinutes: $estimatedMinutes, conversationTurnCount: $conversationTurnCount, assessableTurnCount: $assessableTurnCount, completedTurnCount: $completedTurnCount, totalTurnCount: $totalTurnCount, progressPercent: $progressPercent, isCompleted: $isCompleted, lastPracticedAt: $lastPracticedAt, completionSummary: $completionSummary, turns: $turns)';
}


}

/// @nodoc
abstract mixin class $DialogueDetailResponseDtoCopyWith<$Res>  {
  factory $DialogueDetailResponseDtoCopyWith(DialogueDetailResponseDto value, $Res Function(DialogueDetailResponseDto) _then) = _$DialogueDetailResponseDtoCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String title, String description, String? scenarioContext, String? learnerRoleName, String? partnerRoleName, String? partnerDisplayName, String? coverKey, List<String> objectives, List<String> usefulPhrases, String topic, String difficulty, int estimatedMinutes, int? conversationTurnCount, int? assessableTurnCount, int completedTurnCount, int totalTurnCount, double progressPercent, bool isCompleted, String? lastPracticedAt, DialogueCompletionSummaryDto? completionSummary, List<DialogueTurnDto> turns
});


$DialogueCompletionSummaryDtoCopyWith<$Res>? get completionSummary;

}
/// @nodoc
class _$DialogueDetailResponseDtoCopyWithImpl<$Res>
    implements $DialogueDetailResponseDtoCopyWith<$Res> {
  _$DialogueDetailResponseDtoCopyWithImpl(this._self, this._then);

  final DialogueDetailResponseDto _self;
  final $Res Function(DialogueDetailResponseDto) _then;

/// Create a copy of DialogueDetailResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? description = null,Object? scenarioContext = freezed,Object? learnerRoleName = freezed,Object? partnerRoleName = freezed,Object? partnerDisplayName = freezed,Object? coverKey = freezed,Object? objectives = null,Object? usefulPhrases = null,Object? topic = null,Object? difficulty = null,Object? estimatedMinutes = null,Object? conversationTurnCount = freezed,Object? assessableTurnCount = freezed,Object? completedTurnCount = null,Object? totalTurnCount = null,Object? progressPercent = null,Object? isCompleted = null,Object? lastPracticedAt = freezed,Object? completionSummary = freezed,Object? turns = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,scenarioContext: freezed == scenarioContext ? _self.scenarioContext : scenarioContext // ignore: cast_nullable_to_non_nullable
as String?,learnerRoleName: freezed == learnerRoleName ? _self.learnerRoleName : learnerRoleName // ignore: cast_nullable_to_non_nullable
as String?,partnerRoleName: freezed == partnerRoleName ? _self.partnerRoleName : partnerRoleName // ignore: cast_nullable_to_non_nullable
as String?,partnerDisplayName: freezed == partnerDisplayName ? _self.partnerDisplayName : partnerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,coverKey: freezed == coverKey ? _self.coverKey : coverKey // ignore: cast_nullable_to_non_nullable
as String?,objectives: null == objectives ? _self.objectives : objectives // ignore: cast_nullable_to_non_nullable
as List<String>,usefulPhrases: null == usefulPhrases ? _self.usefulPhrases : usefulPhrases // ignore: cast_nullable_to_non_nullable
as List<String>,topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,estimatedMinutes: null == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int,conversationTurnCount: freezed == conversationTurnCount ? _self.conversationTurnCount : conversationTurnCount // ignore: cast_nullable_to_non_nullable
as int?,assessableTurnCount: freezed == assessableTurnCount ? _self.assessableTurnCount : assessableTurnCount // ignore: cast_nullable_to_non_nullable
as int?,completedTurnCount: null == completedTurnCount ? _self.completedTurnCount : completedTurnCount // ignore: cast_nullable_to_non_nullable
as int,totalTurnCount: null == totalTurnCount ? _self.totalTurnCount : totalTurnCount // ignore: cast_nullable_to_non_nullable
as int,progressPercent: null == progressPercent ? _self.progressPercent : progressPercent // ignore: cast_nullable_to_non_nullable
as double,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,lastPracticedAt: freezed == lastPracticedAt ? _self.lastPracticedAt : lastPracticedAt // ignore: cast_nullable_to_non_nullable
as String?,completionSummary: freezed == completionSummary ? _self.completionSummary : completionSummary // ignore: cast_nullable_to_non_nullable
as DialogueCompletionSummaryDto?,turns: null == turns ? _self.turns : turns // ignore: cast_nullable_to_non_nullable
as List<DialogueTurnDto>,
  ));
}
/// Create a copy of DialogueDetailResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DialogueCompletionSummaryDtoCopyWith<$Res>? get completionSummary {
    if (_self.completionSummary == null) {
    return null;
  }

  return $DialogueCompletionSummaryDtoCopyWith<$Res>(_self.completionSummary!, (value) {
    return _then(_self.copyWith(completionSummary: value));
  });
}
}


/// Adds pattern-matching-related methods to [DialogueDetailResponseDto].
extension DialogueDetailResponseDtoPatterns on DialogueDetailResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DialogueDetailResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DialogueDetailResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DialogueDetailResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _DialogueDetailResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DialogueDetailResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _DialogueDetailResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String title,  String description,  String? scenarioContext,  String? learnerRoleName,  String? partnerRoleName,  String? partnerDisplayName,  String? coverKey,  List<String> objectives,  List<String> usefulPhrases,  String topic,  String difficulty,  int estimatedMinutes,  int? conversationTurnCount,  int? assessableTurnCount,  int completedTurnCount,  int totalTurnCount,  double progressPercent,  bool isCompleted,  String? lastPracticedAt,  DialogueCompletionSummaryDto? completionSummary,  List<DialogueTurnDto> turns)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DialogueDetailResponseDto() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.description,_that.scenarioContext,_that.learnerRoleName,_that.partnerRoleName,_that.partnerDisplayName,_that.coverKey,_that.objectives,_that.usefulPhrases,_that.topic,_that.difficulty,_that.estimatedMinutes,_that.conversationTurnCount,_that.assessableTurnCount,_that.completedTurnCount,_that.totalTurnCount,_that.progressPercent,_that.isCompleted,_that.lastPracticedAt,_that.completionSummary,_that.turns);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String title,  String description,  String? scenarioContext,  String? learnerRoleName,  String? partnerRoleName,  String? partnerDisplayName,  String? coverKey,  List<String> objectives,  List<String> usefulPhrases,  String topic,  String difficulty,  int estimatedMinutes,  int? conversationTurnCount,  int? assessableTurnCount,  int completedTurnCount,  int totalTurnCount,  double progressPercent,  bool isCompleted,  String? lastPracticedAt,  DialogueCompletionSummaryDto? completionSummary,  List<DialogueTurnDto> turns)  $default,) {final _that = this;
switch (_that) {
case _DialogueDetailResponseDto():
return $default(_that.id,_that.slug,_that.title,_that.description,_that.scenarioContext,_that.learnerRoleName,_that.partnerRoleName,_that.partnerDisplayName,_that.coverKey,_that.objectives,_that.usefulPhrases,_that.topic,_that.difficulty,_that.estimatedMinutes,_that.conversationTurnCount,_that.assessableTurnCount,_that.completedTurnCount,_that.totalTurnCount,_that.progressPercent,_that.isCompleted,_that.lastPracticedAt,_that.completionSummary,_that.turns);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String title,  String description,  String? scenarioContext,  String? learnerRoleName,  String? partnerRoleName,  String? partnerDisplayName,  String? coverKey,  List<String> objectives,  List<String> usefulPhrases,  String topic,  String difficulty,  int estimatedMinutes,  int? conversationTurnCount,  int? assessableTurnCount,  int completedTurnCount,  int totalTurnCount,  double progressPercent,  bool isCompleted,  String? lastPracticedAt,  DialogueCompletionSummaryDto? completionSummary,  List<DialogueTurnDto> turns)?  $default,) {final _that = this;
switch (_that) {
case _DialogueDetailResponseDto() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.description,_that.scenarioContext,_that.learnerRoleName,_that.partnerRoleName,_that.partnerDisplayName,_that.coverKey,_that.objectives,_that.usefulPhrases,_that.topic,_that.difficulty,_that.estimatedMinutes,_that.conversationTurnCount,_that.assessableTurnCount,_that.completedTurnCount,_that.totalTurnCount,_that.progressPercent,_that.isCompleted,_that.lastPracticedAt,_that.completionSummary,_that.turns);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DialogueDetailResponseDto extends DialogueDetailResponseDto {
  const _DialogueDetailResponseDto({required this.id, required this.slug, required this.title, required this.description, this.scenarioContext, this.learnerRoleName, this.partnerRoleName, this.partnerDisplayName, this.coverKey, final  List<String> objectives = const <String>[], final  List<String> usefulPhrases = const <String>[], required this.topic, required this.difficulty, required this.estimatedMinutes, this.conversationTurnCount, this.assessableTurnCount, required this.completedTurnCount, required this.totalTurnCount, required this.progressPercent, required this.isCompleted, this.lastPracticedAt, this.completionSummary, final  List<DialogueTurnDto> turns = const <DialogueTurnDto>[]}): _objectives = objectives,_usefulPhrases = usefulPhrases,_turns = turns,super._();
  factory _DialogueDetailResponseDto.fromJson(Map<String, dynamic> json) => _$DialogueDetailResponseDtoFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String title;
@override final  String description;
@override final  String? scenarioContext;
@override final  String? learnerRoleName;
@override final  String? partnerRoleName;
@override final  String? partnerDisplayName;
@override final  String? coverKey;
 final  List<String> _objectives;
@override@JsonKey() List<String> get objectives {
  if (_objectives is EqualUnmodifiableListView) return _objectives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_objectives);
}

 final  List<String> _usefulPhrases;
@override@JsonKey() List<String> get usefulPhrases {
  if (_usefulPhrases is EqualUnmodifiableListView) return _usefulPhrases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_usefulPhrases);
}

@override final  String topic;
@override final  String difficulty;
@override final  int estimatedMinutes;
@override final  int? conversationTurnCount;
@override final  int? assessableTurnCount;
@override final  int completedTurnCount;
@override final  int totalTurnCount;
@override final  double progressPercent;
@override final  bool isCompleted;
@override final  String? lastPracticedAt;
@override final  DialogueCompletionSummaryDto? completionSummary;
 final  List<DialogueTurnDto> _turns;
@override@JsonKey() List<DialogueTurnDto> get turns {
  if (_turns is EqualUnmodifiableListView) return _turns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_turns);
}


/// Create a copy of DialogueDetailResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DialogueDetailResponseDtoCopyWith<_DialogueDetailResponseDto> get copyWith => __$DialogueDetailResponseDtoCopyWithImpl<_DialogueDetailResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DialogueDetailResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DialogueDetailResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.scenarioContext, scenarioContext) || other.scenarioContext == scenarioContext)&&(identical(other.learnerRoleName, learnerRoleName) || other.learnerRoleName == learnerRoleName)&&(identical(other.partnerRoleName, partnerRoleName) || other.partnerRoleName == partnerRoleName)&&(identical(other.partnerDisplayName, partnerDisplayName) || other.partnerDisplayName == partnerDisplayName)&&(identical(other.coverKey, coverKey) || other.coverKey == coverKey)&&const DeepCollectionEquality().equals(other._objectives, _objectives)&&const DeepCollectionEquality().equals(other._usefulPhrases, _usefulPhrases)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes)&&(identical(other.conversationTurnCount, conversationTurnCount) || other.conversationTurnCount == conversationTurnCount)&&(identical(other.assessableTurnCount, assessableTurnCount) || other.assessableTurnCount == assessableTurnCount)&&(identical(other.completedTurnCount, completedTurnCount) || other.completedTurnCount == completedTurnCount)&&(identical(other.totalTurnCount, totalTurnCount) || other.totalTurnCount == totalTurnCount)&&(identical(other.progressPercent, progressPercent) || other.progressPercent == progressPercent)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.lastPracticedAt, lastPracticedAt) || other.lastPracticedAt == lastPracticedAt)&&(identical(other.completionSummary, completionSummary) || other.completionSummary == completionSummary)&&const DeepCollectionEquality().equals(other._turns, _turns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,slug,title,description,scenarioContext,learnerRoleName,partnerRoleName,partnerDisplayName,coverKey,const DeepCollectionEquality().hash(_objectives),const DeepCollectionEquality().hash(_usefulPhrases),topic,difficulty,estimatedMinutes,conversationTurnCount,assessableTurnCount,completedTurnCount,totalTurnCount,progressPercent,isCompleted,lastPracticedAt,completionSummary,const DeepCollectionEquality().hash(_turns)]);

@override
String toString() {
  return 'DialogueDetailResponseDto(id: $id, slug: $slug, title: $title, description: $description, scenarioContext: $scenarioContext, learnerRoleName: $learnerRoleName, partnerRoleName: $partnerRoleName, partnerDisplayName: $partnerDisplayName, coverKey: $coverKey, objectives: $objectives, usefulPhrases: $usefulPhrases, topic: $topic, difficulty: $difficulty, estimatedMinutes: $estimatedMinutes, conversationTurnCount: $conversationTurnCount, assessableTurnCount: $assessableTurnCount, completedTurnCount: $completedTurnCount, totalTurnCount: $totalTurnCount, progressPercent: $progressPercent, isCompleted: $isCompleted, lastPracticedAt: $lastPracticedAt, completionSummary: $completionSummary, turns: $turns)';
}


}

/// @nodoc
abstract mixin class _$DialogueDetailResponseDtoCopyWith<$Res> implements $DialogueDetailResponseDtoCopyWith<$Res> {
  factory _$DialogueDetailResponseDtoCopyWith(_DialogueDetailResponseDto value, $Res Function(_DialogueDetailResponseDto) _then) = __$DialogueDetailResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String title, String description, String? scenarioContext, String? learnerRoleName, String? partnerRoleName, String? partnerDisplayName, String? coverKey, List<String> objectives, List<String> usefulPhrases, String topic, String difficulty, int estimatedMinutes, int? conversationTurnCount, int? assessableTurnCount, int completedTurnCount, int totalTurnCount, double progressPercent, bool isCompleted, String? lastPracticedAt, DialogueCompletionSummaryDto? completionSummary, List<DialogueTurnDto> turns
});


@override $DialogueCompletionSummaryDtoCopyWith<$Res>? get completionSummary;

}
/// @nodoc
class __$DialogueDetailResponseDtoCopyWithImpl<$Res>
    implements _$DialogueDetailResponseDtoCopyWith<$Res> {
  __$DialogueDetailResponseDtoCopyWithImpl(this._self, this._then);

  final _DialogueDetailResponseDto _self;
  final $Res Function(_DialogueDetailResponseDto) _then;

/// Create a copy of DialogueDetailResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? description = null,Object? scenarioContext = freezed,Object? learnerRoleName = freezed,Object? partnerRoleName = freezed,Object? partnerDisplayName = freezed,Object? coverKey = freezed,Object? objectives = null,Object? usefulPhrases = null,Object? topic = null,Object? difficulty = null,Object? estimatedMinutes = null,Object? conversationTurnCount = freezed,Object? assessableTurnCount = freezed,Object? completedTurnCount = null,Object? totalTurnCount = null,Object? progressPercent = null,Object? isCompleted = null,Object? lastPracticedAt = freezed,Object? completionSummary = freezed,Object? turns = null,}) {
  return _then(_DialogueDetailResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,scenarioContext: freezed == scenarioContext ? _self.scenarioContext : scenarioContext // ignore: cast_nullable_to_non_nullable
as String?,learnerRoleName: freezed == learnerRoleName ? _self.learnerRoleName : learnerRoleName // ignore: cast_nullable_to_non_nullable
as String?,partnerRoleName: freezed == partnerRoleName ? _self.partnerRoleName : partnerRoleName // ignore: cast_nullable_to_non_nullable
as String?,partnerDisplayName: freezed == partnerDisplayName ? _self.partnerDisplayName : partnerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,coverKey: freezed == coverKey ? _self.coverKey : coverKey // ignore: cast_nullable_to_non_nullable
as String?,objectives: null == objectives ? _self._objectives : objectives // ignore: cast_nullable_to_non_nullable
as List<String>,usefulPhrases: null == usefulPhrases ? _self._usefulPhrases : usefulPhrases // ignore: cast_nullable_to_non_nullable
as List<String>,topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,estimatedMinutes: null == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int,conversationTurnCount: freezed == conversationTurnCount ? _self.conversationTurnCount : conversationTurnCount // ignore: cast_nullable_to_non_nullable
as int?,assessableTurnCount: freezed == assessableTurnCount ? _self.assessableTurnCount : assessableTurnCount // ignore: cast_nullable_to_non_nullable
as int?,completedTurnCount: null == completedTurnCount ? _self.completedTurnCount : completedTurnCount // ignore: cast_nullable_to_non_nullable
as int,totalTurnCount: null == totalTurnCount ? _self.totalTurnCount : totalTurnCount // ignore: cast_nullable_to_non_nullable
as int,progressPercent: null == progressPercent ? _self.progressPercent : progressPercent // ignore: cast_nullable_to_non_nullable
as double,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,lastPracticedAt: freezed == lastPracticedAt ? _self.lastPracticedAt : lastPracticedAt // ignore: cast_nullable_to_non_nullable
as String?,completionSummary: freezed == completionSummary ? _self.completionSummary : completionSummary // ignore: cast_nullable_to_non_nullable
as DialogueCompletionSummaryDto?,turns: null == turns ? _self._turns : turns // ignore: cast_nullable_to_non_nullable
as List<DialogueTurnDto>,
  ));
}

/// Create a copy of DialogueDetailResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DialogueCompletionSummaryDtoCopyWith<$Res>? get completionSummary {
    if (_self.completionSummary == null) {
    return null;
  }

  return $DialogueCompletionSummaryDtoCopyWith<$Res>(_self.completionSummary!, (value) {
    return _then(_self.copyWith(completionSummary: value));
  });
}
}


/// @nodoc
mixin _$DialogueCompletionSummaryDto {

 bool get isCompleted; int get completedTurnCount; int get totalTurnCount; double? get averageBestScore; List<DialogueCompletionTurnDto> get strongestTurns; List<DialogueCompletionTurnDto> get needsPracticeTurns;
/// Create a copy of DialogueCompletionSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DialogueCompletionSummaryDtoCopyWith<DialogueCompletionSummaryDto> get copyWith => _$DialogueCompletionSummaryDtoCopyWithImpl<DialogueCompletionSummaryDto>(this as DialogueCompletionSummaryDto, _$identity);

  /// Serializes this DialogueCompletionSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueCompletionSummaryDto&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.completedTurnCount, completedTurnCount) || other.completedTurnCount == completedTurnCount)&&(identical(other.totalTurnCount, totalTurnCount) || other.totalTurnCount == totalTurnCount)&&(identical(other.averageBestScore, averageBestScore) || other.averageBestScore == averageBestScore)&&const DeepCollectionEquality().equals(other.strongestTurns, strongestTurns)&&const DeepCollectionEquality().equals(other.needsPracticeTurns, needsPracticeTurns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,isCompleted,completedTurnCount,totalTurnCount,averageBestScore,const DeepCollectionEquality().hash(strongestTurns),const DeepCollectionEquality().hash(needsPracticeTurns));

@override
String toString() {
  return 'DialogueCompletionSummaryDto(isCompleted: $isCompleted, completedTurnCount: $completedTurnCount, totalTurnCount: $totalTurnCount, averageBestScore: $averageBestScore, strongestTurns: $strongestTurns, needsPracticeTurns: $needsPracticeTurns)';
}


}

/// @nodoc
abstract mixin class $DialogueCompletionSummaryDtoCopyWith<$Res>  {
  factory $DialogueCompletionSummaryDtoCopyWith(DialogueCompletionSummaryDto value, $Res Function(DialogueCompletionSummaryDto) _then) = _$DialogueCompletionSummaryDtoCopyWithImpl;
@useResult
$Res call({
 bool isCompleted, int completedTurnCount, int totalTurnCount, double? averageBestScore, List<DialogueCompletionTurnDto> strongestTurns, List<DialogueCompletionTurnDto> needsPracticeTurns
});




}
/// @nodoc
class _$DialogueCompletionSummaryDtoCopyWithImpl<$Res>
    implements $DialogueCompletionSummaryDtoCopyWith<$Res> {
  _$DialogueCompletionSummaryDtoCopyWithImpl(this._self, this._then);

  final DialogueCompletionSummaryDto _self;
  final $Res Function(DialogueCompletionSummaryDto) _then;

/// Create a copy of DialogueCompletionSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isCompleted = null,Object? completedTurnCount = null,Object? totalTurnCount = null,Object? averageBestScore = freezed,Object? strongestTurns = null,Object? needsPracticeTurns = null,}) {
  return _then(_self.copyWith(
isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,completedTurnCount: null == completedTurnCount ? _self.completedTurnCount : completedTurnCount // ignore: cast_nullable_to_non_nullable
as int,totalTurnCount: null == totalTurnCount ? _self.totalTurnCount : totalTurnCount // ignore: cast_nullable_to_non_nullable
as int,averageBestScore: freezed == averageBestScore ? _self.averageBestScore : averageBestScore // ignore: cast_nullable_to_non_nullable
as double?,strongestTurns: null == strongestTurns ? _self.strongestTurns : strongestTurns // ignore: cast_nullable_to_non_nullable
as List<DialogueCompletionTurnDto>,needsPracticeTurns: null == needsPracticeTurns ? _self.needsPracticeTurns : needsPracticeTurns // ignore: cast_nullable_to_non_nullable
as List<DialogueCompletionTurnDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [DialogueCompletionSummaryDto].
extension DialogueCompletionSummaryDtoPatterns on DialogueCompletionSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DialogueCompletionSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DialogueCompletionSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DialogueCompletionSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _DialogueCompletionSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DialogueCompletionSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _DialogueCompletionSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isCompleted,  int completedTurnCount,  int totalTurnCount,  double? averageBestScore,  List<DialogueCompletionTurnDto> strongestTurns,  List<DialogueCompletionTurnDto> needsPracticeTurns)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DialogueCompletionSummaryDto() when $default != null:
return $default(_that.isCompleted,_that.completedTurnCount,_that.totalTurnCount,_that.averageBestScore,_that.strongestTurns,_that.needsPracticeTurns);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isCompleted,  int completedTurnCount,  int totalTurnCount,  double? averageBestScore,  List<DialogueCompletionTurnDto> strongestTurns,  List<DialogueCompletionTurnDto> needsPracticeTurns)  $default,) {final _that = this;
switch (_that) {
case _DialogueCompletionSummaryDto():
return $default(_that.isCompleted,_that.completedTurnCount,_that.totalTurnCount,_that.averageBestScore,_that.strongestTurns,_that.needsPracticeTurns);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isCompleted,  int completedTurnCount,  int totalTurnCount,  double? averageBestScore,  List<DialogueCompletionTurnDto> strongestTurns,  List<DialogueCompletionTurnDto> needsPracticeTurns)?  $default,) {final _that = this;
switch (_that) {
case _DialogueCompletionSummaryDto() when $default != null:
return $default(_that.isCompleted,_that.completedTurnCount,_that.totalTurnCount,_that.averageBestScore,_that.strongestTurns,_that.needsPracticeTurns);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DialogueCompletionSummaryDto extends DialogueCompletionSummaryDto {
  const _DialogueCompletionSummaryDto({required this.isCompleted, required this.completedTurnCount, required this.totalTurnCount, this.averageBestScore, final  List<DialogueCompletionTurnDto> strongestTurns = const <DialogueCompletionTurnDto>[], final  List<DialogueCompletionTurnDto> needsPracticeTurns = const <DialogueCompletionTurnDto>[]}): _strongestTurns = strongestTurns,_needsPracticeTurns = needsPracticeTurns,super._();
  factory _DialogueCompletionSummaryDto.fromJson(Map<String, dynamic> json) => _$DialogueCompletionSummaryDtoFromJson(json);

@override final  bool isCompleted;
@override final  int completedTurnCount;
@override final  int totalTurnCount;
@override final  double? averageBestScore;
 final  List<DialogueCompletionTurnDto> _strongestTurns;
@override@JsonKey() List<DialogueCompletionTurnDto> get strongestTurns {
  if (_strongestTurns is EqualUnmodifiableListView) return _strongestTurns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_strongestTurns);
}

 final  List<DialogueCompletionTurnDto> _needsPracticeTurns;
@override@JsonKey() List<DialogueCompletionTurnDto> get needsPracticeTurns {
  if (_needsPracticeTurns is EqualUnmodifiableListView) return _needsPracticeTurns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_needsPracticeTurns);
}


/// Create a copy of DialogueCompletionSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DialogueCompletionSummaryDtoCopyWith<_DialogueCompletionSummaryDto> get copyWith => __$DialogueCompletionSummaryDtoCopyWithImpl<_DialogueCompletionSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DialogueCompletionSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DialogueCompletionSummaryDto&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.completedTurnCount, completedTurnCount) || other.completedTurnCount == completedTurnCount)&&(identical(other.totalTurnCount, totalTurnCount) || other.totalTurnCount == totalTurnCount)&&(identical(other.averageBestScore, averageBestScore) || other.averageBestScore == averageBestScore)&&const DeepCollectionEquality().equals(other._strongestTurns, _strongestTurns)&&const DeepCollectionEquality().equals(other._needsPracticeTurns, _needsPracticeTurns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,isCompleted,completedTurnCount,totalTurnCount,averageBestScore,const DeepCollectionEquality().hash(_strongestTurns),const DeepCollectionEquality().hash(_needsPracticeTurns));

@override
String toString() {
  return 'DialogueCompletionSummaryDto(isCompleted: $isCompleted, completedTurnCount: $completedTurnCount, totalTurnCount: $totalTurnCount, averageBestScore: $averageBestScore, strongestTurns: $strongestTurns, needsPracticeTurns: $needsPracticeTurns)';
}


}

/// @nodoc
abstract mixin class _$DialogueCompletionSummaryDtoCopyWith<$Res> implements $DialogueCompletionSummaryDtoCopyWith<$Res> {
  factory _$DialogueCompletionSummaryDtoCopyWith(_DialogueCompletionSummaryDto value, $Res Function(_DialogueCompletionSummaryDto) _then) = __$DialogueCompletionSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 bool isCompleted, int completedTurnCount, int totalTurnCount, double? averageBestScore, List<DialogueCompletionTurnDto> strongestTurns, List<DialogueCompletionTurnDto> needsPracticeTurns
});




}
/// @nodoc
class __$DialogueCompletionSummaryDtoCopyWithImpl<$Res>
    implements _$DialogueCompletionSummaryDtoCopyWith<$Res> {
  __$DialogueCompletionSummaryDtoCopyWithImpl(this._self, this._then);

  final _DialogueCompletionSummaryDto _self;
  final $Res Function(_DialogueCompletionSummaryDto) _then;

/// Create a copy of DialogueCompletionSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isCompleted = null,Object? completedTurnCount = null,Object? totalTurnCount = null,Object? averageBestScore = freezed,Object? strongestTurns = null,Object? needsPracticeTurns = null,}) {
  return _then(_DialogueCompletionSummaryDto(
isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,completedTurnCount: null == completedTurnCount ? _self.completedTurnCount : completedTurnCount // ignore: cast_nullable_to_non_nullable
as int,totalTurnCount: null == totalTurnCount ? _self.totalTurnCount : totalTurnCount // ignore: cast_nullable_to_non_nullable
as int,averageBestScore: freezed == averageBestScore ? _self.averageBestScore : averageBestScore // ignore: cast_nullable_to_non_nullable
as double?,strongestTurns: null == strongestTurns ? _self._strongestTurns : strongestTurns // ignore: cast_nullable_to_non_nullable
as List<DialogueCompletionTurnDto>,needsPracticeTurns: null == needsPracticeTurns ? _self._needsPracticeTurns : needsPracticeTurns // ignore: cast_nullable_to_non_nullable
as List<DialogueCompletionTurnDto>,
  ));
}


}


/// @nodoc
mixin _$DialogueCompletionTurnDto {

 String get turnId; int get orderIndex; String get targetText; int? get bestScore; String? get bestClassification;
/// Create a copy of DialogueCompletionTurnDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DialogueCompletionTurnDtoCopyWith<DialogueCompletionTurnDto> get copyWith => _$DialogueCompletionTurnDtoCopyWithImpl<DialogueCompletionTurnDto>(this as DialogueCompletionTurnDto, _$identity);

  /// Serializes this DialogueCompletionTurnDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueCompletionTurnDto&&(identical(other.turnId, turnId) || other.turnId == turnId)&&(identical(other.orderIndex, orderIndex) || other.orderIndex == orderIndex)&&(identical(other.targetText, targetText) || other.targetText == targetText)&&(identical(other.bestScore, bestScore) || other.bestScore == bestScore)&&(identical(other.bestClassification, bestClassification) || other.bestClassification == bestClassification));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,turnId,orderIndex,targetText,bestScore,bestClassification);

@override
String toString() {
  return 'DialogueCompletionTurnDto(turnId: $turnId, orderIndex: $orderIndex, targetText: $targetText, bestScore: $bestScore, bestClassification: $bestClassification)';
}


}

/// @nodoc
abstract mixin class $DialogueCompletionTurnDtoCopyWith<$Res>  {
  factory $DialogueCompletionTurnDtoCopyWith(DialogueCompletionTurnDto value, $Res Function(DialogueCompletionTurnDto) _then) = _$DialogueCompletionTurnDtoCopyWithImpl;
@useResult
$Res call({
 String turnId, int orderIndex, String targetText, int? bestScore, String? bestClassification
});




}
/// @nodoc
class _$DialogueCompletionTurnDtoCopyWithImpl<$Res>
    implements $DialogueCompletionTurnDtoCopyWith<$Res> {
  _$DialogueCompletionTurnDtoCopyWithImpl(this._self, this._then);

  final DialogueCompletionTurnDto _self;
  final $Res Function(DialogueCompletionTurnDto) _then;

/// Create a copy of DialogueCompletionTurnDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? turnId = null,Object? orderIndex = null,Object? targetText = null,Object? bestScore = freezed,Object? bestClassification = freezed,}) {
  return _then(_self.copyWith(
turnId: null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,targetText: null == targetText ? _self.targetText : targetText // ignore: cast_nullable_to_non_nullable
as String,bestScore: freezed == bestScore ? _self.bestScore : bestScore // ignore: cast_nullable_to_non_nullable
as int?,bestClassification: freezed == bestClassification ? _self.bestClassification : bestClassification // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DialogueCompletionTurnDto].
extension DialogueCompletionTurnDtoPatterns on DialogueCompletionTurnDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DialogueCompletionTurnDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DialogueCompletionTurnDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DialogueCompletionTurnDto value)  $default,){
final _that = this;
switch (_that) {
case _DialogueCompletionTurnDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DialogueCompletionTurnDto value)?  $default,){
final _that = this;
switch (_that) {
case _DialogueCompletionTurnDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String turnId,  int orderIndex,  String targetText,  int? bestScore,  String? bestClassification)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DialogueCompletionTurnDto() when $default != null:
return $default(_that.turnId,_that.orderIndex,_that.targetText,_that.bestScore,_that.bestClassification);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String turnId,  int orderIndex,  String targetText,  int? bestScore,  String? bestClassification)  $default,) {final _that = this;
switch (_that) {
case _DialogueCompletionTurnDto():
return $default(_that.turnId,_that.orderIndex,_that.targetText,_that.bestScore,_that.bestClassification);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String turnId,  int orderIndex,  String targetText,  int? bestScore,  String? bestClassification)?  $default,) {final _that = this;
switch (_that) {
case _DialogueCompletionTurnDto() when $default != null:
return $default(_that.turnId,_that.orderIndex,_that.targetText,_that.bestScore,_that.bestClassification);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DialogueCompletionTurnDto extends DialogueCompletionTurnDto {
  const _DialogueCompletionTurnDto({required this.turnId, required this.orderIndex, required this.targetText, this.bestScore, this.bestClassification}): super._();
  factory _DialogueCompletionTurnDto.fromJson(Map<String, dynamic> json) => _$DialogueCompletionTurnDtoFromJson(json);

@override final  String turnId;
@override final  int orderIndex;
@override final  String targetText;
@override final  int? bestScore;
@override final  String? bestClassification;

/// Create a copy of DialogueCompletionTurnDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DialogueCompletionTurnDtoCopyWith<_DialogueCompletionTurnDto> get copyWith => __$DialogueCompletionTurnDtoCopyWithImpl<_DialogueCompletionTurnDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DialogueCompletionTurnDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DialogueCompletionTurnDto&&(identical(other.turnId, turnId) || other.turnId == turnId)&&(identical(other.orderIndex, orderIndex) || other.orderIndex == orderIndex)&&(identical(other.targetText, targetText) || other.targetText == targetText)&&(identical(other.bestScore, bestScore) || other.bestScore == bestScore)&&(identical(other.bestClassification, bestClassification) || other.bestClassification == bestClassification));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,turnId,orderIndex,targetText,bestScore,bestClassification);

@override
String toString() {
  return 'DialogueCompletionTurnDto(turnId: $turnId, orderIndex: $orderIndex, targetText: $targetText, bestScore: $bestScore, bestClassification: $bestClassification)';
}


}

/// @nodoc
abstract mixin class _$DialogueCompletionTurnDtoCopyWith<$Res> implements $DialogueCompletionTurnDtoCopyWith<$Res> {
  factory _$DialogueCompletionTurnDtoCopyWith(_DialogueCompletionTurnDto value, $Res Function(_DialogueCompletionTurnDto) _then) = __$DialogueCompletionTurnDtoCopyWithImpl;
@override @useResult
$Res call({
 String turnId, int orderIndex, String targetText, int? bestScore, String? bestClassification
});




}
/// @nodoc
class __$DialogueCompletionTurnDtoCopyWithImpl<$Res>
    implements _$DialogueCompletionTurnDtoCopyWith<$Res> {
  __$DialogueCompletionTurnDtoCopyWithImpl(this._self, this._then);

  final _DialogueCompletionTurnDto _self;
  final $Res Function(_DialogueCompletionTurnDto) _then;

/// Create a copy of DialogueCompletionTurnDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? turnId = null,Object? orderIndex = null,Object? targetText = null,Object? bestScore = freezed,Object? bestClassification = freezed,}) {
  return _then(_DialogueCompletionTurnDto(
turnId: null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,targetText: null == targetText ? _self.targetText : targetText // ignore: cast_nullable_to_non_nullable
as String,bestScore: freezed == bestScore ? _self.bestScore : bestScore // ignore: cast_nullable_to_non_nullable
as int?,bestClassification: freezed == bestClassification ? _self.bestClassification : bestClassification // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DialogueTurnDto {

 String get id; int get orderIndex; String get turnRole; String get speakerKey; String get speakerDisplayName; String get targetText; int get attemptCount; bool get isAssessable; bool get isCompleted; int get totalTurnCount; String? get translation; String? get optionalHint; int? get bestScore; String? get bestClassification; String? get bestAttemptId; String? get lastAttemptId; String? get lastPracticedAt;
/// Create a copy of DialogueTurnDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DialogueTurnDtoCopyWith<DialogueTurnDto> get copyWith => _$DialogueTurnDtoCopyWithImpl<DialogueTurnDto>(this as DialogueTurnDto, _$identity);

  /// Serializes this DialogueTurnDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueTurnDto&&(identical(other.id, id) || other.id == id)&&(identical(other.orderIndex, orderIndex) || other.orderIndex == orderIndex)&&(identical(other.turnRole, turnRole) || other.turnRole == turnRole)&&(identical(other.speakerKey, speakerKey) || other.speakerKey == speakerKey)&&(identical(other.speakerDisplayName, speakerDisplayName) || other.speakerDisplayName == speakerDisplayName)&&(identical(other.targetText, targetText) || other.targetText == targetText)&&(identical(other.attemptCount, attemptCount) || other.attemptCount == attemptCount)&&(identical(other.isAssessable, isAssessable) || other.isAssessable == isAssessable)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.totalTurnCount, totalTurnCount) || other.totalTurnCount == totalTurnCount)&&(identical(other.translation, translation) || other.translation == translation)&&(identical(other.optionalHint, optionalHint) || other.optionalHint == optionalHint)&&(identical(other.bestScore, bestScore) || other.bestScore == bestScore)&&(identical(other.bestClassification, bestClassification) || other.bestClassification == bestClassification)&&(identical(other.bestAttemptId, bestAttemptId) || other.bestAttemptId == bestAttemptId)&&(identical(other.lastAttemptId, lastAttemptId) || other.lastAttemptId == lastAttemptId)&&(identical(other.lastPracticedAt, lastPracticedAt) || other.lastPracticedAt == lastPracticedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderIndex,turnRole,speakerKey,speakerDisplayName,targetText,attemptCount,isAssessable,isCompleted,totalTurnCount,translation,optionalHint,bestScore,bestClassification,bestAttemptId,lastAttemptId,lastPracticedAt);

@override
String toString() {
  return 'DialogueTurnDto(id: $id, orderIndex: $orderIndex, turnRole: $turnRole, speakerKey: $speakerKey, speakerDisplayName: $speakerDisplayName, targetText: $targetText, attemptCount: $attemptCount, isAssessable: $isAssessable, isCompleted: $isCompleted, totalTurnCount: $totalTurnCount, translation: $translation, optionalHint: $optionalHint, bestScore: $bestScore, bestClassification: $bestClassification, bestAttemptId: $bestAttemptId, lastAttemptId: $lastAttemptId, lastPracticedAt: $lastPracticedAt)';
}


}

/// @nodoc
abstract mixin class $DialogueTurnDtoCopyWith<$Res>  {
  factory $DialogueTurnDtoCopyWith(DialogueTurnDto value, $Res Function(DialogueTurnDto) _then) = _$DialogueTurnDtoCopyWithImpl;
@useResult
$Res call({
 String id, int orderIndex, String turnRole, String speakerKey, String speakerDisplayName, String targetText, int attemptCount, bool isAssessable, bool isCompleted, int totalTurnCount, String? translation, String? optionalHint, int? bestScore, String? bestClassification, String? bestAttemptId, String? lastAttemptId, String? lastPracticedAt
});




}
/// @nodoc
class _$DialogueTurnDtoCopyWithImpl<$Res>
    implements $DialogueTurnDtoCopyWith<$Res> {
  _$DialogueTurnDtoCopyWithImpl(this._self, this._then);

  final DialogueTurnDto _self;
  final $Res Function(DialogueTurnDto) _then;

/// Create a copy of DialogueTurnDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderIndex = null,Object? turnRole = null,Object? speakerKey = null,Object? speakerDisplayName = null,Object? targetText = null,Object? attemptCount = null,Object? isAssessable = null,Object? isCompleted = null,Object? totalTurnCount = null,Object? translation = freezed,Object? optionalHint = freezed,Object? bestScore = freezed,Object? bestClassification = freezed,Object? bestAttemptId = freezed,Object? lastAttemptId = freezed,Object? lastPracticedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,turnRole: null == turnRole ? _self.turnRole : turnRole // ignore: cast_nullable_to_non_nullable
as String,speakerKey: null == speakerKey ? _self.speakerKey : speakerKey // ignore: cast_nullable_to_non_nullable
as String,speakerDisplayName: null == speakerDisplayName ? _self.speakerDisplayName : speakerDisplayName // ignore: cast_nullable_to_non_nullable
as String,targetText: null == targetText ? _self.targetText : targetText // ignore: cast_nullable_to_non_nullable
as String,attemptCount: null == attemptCount ? _self.attemptCount : attemptCount // ignore: cast_nullable_to_non_nullable
as int,isAssessable: null == isAssessable ? _self.isAssessable : isAssessable // ignore: cast_nullable_to_non_nullable
as bool,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,totalTurnCount: null == totalTurnCount ? _self.totalTurnCount : totalTurnCount // ignore: cast_nullable_to_non_nullable
as int,translation: freezed == translation ? _self.translation : translation // ignore: cast_nullable_to_non_nullable
as String?,optionalHint: freezed == optionalHint ? _self.optionalHint : optionalHint // ignore: cast_nullable_to_non_nullable
as String?,bestScore: freezed == bestScore ? _self.bestScore : bestScore // ignore: cast_nullable_to_non_nullable
as int?,bestClassification: freezed == bestClassification ? _self.bestClassification : bestClassification // ignore: cast_nullable_to_non_nullable
as String?,bestAttemptId: freezed == bestAttemptId ? _self.bestAttemptId : bestAttemptId // ignore: cast_nullable_to_non_nullable
as String?,lastAttemptId: freezed == lastAttemptId ? _self.lastAttemptId : lastAttemptId // ignore: cast_nullable_to_non_nullable
as String?,lastPracticedAt: freezed == lastPracticedAt ? _self.lastPracticedAt : lastPracticedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DialogueTurnDto].
extension DialogueTurnDtoPatterns on DialogueTurnDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DialogueTurnDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DialogueTurnDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DialogueTurnDto value)  $default,){
final _that = this;
switch (_that) {
case _DialogueTurnDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DialogueTurnDto value)?  $default,){
final _that = this;
switch (_that) {
case _DialogueTurnDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int orderIndex,  String turnRole,  String speakerKey,  String speakerDisplayName,  String targetText,  int attemptCount,  bool isAssessable,  bool isCompleted,  int totalTurnCount,  String? translation,  String? optionalHint,  int? bestScore,  String? bestClassification,  String? bestAttemptId,  String? lastAttemptId,  String? lastPracticedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DialogueTurnDto() when $default != null:
return $default(_that.id,_that.orderIndex,_that.turnRole,_that.speakerKey,_that.speakerDisplayName,_that.targetText,_that.attemptCount,_that.isAssessable,_that.isCompleted,_that.totalTurnCount,_that.translation,_that.optionalHint,_that.bestScore,_that.bestClassification,_that.bestAttemptId,_that.lastAttemptId,_that.lastPracticedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int orderIndex,  String turnRole,  String speakerKey,  String speakerDisplayName,  String targetText,  int attemptCount,  bool isAssessable,  bool isCompleted,  int totalTurnCount,  String? translation,  String? optionalHint,  int? bestScore,  String? bestClassification,  String? bestAttemptId,  String? lastAttemptId,  String? lastPracticedAt)  $default,) {final _that = this;
switch (_that) {
case _DialogueTurnDto():
return $default(_that.id,_that.orderIndex,_that.turnRole,_that.speakerKey,_that.speakerDisplayName,_that.targetText,_that.attemptCount,_that.isAssessable,_that.isCompleted,_that.totalTurnCount,_that.translation,_that.optionalHint,_that.bestScore,_that.bestClassification,_that.bestAttemptId,_that.lastAttemptId,_that.lastPracticedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int orderIndex,  String turnRole,  String speakerKey,  String speakerDisplayName,  String targetText,  int attemptCount,  bool isAssessable,  bool isCompleted,  int totalTurnCount,  String? translation,  String? optionalHint,  int? bestScore,  String? bestClassification,  String? bestAttemptId,  String? lastAttemptId,  String? lastPracticedAt)?  $default,) {final _that = this;
switch (_that) {
case _DialogueTurnDto() when $default != null:
return $default(_that.id,_that.orderIndex,_that.turnRole,_that.speakerKey,_that.speakerDisplayName,_that.targetText,_that.attemptCount,_that.isAssessable,_that.isCompleted,_that.totalTurnCount,_that.translation,_that.optionalHint,_that.bestScore,_that.bestClassification,_that.bestAttemptId,_that.lastAttemptId,_that.lastPracticedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DialogueTurnDto extends DialogueTurnDto {
  const _DialogueTurnDto({required this.id, required this.orderIndex, this.turnRole = 'LEARNER', required this.speakerKey, required this.speakerDisplayName, required this.targetText, required this.attemptCount, this.isAssessable = true, required this.isCompleted, required this.totalTurnCount, this.translation, this.optionalHint, this.bestScore, this.bestClassification, this.bestAttemptId, this.lastAttemptId, this.lastPracticedAt}): super._();
  factory _DialogueTurnDto.fromJson(Map<String, dynamic> json) => _$DialogueTurnDtoFromJson(json);

@override final  String id;
@override final  int orderIndex;
@override@JsonKey() final  String turnRole;
@override final  String speakerKey;
@override final  String speakerDisplayName;
@override final  String targetText;
@override final  int attemptCount;
@override@JsonKey() final  bool isAssessable;
@override final  bool isCompleted;
@override final  int totalTurnCount;
@override final  String? translation;
@override final  String? optionalHint;
@override final  int? bestScore;
@override final  String? bestClassification;
@override final  String? bestAttemptId;
@override final  String? lastAttemptId;
@override final  String? lastPracticedAt;

/// Create a copy of DialogueTurnDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DialogueTurnDtoCopyWith<_DialogueTurnDto> get copyWith => __$DialogueTurnDtoCopyWithImpl<_DialogueTurnDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DialogueTurnDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DialogueTurnDto&&(identical(other.id, id) || other.id == id)&&(identical(other.orderIndex, orderIndex) || other.orderIndex == orderIndex)&&(identical(other.turnRole, turnRole) || other.turnRole == turnRole)&&(identical(other.speakerKey, speakerKey) || other.speakerKey == speakerKey)&&(identical(other.speakerDisplayName, speakerDisplayName) || other.speakerDisplayName == speakerDisplayName)&&(identical(other.targetText, targetText) || other.targetText == targetText)&&(identical(other.attemptCount, attemptCount) || other.attemptCount == attemptCount)&&(identical(other.isAssessable, isAssessable) || other.isAssessable == isAssessable)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.totalTurnCount, totalTurnCount) || other.totalTurnCount == totalTurnCount)&&(identical(other.translation, translation) || other.translation == translation)&&(identical(other.optionalHint, optionalHint) || other.optionalHint == optionalHint)&&(identical(other.bestScore, bestScore) || other.bestScore == bestScore)&&(identical(other.bestClassification, bestClassification) || other.bestClassification == bestClassification)&&(identical(other.bestAttemptId, bestAttemptId) || other.bestAttemptId == bestAttemptId)&&(identical(other.lastAttemptId, lastAttemptId) || other.lastAttemptId == lastAttemptId)&&(identical(other.lastPracticedAt, lastPracticedAt) || other.lastPracticedAt == lastPracticedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderIndex,turnRole,speakerKey,speakerDisplayName,targetText,attemptCount,isAssessable,isCompleted,totalTurnCount,translation,optionalHint,bestScore,bestClassification,bestAttemptId,lastAttemptId,lastPracticedAt);

@override
String toString() {
  return 'DialogueTurnDto(id: $id, orderIndex: $orderIndex, turnRole: $turnRole, speakerKey: $speakerKey, speakerDisplayName: $speakerDisplayName, targetText: $targetText, attemptCount: $attemptCount, isAssessable: $isAssessable, isCompleted: $isCompleted, totalTurnCount: $totalTurnCount, translation: $translation, optionalHint: $optionalHint, bestScore: $bestScore, bestClassification: $bestClassification, bestAttemptId: $bestAttemptId, lastAttemptId: $lastAttemptId, lastPracticedAt: $lastPracticedAt)';
}


}

/// @nodoc
abstract mixin class _$DialogueTurnDtoCopyWith<$Res> implements $DialogueTurnDtoCopyWith<$Res> {
  factory _$DialogueTurnDtoCopyWith(_DialogueTurnDto value, $Res Function(_DialogueTurnDto) _then) = __$DialogueTurnDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, int orderIndex, String turnRole, String speakerKey, String speakerDisplayName, String targetText, int attemptCount, bool isAssessable, bool isCompleted, int totalTurnCount, String? translation, String? optionalHint, int? bestScore, String? bestClassification, String? bestAttemptId, String? lastAttemptId, String? lastPracticedAt
});




}
/// @nodoc
class __$DialogueTurnDtoCopyWithImpl<$Res>
    implements _$DialogueTurnDtoCopyWith<$Res> {
  __$DialogueTurnDtoCopyWithImpl(this._self, this._then);

  final _DialogueTurnDto _self;
  final $Res Function(_DialogueTurnDto) _then;

/// Create a copy of DialogueTurnDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderIndex = null,Object? turnRole = null,Object? speakerKey = null,Object? speakerDisplayName = null,Object? targetText = null,Object? attemptCount = null,Object? isAssessable = null,Object? isCompleted = null,Object? totalTurnCount = null,Object? translation = freezed,Object? optionalHint = freezed,Object? bestScore = freezed,Object? bestClassification = freezed,Object? bestAttemptId = freezed,Object? lastAttemptId = freezed,Object? lastPracticedAt = freezed,}) {
  return _then(_DialogueTurnDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,turnRole: null == turnRole ? _self.turnRole : turnRole // ignore: cast_nullable_to_non_nullable
as String,speakerKey: null == speakerKey ? _self.speakerKey : speakerKey // ignore: cast_nullable_to_non_nullable
as String,speakerDisplayName: null == speakerDisplayName ? _self.speakerDisplayName : speakerDisplayName // ignore: cast_nullable_to_non_nullable
as String,targetText: null == targetText ? _self.targetText : targetText // ignore: cast_nullable_to_non_nullable
as String,attemptCount: null == attemptCount ? _self.attemptCount : attemptCount // ignore: cast_nullable_to_non_nullable
as int,isAssessable: null == isAssessable ? _self.isAssessable : isAssessable // ignore: cast_nullable_to_non_nullable
as bool,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,totalTurnCount: null == totalTurnCount ? _self.totalTurnCount : totalTurnCount // ignore: cast_nullable_to_non_nullable
as int,translation: freezed == translation ? _self.translation : translation // ignore: cast_nullable_to_non_nullable
as String?,optionalHint: freezed == optionalHint ? _self.optionalHint : optionalHint // ignore: cast_nullable_to_non_nullable
as String?,bestScore: freezed == bestScore ? _self.bestScore : bestScore // ignore: cast_nullable_to_non_nullable
as int?,bestClassification: freezed == bestClassification ? _self.bestClassification : bestClassification // ignore: cast_nullable_to_non_nullable
as String?,bestAttemptId: freezed == bestAttemptId ? _self.bestAttemptId : bestAttemptId // ignore: cast_nullable_to_non_nullable
as String?,lastAttemptId: freezed == lastAttemptId ? _self.lastAttemptId : lastAttemptId // ignore: cast_nullable_to_non_nullable
as String?,lastPracticedAt: freezed == lastPracticedAt ? _self.lastPracticedAt : lastPracticedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
