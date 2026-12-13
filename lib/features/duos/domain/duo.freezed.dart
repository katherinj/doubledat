// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'duo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Duo {

 String get id; String get memberA; String get memberB; String get invitedBy; String? get name; String? get color; DuoStatus get status; bool get groupHangOk;
/// Create a copy of Duo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuoCopyWith<Duo> get copyWith => _$DuoCopyWithImpl<Duo>(this as Duo, _$identity);

  /// Serializes this Duo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Duo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Duo&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.memberA, _this.memberA) || other.memberA == _this.memberA)&&(identical(other.memberB, _this.memberB) || other.memberB == _this.memberB)&&(identical(other.invitedBy, _this.invitedBy) || other.invitedBy == _this.invitedBy)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.groupHangOk, _this.groupHangOk) || other.groupHangOk == _this.groupHangOk));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Duo;
  return Object.hash(runtimeType,_this.id,_this.memberA,_this.memberB,_this.invitedBy,_this.name,_this.color,_this.status,_this.groupHangOk);
}

@override
String toString() {
  final _this = this as Duo;
  return 'Duo(id: ${_this.id}, memberA: ${_this.memberA}, memberB: ${_this.memberB}, invitedBy: ${_this.invitedBy}, name: ${_this.name}, color: ${_this.color}, status: ${_this.status}, groupHangOk: ${_this.groupHangOk})';
}


}

/// @nodoc
abstract mixin class $DuoCopyWith<$Res>  {
  factory $DuoCopyWith(Duo value, $Res Function(Duo) _then) = _$DuoCopyWithImpl;
@useResult
$Res call({
 String id, String memberA, String memberB, String invitedBy, String? name, String? color, DuoStatus status, bool groupHangOk
});




}
/// @nodoc
class _$DuoCopyWithImpl<$Res>
    implements $DuoCopyWith<$Res> {
  _$DuoCopyWithImpl(this._self, this._then);

  final Duo _self;
  final $Res Function(Duo) _then;

/// Create a copy of Duo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? memberA = null,Object? memberB = null,Object? invitedBy = null,Object? name = freezed,Object? color = freezed,Object? status = null,Object? groupHangOk = null,}) {
  return _then(Duo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,memberA: null == memberA ? _self.memberA : memberA // ignore: cast_nullable_to_non_nullable
as String,memberB: null == memberB ? _self.memberB : memberB // ignore: cast_nullable_to_non_nullable
as String,invitedBy: null == invitedBy ? _self.invitedBy : invitedBy // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DuoStatus,groupHangOk: null == groupHangOk ? _self.groupHangOk : groupHangOk // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Duo].
extension DuoPatterns on Duo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Duo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Duo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Duo value)  $default,){
final _that = this;
switch (_that) {
case _Duo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Duo value)?  $default,){
final _that = this;
switch (_that) {
case _Duo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String memberA,  String memberB,  String invitedBy,  String? name,  String? color,  DuoStatus status,  bool groupHangOk)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Duo() when $default != null:
return $default(_that.id,_that.memberA,_that.memberB,_that.invitedBy,_that.name,_that.color,_that.status,_that.groupHangOk);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String memberA,  String memberB,  String invitedBy,  String? name,  String? color,  DuoStatus status,  bool groupHangOk)  $default,) {final _that = this;
switch (_that) {
case _Duo():
return $default(_that.id,_that.memberA,_that.memberB,_that.invitedBy,_that.name,_that.color,_that.status,_that.groupHangOk);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String memberA,  String memberB,  String invitedBy,  String? name,  String? color,  DuoStatus status,  bool groupHangOk)?  $default,) {final _that = this;
switch (_that) {
case _Duo() when $default != null:
return $default(_that.id,_that.memberA,_that.memberB,_that.invitedBy,_that.name,_that.color,_that.status,_that.groupHangOk);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Duo implements Duo {
  const _Duo({required this.id, required this.memberA, required this.memberB, required this.invitedBy, this.name, this.color, required this.status, this.groupHangOk = false});
  factory _Duo.fromJson(Map<String, dynamic> json) => _$DuoFromJson(json);

@override final  String id;
@override final  String memberA;
@override final  String memberB;
@override final  String invitedBy;
@override final  String? name;
@override final  String? color;
@override final  DuoStatus status;
@override@JsonKey() final  bool groupHangOk;

/// Create a copy of Duo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DuoCopyWith<_Duo> get copyWith => __$DuoCopyWithImpl<_Duo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DuoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Duo&&(identical(other.id, id) || other.id == id)&&(identical(other.memberA, memberA) || other.memberA == memberA)&&(identical(other.memberB, memberB) || other.memberB == memberB)&&(identical(other.invitedBy, invitedBy) || other.invitedBy == invitedBy)&&(identical(other.name, name) || other.name == name)&&(identical(other.color, color) || other.color == color)&&(identical(other.status, status) || other.status == status)&&(identical(other.groupHangOk, groupHangOk) || other.groupHangOk == groupHangOk));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,memberA,memberB,invitedBy,name,color,status,groupHangOk);
}

@override
String toString() {
    return 'Duo(id: $id, memberA: $memberA, memberB: $memberB, invitedBy: $invitedBy, name: $name, color: $color, status: $status, groupHangOk: $groupHangOk)';
}


}

/// @nodoc
abstract mixin class _$DuoCopyWith<$Res> implements $DuoCopyWith<$Res> {
  factory _$DuoCopyWith(_Duo value, $Res Function(_Duo) _then) = __$DuoCopyWithImpl;
@override @useResult
$Res call({
 String id, String memberA, String memberB, String invitedBy, String? name, String? color, DuoStatus status, bool groupHangOk
});




}
/// @nodoc
class __$DuoCopyWithImpl<$Res>
    implements _$DuoCopyWith<$Res> {
  __$DuoCopyWithImpl(this._self, this._then);

  final _Duo _self;
  final $Res Function(_Duo) _then;

/// Create a copy of Duo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? memberA = null,Object? memberB = null,Object? invitedBy = null,Object? name = freezed,Object? color = freezed,Object? status = null,Object? groupHangOk = null,}) {
  return _then(_Duo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,memberA: null == memberA ? _self.memberA : memberA // ignore: cast_nullable_to_non_nullable
as String,memberB: null == memberB ? _self.memberB : memberB // ignore: cast_nullable_to_non_nullable
as String,invitedBy: null == invitedBy ? _self.invitedBy : invitedBy // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DuoStatus,groupHangOk: null == groupHangOk ? _self.groupHangOk : groupHangOk // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$MyDuo {

 Duo get duo; String get myId; Profile? get partner;
/// Create a copy of MyDuo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyDuoCopyWith<MyDuo> get copyWith => _$MyDuoCopyWithImpl<MyDuo>(this as MyDuo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyDuo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyDuo&&(identical(other.duo, _this.duo) || other.duo == _this.duo)&&(identical(other.myId, _this.myId) || other.myId == _this.myId)&&(identical(other.partner, _this.partner) || other.partner == _this.partner));
}


@override
int get hashCode {
  final _this = this as MyDuo;
  return Object.hash(runtimeType,_this.duo,_this.myId,_this.partner);
}

@override
String toString() {
  final _this = this as MyDuo;
  return 'MyDuo(duo: ${_this.duo}, myId: ${_this.myId}, partner: ${_this.partner})';
}


}

/// @nodoc
abstract mixin class $MyDuoCopyWith<$Res>  {
  factory $MyDuoCopyWith(MyDuo value, $Res Function(MyDuo) _then) = _$MyDuoCopyWithImpl;
@useResult
$Res call({
 Duo duo, String myId, Profile? partner
});


$DuoCopyWith<$Res> get duo;$ProfileCopyWith<$Res>? get partner;

}
/// @nodoc
class _$MyDuoCopyWithImpl<$Res>
    implements $MyDuoCopyWith<$Res> {
  _$MyDuoCopyWithImpl(this._self, this._then);

  final MyDuo _self;
  final $Res Function(MyDuo) _then;

/// Create a copy of MyDuo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? duo = null,Object? myId = null,Object? partner = freezed,}) {
  return _then(MyDuo(
duo: null == duo ? _self.duo : duo // ignore: cast_nullable_to_non_nullable
as Duo,myId: null == myId ? _self.myId : myId // ignore: cast_nullable_to_non_nullable
as String,partner: freezed == partner ? _self.partner : partner // ignore: cast_nullable_to_non_nullable
as Profile?,
  ));
}
/// Create a copy of MyDuo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DuoCopyWith<$Res> get duo {
  
  return $DuoCopyWith<$Res>(_self.duo, (value) {
    return _then(_self.copyWith(duo: value));
  });
}/// Create a copy of MyDuo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileCopyWith<$Res>? get partner {
    if (_self.partner == null) {
    return null;
  }

  return $ProfileCopyWith<$Res>(_self.partner!, (value) {
    return _then(_self.copyWith(partner: value));
  });
}
}


/// Adds pattern-matching-related methods to [MyDuo].
extension MyDuoPatterns on MyDuo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyDuo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyDuo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyDuo value)  $default,){
final _that = this;
switch (_that) {
case _MyDuo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyDuo value)?  $default,){
final _that = this;
switch (_that) {
case _MyDuo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Duo duo,  String myId,  Profile? partner)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyDuo() when $default != null:
return $default(_that.duo,_that.myId,_that.partner);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Duo duo,  String myId,  Profile? partner)  $default,) {final _that = this;
switch (_that) {
case _MyDuo():
return $default(_that.duo,_that.myId,_that.partner);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Duo duo,  String myId,  Profile? partner)?  $default,) {final _that = this;
switch (_that) {
case _MyDuo() when $default != null:
return $default(_that.duo,_that.myId,_that.partner);case _:
  return null;

}
}

}

/// @nodoc


class _MyDuo extends MyDuo {
  const _MyDuo({required this.duo, required this.myId, this.partner}): super._();
  

@override final  Duo duo;
@override final  String myId;
@override final  Profile? partner;

/// Create a copy of MyDuo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyDuoCopyWith<_MyDuo> get copyWith => __$MyDuoCopyWithImpl<_MyDuo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyDuo&&(identical(other.duo, duo) || other.duo == duo)&&(identical(other.myId, myId) || other.myId == myId)&&(identical(other.partner, partner) || other.partner == partner));
}


@override
int get hashCode {
    return Object.hash(runtimeType,duo,myId,partner);
}

@override
String toString() {
    return 'MyDuo(duo: $duo, myId: $myId, partner: $partner)';
}


}

/// @nodoc
abstract mixin class _$MyDuoCopyWith<$Res> implements $MyDuoCopyWith<$Res> {
  factory _$MyDuoCopyWith(_MyDuo value, $Res Function(_MyDuo) _then) = __$MyDuoCopyWithImpl;
@override @useResult
$Res call({
 Duo duo, String myId, Profile? partner
});


@override $DuoCopyWith<$Res> get duo;@override $ProfileCopyWith<$Res>? get partner;

}
/// @nodoc
class __$MyDuoCopyWithImpl<$Res>
    implements _$MyDuoCopyWith<$Res> {
  __$MyDuoCopyWithImpl(this._self, this._then);

  final _MyDuo _self;
  final $Res Function(_MyDuo) _then;

/// Create a copy of MyDuo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? duo = null,Object? myId = null,Object? partner = freezed,}) {
  return _then(_MyDuo(
duo: null == duo ? _self.duo : duo // ignore: cast_nullable_to_non_nullable
as Duo,myId: null == myId ? _self.myId : myId // ignore: cast_nullable_to_non_nullable
as String,partner: freezed == partner ? _self.partner : partner // ignore: cast_nullable_to_non_nullable
as Profile?,
  ));
}

/// Create a copy of MyDuo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DuoCopyWith<$Res> get duo {
  
  return $DuoCopyWith<$Res>(_self.duo, (value) {
    return _then(_self.copyWith(duo: value));
  });
}/// Create a copy of MyDuo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileCopyWith<$Res>? get partner {
    if (_self.partner == null) {
    return null;
  }

  return $ProfileCopyWith<$Res>(_self.partner!, (value) {
    return _then(_self.copyWith(partner: value));
  });
}
}


/// @nodoc
mixin _$DuoInvite {

 String get inviteId; String get code; DateTime get expiresAt;
/// Create a copy of DuoInvite
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuoInviteCopyWith<DuoInvite> get copyWith => _$DuoInviteCopyWithImpl<DuoInvite>(this as DuoInvite, _$identity);

  /// Serializes this DuoInvite to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DuoInvite;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DuoInvite&&(identical(other.inviteId, _this.inviteId) || other.inviteId == _this.inviteId)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DuoInvite;
  return Object.hash(runtimeType,_this.inviteId,_this.code,_this.expiresAt);
}

@override
String toString() {
  final _this = this as DuoInvite;
  return 'DuoInvite(inviteId: ${_this.inviteId}, code: ${_this.code}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $DuoInviteCopyWith<$Res>  {
  factory $DuoInviteCopyWith(DuoInvite value, $Res Function(DuoInvite) _then) = _$DuoInviteCopyWithImpl;
@useResult
$Res call({
 String inviteId, String code, DateTime expiresAt
});




}
/// @nodoc
class _$DuoInviteCopyWithImpl<$Res>
    implements $DuoInviteCopyWith<$Res> {
  _$DuoInviteCopyWithImpl(this._self, this._then);

  final DuoInvite _self;
  final $Res Function(DuoInvite) _then;

/// Create a copy of DuoInvite
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inviteId = null,Object? code = null,Object? expiresAt = null,}) {
  return _then(DuoInvite(
inviteId: null == inviteId ? _self.inviteId : inviteId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [DuoInvite].
extension DuoInvitePatterns on DuoInvite {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DuoInvite value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DuoInvite() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DuoInvite value)  $default,){
final _that = this;
switch (_that) {
case _DuoInvite():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DuoInvite value)?  $default,){
final _that = this;
switch (_that) {
case _DuoInvite() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String inviteId,  String code,  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DuoInvite() when $default != null:
return $default(_that.inviteId,_that.code,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String inviteId,  String code,  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _DuoInvite():
return $default(_that.inviteId,_that.code,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String inviteId,  String code,  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _DuoInvite() when $default != null:
return $default(_that.inviteId,_that.code,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DuoInvite implements DuoInvite {
  const _DuoInvite({required this.inviteId, required this.code, required this.expiresAt});
  factory _DuoInvite.fromJson(Map<String, dynamic> json) => _$DuoInviteFromJson(json);

@override final  String inviteId;
@override final  String code;
@override final  DateTime expiresAt;

/// Create a copy of DuoInvite
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DuoInviteCopyWith<_DuoInvite> get copyWith => __$DuoInviteCopyWithImpl<_DuoInvite>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DuoInviteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DuoInvite&&(identical(other.inviteId, inviteId) || other.inviteId == inviteId)&&(identical(other.code, code) || other.code == code)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,inviteId,code,expiresAt);
}

@override
String toString() {
    return 'DuoInvite(inviteId: $inviteId, code: $code, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$DuoInviteCopyWith<$Res> implements $DuoInviteCopyWith<$Res> {
  factory _$DuoInviteCopyWith(_DuoInvite value, $Res Function(_DuoInvite) _then) = __$DuoInviteCopyWithImpl;
@override @useResult
$Res call({
 String inviteId, String code, DateTime expiresAt
});




}
/// @nodoc
class __$DuoInviteCopyWithImpl<$Res>
    implements _$DuoInviteCopyWith<$Res> {
  __$DuoInviteCopyWithImpl(this._self, this._then);

  final _DuoInvite _self;
  final $Res Function(_DuoInvite) _then;

/// Create a copy of DuoInvite
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inviteId = null,Object? code = null,Object? expiresAt = null,}) {
  return _then(_DuoInvite(
inviteId: null == inviteId ? _self.inviteId : inviteId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$UnlockedColor {

 String get color; String? get sourceDuo;
/// Create a copy of UnlockedColor
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnlockedColorCopyWith<UnlockedColor> get copyWith => _$UnlockedColorCopyWithImpl<UnlockedColor>(this as UnlockedColor, _$identity);

  /// Serializes this UnlockedColor to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UnlockedColor;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnlockedColor&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.sourceDuo, _this.sourceDuo) || other.sourceDuo == _this.sourceDuo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UnlockedColor;
  return Object.hash(runtimeType,_this.color,_this.sourceDuo);
}

@override
String toString() {
  final _this = this as UnlockedColor;
  return 'UnlockedColor(color: ${_this.color}, sourceDuo: ${_this.sourceDuo})';
}


}

/// @nodoc
abstract mixin class $UnlockedColorCopyWith<$Res>  {
  factory $UnlockedColorCopyWith(UnlockedColor value, $Res Function(UnlockedColor) _then) = _$UnlockedColorCopyWithImpl;
@useResult
$Res call({
 String color, String? sourceDuo
});




}
/// @nodoc
class _$UnlockedColorCopyWithImpl<$Res>
    implements $UnlockedColorCopyWith<$Res> {
  _$UnlockedColorCopyWithImpl(this._self, this._then);

  final UnlockedColor _self;
  final $Res Function(UnlockedColor) _then;

/// Create a copy of UnlockedColor
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? color = null,Object? sourceDuo = freezed,}) {
  return _then(UnlockedColor(
color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,sourceDuo: freezed == sourceDuo ? _self.sourceDuo : sourceDuo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UnlockedColor].
extension UnlockedColorPatterns on UnlockedColor {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UnlockedColor value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UnlockedColor() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UnlockedColor value)  $default,){
final _that = this;
switch (_that) {
case _UnlockedColor():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UnlockedColor value)?  $default,){
final _that = this;
switch (_that) {
case _UnlockedColor() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String color,  String? sourceDuo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UnlockedColor() when $default != null:
return $default(_that.color,_that.sourceDuo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String color,  String? sourceDuo)  $default,) {final _that = this;
switch (_that) {
case _UnlockedColor():
return $default(_that.color,_that.sourceDuo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String color,  String? sourceDuo)?  $default,) {final _that = this;
switch (_that) {
case _UnlockedColor() when $default != null:
return $default(_that.color,_that.sourceDuo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UnlockedColor implements UnlockedColor {
  const _UnlockedColor({required this.color, this.sourceDuo});
  factory _UnlockedColor.fromJson(Map<String, dynamic> json) => _$UnlockedColorFromJson(json);

@override final  String color;
@override final  String? sourceDuo;

/// Create a copy of UnlockedColor
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnlockedColorCopyWith<_UnlockedColor> get copyWith => __$UnlockedColorCopyWithImpl<_UnlockedColor>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnlockedColorToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnlockedColor&&(identical(other.color, color) || other.color == color)&&(identical(other.sourceDuo, sourceDuo) || other.sourceDuo == sourceDuo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,color,sourceDuo);
}

@override
String toString() {
    return 'UnlockedColor(color: $color, sourceDuo: $sourceDuo)';
}


}

/// @nodoc
abstract mixin class _$UnlockedColorCopyWith<$Res> implements $UnlockedColorCopyWith<$Res> {
  factory _$UnlockedColorCopyWith(_UnlockedColor value, $Res Function(_UnlockedColor) _then) = __$UnlockedColorCopyWithImpl;
@override @useResult
$Res call({
 String color, String? sourceDuo
});




}
/// @nodoc
class __$UnlockedColorCopyWithImpl<$Res>
    implements _$UnlockedColorCopyWith<$Res> {
  __$UnlockedColorCopyWithImpl(this._self, this._then);

  final _UnlockedColor _self;
  final $Res Function(_UnlockedColor) _then;

/// Create a copy of UnlockedColor
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? color = null,Object? sourceDuo = freezed,}) {
  return _then(_UnlockedColor(
color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,sourceDuo: freezed == sourceDuo ? _self.sourceDuo : sourceDuo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
