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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SessionInitial value)?  initial,TResult Function( SessionRestoring value)?  restoring,TResult Function( SessionRestorationFailure value)?  restorationFailure,TResult Function( SessionAppIntroRequired value)?  appIntroRequired,TResult Function( SessionOnboardingResolving value)?  onboardingResolving,TResult Function( SessionOnboardingRequired value)?  onboardingRequired,TResult Function( SessionOnboardingStatusFailure value)?  onboardingStatusFailure,TResult Function( SessionUnauthenticated value)?  unauthenticated,TResult Function( SessionAuthenticated value)?  authenticated,TResult Function( SessionExpired value)?  expired,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SessionInitial() when initial != null:
return initial(_that);case SessionRestoring() when restoring != null:
return restoring(_that);case SessionRestorationFailure() when restorationFailure != null:
return restorationFailure(_that);case SessionAppIntroRequired() when appIntroRequired != null:
return appIntroRequired(_that);case SessionOnboardingResolving() when onboardingResolving != null:
return onboardingResolving(_that);case SessionOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that);case SessionOnboardingStatusFailure() when onboardingStatusFailure != null:
return onboardingStatusFailure(_that);case SessionUnauthenticated() when unauthenticated != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SessionInitial value)  initial,required TResult Function( SessionRestoring value)  restoring,required TResult Function( SessionRestorationFailure value)  restorationFailure,required TResult Function( SessionAppIntroRequired value)  appIntroRequired,required TResult Function( SessionOnboardingResolving value)  onboardingResolving,required TResult Function( SessionOnboardingRequired value)  onboardingRequired,required TResult Function( SessionOnboardingStatusFailure value)  onboardingStatusFailure,required TResult Function( SessionUnauthenticated value)  unauthenticated,required TResult Function( SessionAuthenticated value)  authenticated,required TResult Function( SessionExpired value)  expired,}){
final _that = this;
switch (_that) {
case SessionInitial():
return initial(_that);case SessionRestoring():
return restoring(_that);case SessionRestorationFailure():
return restorationFailure(_that);case SessionAppIntroRequired():
return appIntroRequired(_that);case SessionOnboardingResolving():
return onboardingResolving(_that);case SessionOnboardingRequired():
return onboardingRequired(_that);case SessionOnboardingStatusFailure():
return onboardingStatusFailure(_that);case SessionUnauthenticated():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SessionInitial value)?  initial,TResult? Function( SessionRestoring value)?  restoring,TResult? Function( SessionRestorationFailure value)?  restorationFailure,TResult? Function( SessionAppIntroRequired value)?  appIntroRequired,TResult? Function( SessionOnboardingResolving value)?  onboardingResolving,TResult? Function( SessionOnboardingRequired value)?  onboardingRequired,TResult? Function( SessionOnboardingStatusFailure value)?  onboardingStatusFailure,TResult? Function( SessionUnauthenticated value)?  unauthenticated,TResult? Function( SessionAuthenticated value)?  authenticated,TResult? Function( SessionExpired value)?  expired,}){
final _that = this;
switch (_that) {
case SessionInitial() when initial != null:
return initial(_that);case SessionRestoring() when restoring != null:
return restoring(_that);case SessionRestorationFailure() when restorationFailure != null:
return restorationFailure(_that);case SessionAppIntroRequired() when appIntroRequired != null:
return appIntroRequired(_that);case SessionOnboardingResolving() when onboardingResolving != null:
return onboardingResolving(_that);case SessionOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that);case SessionOnboardingStatusFailure() when onboardingStatusFailure != null:
return onboardingStatusFailure(_that);case SessionUnauthenticated() when unauthenticated != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  restoring,TResult Function( AppFailure failure)?  restorationFailure,TResult Function( bool hasStarted,  bool isStarting,  bool isCompleting)?  appIntroRequired,TResult Function( AuthenticatedUser user)?  onboardingResolving,TResult Function( AuthenticatedUser user,  AccountSetupDestination destination,  bool isCompleting)?  onboardingRequired,TResult Function( AuthenticatedUser user,  AppFailure failure,  OnboardingStatus? status)?  onboardingStatusFailure,TResult Function()?  unauthenticated,TResult Function( AuthenticatedUser user,  bool isDeletingAccount,  AppFailure? accountDeletionFailure)?  authenticated,TResult Function()?  expired,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SessionInitial() when initial != null:
return initial();case SessionRestoring() when restoring != null:
return restoring();case SessionRestorationFailure() when restorationFailure != null:
return restorationFailure(_that.failure);case SessionAppIntroRequired() when appIntroRequired != null:
return appIntroRequired(_that.hasStarted,_that.isStarting,_that.isCompleting);case SessionOnboardingResolving() when onboardingResolving != null:
return onboardingResolving(_that.user);case SessionOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that.user,_that.destination,_that.isCompleting);case SessionOnboardingStatusFailure() when onboardingStatusFailure != null:
return onboardingStatusFailure(_that.user,_that.failure,_that.status);case SessionUnauthenticated() when unauthenticated != null:
return unauthenticated();case SessionAuthenticated() when authenticated != null:
return authenticated(_that.user,_that.isDeletingAccount,_that.accountDeletionFailure);case SessionExpired() when expired != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  restoring,required TResult Function( AppFailure failure)  restorationFailure,required TResult Function( bool hasStarted,  bool isStarting,  bool isCompleting)  appIntroRequired,required TResult Function( AuthenticatedUser user)  onboardingResolving,required TResult Function( AuthenticatedUser user,  AccountSetupDestination destination,  bool isCompleting)  onboardingRequired,required TResult Function( AuthenticatedUser user,  AppFailure failure,  OnboardingStatus? status)  onboardingStatusFailure,required TResult Function()  unauthenticated,required TResult Function( AuthenticatedUser user,  bool isDeletingAccount,  AppFailure? accountDeletionFailure)  authenticated,required TResult Function()  expired,}) {final _that = this;
switch (_that) {
case SessionInitial():
return initial();case SessionRestoring():
return restoring();case SessionRestorationFailure():
return restorationFailure(_that.failure);case SessionAppIntroRequired():
return appIntroRequired(_that.hasStarted,_that.isStarting,_that.isCompleting);case SessionOnboardingResolving():
return onboardingResolving(_that.user);case SessionOnboardingRequired():
return onboardingRequired(_that.user,_that.destination,_that.isCompleting);case SessionOnboardingStatusFailure():
return onboardingStatusFailure(_that.user,_that.failure,_that.status);case SessionUnauthenticated():
return unauthenticated();case SessionAuthenticated():
return authenticated(_that.user,_that.isDeletingAccount,_that.accountDeletionFailure);case SessionExpired():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  restoring,TResult? Function( AppFailure failure)?  restorationFailure,TResult? Function( bool hasStarted,  bool isStarting,  bool isCompleting)?  appIntroRequired,TResult? Function( AuthenticatedUser user)?  onboardingResolving,TResult? Function( AuthenticatedUser user,  AccountSetupDestination destination,  bool isCompleting)?  onboardingRequired,TResult? Function( AuthenticatedUser user,  AppFailure failure,  OnboardingStatus? status)?  onboardingStatusFailure,TResult? Function()?  unauthenticated,TResult? Function( AuthenticatedUser user,  bool isDeletingAccount,  AppFailure? accountDeletionFailure)?  authenticated,TResult? Function()?  expired,}) {final _that = this;
switch (_that) {
case SessionInitial() when initial != null:
return initial();case SessionRestoring() when restoring != null:
return restoring();case SessionRestorationFailure() when restorationFailure != null:
return restorationFailure(_that.failure);case SessionAppIntroRequired() when appIntroRequired != null:
return appIntroRequired(_that.hasStarted,_that.isStarting,_that.isCompleting);case SessionOnboardingResolving() when onboardingResolving != null:
return onboardingResolving(_that.user);case SessionOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that.user,_that.destination,_that.isCompleting);case SessionOnboardingStatusFailure() when onboardingStatusFailure != null:
return onboardingStatusFailure(_that.user,_that.failure,_that.status);case SessionUnauthenticated() when unauthenticated != null:
return unauthenticated();case SessionAuthenticated() when authenticated != null:
return authenticated(_that.user,_that.isDeletingAccount,_that.accountDeletionFailure);case SessionExpired() when expired != null:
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


class SessionRestorationFailure implements SessionState {
  const SessionRestorationFailure({required this.failure});
  

 final  AppFailure failure;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionRestorationFailureCopyWith<SessionRestorationFailure> get copyWith => _$SessionRestorationFailureCopyWithImpl<SessionRestorationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionRestorationFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'SessionState.restorationFailure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SessionRestorationFailureCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionRestorationFailureCopyWith(SessionRestorationFailure value, $Res Function(SessionRestorationFailure) _then) = _$SessionRestorationFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$SessionRestorationFailureCopyWithImpl<$Res>
    implements $SessionRestorationFailureCopyWith<$Res> {
  _$SessionRestorationFailureCopyWithImpl(this._self, this._then);

  final SessionRestorationFailure _self;
  final $Res Function(SessionRestorationFailure) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(SessionRestorationFailure(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class SessionAppIntroRequired implements SessionState {
  const SessionAppIntroRequired({this.hasStarted = false, this.isStarting = false, this.isCompleting = false});
  

@JsonKey() final  bool hasStarted;
@JsonKey() final  bool isStarting;
@JsonKey() final  bool isCompleting;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionAppIntroRequiredCopyWith<SessionAppIntroRequired> get copyWith => _$SessionAppIntroRequiredCopyWithImpl<SessionAppIntroRequired>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionAppIntroRequired&&(identical(other.hasStarted, hasStarted) || other.hasStarted == hasStarted)&&(identical(other.isStarting, isStarting) || other.isStarting == isStarting)&&(identical(other.isCompleting, isCompleting) || other.isCompleting == isCompleting));
}


@override
int get hashCode => Object.hash(runtimeType,hasStarted,isStarting,isCompleting);

@override
String toString() {
  return 'SessionState.appIntroRequired(hasStarted: $hasStarted, isStarting: $isStarting, isCompleting: $isCompleting)';
}


}

/// @nodoc
abstract mixin class $SessionAppIntroRequiredCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionAppIntroRequiredCopyWith(SessionAppIntroRequired value, $Res Function(SessionAppIntroRequired) _then) = _$SessionAppIntroRequiredCopyWithImpl;
@useResult
$Res call({
 bool hasStarted, bool isStarting, bool isCompleting
});




}
/// @nodoc
class _$SessionAppIntroRequiredCopyWithImpl<$Res>
    implements $SessionAppIntroRequiredCopyWith<$Res> {
  _$SessionAppIntroRequiredCopyWithImpl(this._self, this._then);

  final SessionAppIntroRequired _self;
  final $Res Function(SessionAppIntroRequired) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? hasStarted = null,Object? isStarting = null,Object? isCompleting = null,}) {
  return _then(SessionAppIntroRequired(
hasStarted: null == hasStarted ? _self.hasStarted : hasStarted // ignore: cast_nullable_to_non_nullable
as bool,isStarting: null == isStarting ? _self.isStarting : isStarting // ignore: cast_nullable_to_non_nullable
as bool,isCompleting: null == isCompleting ? _self.isCompleting : isCompleting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SessionOnboardingResolving implements SessionState {
  const SessionOnboardingResolving({required this.user});
  

 final  AuthenticatedUser user;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionOnboardingResolvingCopyWith<SessionOnboardingResolving> get copyWith => _$SessionOnboardingResolvingCopyWithImpl<SessionOnboardingResolving>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionOnboardingResolving&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode => Object.hash(runtimeType,user);

@override
String toString() {
  return 'SessionState.onboardingResolving(user: $user)';
}


}

/// @nodoc
abstract mixin class $SessionOnboardingResolvingCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionOnboardingResolvingCopyWith(SessionOnboardingResolving value, $Res Function(SessionOnboardingResolving) _then) = _$SessionOnboardingResolvingCopyWithImpl;
@useResult
$Res call({
 AuthenticatedUser user
});




}
/// @nodoc
class _$SessionOnboardingResolvingCopyWithImpl<$Res>
    implements $SessionOnboardingResolvingCopyWith<$Res> {
  _$SessionOnboardingResolvingCopyWithImpl(this._self, this._then);

  final SessionOnboardingResolving _self;
  final $Res Function(SessionOnboardingResolving) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(SessionOnboardingResolving(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthenticatedUser,
  ));
}


}

/// @nodoc


class SessionOnboardingRequired implements SessionState {
  const SessionOnboardingRequired({required this.user, required this.destination, this.isCompleting = false});
  

 final  AuthenticatedUser user;
 final  AccountSetupDestination destination;
@JsonKey() final  bool isCompleting;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionOnboardingRequiredCopyWith<SessionOnboardingRequired> get copyWith => _$SessionOnboardingRequiredCopyWithImpl<SessionOnboardingRequired>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionOnboardingRequired&&(identical(other.user, user) || other.user == user)&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.isCompleting, isCompleting) || other.isCompleting == isCompleting));
}


@override
int get hashCode => Object.hash(runtimeType,user,destination,isCompleting);

@override
String toString() {
  return 'SessionState.onboardingRequired(user: $user, destination: $destination, isCompleting: $isCompleting)';
}


}

/// @nodoc
abstract mixin class $SessionOnboardingRequiredCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionOnboardingRequiredCopyWith(SessionOnboardingRequired value, $Res Function(SessionOnboardingRequired) _then) = _$SessionOnboardingRequiredCopyWithImpl;
@useResult
$Res call({
 AuthenticatedUser user, AccountSetupDestination destination, bool isCompleting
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
@pragma('vm:prefer-inline') $Res call({Object? user = null,Object? destination = null,Object? isCompleting = null,}) {
  return _then(SessionOnboardingRequired(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthenticatedUser,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as AccountSetupDestination,isCompleting: null == isCompleting ? _self.isCompleting : isCompleting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SessionOnboardingStatusFailure implements SessionState {
  const SessionOnboardingStatusFailure({required this.user, required this.failure, this.status});
  

 final  AuthenticatedUser user;
 final  AppFailure failure;
 final  OnboardingStatus? status;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionOnboardingStatusFailureCopyWith<SessionOnboardingStatusFailure> get copyWith => _$SessionOnboardingStatusFailureCopyWithImpl<SessionOnboardingStatusFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionOnboardingStatusFailure&&(identical(other.user, user) || other.user == user)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,user,failure,status);

@override
String toString() {
  return 'SessionState.onboardingStatusFailure(user: $user, failure: $failure, status: $status)';
}


}

/// @nodoc
abstract mixin class $SessionOnboardingStatusFailureCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionOnboardingStatusFailureCopyWith(SessionOnboardingStatusFailure value, $Res Function(SessionOnboardingStatusFailure) _then) = _$SessionOnboardingStatusFailureCopyWithImpl;
@useResult
$Res call({
 AuthenticatedUser user, AppFailure failure, OnboardingStatus? status
});




}
/// @nodoc
class _$SessionOnboardingStatusFailureCopyWithImpl<$Res>
    implements $SessionOnboardingStatusFailureCopyWith<$Res> {
  _$SessionOnboardingStatusFailureCopyWithImpl(this._self, this._then);

  final SessionOnboardingStatusFailure _self;
  final $Res Function(SessionOnboardingStatusFailure) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,Object? failure = null,Object? status = freezed,}) {
  return _then(SessionOnboardingStatusFailure(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthenticatedUser,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OnboardingStatus?,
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
  const SessionAuthenticated({required this.user, this.isDeletingAccount = false, this.accountDeletionFailure});
  

 final  AuthenticatedUser user;
@JsonKey() final  bool isDeletingAccount;
 final  AppFailure? accountDeletionFailure;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionAuthenticatedCopyWith<SessionAuthenticated> get copyWith => _$SessionAuthenticatedCopyWithImpl<SessionAuthenticated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionAuthenticated&&(identical(other.user, user) || other.user == user)&&(identical(other.isDeletingAccount, isDeletingAccount) || other.isDeletingAccount == isDeletingAccount)&&(identical(other.accountDeletionFailure, accountDeletionFailure) || other.accountDeletionFailure == accountDeletionFailure));
}


@override
int get hashCode => Object.hash(runtimeType,user,isDeletingAccount,accountDeletionFailure);

@override
String toString() {
  return 'SessionState.authenticated(user: $user, isDeletingAccount: $isDeletingAccount, accountDeletionFailure: $accountDeletionFailure)';
}


}

/// @nodoc
abstract mixin class $SessionAuthenticatedCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionAuthenticatedCopyWith(SessionAuthenticated value, $Res Function(SessionAuthenticated) _then) = _$SessionAuthenticatedCopyWithImpl;
@useResult
$Res call({
 AuthenticatedUser user, bool isDeletingAccount, AppFailure? accountDeletionFailure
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
@pragma('vm:prefer-inline') $Res call({Object? user = null,Object? isDeletingAccount = null,Object? accountDeletionFailure = freezed,}) {
  return _then(SessionAuthenticated(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthenticatedUser,isDeletingAccount: null == isDeletingAccount ? _self.isDeletingAccount : isDeletingAccount // ignore: cast_nullable_to_non_nullable
as bool,accountDeletionFailure: freezed == accountDeletionFailure ? _self.accountDeletionFailure : accountDeletionFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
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
