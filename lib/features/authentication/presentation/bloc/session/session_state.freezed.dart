// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SessionState()';
}


}

/// @nodoc
class $SessionStateCopyWith<$Res>  {
$SessionStateCopyWith(SessionState _, $Res Function(SessionState) __);
}


/// Adds pattern-matching-related methods to [SessionState].
extension SessionStatePatterns on SessionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SessionInitial value)?  initial,TResult Function( SessionRestoring value)?  restoring,TResult Function( SessionAppIntroRequired value)?  appIntroRequired,TResult Function( SessionOnboardingRequired value)?  onboardingRequired,TResult Function( SessionUnauthenticated value)?  unauthenticated,TResult Function( SessionAuthenticated value)?  authenticated,TResult Function( SessionExpired value)?  expired,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SessionInitial() when initial != null:
return initial(_that);case SessionRestoring() when restoring != null:
return restoring(_that);case SessionAppIntroRequired() when appIntroRequired != null:
return appIntroRequired(_that);case SessionOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that);case SessionUnauthenticated() when unauthenticated != null:
return unauthenticated(_that);case SessionAuthenticated() when authenticated != null:
return authenticated(_that);case SessionExpired() when expired != null:
return expired(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SessionInitial value)  initial,required TResult Function( SessionRestoring value)  restoring,required TResult Function( SessionAppIntroRequired value)  appIntroRequired,required TResult Function( SessionOnboardingRequired value)  onboardingRequired,required TResult Function( SessionUnauthenticated value)  unauthenticated,required TResult Function( SessionAuthenticated value)  authenticated,required TResult Function( SessionExpired value)  expired,}){
final _that = this;
switch (_that) {
case SessionInitial():
return initial(_that);case SessionRestoring():
return restoring(_that);case SessionAppIntroRequired():
return appIntroRequired(_that);case SessionOnboardingRequired():
return onboardingRequired(_that);case SessionUnauthenticated():
return unauthenticated(_that);case SessionAuthenticated():
return authenticated(_that);case SessionExpired():
return expired(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SessionInitial value)?  initial,TResult? Function( SessionRestoring value)?  restoring,TResult? Function( SessionAppIntroRequired value)?  appIntroRequired,TResult? Function( SessionOnboardingRequired value)?  onboardingRequired,TResult? Function( SessionUnauthenticated value)?  unauthenticated,TResult? Function( SessionAuthenticated value)?  authenticated,TResult? Function( SessionExpired value)?  expired,}){
final _that = this;
switch (_that) {
case SessionInitial() when initial != null:
return initial(_that);case SessionRestoring() when restoring != null:
return restoring(_that);case SessionAppIntroRequired() when appIntroRequired != null:
return appIntroRequired(_that);case SessionOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that);case SessionUnauthenticated() when unauthenticated != null:
return unauthenticated(_that);case SessionAuthenticated() when authenticated != null:
return authenticated(_that);case SessionExpired() when expired != null:
return expired(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  restoring,TResult Function()?  appIntroRequired,TResult Function( bool isCompleting)?  onboardingRequired,TResult Function()?  unauthenticated,TResult Function( AuthenticatedUser user)?  authenticated,TResult Function()?  expired,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SessionInitial() when initial != null:
return initial();case SessionRestoring() when restoring != null:
return restoring();case SessionAppIntroRequired() when appIntroRequired != null:
return appIntroRequired();case SessionOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that.isCompleting);case SessionUnauthenticated() when unauthenticated != null:
return unauthenticated();case SessionAuthenticated() when authenticated != null:
return authenticated(_that.user);case SessionExpired() when expired != null:
return expired();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  restoring,required TResult Function()  appIntroRequired,required TResult Function( bool isCompleting)  onboardingRequired,required TResult Function()  unauthenticated,required TResult Function( AuthenticatedUser user)  authenticated,required TResult Function()  expired,}) {final _that = this;
switch (_that) {
case SessionInitial():
return initial();case SessionRestoring():
return restoring();case SessionAppIntroRequired():
return appIntroRequired();case SessionOnboardingRequired():
return onboardingRequired(_that.isCompleting);case SessionUnauthenticated():
return unauthenticated();case SessionAuthenticated():
return authenticated(_that.user);case SessionExpired():
return expired();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  restoring,TResult? Function()?  appIntroRequired,TResult? Function( bool isCompleting)?  onboardingRequired,TResult? Function()?  unauthenticated,TResult? Function( AuthenticatedUser user)?  authenticated,TResult? Function()?  expired,}) {final _that = this;
switch (_that) {
case SessionInitial() when initial != null:
return initial();case SessionRestoring() when restoring != null:
return restoring();case SessionAppIntroRequired() when appIntroRequired != null:
return appIntroRequired();case SessionOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that.isCompleting);case SessionUnauthenticated() when unauthenticated != null:
return unauthenticated();case SessionAuthenticated() when authenticated != null:
return authenticated(_that.user);case SessionExpired() when expired != null:
return expired();case _:
  return null;

}
}

}

/// @nodoc


class SessionInitial implements SessionState {
  const SessionInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SessionState.initial()';
}


}




/// @nodoc


class SessionRestoring implements SessionState {
  const SessionRestoring();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionRestoring);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SessionState.restoring()';
}


}




/// @nodoc


class SessionAppIntroRequired implements SessionState {
  const SessionAppIntroRequired();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionAppIntroRequired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SessionState.appIntroRequired()';
}


}




/// @nodoc


class SessionOnboardingRequired implements SessionState {
  const SessionOnboardingRequired({this.isCompleting = false});
  

@JsonKey() final  bool isCompleting;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionOnboardingRequiredCopyWith<SessionOnboardingRequired> get copyWith => _$SessionOnboardingRequiredCopyWithImpl<SessionOnboardingRequired>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionOnboardingRequired&&(identical(other.isCompleting, isCompleting) || other.isCompleting == isCompleting));
}


@override
int get hashCode => Object.hash(runtimeType,isCompleting);

@override
String toString() {
  return 'SessionState.onboardingRequired(isCompleting: $isCompleting)';
}


}

/// @nodoc
abstract mixin class $SessionOnboardingRequiredCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionOnboardingRequiredCopyWith(SessionOnboardingRequired value, $Res Function(SessionOnboardingRequired) _then) = _$SessionOnboardingRequiredCopyWithImpl;
@useResult
$Res call({
 bool isCompleting
});




}
/// @nodoc
class _$SessionOnboardingRequiredCopyWithImpl<$Res>
    implements $SessionOnboardingRequiredCopyWith<$Res> {
  _$SessionOnboardingRequiredCopyWithImpl(this._self, this._then);

  final SessionOnboardingRequired _self;
  final $Res Function(SessionOnboardingRequired) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? isCompleting = null,}) {
  return _then(SessionOnboardingRequired(
isCompleting: null == isCompleting ? _self.isCompleting : isCompleting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SessionUnauthenticated implements SessionState {
  const SessionUnauthenticated();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionUnauthenticated);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SessionState.unauthenticated()';
}


}




/// @nodoc


class SessionAuthenticated implements SessionState {
  const SessionAuthenticated({required this.user});
  

 final  AuthenticatedUser user;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionAuthenticatedCopyWith<SessionAuthenticated> get copyWith => _$SessionAuthenticatedCopyWithImpl<SessionAuthenticated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionAuthenticated&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode => Object.hash(runtimeType,user);

@override
String toString() {
  return 'SessionState.authenticated(user: $user)';
}


}

/// @nodoc
abstract mixin class $SessionAuthenticatedCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionAuthenticatedCopyWith(SessionAuthenticated value, $Res Function(SessionAuthenticated) _then) = _$SessionAuthenticatedCopyWithImpl;
@useResult
$Res call({
 AuthenticatedUser user
});




}
/// @nodoc
class _$SessionAuthenticatedCopyWithImpl<$Res>
    implements $SessionAuthenticatedCopyWith<$Res> {
  _$SessionAuthenticatedCopyWithImpl(this._self, this._then);

  final SessionAuthenticated _self;
  final $Res Function(SessionAuthenticated) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(SessionAuthenticated(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthenticatedUser,
  ));
}


}

/// @nodoc


class SessionExpired implements SessionState {
  const SessionExpired();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionExpired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SessionState.expired()';
}


}




// dart format on
