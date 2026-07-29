// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pronunciation_practice_context_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PracticeContextDto {

 String get mode; String? get dialogueId; String? get dialogueTitle; String? get turnId; int? get turnOrder; String? get turnRole; String? get speakerKey; String? get speakerDisplayName; int? get completedTurnCount; int? get totalTurnCount; double? get progressPercent; bool? get isDialogueCompleted; String? get nextTurnId; String? get nextConversationTurnId; String? get nextLearnerTurnId;
/// Create a copy of PracticeContextDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PracticeContextDtoCopyWith<PracticeContextDto> get copyWith => _$PracticeContextDtoCopyWithImpl<PracticeContextDto>(this as PracticeContextDto, _$identity);

  /// Serializes this PracticeContextDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PracticeContextDto&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.dialogueId, dialogueId) || other.dialogueId == dialogueId)&&(identical(other.dialogueTitle, dialogueTitle) || other.dialogueTitle == dialogueTitle)&&(identical(other.turnId, turnId) || other.turnId == turnId)&&(identical(other.turnOrder, turnOrder) || other.turnOrder == turnOrder)&&(identical(other.turnRole, turnRole) || other.turnRole == turnRole)&&(identical(other.speakerKey, speakerKey) || other.speakerKey == speakerKey)&&(identical(other.speakerDisplayName, speakerDisplayName) || other.speakerDisplayName == speakerDisplayName)&&(identical(other.completedTurnCount, completedTurnCount) || other.completedTurnCount == completedTurnCount)&&(identical(other.totalTurnCount, totalTurnCount) || other.totalTurnCount == totalTurnCount)&&(identical(other.progressPercent, progressPercent) || other.progressPercent == progressPercent)&&(identical(other.isDialogueCompleted, isDialogueCompleted) || other.isDialogueCompleted == isDialogueCompleted)&&(identical(other.nextTurnId, nextTurnId) || other.nextTurnId == nextTurnId)&&(identical(other.nextConversationTurnId, nextConversationTurnId) || other.nextConversationTurnId == nextConversationTurnId)&&(identical(other.nextLearnerTurnId, nextLearnerTurnId) || other.nextLearnerTurnId == nextLearnerTurnId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,dialogueId,dialogueTitle,turnId,turnOrder,turnRole,speakerKey,speakerDisplayName,completedTurnCount,totalTurnCount,progressPercent,isDialogueCompleted,nextTurnId,nextConversationTurnId,nextLearnerTurnId);

@override
String toString() {
  return 'PracticeContextDto(mode: $mode, dialogueId: $dialogueId, dialogueTitle: $dialogueTitle, turnId: $turnId, turnOrder: $turnOrder, turnRole: $turnRole, speakerKey: $speakerKey, speakerDisplayName: $speakerDisplayName, completedTurnCount: $completedTurnCount, totalTurnCount: $totalTurnCount, progressPercent: $progressPercent, isDialogueCompleted: $isDialogueCompleted, nextTurnId: $nextTurnId, nextConversationTurnId: $nextConversationTurnId, nextLearnerTurnId: $nextLearnerTurnId)';
}


}

/// @nodoc
abstract mixin class $PracticeContextDtoCopyWith<$Res>  {
  factory $PracticeContextDtoCopyWith(PracticeContextDto value, $Res Function(PracticeContextDto) _then) = _$PracticeContextDtoCopyWithImpl;
@useResult
$Res call({
 String mode, String? dialogueId, String? dialogueTitle, String? turnId, int? turnOrder, String? turnRole, String? speakerKey, String? speakerDisplayName, int? completedTurnCount, int? totalTurnCount, double? progressPercent, bool? isDialogueCompleted, String? nextTurnId, String? nextConversationTurnId, String? nextLearnerTurnId
});




}
/// @nodoc
class _$PracticeContextDtoCopyWithImpl<$Res>
    implements $PracticeContextDtoCopyWith<$Res> {
  _$PracticeContextDtoCopyWithImpl(this._self, this._then);

  final PracticeContextDto _self;
  final $Res Function(PracticeContextDto) _then;

/// Create a copy of PracticeContextDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? dialogueId = freezed,Object? dialogueTitle = freezed,Object? turnId = freezed,Object? turnOrder = freezed,Object? turnRole = freezed,Object? speakerKey = freezed,Object? speakerDisplayName = freezed,Object? completedTurnCount = freezed,Object? totalTurnCount = freezed,Object? progressPercent = freezed,Object? isDialogueCompleted = freezed,Object? nextTurnId = freezed,Object? nextConversationTurnId = freezed,Object? nextLearnerTurnId = freezed,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,dialogueId: freezed == dialogueId ? _self.dialogueId : dialogueId // ignore: cast_nullable_to_non_nullable
as String?,dialogueTitle: freezed == dialogueTitle ? _self.dialogueTitle : dialogueTitle // ignore: cast_nullable_to_non_nullable
as String?,turnId: freezed == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String?,turnOrder: freezed == turnOrder ? _self.turnOrder : turnOrder // ignore: cast_nullable_to_non_nullable
as int?,turnRole: freezed == turnRole ? _self.turnRole : turnRole // ignore: cast_nullable_to_non_nullable
as String?,speakerKey: freezed == speakerKey ? _self.speakerKey : speakerKey // ignore: cast_nullable_to_non_nullable
as String?,speakerDisplayName: freezed == speakerDisplayName ? _self.speakerDisplayName : speakerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,completedTurnCount: freezed == completedTurnCount ? _self.completedTurnCount : completedTurnCount // ignore: cast_nullable_to_non_nullable
as int?,totalTurnCount: freezed == totalTurnCount ? _self.totalTurnCount : totalTurnCount // ignore: cast_nullable_to_non_nullable
as int?,progressPercent: freezed == progressPercent ? _self.progressPercent : progressPercent // ignore: cast_nullable_to_non_nullable
as double?,isDialogueCompleted: freezed == isDialogueCompleted ? _self.isDialogueCompleted : isDialogueCompleted // ignore: cast_nullable_to_non_nullable
as bool?,nextTurnId: freezed == nextTurnId ? _self.nextTurnId : nextTurnId // ignore: cast_nullable_to_non_nullable
as String?,nextConversationTurnId: freezed == nextConversationTurnId ? _self.nextConversationTurnId : nextConversationTurnId // ignore: cast_nullable_to_non_nullable
as String?,nextLearnerTurnId: freezed == nextLearnerTurnId ? _self.nextLearnerTurnId : nextLearnerTurnId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PracticeContextDto].
extension PracticeContextDtoPatterns on PracticeContextDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PracticeContextDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PracticeContextDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PracticeContextDto value)  $default,){
final _that = this;
switch (_that) {
case _PracticeContextDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PracticeContextDto value)?  $default,){
final _that = this;
switch (_that) {
case _PracticeContextDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mode,  String? dialogueId,  String? dialogueTitle,  String? turnId,  int? turnOrder,  String? turnRole,  String? speakerKey,  String? speakerDisplayName,  int? completedTurnCount,  int? totalTurnCount,  double? progressPercent,  bool? isDialogueCompleted,  String? nextTurnId,  String? nextConversationTurnId,  String? nextLearnerTurnId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PracticeContextDto() when $default != null:
return $default(_that.mode,_that.dialogueId,_that.dialogueTitle,_that.turnId,_that.turnOrder,_that.turnRole,_that.speakerKey,_that.speakerDisplayName,_that.completedTurnCount,_that.totalTurnCount,_that.progressPercent,_that.isDialogueCompleted,_that.nextTurnId,_that.nextConversationTurnId,_that.nextLearnerTurnId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mode,  String? dialogueId,  String? dialogueTitle,  String? turnId,  int? turnOrder,  String? turnRole,  String? speakerKey,  String? speakerDisplayName,  int? completedTurnCount,  int? totalTurnCount,  double? progressPercent,  bool? isDialogueCompleted,  String? nextTurnId,  String? nextConversationTurnId,  String? nextLearnerTurnId)  $default,) {final _that = this;
switch (_that) {
case _PracticeContextDto():
return $default(_that.mode,_that.dialogueId,_that.dialogueTitle,_that.turnId,_that.turnOrder,_that.turnRole,_that.speakerKey,_that.speakerDisplayName,_that.completedTurnCount,_that.totalTurnCount,_that.progressPercent,_that.isDialogueCompleted,_that.nextTurnId,_that.nextConversationTurnId,_that.nextLearnerTurnId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mode,  String? dialogueId,  String? dialogueTitle,  String? turnId,  int? turnOrder,  String? turnRole,  String? speakerKey,  String? speakerDisplayName,  int? completedTurnCount,  int? totalTurnCount,  double? progressPercent,  bool? isDialogueCompleted,  String? nextTurnId,  String? nextConversationTurnId,  String? nextLearnerTurnId)?  $default,) {final _that = this;
switch (_that) {
case _PracticeContextDto() when $default != null:
return $default(_that.mode,_that.dialogueId,_that.dialogueTitle,_that.turnId,_that.turnOrder,_that.turnRole,_that.speakerKey,_that.speakerDisplayName,_that.completedTurnCount,_that.totalTurnCount,_that.progressPercent,_that.isDialogueCompleted,_that.nextTurnId,_that.nextConversationTurnId,_that.nextLearnerTurnId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PracticeContextDto extends PracticeContextDto {
  const _PracticeContextDto({required this.mode, this.dialogueId, this.dialogueTitle, this.turnId, this.turnOrder, this.turnRole, this.speakerKey, this.speakerDisplayName, this.completedTurnCount, this.totalTurnCount, this.progressPercent, this.isDialogueCompleted, this.nextTurnId, this.nextConversationTurnId, this.nextLearnerTurnId}): super._();
  factory _PracticeContextDto.fromJson(Map<String, dynamic> json) => _$PracticeContextDtoFromJson(json);

@override final  String mode;
@override final  String? dialogueId;
@override final  String? dialogueTitle;
@override final  String? turnId;
@override final  int? turnOrder;
@override final  String? turnRole;
@override final  String? speakerKey;
@override final  String? speakerDisplayName;
@override final  int? completedTurnCount;
@override final  int? totalTurnCount;
@override final  double? progressPercent;
@override final  bool? isDialogueCompleted;
@override final  String? nextTurnId;
@override final  String? nextConversationTurnId;
@override final  String? nextLearnerTurnId;

/// Create a copy of PracticeContextDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PracticeContextDtoCopyWith<_PracticeContextDto> get copyWith => __$PracticeContextDtoCopyWithImpl<_PracticeContextDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PracticeContextDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PracticeContextDto&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.dialogueId, dialogueId) || other.dialogueId == dialogueId)&&(identical(other.dialogueTitle, dialogueTitle) || other.dialogueTitle == dialogueTitle)&&(identical(other.turnId, turnId) || other.turnId == turnId)&&(identical(other.turnOrder, turnOrder) || other.turnOrder == turnOrder)&&(identical(other.turnRole, turnRole) || other.turnRole == turnRole)&&(identical(other.speakerKey, speakerKey) || other.speakerKey == speakerKey)&&(identical(other.speakerDisplayName, speakerDisplayName) || other.speakerDisplayName == speakerDisplayName)&&(identical(other.completedTurnCount, completedTurnCount) || other.completedTurnCount == completedTurnCount)&&(identical(other.totalTurnCount, totalTurnCount) || other.totalTurnCount == totalTurnCount)&&(identical(other.progressPercent, progressPercent) || other.progressPercent == progressPercent)&&(identical(other.isDialogueCompleted, isDialogueCompleted) || other.isDialogueCompleted == isDialogueCompleted)&&(identical(other.nextTurnId, nextTurnId) || other.nextTurnId == nextTurnId)&&(identical(other.nextConversationTurnId, nextConversationTurnId) || other.nextConversationTurnId == nextConversationTurnId)&&(identical(other.nextLearnerTurnId, nextLearnerTurnId) || other.nextLearnerTurnId == nextLearnerTurnId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,dialogueId,dialogueTitle,turnId,turnOrder,turnRole,speakerKey,speakerDisplayName,completedTurnCount,totalTurnCount,progressPercent,isDialogueCompleted,nextTurnId,nextConversationTurnId,nextLearnerTurnId);

@override
String toString() {
  return 'PracticeContextDto(mode: $mode, dialogueId: $dialogueId, dialogueTitle: $dialogueTitle, turnId: $turnId, turnOrder: $turnOrder, turnRole: $turnRole, speakerKey: $speakerKey, speakerDisplayName: $speakerDisplayName, completedTurnCount: $completedTurnCount, totalTurnCount: $totalTurnCount, progressPercent: $progressPercent, isDialogueCompleted: $isDialogueCompleted, nextTurnId: $nextTurnId, nextConversationTurnId: $nextConversationTurnId, nextLearnerTurnId: $nextLearnerTurnId)';
}


}

/// @nodoc
abstract mixin class _$PracticeContextDtoCopyWith<$Res> implements $PracticeContextDtoCopyWith<$Res> {
  factory _$PracticeContextDtoCopyWith(_PracticeContextDto value, $Res Function(_PracticeContextDto) _then) = __$PracticeContextDtoCopyWithImpl;
@override @useResult
$Res call({
 String mode, String? dialogueId, String? dialogueTitle, String? turnId, int? turnOrder, String? turnRole, String? speakerKey, String? speakerDisplayName, int? completedTurnCount, int? totalTurnCount, double? progressPercent, bool? isDialogueCompleted, String? nextTurnId, String? nextConversationTurnId, String? nextLearnerTurnId
});




}
/// @nodoc
class __$PracticeContextDtoCopyWithImpl<$Res>
    implements _$PracticeContextDtoCopyWith<$Res> {
  __$PracticeContextDtoCopyWithImpl(this._self, this._then);

  final _PracticeContextDto _self;
  final $Res Function(_PracticeContextDto) _then;

/// Create a copy of PracticeContextDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? dialogueId = freezed,Object? dialogueTitle = freezed,Object? turnId = freezed,Object? turnOrder = freezed,Object? turnRole = freezed,Object? speakerKey = freezed,Object? speakerDisplayName = freezed,Object? completedTurnCount = freezed,Object? totalTurnCount = freezed,Object? progressPercent = freezed,Object? isDialogueCompleted = freezed,Object? nextTurnId = freezed,Object? nextConversationTurnId = freezed,Object? nextLearnerTurnId = freezed,}) {
  return _then(_PracticeContextDto(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,dialogueId: freezed == dialogueId ? _self.dialogueId : dialogueId // ignore: cast_nullable_to_non_nullable
as String?,dialogueTitle: freezed == dialogueTitle ? _self.dialogueTitle : dialogueTitle // ignore: cast_nullable_to_non_nullable
as String?,turnId: freezed == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String?,turnOrder: freezed == turnOrder ? _self.turnOrder : turnOrder // ignore: cast_nullable_to_non_nullable
as int?,turnRole: freezed == turnRole ? _self.turnRole : turnRole // ignore: cast_nullable_to_non_nullable
as String?,speakerKey: freezed == speakerKey ? _self.speakerKey : speakerKey // ignore: cast_nullable_to_non_nullable
as String?,speakerDisplayName: freezed == speakerDisplayName ? _self.speakerDisplayName : speakerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,completedTurnCount: freezed == completedTurnCount ? _self.completedTurnCount : completedTurnCount // ignore: cast_nullable_to_non_nullable
as int?,totalTurnCount: freezed == totalTurnCount ? _self.totalTurnCount : totalTurnCount // ignore: cast_nullable_to_non_nullable
as int?,progressPercent: freezed == progressPercent ? _self.progressPercent : progressPercent // ignore: cast_nullable_to_non_nullable
as double?,isDialogueCompleted: freezed == isDialogueCompleted ? _self.isDialogueCompleted : isDialogueCompleted // ignore: cast_nullable_to_non_nullable
as bool?,nextTurnId: freezed == nextTurnId ? _self.nextTurnId : nextTurnId // ignore: cast_nullable_to_non_nullable
as String?,nextConversationTurnId: freezed == nextConversationTurnId ? _self.nextConversationTurnId : nextConversationTurnId // ignore: cast_nullable_to_non_nullable
as String?,nextLearnerTurnId: freezed == nextLearnerTurnId ? _self.nextLearnerTurnId : nextLearnerTurnId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DialogueContextDto {

 String get id; String get title;
/// Create a copy of DialogueContextDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DialogueContextDtoCopyWith<DialogueContextDto> get copyWith => _$DialogueContextDtoCopyWithImpl<DialogueContextDto>(this as DialogueContextDto, _$identity);

  /// Serializes this DialogueContextDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueContextDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title);

@override
String toString() {
  return 'DialogueContextDto(id: $id, title: $title)';
}


}

/// @nodoc
abstract mixin class $DialogueContextDtoCopyWith<$Res>  {
  factory $DialogueContextDtoCopyWith(DialogueContextDto value, $Res Function(DialogueContextDto) _then) = _$DialogueContextDtoCopyWithImpl;
@useResult
$Res call({
 String id, String title
});




}
/// @nodoc
class _$DialogueContextDtoCopyWithImpl<$Res>
    implements $DialogueContextDtoCopyWith<$Res> {
  _$DialogueContextDtoCopyWithImpl(this._self, this._then);

  final DialogueContextDto _self;
  final $Res Function(DialogueContextDto) _then;

/// Create a copy of DialogueContextDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DialogueContextDto].
extension DialogueContextDtoPatterns on DialogueContextDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DialogueContextDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DialogueContextDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DialogueContextDto value)  $default,){
final _that = this;
switch (_that) {
case _DialogueContextDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DialogueContextDto value)?  $default,){
final _that = this;
switch (_that) {
case _DialogueContextDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DialogueContextDto() when $default != null:
return $default(_that.id,_that.title);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title)  $default,) {final _that = this;
switch (_that) {
case _DialogueContextDto():
return $default(_that.id,_that.title);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title)?  $default,) {final _that = this;
switch (_that) {
case _DialogueContextDto() when $default != null:
return $default(_that.id,_that.title);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DialogueContextDto extends DialogueContextDto {
  const _DialogueContextDto({required this.id, required this.title}): super._();
  factory _DialogueContextDto.fromJson(Map<String, dynamic> json) => _$DialogueContextDtoFromJson(json);

@override final  String id;
@override final  String title;

/// Create a copy of DialogueContextDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DialogueContextDtoCopyWith<_DialogueContextDto> get copyWith => __$DialogueContextDtoCopyWithImpl<_DialogueContextDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DialogueContextDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DialogueContextDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title);

@override
String toString() {
  return 'DialogueContextDto(id: $id, title: $title)';
}


}

/// @nodoc
abstract mixin class _$DialogueContextDtoCopyWith<$Res> implements $DialogueContextDtoCopyWith<$Res> {
  factory _$DialogueContextDtoCopyWith(_DialogueContextDto value, $Res Function(_DialogueContextDto) _then) = __$DialogueContextDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String title
});




}
/// @nodoc
class __$DialogueContextDtoCopyWithImpl<$Res>
    implements _$DialogueContextDtoCopyWith<$Res> {
  __$DialogueContextDtoCopyWithImpl(this._self, this._then);

  final _DialogueContextDto _self;
  final $Res Function(_DialogueContextDto) _then;

/// Create a copy of DialogueContextDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,}) {
  return _then(_DialogueContextDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DialogueTurnContextDto {

 String get id; int get orderIndex; String get speakerDisplayName;
/// Create a copy of DialogueTurnContextDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DialogueTurnContextDtoCopyWith<DialogueTurnContextDto> get copyWith => _$DialogueTurnContextDtoCopyWithImpl<DialogueTurnContextDto>(this as DialogueTurnContextDto, _$identity);

  /// Serializes this DialogueTurnContextDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DialogueTurnContextDto&&(identical(other.id, id) || other.id == id)&&(identical(other.orderIndex, orderIndex) || other.orderIndex == orderIndex)&&(identical(other.speakerDisplayName, speakerDisplayName) || other.speakerDisplayName == speakerDisplayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderIndex,speakerDisplayName);

@override
String toString() {
  return 'DialogueTurnContextDto(id: $id, orderIndex: $orderIndex, speakerDisplayName: $speakerDisplayName)';
}


}

/// @nodoc
abstract mixin class $DialogueTurnContextDtoCopyWith<$Res>  {
  factory $DialogueTurnContextDtoCopyWith(DialogueTurnContextDto value, $Res Function(DialogueTurnContextDto) _then) = _$DialogueTurnContextDtoCopyWithImpl;
@useResult
$Res call({
 String id, int orderIndex, String speakerDisplayName
});




}
/// @nodoc
class _$DialogueTurnContextDtoCopyWithImpl<$Res>
    implements $DialogueTurnContextDtoCopyWith<$Res> {
  _$DialogueTurnContextDtoCopyWithImpl(this._self, this._then);

  final DialogueTurnContextDto _self;
  final $Res Function(DialogueTurnContextDto) _then;

/// Create a copy of DialogueTurnContextDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderIndex = null,Object? speakerDisplayName = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,speakerDisplayName: null == speakerDisplayName ? _self.speakerDisplayName : speakerDisplayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DialogueTurnContextDto].
extension DialogueTurnContextDtoPatterns on DialogueTurnContextDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DialogueTurnContextDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DialogueTurnContextDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DialogueTurnContextDto value)  $default,){
final _that = this;
switch (_that) {
case _DialogueTurnContextDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DialogueTurnContextDto value)?  $default,){
final _that = this;
switch (_that) {
case _DialogueTurnContextDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int orderIndex,  String speakerDisplayName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DialogueTurnContextDto() when $default != null:
return $default(_that.id,_that.orderIndex,_that.speakerDisplayName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int orderIndex,  String speakerDisplayName)  $default,) {final _that = this;
switch (_that) {
case _DialogueTurnContextDto():
return $default(_that.id,_that.orderIndex,_that.speakerDisplayName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int orderIndex,  String speakerDisplayName)?  $default,) {final _that = this;
switch (_that) {
case _DialogueTurnContextDto() when $default != null:
return $default(_that.id,_that.orderIndex,_that.speakerDisplayName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DialogueTurnContextDto extends DialogueTurnContextDto {
  const _DialogueTurnContextDto({required this.id, required this.orderIndex, required this.speakerDisplayName}): super._();
  factory _DialogueTurnContextDto.fromJson(Map<String, dynamic> json) => _$DialogueTurnContextDtoFromJson(json);

@override final  String id;
@override final  int orderIndex;
@override final  String speakerDisplayName;

/// Create a copy of DialogueTurnContextDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DialogueTurnContextDtoCopyWith<_DialogueTurnContextDto> get copyWith => __$DialogueTurnContextDtoCopyWithImpl<_DialogueTurnContextDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DialogueTurnContextDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DialogueTurnContextDto&&(identical(other.id, id) || other.id == id)&&(identical(other.orderIndex, orderIndex) || other.orderIndex == orderIndex)&&(identical(other.speakerDisplayName, speakerDisplayName) || other.speakerDisplayName == speakerDisplayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderIndex,speakerDisplayName);

@override
String toString() {
  return 'DialogueTurnContextDto(id: $id, orderIndex: $orderIndex, speakerDisplayName: $speakerDisplayName)';
}


}

/// @nodoc
abstract mixin class _$DialogueTurnContextDtoCopyWith<$Res> implements $DialogueTurnContextDtoCopyWith<$Res> {
  factory _$DialogueTurnContextDtoCopyWith(_DialogueTurnContextDto value, $Res Function(_DialogueTurnContextDto) _then) = __$DialogueTurnContextDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, int orderIndex, String speakerDisplayName
});




}
/// @nodoc
class __$DialogueTurnContextDtoCopyWithImpl<$Res>
    implements _$DialogueTurnContextDtoCopyWith<$Res> {
  __$DialogueTurnContextDtoCopyWithImpl(this._self, this._then);

  final _DialogueTurnContextDto _self;
  final $Res Function(_DialogueTurnContextDto) _then;

/// Create a copy of DialogueTurnContextDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderIndex = null,Object? speakerDisplayName = null,}) {
  return _then(_DialogueTurnContextDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,speakerDisplayName: null == speakerDisplayName ? _self.speakerDisplayName : speakerDisplayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
