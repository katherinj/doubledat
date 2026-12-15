// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Profile {

 String get id; String get firstName; List<String> get pronouns; List<String> get genderIdentity; List<String> get interestedIn; int get ageMin; int get ageMax; String? get bio; String? get city; String get backgroundColor; bool get showOrientation;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);

  /// Serializes this Profile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Profile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&const DeepCollectionEquality().equals(other.pronouns, _this.pronouns)&&const DeepCollectionEquality().equals(other.genderIdentity, _this.genderIdentity)&&const DeepCollectionEquality().equals(other.interestedIn, _this.interestedIn)&&(identical(other.ageMin, _this.ageMin) || other.ageMin == _this.ageMin)&&(identical(other.ageMax, _this.ageMax) || other.ageMax == _this.ageMax)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.backgroundColor, _this.backgroundColor) || other.backgroundColor == _this.backgroundColor)&&(identical(other.showOrientation, _this.showOrientation) || other.showOrientation == _this.showOrientation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Profile;
  return Object.hash(runtimeType,_this.id,_this.firstName,const DeepCollectionEquality().hash(_this.pronouns),const DeepCollectionEquality().hash(_this.genderIdentity),const DeepCollectionEquality().hash(_this.interestedIn),_this.ageMin,_this.ageMax,_this.bio,_this.city,_this.backgroundColor,_this.showOrientation);
}

@override
String toString() {
  final _this = this as Profile;
  return 'Profile(id: ${_this.id}, firstName: ${_this.firstName}, pronouns: ${_this.pronouns}, genderIdentity: ${_this.genderIdentity}, interestedIn: ${_this.interestedIn}, ageMin: ${_this.ageMin}, ageMax: ${_this.ageMax}, bio: ${_this.bio}, city: ${_this.city}, backgroundColor: ${_this.backgroundColor}, showOrientation: ${_this.showOrientation})';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 String id, String firstName, List<String> pronouns, List<String> genderIdentity, List<String> interestedIn, int ageMin, int ageMax, String? bio, String? city, String backgroundColor, bool showOrientation
});




}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? pronouns = null,Object? genderIdentity = null,Object? interestedIn = null,Object? ageMin = null,Object? ageMax = null,Object? bio = freezed,Object? city = freezed,Object? backgroundColor = null,Object? showOrientation = null,}) {
  return _then(Profile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,pronouns: null == pronouns ? _self.pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,genderIdentity: null == genderIdentity ? _self.genderIdentity : genderIdentity // ignore: cast_nullable_to_non_nullable
as List<String>,interestedIn: null == interestedIn ? _self.interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<String>,ageMin: null == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int,ageMax: null == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,backgroundColor: null == backgroundColor ? _self.backgroundColor : backgroundColor // ignore: cast_nullable_to_non_nullable
as String,showOrientation: null == showOrientation ? _self.showOrientation : showOrientation // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Profile].
extension ProfilePatterns on Profile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Profile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Profile value)  $default,){
final _that = this;
switch (_that) {
case _Profile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Profile value)?  $default,){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String firstName,  List<String> pronouns,  List<String> genderIdentity,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio,  String? city,  String backgroundColor,  bool showOrientation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.id,_that.firstName,_that.pronouns,_that.genderIdentity,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio,_that.city,_that.backgroundColor,_that.showOrientation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String firstName,  List<String> pronouns,  List<String> genderIdentity,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio,  String? city,  String backgroundColor,  bool showOrientation)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.id,_that.firstName,_that.pronouns,_that.genderIdentity,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio,_that.city,_that.backgroundColor,_that.showOrientation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String firstName,  List<String> pronouns,  List<String> genderIdentity,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio,  String? city,  String backgroundColor,  bool showOrientation)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.id,_that.firstName,_that.pronouns,_that.genderIdentity,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio,_that.city,_that.backgroundColor,_that.showOrientation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Profile implements Profile {
  const _Profile({required this.id, required this.firstName,  List<String> pronouns = const <String>[],  List<String> genderIdentity = const <String>[],  List<String> interestedIn = const <String>[], this.ageMin = 18, this.ageMax = 99, this.bio, this.city, this.backgroundColor = 'white', this.showOrientation = false}): _pronouns = pronouns,_genderIdentity = genderIdentity,_interestedIn = interestedIn;
  factory _Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);

@override final  String id;
@override final  String firstName;
 final  List<String> _pronouns;
@override@JsonKey() List<String> get pronouns {
  if (_pronouns is EqualUnmodifiableListView) return _pronouns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pronouns);
}

 final  List<String> _genderIdentity;
@override@JsonKey() List<String> get genderIdentity {
  if (_genderIdentity is EqualUnmodifiableListView) return _genderIdentity;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_genderIdentity);
}

 final  List<String> _interestedIn;
@override@JsonKey() List<String> get interestedIn {
  if (_interestedIn is EqualUnmodifiableListView) return _interestedIn;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interestedIn);
}

@override@JsonKey() final  int ageMin;
@override@JsonKey() final  int ageMax;
@override final  String? bio;
@override final  String? city;
@override@JsonKey() final  String backgroundColor;
@override@JsonKey() final  bool showOrientation;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&const DeepCollectionEquality().equals(other.pronouns, _pronouns)&&const DeepCollectionEquality().equals(other.genderIdentity, _genderIdentity)&&const DeepCollectionEquality().equals(other.interestedIn, _interestedIn)&&(identical(other.ageMin, ageMin) || other.ageMin == ageMin)&&(identical(other.ageMax, ageMax) || other.ageMax == ageMax)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.city, city) || other.city == city)&&(identical(other.backgroundColor, backgroundColor) || other.backgroundColor == backgroundColor)&&(identical(other.showOrientation, showOrientation) || other.showOrientation == showOrientation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,const DeepCollectionEquality().hash(_pronouns),const DeepCollectionEquality().hash(_genderIdentity),const DeepCollectionEquality().hash(_interestedIn),ageMin,ageMax,bio,city,backgroundColor,showOrientation);
}

@override
String toString() {
    return 'Profile(id: $id, firstName: $firstName, pronouns: $pronouns, genderIdentity: $genderIdentity, interestedIn: $interestedIn, ageMin: $ageMin, ageMax: $ageMax, bio: $bio, city: $city, backgroundColor: $backgroundColor, showOrientation: $showOrientation)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String firstName, List<String> pronouns, List<String> genderIdentity, List<String> interestedIn, int ageMin, int ageMax, String? bio, String? city, String backgroundColor, bool showOrientation
});




}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? pronouns = null,Object? genderIdentity = null,Object? interestedIn = null,Object? ageMin = null,Object? ageMax = null,Object? bio = freezed,Object? city = freezed,Object? backgroundColor = null,Object? showOrientation = null,}) {
  return _then(_Profile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,pronouns: null == pronouns ? _self._pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,genderIdentity: null == genderIdentity ? _self._genderIdentity : genderIdentity // ignore: cast_nullable_to_non_nullable
as List<String>,interestedIn: null == interestedIn ? _self._interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<String>,ageMin: null == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int,ageMax: null == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,backgroundColor: null == backgroundColor ? _self.backgroundColor : backgroundColor // ignore: cast_nullable_to_non_nullable
as String,showOrientation: null == showOrientation ? _self.showOrientation : showOrientation // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ProfileDraft {

 String get firstName; DateTime get birthdate; List<String> get pronouns; List<String> get genderIdentity; List<String> get interestedIn; int get ageMin; int get ageMax; String? get bio;
/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileDraftCopyWith<ProfileDraft> get copyWith => _$ProfileDraftCopyWithImpl<ProfileDraft>(this as ProfileDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileDraft&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.birthdate, _this.birthdate) || other.birthdate == _this.birthdate)&&const DeepCollectionEquality().equals(other.pronouns, _this.pronouns)&&const DeepCollectionEquality().equals(other.genderIdentity, _this.genderIdentity)&&const DeepCollectionEquality().equals(other.interestedIn, _this.interestedIn)&&(identical(other.ageMin, _this.ageMin) || other.ageMin == _this.ageMin)&&(identical(other.ageMax, _this.ageMax) || other.ageMax == _this.ageMax)&&(identical(other.bio, _this.bio) || other.bio == _this.bio));
}


@override
int get hashCode {
  final _this = this as ProfileDraft;
  return Object.hash(runtimeType,_this.firstName,_this.birthdate,const DeepCollectionEquality().hash(_this.pronouns),const DeepCollectionEquality().hash(_this.genderIdentity),const DeepCollectionEquality().hash(_this.interestedIn),_this.ageMin,_this.ageMax,_this.bio);
}

@override
String toString() {
  final _this = this as ProfileDraft;
  return 'ProfileDraft(firstName: ${_this.firstName}, birthdate: ${_this.birthdate}, pronouns: ${_this.pronouns}, genderIdentity: ${_this.genderIdentity}, interestedIn: ${_this.interestedIn}, ageMin: ${_this.ageMin}, ageMax: ${_this.ageMax}, bio: ${_this.bio})';
}


}

/// @nodoc
abstract mixin class $ProfileDraftCopyWith<$Res>  {
  factory $ProfileDraftCopyWith(ProfileDraft value, $Res Function(ProfileDraft) _then) = _$ProfileDraftCopyWithImpl;
@useResult
$Res call({
 String firstName, DateTime birthdate, List<String> pronouns, List<String> genderIdentity, List<String> interestedIn, int ageMin, int ageMax, String? bio
});




}
/// @nodoc
class _$ProfileDraftCopyWithImpl<$Res>
    implements $ProfileDraftCopyWith<$Res> {
  _$ProfileDraftCopyWithImpl(this._self, this._then);

  final ProfileDraft _self;
  final $Res Function(ProfileDraft) _then;

/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? birthdate = null,Object? pronouns = null,Object? genderIdentity = null,Object? interestedIn = null,Object? ageMin = null,Object? ageMax = null,Object? bio = freezed,}) {
  return _then(ProfileDraft(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,birthdate: null == birthdate ? _self.birthdate : birthdate // ignore: cast_nullable_to_non_nullable
as DateTime,pronouns: null == pronouns ? _self.pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,genderIdentity: null == genderIdentity ? _self.genderIdentity : genderIdentity // ignore: cast_nullable_to_non_nullable
as List<String>,interestedIn: null == interestedIn ? _self.interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<String>,ageMin: null == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int,ageMax: null == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileDraft].
extension ProfileDraftPatterns on ProfileDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileDraft value)  $default,){
final _that = this;
switch (_that) {
case _ProfileDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String firstName,  DateTime birthdate,  List<String> pronouns,  List<String> genderIdentity,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileDraft() when $default != null:
return $default(_that.firstName,_that.birthdate,_that.pronouns,_that.genderIdentity,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String firstName,  DateTime birthdate,  List<String> pronouns,  List<String> genderIdentity,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio)  $default,) {final _that = this;
switch (_that) {
case _ProfileDraft():
return $default(_that.firstName,_that.birthdate,_that.pronouns,_that.genderIdentity,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String firstName,  DateTime birthdate,  List<String> pronouns,  List<String> genderIdentity,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio)?  $default,) {final _that = this;
switch (_that) {
case _ProfileDraft() when $default != null:
return $default(_that.firstName,_that.birthdate,_that.pronouns,_that.genderIdentity,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileDraft implements ProfileDraft {
  const _ProfileDraft({required this.firstName, required this.birthdate, required  List<String> pronouns, required  List<String> genderIdentity, required  List<String> interestedIn, required this.ageMin, required this.ageMax, this.bio}): _pronouns = pronouns,_genderIdentity = genderIdentity,_interestedIn = interestedIn;
  

@override final  String firstName;
@override final  DateTime birthdate;
 final  List<String> _pronouns;
@override List<String> get pronouns {
  if (_pronouns is EqualUnmodifiableListView) return _pronouns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pronouns);
}

 final  List<String> _genderIdentity;
@override List<String> get genderIdentity {
  if (_genderIdentity is EqualUnmodifiableListView) return _genderIdentity;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_genderIdentity);
}

 final  List<String> _interestedIn;
@override List<String> get interestedIn {
  if (_interestedIn is EqualUnmodifiableListView) return _interestedIn;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interestedIn);
}

@override final  int ageMin;
@override final  int ageMax;
@override final  String? bio;

/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileDraftCopyWith<_ProfileDraft> get copyWith => __$ProfileDraftCopyWithImpl<_ProfileDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileDraft&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.birthdate, birthdate) || other.birthdate == birthdate)&&const DeepCollectionEquality().equals(other.pronouns, _pronouns)&&const DeepCollectionEquality().equals(other.genderIdentity, _genderIdentity)&&const DeepCollectionEquality().equals(other.interestedIn, _interestedIn)&&(identical(other.ageMin, ageMin) || other.ageMin == ageMin)&&(identical(other.ageMax, ageMax) || other.ageMax == ageMax)&&(identical(other.bio, bio) || other.bio == bio));
}


@override
int get hashCode {
    return Object.hash(runtimeType,firstName,birthdate,const DeepCollectionEquality().hash(_pronouns),const DeepCollectionEquality().hash(_genderIdentity),const DeepCollectionEquality().hash(_interestedIn),ageMin,ageMax,bio);
}

@override
String toString() {
    return 'ProfileDraft(firstName: $firstName, birthdate: $birthdate, pronouns: $pronouns, genderIdentity: $genderIdentity, interestedIn: $interestedIn, ageMin: $ageMin, ageMax: $ageMax, bio: $bio)';
}


}

/// @nodoc
abstract mixin class _$ProfileDraftCopyWith<$Res> implements $ProfileDraftCopyWith<$Res> {
  factory _$ProfileDraftCopyWith(_ProfileDraft value, $Res Function(_ProfileDraft) _then) = __$ProfileDraftCopyWithImpl;
@override @useResult
$Res call({
 String firstName, DateTime birthdate, List<String> pronouns, List<String> genderIdentity, List<String> interestedIn, int ageMin, int ageMax, String? bio
});




}
/// @nodoc
class __$ProfileDraftCopyWithImpl<$Res>
    implements _$ProfileDraftCopyWith<$Res> {
  __$ProfileDraftCopyWithImpl(this._self, this._then);

  final _ProfileDraft _self;
  final $Res Function(_ProfileDraft) _then;

/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? birthdate = null,Object? pronouns = null,Object? genderIdentity = null,Object? interestedIn = null,Object? ageMin = null,Object? ageMax = null,Object? bio = freezed,}) {
  return _then(_ProfileDraft(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,birthdate: null == birthdate ? _self.birthdate : birthdate // ignore: cast_nullable_to_non_nullable
as DateTime,pronouns: null == pronouns ? _self._pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,genderIdentity: null == genderIdentity ? _self._genderIdentity : genderIdentity // ignore: cast_nullable_to_non_nullable
as List<String>,interestedIn: null == interestedIn ? _self._interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<String>,ageMin: null == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int,ageMax: null == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ProfileEdit {

 String get firstName; List<String> get pronouns; List<String> get genderIdentity; List<String> get interestedIn; int get ageMin; int get ageMax; String? get bio;
/// Create a copy of ProfileEdit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileEditCopyWith<ProfileEdit> get copyWith => _$ProfileEditCopyWithImpl<ProfileEdit>(this as ProfileEdit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileEdit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileEdit&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&const DeepCollectionEquality().equals(other.pronouns, _this.pronouns)&&const DeepCollectionEquality().equals(other.genderIdentity, _this.genderIdentity)&&const DeepCollectionEquality().equals(other.interestedIn, _this.interestedIn)&&(identical(other.ageMin, _this.ageMin) || other.ageMin == _this.ageMin)&&(identical(other.ageMax, _this.ageMax) || other.ageMax == _this.ageMax)&&(identical(other.bio, _this.bio) || other.bio == _this.bio));
}


@override
int get hashCode {
  final _this = this as ProfileEdit;
  return Object.hash(runtimeType,_this.firstName,const DeepCollectionEquality().hash(_this.pronouns),const DeepCollectionEquality().hash(_this.genderIdentity),const DeepCollectionEquality().hash(_this.interestedIn),_this.ageMin,_this.ageMax,_this.bio);
}

@override
String toString() {
  final _this = this as ProfileEdit;
  return 'ProfileEdit(firstName: ${_this.firstName}, pronouns: ${_this.pronouns}, genderIdentity: ${_this.genderIdentity}, interestedIn: ${_this.interestedIn}, ageMin: ${_this.ageMin}, ageMax: ${_this.ageMax}, bio: ${_this.bio})';
}


}

/// @nodoc
abstract mixin class $ProfileEditCopyWith<$Res>  {
  factory $ProfileEditCopyWith(ProfileEdit value, $Res Function(ProfileEdit) _then) = _$ProfileEditCopyWithImpl;
@useResult
$Res call({
 String firstName, List<String> pronouns, List<String> genderIdentity, List<String> interestedIn, int ageMin, int ageMax, String? bio
});




}
/// @nodoc
class _$ProfileEditCopyWithImpl<$Res>
    implements $ProfileEditCopyWith<$Res> {
  _$ProfileEditCopyWithImpl(this._self, this._then);

  final ProfileEdit _self;
  final $Res Function(ProfileEdit) _then;

/// Create a copy of ProfileEdit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? pronouns = null,Object? genderIdentity = null,Object? interestedIn = null,Object? ageMin = null,Object? ageMax = null,Object? bio = freezed,}) {
  return _then(ProfileEdit(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,pronouns: null == pronouns ? _self.pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,genderIdentity: null == genderIdentity ? _self.genderIdentity : genderIdentity // ignore: cast_nullable_to_non_nullable
as List<String>,interestedIn: null == interestedIn ? _self.interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<String>,ageMin: null == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int,ageMax: null == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileEdit].
extension ProfileEditPatterns on ProfileEdit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileEdit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileEdit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileEdit value)  $default,){
final _that = this;
switch (_that) {
case _ProfileEdit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileEdit value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileEdit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String firstName,  List<String> pronouns,  List<String> genderIdentity,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileEdit() when $default != null:
return $default(_that.firstName,_that.pronouns,_that.genderIdentity,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String firstName,  List<String> pronouns,  List<String> genderIdentity,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio)  $default,) {final _that = this;
switch (_that) {
case _ProfileEdit():
return $default(_that.firstName,_that.pronouns,_that.genderIdentity,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String firstName,  List<String> pronouns,  List<String> genderIdentity,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio)?  $default,) {final _that = this;
switch (_that) {
case _ProfileEdit() when $default != null:
return $default(_that.firstName,_that.pronouns,_that.genderIdentity,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileEdit implements ProfileEdit {
  const _ProfileEdit({required this.firstName, required  List<String> pronouns, required  List<String> genderIdentity, required  List<String> interestedIn, required this.ageMin, required this.ageMax, this.bio}): _pronouns = pronouns,_genderIdentity = genderIdentity,_interestedIn = interestedIn;
  

@override final  String firstName;
 final  List<String> _pronouns;
@override List<String> get pronouns {
  if (_pronouns is EqualUnmodifiableListView) return _pronouns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pronouns);
}

 final  List<String> _genderIdentity;
@override List<String> get genderIdentity {
  if (_genderIdentity is EqualUnmodifiableListView) return _genderIdentity;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_genderIdentity);
}

 final  List<String> _interestedIn;
@override List<String> get interestedIn {
  if (_interestedIn is EqualUnmodifiableListView) return _interestedIn;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interestedIn);
}

@override final  int ageMin;
@override final  int ageMax;
@override final  String? bio;

/// Create a copy of ProfileEdit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileEditCopyWith<_ProfileEdit> get copyWith => __$ProfileEditCopyWithImpl<_ProfileEdit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileEdit&&(identical(other.firstName, firstName) || other.firstName == firstName)&&const DeepCollectionEquality().equals(other.pronouns, _pronouns)&&const DeepCollectionEquality().equals(other.genderIdentity, _genderIdentity)&&const DeepCollectionEquality().equals(other.interestedIn, _interestedIn)&&(identical(other.ageMin, ageMin) || other.ageMin == ageMin)&&(identical(other.ageMax, ageMax) || other.ageMax == ageMax)&&(identical(other.bio, bio) || other.bio == bio));
}


@override
int get hashCode {
    return Object.hash(runtimeType,firstName,const DeepCollectionEquality().hash(_pronouns),const DeepCollectionEquality().hash(_genderIdentity),const DeepCollectionEquality().hash(_interestedIn),ageMin,ageMax,bio);
}

@override
String toString() {
    return 'ProfileEdit(firstName: $firstName, pronouns: $pronouns, genderIdentity: $genderIdentity, interestedIn: $interestedIn, ageMin: $ageMin, ageMax: $ageMax, bio: $bio)';
}


}

/// @nodoc
abstract mixin class _$ProfileEditCopyWith<$Res> implements $ProfileEditCopyWith<$Res> {
  factory _$ProfileEditCopyWith(_ProfileEdit value, $Res Function(_ProfileEdit) _then) = __$ProfileEditCopyWithImpl;
@override @useResult
$Res call({
 String firstName, List<String> pronouns, List<String> genderIdentity, List<String> interestedIn, int ageMin, int ageMax, String? bio
});




}
/// @nodoc
class __$ProfileEditCopyWithImpl<$Res>
    implements _$ProfileEditCopyWith<$Res> {
  __$ProfileEditCopyWithImpl(this._self, this._then);

  final _ProfileEdit _self;
  final $Res Function(_ProfileEdit) _then;

/// Create a copy of ProfileEdit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? pronouns = null,Object? genderIdentity = null,Object? interestedIn = null,Object? ageMin = null,Object? ageMax = null,Object? bio = freezed,}) {
  return _then(_ProfileEdit(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,pronouns: null == pronouns ? _self._pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,genderIdentity: null == genderIdentity ? _self._genderIdentity : genderIdentity // ignore: cast_nullable_to_non_nullable
as List<String>,interestedIn: null == interestedIn ? _self._interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<String>,ageMin: null == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int,ageMax: null == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
