// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'matching.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DuoMember {

 String get firstName;/// Storage path of their main approved photo (Discover only).
 String? get photo; int? get age; List<String> get pronouns; String? get bio; String? get city;
/// Create a copy of DuoMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuoMemberCopyWith<DuoMember> get copyWith => _$DuoMemberCopyWithImpl<DuoMember>(this as DuoMember, _$identity);

  /// Serializes this DuoMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DuoMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DuoMember&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.photo, _this.photo) || other.photo == _this.photo)&&(identical(other.age, _this.age) || other.age == _this.age)&&const DeepCollectionEquality().equals(other.pronouns, _this.pronouns)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.city, _this.city) || other.city == _this.city));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DuoMember;
  return Object.hash(runtimeType,_this.firstName,_this.photo,_this.age,const DeepCollectionEquality().hash(_this.pronouns),_this.bio,_this.city);
}

@override
String toString() {
  final _this = this as DuoMember;
  return 'DuoMember(firstName: ${_this.firstName}, photo: ${_this.photo}, age: ${_this.age}, pronouns: ${_this.pronouns}, bio: ${_this.bio}, city: ${_this.city})';
}


}

/// @nodoc
abstract mixin class $DuoMemberCopyWith<$Res>  {
  factory $DuoMemberCopyWith(DuoMember value, $Res Function(DuoMember) _then) = _$DuoMemberCopyWithImpl;
@useResult
$Res call({
 String firstName, String? photo, int? age, List<String> pronouns, String? bio, String? city
});




}
/// @nodoc
class _$DuoMemberCopyWithImpl<$Res>
    implements $DuoMemberCopyWith<$Res> {
  _$DuoMemberCopyWithImpl(this._self, this._then);

  final DuoMember _self;
  final $Res Function(DuoMember) _then;

/// Create a copy of DuoMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? photo = freezed,Object? age = freezed,Object? pronouns = null,Object? bio = freezed,Object? city = freezed,}) {
  return _then(DuoMember(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,pronouns: null == pronouns ? _self.pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DuoMember].
extension DuoMemberPatterns on DuoMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DuoMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DuoMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DuoMember value)  $default,){
final _that = this;
switch (_that) {
case _DuoMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DuoMember value)?  $default,){
final _that = this;
switch (_that) {
case _DuoMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String firstName,  String? photo,  int? age,  List<String> pronouns,  String? bio,  String? city)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DuoMember() when $default != null:
return $default(_that.firstName,_that.photo,_that.age,_that.pronouns,_that.bio,_that.city);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String firstName,  String? photo,  int? age,  List<String> pronouns,  String? bio,  String? city)  $default,) {final _that = this;
switch (_that) {
case _DuoMember():
return $default(_that.firstName,_that.photo,_that.age,_that.pronouns,_that.bio,_that.city);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String firstName,  String? photo,  int? age,  List<String> pronouns,  String? bio,  String? city)?  $default,) {final _that = this;
switch (_that) {
case _DuoMember() when $default != null:
return $default(_that.firstName,_that.photo,_that.age,_that.pronouns,_that.bio,_that.city);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DuoMember implements DuoMember {
  const _DuoMember({required this.firstName, this.photo, this.age,  List<String> pronouns = const <String>[], this.bio, this.city}): _pronouns = pronouns;
  factory _DuoMember.fromJson(Map<String, dynamic> json) => _$DuoMemberFromJson(json);

@override final  String firstName;
/// Storage path of their main approved photo (Discover only).
@override final  String? photo;
@override final  int? age;
 final  List<String> _pronouns;
@override@JsonKey() List<String> get pronouns {
  if (_pronouns is EqualUnmodifiableListView) return _pronouns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pronouns);
}

@override final  String? bio;
@override final  String? city;

/// Create a copy of DuoMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DuoMemberCopyWith<_DuoMember> get copyWith => __$DuoMemberCopyWithImpl<_DuoMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DuoMemberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DuoMember&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.age, age) || other.age == age)&&const DeepCollectionEquality().equals(other.pronouns, _pronouns)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.city, city) || other.city == city));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,firstName,photo,age,const DeepCollectionEquality().hash(_pronouns),bio,city);
}

@override
String toString() {
    return 'DuoMember(firstName: $firstName, photo: $photo, age: $age, pronouns: $pronouns, bio: $bio, city: $city)';
}


}

/// @nodoc
abstract mixin class _$DuoMemberCopyWith<$Res> implements $DuoMemberCopyWith<$Res> {
  factory _$DuoMemberCopyWith(_DuoMember value, $Res Function(_DuoMember) _then) = __$DuoMemberCopyWithImpl;
@override @useResult
$Res call({
 String firstName, String? photo, int? age, List<String> pronouns, String? bio, String? city
});




}
/// @nodoc
class __$DuoMemberCopyWithImpl<$Res>
    implements _$DuoMemberCopyWith<$Res> {
  __$DuoMemberCopyWithImpl(this._self, this._then);

  final _DuoMember _self;
  final $Res Function(_DuoMember) _then;

/// Create a copy of DuoMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? photo = freezed,Object? age = freezed,Object? pronouns = null,Object? bio = freezed,Object? city = freezed,}) {
  return _then(_DuoMember(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,pronouns: null == pronouns ? _self._pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DiscoverDuo {

 String get duoId; String? get duoName; String get color; bool get groupHangOk; int? get distanceMiles; List<DuoMember> get members;
/// Create a copy of DiscoverDuo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverDuoCopyWith<DiscoverDuo> get copyWith => _$DiscoverDuoCopyWithImpl<DiscoverDuo>(this as DiscoverDuo, _$identity);

  /// Serializes this DiscoverDuo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiscoverDuo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverDuo&&(identical(other.duoId, _this.duoId) || other.duoId == _this.duoId)&&(identical(other.duoName, _this.duoName) || other.duoName == _this.duoName)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.groupHangOk, _this.groupHangOk) || other.groupHangOk == _this.groupHangOk)&&(identical(other.distanceMiles, _this.distanceMiles) || other.distanceMiles == _this.distanceMiles)&&const DeepCollectionEquality().equals(other.members, _this.members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiscoverDuo;
  return Object.hash(runtimeType,_this.duoId,_this.duoName,_this.color,_this.groupHangOk,_this.distanceMiles,const DeepCollectionEquality().hash(_this.members));
}

@override
String toString() {
  final _this = this as DiscoverDuo;
  return 'DiscoverDuo(duoId: ${_this.duoId}, duoName: ${_this.duoName}, color: ${_this.color}, groupHangOk: ${_this.groupHangOk}, distanceMiles: ${_this.distanceMiles}, members: ${_this.members})';
}


}

/// @nodoc
abstract mixin class $DiscoverDuoCopyWith<$Res>  {
  factory $DiscoverDuoCopyWith(DiscoverDuo value, $Res Function(DiscoverDuo) _then) = _$DiscoverDuoCopyWithImpl;
@useResult
$Res call({
 String duoId, String? duoName, String color, bool groupHangOk, int? distanceMiles, List<DuoMember> members
});




}
/// @nodoc
class _$DiscoverDuoCopyWithImpl<$Res>
    implements $DiscoverDuoCopyWith<$Res> {
  _$DiscoverDuoCopyWithImpl(this._self, this._then);

  final DiscoverDuo _self;
  final $Res Function(DiscoverDuo) _then;

/// Create a copy of DiscoverDuo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? duoId = null,Object? duoName = freezed,Object? color = null,Object? groupHangOk = null,Object? distanceMiles = freezed,Object? members = null,}) {
  return _then(DiscoverDuo(
duoId: null == duoId ? _self.duoId : duoId // ignore: cast_nullable_to_non_nullable
as String,duoName: freezed == duoName ? _self.duoName : duoName // ignore: cast_nullable_to_non_nullable
as String?,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,groupHangOk: null == groupHangOk ? _self.groupHangOk : groupHangOk // ignore: cast_nullable_to_non_nullable
as bool,distanceMiles: freezed == distanceMiles ? _self.distanceMiles : distanceMiles // ignore: cast_nullable_to_non_nullable
as int?,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<DuoMember>,
  ));
}

}


/// Adds pattern-matching-related methods to [DiscoverDuo].
extension DiscoverDuoPatterns on DiscoverDuo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiscoverDuo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiscoverDuo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiscoverDuo value)  $default,){
final _that = this;
switch (_that) {
case _DiscoverDuo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiscoverDuo value)?  $default,){
final _that = this;
switch (_that) {
case _DiscoverDuo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String duoId,  String? duoName,  String color,  bool groupHangOk,  int? distanceMiles,  List<DuoMember> members)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiscoverDuo() when $default != null:
return $default(_that.duoId,_that.duoName,_that.color,_that.groupHangOk,_that.distanceMiles,_that.members);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String duoId,  String? duoName,  String color,  bool groupHangOk,  int? distanceMiles,  List<DuoMember> members)  $default,) {final _that = this;
switch (_that) {
case _DiscoverDuo():
return $default(_that.duoId,_that.duoName,_that.color,_that.groupHangOk,_that.distanceMiles,_that.members);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String duoId,  String? duoName,  String color,  bool groupHangOk,  int? distanceMiles,  List<DuoMember> members)?  $default,) {final _that = this;
switch (_that) {
case _DiscoverDuo() when $default != null:
return $default(_that.duoId,_that.duoName,_that.color,_that.groupHangOk,_that.distanceMiles,_that.members);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiscoverDuo implements DiscoverDuo {
  const _DiscoverDuo({required this.duoId, this.duoName, required this.color, this.groupHangOk = false, this.distanceMiles,  List<DuoMember> members = const <DuoMember>[]}): _members = members;
  factory _DiscoverDuo.fromJson(Map<String, dynamic> json) => _$DiscoverDuoFromJson(json);

@override final  String duoId;
@override final  String? duoName;
@override final  String color;
@override@JsonKey() final  bool groupHangOk;
@override final  int? distanceMiles;
 final  List<DuoMember> _members;
@override@JsonKey() List<DuoMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}


/// Create a copy of DiscoverDuo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiscoverDuoCopyWith<_DiscoverDuo> get copyWith => __$DiscoverDuoCopyWithImpl<_DiscoverDuo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiscoverDuoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiscoverDuo&&(identical(other.duoId, duoId) || other.duoId == duoId)&&(identical(other.duoName, duoName) || other.duoName == duoName)&&(identical(other.color, color) || other.color == color)&&(identical(other.groupHangOk, groupHangOk) || other.groupHangOk == groupHangOk)&&(identical(other.distanceMiles, distanceMiles) || other.distanceMiles == distanceMiles)&&const DeepCollectionEquality().equals(other.members, _members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,duoId,duoName,color,groupHangOk,distanceMiles,const DeepCollectionEquality().hash(_members));
}

@override
String toString() {
    return 'DiscoverDuo(duoId: $duoId, duoName: $duoName, color: $color, groupHangOk: $groupHangOk, distanceMiles: $distanceMiles, members: $members)';
}


}

/// @nodoc
abstract mixin class _$DiscoverDuoCopyWith<$Res> implements $DiscoverDuoCopyWith<$Res> {
  factory _$DiscoverDuoCopyWith(_DiscoverDuo value, $Res Function(_DiscoverDuo) _then) = __$DiscoverDuoCopyWithImpl;
@override @useResult
$Res call({
 String duoId, String? duoName, String color, bool groupHangOk, int? distanceMiles, List<DuoMember> members
});




}
/// @nodoc
class __$DiscoverDuoCopyWithImpl<$Res>
    implements _$DiscoverDuoCopyWith<$Res> {
  __$DiscoverDuoCopyWithImpl(this._self, this._then);

  final _DiscoverDuo _self;
  final $Res Function(_DiscoverDuo) _then;

/// Create a copy of DiscoverDuo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? duoId = null,Object? duoName = freezed,Object? color = null,Object? groupHangOk = null,Object? distanceMiles = freezed,Object? members = null,}) {
  return _then(_DiscoverDuo(
duoId: null == duoId ? _self.duoId : duoId // ignore: cast_nullable_to_non_nullable
as String,duoName: freezed == duoName ? _self.duoName : duoName // ignore: cast_nullable_to_non_nullable
as String?,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,groupHangOk: null == groupHangOk ? _self.groupHangOk : groupHangOk // ignore: cast_nullable_to_non_nullable
as bool,distanceMiles: freezed == distanceMiles ? _self.distanceMiles : distanceMiles // ignore: cast_nullable_to_non_nullable
as int?,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<DuoMember>,
  ));
}


}


/// @nodoc
mixin _$DuoLike {

 String get likeId; String get fromDuo; String get likedBy; LikeStatus get status; DateTime get vetoDeadline; DateTime get createdAt; String get toDuo; String? get toDuoName; String get toDuoColor; List<DuoMember> get toDuoMembers;
/// Create a copy of DuoLike
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuoLikeCopyWith<DuoLike> get copyWith => _$DuoLikeCopyWithImpl<DuoLike>(this as DuoLike, _$identity);

  /// Serializes this DuoLike to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DuoLike;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DuoLike&&(identical(other.likeId, _this.likeId) || other.likeId == _this.likeId)&&(identical(other.fromDuo, _this.fromDuo) || other.fromDuo == _this.fromDuo)&&(identical(other.likedBy, _this.likedBy) || other.likedBy == _this.likedBy)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.vetoDeadline, _this.vetoDeadline) || other.vetoDeadline == _this.vetoDeadline)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.toDuo, _this.toDuo) || other.toDuo == _this.toDuo)&&(identical(other.toDuoName, _this.toDuoName) || other.toDuoName == _this.toDuoName)&&(identical(other.toDuoColor, _this.toDuoColor) || other.toDuoColor == _this.toDuoColor)&&const DeepCollectionEquality().equals(other.toDuoMembers, _this.toDuoMembers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DuoLike;
  return Object.hash(runtimeType,_this.likeId,_this.fromDuo,_this.likedBy,_this.status,_this.vetoDeadline,_this.createdAt,_this.toDuo,_this.toDuoName,_this.toDuoColor,const DeepCollectionEquality().hash(_this.toDuoMembers));
}

@override
String toString() {
  final _this = this as DuoLike;
  return 'DuoLike(likeId: ${_this.likeId}, fromDuo: ${_this.fromDuo}, likedBy: ${_this.likedBy}, status: ${_this.status}, vetoDeadline: ${_this.vetoDeadline}, createdAt: ${_this.createdAt}, toDuo: ${_this.toDuo}, toDuoName: ${_this.toDuoName}, toDuoColor: ${_this.toDuoColor}, toDuoMembers: ${_this.toDuoMembers})';
}


}

/// @nodoc
abstract mixin class $DuoLikeCopyWith<$Res>  {
  factory $DuoLikeCopyWith(DuoLike value, $Res Function(DuoLike) _then) = _$DuoLikeCopyWithImpl;
@useResult
$Res call({
 String likeId, String fromDuo, String likedBy, LikeStatus status, DateTime vetoDeadline, DateTime createdAt, String toDuo, String? toDuoName, String toDuoColor, List<DuoMember> toDuoMembers
});




}
/// @nodoc
class _$DuoLikeCopyWithImpl<$Res>
    implements $DuoLikeCopyWith<$Res> {
  _$DuoLikeCopyWithImpl(this._self, this._then);

  final DuoLike _self;
  final $Res Function(DuoLike) _then;

/// Create a copy of DuoLike
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? likeId = null,Object? fromDuo = null,Object? likedBy = null,Object? status = null,Object? vetoDeadline = null,Object? createdAt = null,Object? toDuo = null,Object? toDuoName = freezed,Object? toDuoColor = null,Object? toDuoMembers = null,}) {
  return _then(DuoLike(
likeId: null == likeId ? _self.likeId : likeId // ignore: cast_nullable_to_non_nullable
as String,fromDuo: null == fromDuo ? _self.fromDuo : fromDuo // ignore: cast_nullable_to_non_nullable
as String,likedBy: null == likedBy ? _self.likedBy : likedBy // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LikeStatus,vetoDeadline: null == vetoDeadline ? _self.vetoDeadline : vetoDeadline // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,toDuo: null == toDuo ? _self.toDuo : toDuo // ignore: cast_nullable_to_non_nullable
as String,toDuoName: freezed == toDuoName ? _self.toDuoName : toDuoName // ignore: cast_nullable_to_non_nullable
as String?,toDuoColor: null == toDuoColor ? _self.toDuoColor : toDuoColor // ignore: cast_nullable_to_non_nullable
as String,toDuoMembers: null == toDuoMembers ? _self.toDuoMembers : toDuoMembers // ignore: cast_nullable_to_non_nullable
as List<DuoMember>,
  ));
}

}


/// Adds pattern-matching-related methods to [DuoLike].
extension DuoLikePatterns on DuoLike {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DuoLike value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DuoLike() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DuoLike value)  $default,){
final _that = this;
switch (_that) {
case _DuoLike():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DuoLike value)?  $default,){
final _that = this;
switch (_that) {
case _DuoLike() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String likeId,  String fromDuo,  String likedBy,  LikeStatus status,  DateTime vetoDeadline,  DateTime createdAt,  String toDuo,  String? toDuoName,  String toDuoColor,  List<DuoMember> toDuoMembers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DuoLike() when $default != null:
return $default(_that.likeId,_that.fromDuo,_that.likedBy,_that.status,_that.vetoDeadline,_that.createdAt,_that.toDuo,_that.toDuoName,_that.toDuoColor,_that.toDuoMembers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String likeId,  String fromDuo,  String likedBy,  LikeStatus status,  DateTime vetoDeadline,  DateTime createdAt,  String toDuo,  String? toDuoName,  String toDuoColor,  List<DuoMember> toDuoMembers)  $default,) {final _that = this;
switch (_that) {
case _DuoLike():
return $default(_that.likeId,_that.fromDuo,_that.likedBy,_that.status,_that.vetoDeadline,_that.createdAt,_that.toDuo,_that.toDuoName,_that.toDuoColor,_that.toDuoMembers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String likeId,  String fromDuo,  String likedBy,  LikeStatus status,  DateTime vetoDeadline,  DateTime createdAt,  String toDuo,  String? toDuoName,  String toDuoColor,  List<DuoMember> toDuoMembers)?  $default,) {final _that = this;
switch (_that) {
case _DuoLike() when $default != null:
return $default(_that.likeId,_that.fromDuo,_that.likedBy,_that.status,_that.vetoDeadline,_that.createdAt,_that.toDuo,_that.toDuoName,_that.toDuoColor,_that.toDuoMembers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DuoLike extends DuoLike {
  const _DuoLike({required this.likeId, required this.fromDuo, required this.likedBy, required this.status, required this.vetoDeadline, required this.createdAt, required this.toDuo, this.toDuoName, required this.toDuoColor,  List<DuoMember> toDuoMembers = const <DuoMember>[]}): _toDuoMembers = toDuoMembers,super._();
  factory _DuoLike.fromJson(Map<String, dynamic> json) => _$DuoLikeFromJson(json);

@override final  String likeId;
@override final  String fromDuo;
@override final  String likedBy;
@override final  LikeStatus status;
@override final  DateTime vetoDeadline;
@override final  DateTime createdAt;
@override final  String toDuo;
@override final  String? toDuoName;
@override final  String toDuoColor;
 final  List<DuoMember> _toDuoMembers;
@override@JsonKey() List<DuoMember> get toDuoMembers {
  if (_toDuoMembers is EqualUnmodifiableListView) return _toDuoMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_toDuoMembers);
}


/// Create a copy of DuoLike
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DuoLikeCopyWith<_DuoLike> get copyWith => __$DuoLikeCopyWithImpl<_DuoLike>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DuoLikeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DuoLike&&(identical(other.likeId, likeId) || other.likeId == likeId)&&(identical(other.fromDuo, fromDuo) || other.fromDuo == fromDuo)&&(identical(other.likedBy, likedBy) || other.likedBy == likedBy)&&(identical(other.status, status) || other.status == status)&&(identical(other.vetoDeadline, vetoDeadline) || other.vetoDeadline == vetoDeadline)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.toDuo, toDuo) || other.toDuo == toDuo)&&(identical(other.toDuoName, toDuoName) || other.toDuoName == toDuoName)&&(identical(other.toDuoColor, toDuoColor) || other.toDuoColor == toDuoColor)&&const DeepCollectionEquality().equals(other.toDuoMembers, _toDuoMembers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,likeId,fromDuo,likedBy,status,vetoDeadline,createdAt,toDuo,toDuoName,toDuoColor,const DeepCollectionEquality().hash(_toDuoMembers));
}

@override
String toString() {
    return 'DuoLike(likeId: $likeId, fromDuo: $fromDuo, likedBy: $likedBy, status: $status, vetoDeadline: $vetoDeadline, createdAt: $createdAt, toDuo: $toDuo, toDuoName: $toDuoName, toDuoColor: $toDuoColor, toDuoMembers: $toDuoMembers)';
}


}

/// @nodoc
abstract mixin class _$DuoLikeCopyWith<$Res> implements $DuoLikeCopyWith<$Res> {
  factory _$DuoLikeCopyWith(_DuoLike value, $Res Function(_DuoLike) _then) = __$DuoLikeCopyWithImpl;
@override @useResult
$Res call({
 String likeId, String fromDuo, String likedBy, LikeStatus status, DateTime vetoDeadline, DateTime createdAt, String toDuo, String? toDuoName, String toDuoColor, List<DuoMember> toDuoMembers
});




}
/// @nodoc
class __$DuoLikeCopyWithImpl<$Res>
    implements _$DuoLikeCopyWith<$Res> {
  __$DuoLikeCopyWithImpl(this._self, this._then);

  final _DuoLike _self;
  final $Res Function(_DuoLike) _then;

/// Create a copy of DuoLike
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? likeId = null,Object? fromDuo = null,Object? likedBy = null,Object? status = null,Object? vetoDeadline = null,Object? createdAt = null,Object? toDuo = null,Object? toDuoName = freezed,Object? toDuoColor = null,Object? toDuoMembers = null,}) {
  return _then(_DuoLike(
likeId: null == likeId ? _self.likeId : likeId // ignore: cast_nullable_to_non_nullable
as String,fromDuo: null == fromDuo ? _self.fromDuo : fromDuo // ignore: cast_nullable_to_non_nullable
as String,likedBy: null == likedBy ? _self.likedBy : likedBy // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LikeStatus,vetoDeadline: null == vetoDeadline ? _self.vetoDeadline : vetoDeadline // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,toDuo: null == toDuo ? _self.toDuo : toDuo // ignore: cast_nullable_to_non_nullable
as String,toDuoName: freezed == toDuoName ? _self.toDuoName : toDuoName // ignore: cast_nullable_to_non_nullable
as String?,toDuoColor: null == toDuoColor ? _self.toDuoColor : toDuoColor // ignore: cast_nullable_to_non_nullable
as String,toDuoMembers: null == toDuoMembers ? _self._toDuoMembers : toDuoMembers // ignore: cast_nullable_to_non_nullable
as List<DuoMember>,
  ));
}


}

/// @nodoc
mixin _$DuoMatch {

 String get id; MyDuo get myDuo; Duo get theirDuo; List<Profile> get theirMembers;/// The chat color: the named mix, or the shared duo color when both duos chose the same one.
 String get mixColor; DateTime get createdAt;/// This match is what unlocked [mixColor] for me (false if I already had it, or for a same-color match).
 bool get unlockedMixForMe;
/// Create a copy of DuoMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuoMatchCopyWith<DuoMatch> get copyWith => _$DuoMatchCopyWithImpl<DuoMatch>(this as DuoMatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DuoMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DuoMatch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.myDuo, _this.myDuo) || other.myDuo == _this.myDuo)&&(identical(other.theirDuo, _this.theirDuo) || other.theirDuo == _this.theirDuo)&&const DeepCollectionEquality().equals(other.theirMembers, _this.theirMembers)&&(identical(other.mixColor, _this.mixColor) || other.mixColor == _this.mixColor)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.unlockedMixForMe, _this.unlockedMixForMe) || other.unlockedMixForMe == _this.unlockedMixForMe));
}


@override
int get hashCode {
  final _this = this as DuoMatch;
  return Object.hash(runtimeType,_this.id,_this.myDuo,_this.theirDuo,const DeepCollectionEquality().hash(_this.theirMembers),_this.mixColor,_this.createdAt,_this.unlockedMixForMe);
}

@override
String toString() {
  final _this = this as DuoMatch;
  return 'DuoMatch(id: ${_this.id}, myDuo: ${_this.myDuo}, theirDuo: ${_this.theirDuo}, theirMembers: ${_this.theirMembers}, mixColor: ${_this.mixColor}, createdAt: ${_this.createdAt}, unlockedMixForMe: ${_this.unlockedMixForMe})';
}


}

/// @nodoc
abstract mixin class $DuoMatchCopyWith<$Res>  {
  factory $DuoMatchCopyWith(DuoMatch value, $Res Function(DuoMatch) _then) = _$DuoMatchCopyWithImpl;
@useResult
$Res call({
 String id, MyDuo myDuo, Duo theirDuo, List<Profile> theirMembers, String mixColor, DateTime createdAt, bool unlockedMixForMe
});


$MyDuoCopyWith<$Res> get myDuo;$DuoCopyWith<$Res> get theirDuo;

}
/// @nodoc
class _$DuoMatchCopyWithImpl<$Res>
    implements $DuoMatchCopyWith<$Res> {
  _$DuoMatchCopyWithImpl(this._self, this._then);

  final DuoMatch _self;
  final $Res Function(DuoMatch) _then;

/// Create a copy of DuoMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? myDuo = null,Object? theirDuo = null,Object? theirMembers = null,Object? mixColor = null,Object? createdAt = null,Object? unlockedMixForMe = null,}) {
  return _then(DuoMatch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,myDuo: null == myDuo ? _self.myDuo : myDuo // ignore: cast_nullable_to_non_nullable
as MyDuo,theirDuo: null == theirDuo ? _self.theirDuo : theirDuo // ignore: cast_nullable_to_non_nullable
as Duo,theirMembers: null == theirMembers ? _self.theirMembers : theirMembers // ignore: cast_nullable_to_non_nullable
as List<Profile>,mixColor: null == mixColor ? _self.mixColor : mixColor // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,unlockedMixForMe: null == unlockedMixForMe ? _self.unlockedMixForMe : unlockedMixForMe // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of DuoMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyDuoCopyWith<$Res> get myDuo {
  
  return $MyDuoCopyWith<$Res>(_self.myDuo, (value) {
    return _then(_self.copyWith(myDuo: value));
  });
}/// Create a copy of DuoMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DuoCopyWith<$Res> get theirDuo {
  
  return $DuoCopyWith<$Res>(_self.theirDuo, (value) {
    return _then(_self.copyWith(theirDuo: value));
  });
}
}


/// Adds pattern-matching-related methods to [DuoMatch].
extension DuoMatchPatterns on DuoMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DuoMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DuoMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DuoMatch value)  $default,){
final _that = this;
switch (_that) {
case _DuoMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DuoMatch value)?  $default,){
final _that = this;
switch (_that) {
case _DuoMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  MyDuo myDuo,  Duo theirDuo,  List<Profile> theirMembers,  String mixColor,  DateTime createdAt,  bool unlockedMixForMe)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DuoMatch() when $default != null:
return $default(_that.id,_that.myDuo,_that.theirDuo,_that.theirMembers,_that.mixColor,_that.createdAt,_that.unlockedMixForMe);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  MyDuo myDuo,  Duo theirDuo,  List<Profile> theirMembers,  String mixColor,  DateTime createdAt,  bool unlockedMixForMe)  $default,) {final _that = this;
switch (_that) {
case _DuoMatch():
return $default(_that.id,_that.myDuo,_that.theirDuo,_that.theirMembers,_that.mixColor,_that.createdAt,_that.unlockedMixForMe);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  MyDuo myDuo,  Duo theirDuo,  List<Profile> theirMembers,  String mixColor,  DateTime createdAt,  bool unlockedMixForMe)?  $default,) {final _that = this;
switch (_that) {
case _DuoMatch() when $default != null:
return $default(_that.id,_that.myDuo,_that.theirDuo,_that.theirMembers,_that.mixColor,_that.createdAt,_that.unlockedMixForMe);case _:
  return null;

}
}

}

/// @nodoc


class _DuoMatch implements DuoMatch {
  const _DuoMatch({required this.id, required this.myDuo, required this.theirDuo,  List<Profile> theirMembers = const <Profile>[], required this.mixColor, required this.createdAt, this.unlockedMixForMe = false}): _theirMembers = theirMembers;
  

@override final  String id;
@override final  MyDuo myDuo;
@override final  Duo theirDuo;
 final  List<Profile> _theirMembers;
@override@JsonKey() List<Profile> get theirMembers {
  if (_theirMembers is EqualUnmodifiableListView) return _theirMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_theirMembers);
}

/// The chat color: the named mix, or the shared duo color when both duos chose the same one.
@override final  String mixColor;
@override final  DateTime createdAt;
/// This match is what unlocked [mixColor] for me (false if I already had it, or for a same-color match).
@override@JsonKey() final  bool unlockedMixForMe;

/// Create a copy of DuoMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DuoMatchCopyWith<_DuoMatch> get copyWith => __$DuoMatchCopyWithImpl<_DuoMatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DuoMatch&&(identical(other.id, id) || other.id == id)&&(identical(other.myDuo, myDuo) || other.myDuo == myDuo)&&(identical(other.theirDuo, theirDuo) || other.theirDuo == theirDuo)&&const DeepCollectionEquality().equals(other.theirMembers, _theirMembers)&&(identical(other.mixColor, mixColor) || other.mixColor == mixColor)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.unlockedMixForMe, unlockedMixForMe) || other.unlockedMixForMe == unlockedMixForMe));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,myDuo,theirDuo,const DeepCollectionEquality().hash(_theirMembers),mixColor,createdAt,unlockedMixForMe);
}

@override
String toString() {
    return 'DuoMatch(id: $id, myDuo: $myDuo, theirDuo: $theirDuo, theirMembers: $theirMembers, mixColor: $mixColor, createdAt: $createdAt, unlockedMixForMe: $unlockedMixForMe)';
}


}

/// @nodoc
abstract mixin class _$DuoMatchCopyWith<$Res> implements $DuoMatchCopyWith<$Res> {
  factory _$DuoMatchCopyWith(_DuoMatch value, $Res Function(_DuoMatch) _then) = __$DuoMatchCopyWithImpl;
@override @useResult
$Res call({
 String id, MyDuo myDuo, Duo theirDuo, List<Profile> theirMembers, String mixColor, DateTime createdAt, bool unlockedMixForMe
});


@override $MyDuoCopyWith<$Res> get myDuo;@override $DuoCopyWith<$Res> get theirDuo;

}
/// @nodoc
class __$DuoMatchCopyWithImpl<$Res>
    implements _$DuoMatchCopyWith<$Res> {
  __$DuoMatchCopyWithImpl(this._self, this._then);

  final _DuoMatch _self;
  final $Res Function(_DuoMatch) _then;

/// Create a copy of DuoMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? myDuo = null,Object? theirDuo = null,Object? theirMembers = null,Object? mixColor = null,Object? createdAt = null,Object? unlockedMixForMe = null,}) {
  return _then(_DuoMatch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,myDuo: null == myDuo ? _self.myDuo : myDuo // ignore: cast_nullable_to_non_nullable
as MyDuo,theirDuo: null == theirDuo ? _self.theirDuo : theirDuo // ignore: cast_nullable_to_non_nullable
as Duo,theirMembers: null == theirMembers ? _self._theirMembers : theirMembers // ignore: cast_nullable_to_non_nullable
as List<Profile>,mixColor: null == mixColor ? _self.mixColor : mixColor // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,unlockedMixForMe: null == unlockedMixForMe ? _self.unlockedMixForMe : unlockedMixForMe // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of DuoMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyDuoCopyWith<$Res> get myDuo {
  
  return $MyDuoCopyWith<$Res>(_self.myDuo, (value) {
    return _then(_self.copyWith(myDuo: value));
  });
}/// Create a copy of DuoMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DuoCopyWith<$Res> get theirDuo {
  
  return $DuoCopyWith<$Res>(_self.theirDuo, (value) {
    return _then(_self.copyWith(theirDuo: value));
  });
}
}

// dart format on
