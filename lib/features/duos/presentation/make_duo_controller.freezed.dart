// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'make_duo_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MakeDuoState {

/// The code to share, once created.
 DuoInvite? get invite;/// The pending duo the friend created by joining; set-up starts when this is set.
 MyDuo? get joinedDuo;/// A request is running (getting a code, checking, creating).
 bool get busy;/// The last check found that the friend hasn't joined yet.
 bool get notJoinedYet;/// The last action failed.
 Failure? get failure;/// Set once the duo is created, so the screen moves on to D04.
 String? get createdDuoId;
/// Create a copy of MakeDuoState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MakeDuoStateCopyWith<MakeDuoState> get copyWith => _$MakeDuoStateCopyWithImpl<MakeDuoState>(this as MakeDuoState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MakeDuoState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MakeDuoState&&(identical(other.invite, _this.invite) || other.invite == _this.invite)&&(identical(other.joinedDuo, _this.joinedDuo) || other.joinedDuo == _this.joinedDuo)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.notJoinedYet, _this.notJoinedYet) || other.notJoinedYet == _this.notJoinedYet)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.createdDuoId, _this.createdDuoId) || other.createdDuoId == _this.createdDuoId));
}


@override
int get hashCode {
  final _this = this as MakeDuoState;
  return Object.hash(runtimeType,_this.invite,_this.joinedDuo,_this.busy,_this.notJoinedYet,_this.failure,_this.createdDuoId);
}

@override
String toString() {
  final _this = this as MakeDuoState;
  return 'MakeDuoState(invite: ${_this.invite}, joinedDuo: ${_this.joinedDuo}, busy: ${_this.busy}, notJoinedYet: ${_this.notJoinedYet}, failure: ${_this.failure}, createdDuoId: ${_this.createdDuoId})';
}


}

/// @nodoc
abstract mixin class $MakeDuoStateCopyWith<$Res>  {
  factory $MakeDuoStateCopyWith(MakeDuoState value, $Res Function(MakeDuoState) _then) = _$MakeDuoStateCopyWithImpl;
@useResult
$Res call({
 DuoInvite? invite, MyDuo? joinedDuo, bool busy, bool notJoinedYet, Failure? failure, String? createdDuoId
});


$DuoInviteCopyWith<$Res>? get invite;$MyDuoCopyWith<$Res>? get joinedDuo;

}
/// @nodoc
class _$MakeDuoStateCopyWithImpl<$Res>
    implements $MakeDuoStateCopyWith<$Res> {
  _$MakeDuoStateCopyWithImpl(this._self, this._then);

  final MakeDuoState _self;
  final $Res Function(MakeDuoState) _then;

/// Create a copy of MakeDuoState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? invite = freezed,Object? joinedDuo = freezed,Object? busy = null,Object? notJoinedYet = null,Object? failure = freezed,Object? createdDuoId = freezed,}) {
  return _then(MakeDuoState(
invite: freezed == invite ? _self.invite : invite // ignore: cast_nullable_to_non_nullable
as DuoInvite?,joinedDuo: freezed == joinedDuo ? _self.joinedDuo : joinedDuo // ignore: cast_nullable_to_non_nullable
as MyDuo?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,notJoinedYet: null == notJoinedYet ? _self.notJoinedYet : notJoinedYet // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,createdDuoId: freezed == createdDuoId ? _self.createdDuoId : createdDuoId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of MakeDuoState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DuoInviteCopyWith<$Res>? get invite {
    if (_self.invite == null) {
    return null;
  }

  return $DuoInviteCopyWith<$Res>(_self.invite!, (value) {
    return _then(_self.copyWith(invite: value));
  });
}/// Create a copy of MakeDuoState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyDuoCopyWith<$Res>? get joinedDuo {
    if (_self.joinedDuo == null) {
    return null;
  }

  return $MyDuoCopyWith<$Res>(_self.joinedDuo!, (value) {
    return _then(_self.copyWith(joinedDuo: value));
  });
}
}


/// Adds pattern-matching-related methods to [MakeDuoState].
extension MakeDuoStatePatterns on MakeDuoState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MakeDuoState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MakeDuoState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MakeDuoState value)  $default,){
final _that = this;
switch (_that) {
case _MakeDuoState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MakeDuoState value)?  $default,){
final _that = this;
switch (_that) {
case _MakeDuoState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DuoInvite? invite,  MyDuo? joinedDuo,  bool busy,  bool notJoinedYet,  Failure? failure,  String? createdDuoId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MakeDuoState() when $default != null:
return $default(_that.invite,_that.joinedDuo,_that.busy,_that.notJoinedYet,_that.failure,_that.createdDuoId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DuoInvite? invite,  MyDuo? joinedDuo,  bool busy,  bool notJoinedYet,  Failure? failure,  String? createdDuoId)  $default,) {final _that = this;
switch (_that) {
case _MakeDuoState():
return $default(_that.invite,_that.joinedDuo,_that.busy,_that.notJoinedYet,_that.failure,_that.createdDuoId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DuoInvite? invite,  MyDuo? joinedDuo,  bool busy,  bool notJoinedYet,  Failure? failure,  String? createdDuoId)?  $default,) {final _that = this;
switch (_that) {
case _MakeDuoState() when $default != null:
return $default(_that.invite,_that.joinedDuo,_that.busy,_that.notJoinedYet,_that.failure,_that.createdDuoId);case _:
  return null;

}
}

}

/// @nodoc


class _MakeDuoState implements MakeDuoState {
  const _MakeDuoState({this.invite, this.joinedDuo, this.busy = false, this.notJoinedYet = false, this.failure, this.createdDuoId});
  

/// The code to share, once created.
@override final  DuoInvite? invite;
/// The pending duo the friend created by joining; set-up starts when this is set.
@override final  MyDuo? joinedDuo;
/// A request is running (getting a code, checking, creating).
@override@JsonKey() final  bool busy;
/// The last check found that the friend hasn't joined yet.
@override@JsonKey() final  bool notJoinedYet;
/// The last action failed.
@override final  Failure? failure;
/// Set once the duo is created, so the screen moves on to D04.
@override final  String? createdDuoId;

/// Create a copy of MakeDuoState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MakeDuoStateCopyWith<_MakeDuoState> get copyWith => __$MakeDuoStateCopyWithImpl<_MakeDuoState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MakeDuoState&&(identical(other.invite, invite) || other.invite == invite)&&(identical(other.joinedDuo, joinedDuo) || other.joinedDuo == joinedDuo)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.notJoinedYet, notJoinedYet) || other.notJoinedYet == notJoinedYet)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.createdDuoId, createdDuoId) || other.createdDuoId == createdDuoId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,invite,joinedDuo,busy,notJoinedYet,failure,createdDuoId);
}

@override
String toString() {
    return 'MakeDuoState(invite: $invite, joinedDuo: $joinedDuo, busy: $busy, notJoinedYet: $notJoinedYet, failure: $failure, createdDuoId: $createdDuoId)';
}


}

/// @nodoc
abstract mixin class _$MakeDuoStateCopyWith<$Res> implements $MakeDuoStateCopyWith<$Res> {
  factory _$MakeDuoStateCopyWith(_MakeDuoState value, $Res Function(_MakeDuoState) _then) = __$MakeDuoStateCopyWithImpl;
@override @useResult
$Res call({
 DuoInvite? invite, MyDuo? joinedDuo, bool busy, bool notJoinedYet, Failure? failure, String? createdDuoId
});


@override $DuoInviteCopyWith<$Res>? get invite;@override $MyDuoCopyWith<$Res>? get joinedDuo;

}
/// @nodoc
class __$MakeDuoStateCopyWithImpl<$Res>
    implements _$MakeDuoStateCopyWith<$Res> {
  __$MakeDuoStateCopyWithImpl(this._self, this._then);

  final _MakeDuoState _self;
  final $Res Function(_MakeDuoState) _then;

/// Create a copy of MakeDuoState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? invite = freezed,Object? joinedDuo = freezed,Object? busy = null,Object? notJoinedYet = null,Object? failure = freezed,Object? createdDuoId = freezed,}) {
  return _then(_MakeDuoState(
invite: freezed == invite ? _self.invite : invite // ignore: cast_nullable_to_non_nullable
as DuoInvite?,joinedDuo: freezed == joinedDuo ? _self.joinedDuo : joinedDuo // ignore: cast_nullable_to_non_nullable
as MyDuo?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,notJoinedYet: null == notJoinedYet ? _self.notJoinedYet : notJoinedYet // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,createdDuoId: freezed == createdDuoId ? _self.createdDuoId : createdDuoId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of MakeDuoState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DuoInviteCopyWith<$Res>? get invite {
    if (_self.invite == null) {
    return null;
  }

  return $DuoInviteCopyWith<$Res>(_self.invite!, (value) {
    return _then(_self.copyWith(invite: value));
  });
}/// Create a copy of MakeDuoState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyDuoCopyWith<$Res>? get joinedDuo {
    if (_self.joinedDuo == null) {
    return null;
  }

  return $MyDuoCopyWith<$Res>(_self.joinedDuo!, (value) {
    return _then(_self.copyWith(joinedDuo: value));
  });
}
}

// dart format on
