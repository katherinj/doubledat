// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_answers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileAnswers {

 String get firstName;/// Asked only at sign-up: it can't be changed afterwards.
 DateTime? get birthdate; List<String> get pronouns; List<String> get genderIdentity; bool get showGender;/// Null only for someone who signed up before it was asked.
 int? get heightCm; String get city;/// Where [city] is. Null until it's looked up, and when editing without changing the city.
 Coordinates? get coordinates; Map<LifestyleTopic, String> get lifestyle; List<String> get interests; List<PromptAnswer> get prompts; List<String> get interestedIn; int get ageMin; int get ageMax; int get maxDistanceMiles; bool get lookFarther; String? get lookingFor; String get bio;
/// Create a copy of ProfileAnswers
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileAnswersCopyWith<ProfileAnswers> get copyWith => _$ProfileAnswersCopyWithImpl<ProfileAnswers>(this as ProfileAnswers, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileAnswers;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileAnswers&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.birthdate, _this.birthdate) || other.birthdate == _this.birthdate)&&const DeepCollectionEquality().equals(other.pronouns, _this.pronouns)&&const DeepCollectionEquality().equals(other.genderIdentity, _this.genderIdentity)&&(identical(other.showGender, _this.showGender) || other.showGender == _this.showGender)&&(identical(other.heightCm, _this.heightCm) || other.heightCm == _this.heightCm)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.coordinates, _this.coordinates) || other.coordinates == _this.coordinates)&&const DeepCollectionEquality().equals(other.lifestyle, _this.lifestyle)&&const DeepCollectionEquality().equals(other.interests, _this.interests)&&const DeepCollectionEquality().equals(other.prompts, _this.prompts)&&const DeepCollectionEquality().equals(other.interestedIn, _this.interestedIn)&&(identical(other.ageMin, _this.ageMin) || other.ageMin == _this.ageMin)&&(identical(other.ageMax, _this.ageMax) || other.ageMax == _this.ageMax)&&(identical(other.maxDistanceMiles, _this.maxDistanceMiles) || other.maxDistanceMiles == _this.maxDistanceMiles)&&(identical(other.lookFarther, _this.lookFarther) || other.lookFarther == _this.lookFarther)&&(identical(other.lookingFor, _this.lookingFor) || other.lookingFor == _this.lookingFor)&&(identical(other.bio, _this.bio) || other.bio == _this.bio));
}


@override
int get hashCode {
  final _this = this as ProfileAnswers;
  return Object.hash(runtimeType,_this.firstName,_this.birthdate,const DeepCollectionEquality().hash(_this.pronouns),const DeepCollectionEquality().hash(_this.genderIdentity),_this.showGender,_this.heightCm,_this.city,_this.coordinates,const DeepCollectionEquality().hash(_this.lifestyle),const DeepCollectionEquality().hash(_this.interests),const DeepCollectionEquality().hash(_this.prompts),const DeepCollectionEquality().hash(_this.interestedIn),_this.ageMin,_this.ageMax,_this.maxDistanceMiles,_this.lookFarther,_this.lookingFor,_this.bio);
}

@override
String toString() {
  final _this = this as ProfileAnswers;
  return 'ProfileAnswers(firstName: ${_this.firstName}, birthdate: ${_this.birthdate}, pronouns: ${_this.pronouns}, genderIdentity: ${_this.genderIdentity}, showGender: ${_this.showGender}, heightCm: ${_this.heightCm}, city: ${_this.city}, coordinates: ${_this.coordinates}, lifestyle: ${_this.lifestyle}, interests: ${_this.interests}, prompts: ${_this.prompts}, interestedIn: ${_this.interestedIn}, ageMin: ${_this.ageMin}, ageMax: ${_this.ageMax}, maxDistanceMiles: ${_this.maxDistanceMiles}, lookFarther: ${_this.lookFarther}, lookingFor: ${_this.lookingFor}, bio: ${_this.bio})';
}


}

/// @nodoc
abstract mixin class $ProfileAnswersCopyWith<$Res>  {
  factory $ProfileAnswersCopyWith(ProfileAnswers value, $Res Function(ProfileAnswers) _then) = _$ProfileAnswersCopyWithImpl;
@useResult
$Res call({
 String firstName, DateTime? birthdate, List<String> pronouns, List<String> genderIdentity, bool showGender, int? heightCm, String city, Coordinates? coordinates, Map<LifestyleTopic, String> lifestyle, List<String> interests, List<PromptAnswer> prompts, List<String> interestedIn, int ageMin, int ageMax, int maxDistanceMiles, bool lookFarther, String? lookingFor, String bio
});




}
/// @nodoc
class _$ProfileAnswersCopyWithImpl<$Res>
    implements $ProfileAnswersCopyWith<$Res> {
  _$ProfileAnswersCopyWithImpl(this._self, this._then);

  final ProfileAnswers _self;
  final $Res Function(ProfileAnswers) _then;

/// Create a copy of ProfileAnswers
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? birthdate = freezed,Object? pronouns = null,Object? genderIdentity = null,Object? showGender = null,Object? heightCm = freezed,Object? city = null,Object? coordinates = freezed,Object? lifestyle = null,Object? interests = null,Object? prompts = null,Object? interestedIn = null,Object? ageMin = null,Object? ageMax = null,Object? maxDistanceMiles = null,Object? lookFarther = null,Object? lookingFor = freezed,Object? bio = null,}) {
  return _then(ProfileAnswers(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,birthdate: freezed == birthdate ? _self.birthdate : birthdate // ignore: cast_nullable_to_non_nullable
as DateTime?,pronouns: null == pronouns ? _self.pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,genderIdentity: null == genderIdentity ? _self.genderIdentity : genderIdentity // ignore: cast_nullable_to_non_nullable
as List<String>,showGender: null == showGender ? _self.showGender : showGender // ignore: cast_nullable_to_non_nullable
as bool,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as int?,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,lifestyle: null == lifestyle ? _self.lifestyle : lifestyle // ignore: cast_nullable_to_non_nullable
as Map<LifestyleTopic, String>,interests: null == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,prompts: null == prompts ? _self.prompts : prompts // ignore: cast_nullable_to_non_nullable
as List<PromptAnswer>,interestedIn: null == interestedIn ? _self.interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<String>,ageMin: null == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int,ageMax: null == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int,maxDistanceMiles: null == maxDistanceMiles ? _self.maxDistanceMiles : maxDistanceMiles // ignore: cast_nullable_to_non_nullable
as int,lookFarther: null == lookFarther ? _self.lookFarther : lookFarther // ignore: cast_nullable_to_non_nullable
as bool,lookingFor: freezed == lookingFor ? _self.lookingFor : lookingFor // ignore: cast_nullable_to_non_nullable
as String?,bio: null == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileAnswers].
extension ProfileAnswersPatterns on ProfileAnswers {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileAnswers value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileAnswers() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileAnswers value)  $default,){
final _that = this;
switch (_that) {
case _ProfileAnswers():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileAnswers value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileAnswers() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String firstName,  DateTime? birthdate,  List<String> pronouns,  List<String> genderIdentity,  bool showGender,  int? heightCm,  String city,  Coordinates? coordinates,  Map<LifestyleTopic, String> lifestyle,  List<String> interests,  List<PromptAnswer> prompts,  List<String> interestedIn,  int ageMin,  int ageMax,  int maxDistanceMiles,  bool lookFarther,  String? lookingFor,  String bio)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileAnswers() when $default != null:
return $default(_that.firstName,_that.birthdate,_that.pronouns,_that.genderIdentity,_that.showGender,_that.heightCm,_that.city,_that.coordinates,_that.lifestyle,_that.interests,_that.prompts,_that.interestedIn,_that.ageMin,_that.ageMax,_that.maxDistanceMiles,_that.lookFarther,_that.lookingFor,_that.bio);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String firstName,  DateTime? birthdate,  List<String> pronouns,  List<String> genderIdentity,  bool showGender,  int? heightCm,  String city,  Coordinates? coordinates,  Map<LifestyleTopic, String> lifestyle,  List<String> interests,  List<PromptAnswer> prompts,  List<String> interestedIn,  int ageMin,  int ageMax,  int maxDistanceMiles,  bool lookFarther,  String? lookingFor,  String bio)  $default,) {final _that = this;
switch (_that) {
case _ProfileAnswers():
return $default(_that.firstName,_that.birthdate,_that.pronouns,_that.genderIdentity,_that.showGender,_that.heightCm,_that.city,_that.coordinates,_that.lifestyle,_that.interests,_that.prompts,_that.interestedIn,_that.ageMin,_that.ageMax,_that.maxDistanceMiles,_that.lookFarther,_that.lookingFor,_that.bio);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String firstName,  DateTime? birthdate,  List<String> pronouns,  List<String> genderIdentity,  bool showGender,  int? heightCm,  String city,  Coordinates? coordinates,  Map<LifestyleTopic, String> lifestyle,  List<String> interests,  List<PromptAnswer> prompts,  List<String> interestedIn,  int ageMin,  int ageMax,  int maxDistanceMiles,  bool lookFarther,  String? lookingFor,  String bio)?  $default,) {final _that = this;
switch (_that) {
case _ProfileAnswers() when $default != null:
return $default(_that.firstName,_that.birthdate,_that.pronouns,_that.genderIdentity,_that.showGender,_that.heightCm,_that.city,_that.coordinates,_that.lifestyle,_that.interests,_that.prompts,_that.interestedIn,_that.ageMin,_that.ageMax,_that.maxDistanceMiles,_that.lookFarther,_that.lookingFor,_that.bio);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileAnswers implements ProfileAnswers {
  const _ProfileAnswers({this.firstName = '', this.birthdate,  List<String> pronouns = const <String>[],  List<String> genderIdentity = const <String>[], this.showGender = true, this.heightCm, this.city = '', this.coordinates,  Map<LifestyleTopic, String> lifestyle = const <LifestyleTopic, String>{},  List<String> interests = const <String>[],  List<PromptAnswer> prompts = const <PromptAnswer>[],  List<String> interestedIn = const <String>[], this.ageMin = 25, this.ageMax = 34, this.maxDistanceMiles = 25, this.lookFarther = true, this.lookingFor, this.bio = ''}): _pronouns = pronouns,_genderIdentity = genderIdentity,_lifestyle = lifestyle,_interests = interests,_prompts = prompts,_interestedIn = interestedIn;
  

@override@JsonKey() final  String firstName;
/// Asked only at sign-up: it can't be changed afterwards.
@override final  DateTime? birthdate;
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

@override@JsonKey() final  bool showGender;
/// Null only for someone who signed up before it was asked.
@override final  int? heightCm;
@override@JsonKey() final  String city;
/// Where [city] is. Null until it's looked up, and when editing without changing the city.
@override final  Coordinates? coordinates;
 final  Map<LifestyleTopic, String> _lifestyle;
@override@JsonKey() Map<LifestyleTopic, String> get lifestyle {
  if (_lifestyle is EqualUnmodifiableMapView) return _lifestyle;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_lifestyle);
}

 final  List<String> _interests;
@override@JsonKey() List<String> get interests {
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interests);
}

 final  List<PromptAnswer> _prompts;
@override@JsonKey() List<PromptAnswer> get prompts {
  if (_prompts is EqualUnmodifiableListView) return _prompts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_prompts);
}

 final  List<String> _interestedIn;
@override@JsonKey() List<String> get interestedIn {
  if (_interestedIn is EqualUnmodifiableListView) return _interestedIn;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interestedIn);
}

@override@JsonKey() final  int ageMin;
@override@JsonKey() final  int ageMax;
@override@JsonKey() final  int maxDistanceMiles;
@override@JsonKey() final  bool lookFarther;
@override final  String? lookingFor;
@override@JsonKey() final  String bio;

/// Create a copy of ProfileAnswers
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileAnswersCopyWith<_ProfileAnswers> get copyWith => __$ProfileAnswersCopyWithImpl<_ProfileAnswers>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileAnswers&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.birthdate, birthdate) || other.birthdate == birthdate)&&const DeepCollectionEquality().equals(other.pronouns, _pronouns)&&const DeepCollectionEquality().equals(other.genderIdentity, _genderIdentity)&&(identical(other.showGender, showGender) || other.showGender == showGender)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.city, city) || other.city == city)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&const DeepCollectionEquality().equals(other.lifestyle, _lifestyle)&&const DeepCollectionEquality().equals(other.interests, _interests)&&const DeepCollectionEquality().equals(other.prompts, _prompts)&&const DeepCollectionEquality().equals(other.interestedIn, _interestedIn)&&(identical(other.ageMin, ageMin) || other.ageMin == ageMin)&&(identical(other.ageMax, ageMax) || other.ageMax == ageMax)&&(identical(other.maxDistanceMiles, maxDistanceMiles) || other.maxDistanceMiles == maxDistanceMiles)&&(identical(other.lookFarther, lookFarther) || other.lookFarther == lookFarther)&&(identical(other.lookingFor, lookingFor) || other.lookingFor == lookingFor)&&(identical(other.bio, bio) || other.bio == bio));
}


@override
int get hashCode {
    return Object.hash(runtimeType,firstName,birthdate,const DeepCollectionEquality().hash(_pronouns),const DeepCollectionEquality().hash(_genderIdentity),showGender,heightCm,city,coordinates,const DeepCollectionEquality().hash(_lifestyle),const DeepCollectionEquality().hash(_interests),const DeepCollectionEquality().hash(_prompts),const DeepCollectionEquality().hash(_interestedIn),ageMin,ageMax,maxDistanceMiles,lookFarther,lookingFor,bio);
}

@override
String toString() {
    return 'ProfileAnswers(firstName: $firstName, birthdate: $birthdate, pronouns: $pronouns, genderIdentity: $genderIdentity, showGender: $showGender, heightCm: $heightCm, city: $city, coordinates: $coordinates, lifestyle: $lifestyle, interests: $interests, prompts: $prompts, interestedIn: $interestedIn, ageMin: $ageMin, ageMax: $ageMax, maxDistanceMiles: $maxDistanceMiles, lookFarther: $lookFarther, lookingFor: $lookingFor, bio: $bio)';
}


}

/// @nodoc
abstract mixin class _$ProfileAnswersCopyWith<$Res> implements $ProfileAnswersCopyWith<$Res> {
  factory _$ProfileAnswersCopyWith(_ProfileAnswers value, $Res Function(_ProfileAnswers) _then) = __$ProfileAnswersCopyWithImpl;
@override @useResult
$Res call({
 String firstName, DateTime? birthdate, List<String> pronouns, List<String> genderIdentity, bool showGender, int? heightCm, String city, Coordinates? coordinates, Map<LifestyleTopic, String> lifestyle, List<String> interests, List<PromptAnswer> prompts, List<String> interestedIn, int ageMin, int ageMax, int maxDistanceMiles, bool lookFarther, String? lookingFor, String bio
});




}
/// @nodoc
class __$ProfileAnswersCopyWithImpl<$Res>
    implements _$ProfileAnswersCopyWith<$Res> {
  __$ProfileAnswersCopyWithImpl(this._self, this._then);

  final _ProfileAnswers _self;
  final $Res Function(_ProfileAnswers) _then;

/// Create a copy of ProfileAnswers
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? birthdate = freezed,Object? pronouns = null,Object? genderIdentity = null,Object? showGender = null,Object? heightCm = freezed,Object? city = null,Object? coordinates = freezed,Object? lifestyle = null,Object? interests = null,Object? prompts = null,Object? interestedIn = null,Object? ageMin = null,Object? ageMax = null,Object? maxDistanceMiles = null,Object? lookFarther = null,Object? lookingFor = freezed,Object? bio = null,}) {
  return _then(_ProfileAnswers(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,birthdate: freezed == birthdate ? _self.birthdate : birthdate // ignore: cast_nullable_to_non_nullable
as DateTime?,pronouns: null == pronouns ? _self._pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,genderIdentity: null == genderIdentity ? _self._genderIdentity : genderIdentity // ignore: cast_nullable_to_non_nullable
as List<String>,showGender: null == showGender ? _self.showGender : showGender // ignore: cast_nullable_to_non_nullable
as bool,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as int?,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,lifestyle: null == lifestyle ? _self._lifestyle : lifestyle // ignore: cast_nullable_to_non_nullable
as Map<LifestyleTopic, String>,interests: null == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,prompts: null == prompts ? _self._prompts : prompts // ignore: cast_nullable_to_non_nullable
as List<PromptAnswer>,interestedIn: null == interestedIn ? _self._interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<String>,ageMin: null == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int,ageMax: null == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int,maxDistanceMiles: null == maxDistanceMiles ? _self.maxDistanceMiles : maxDistanceMiles // ignore: cast_nullable_to_non_nullable
as int,lookFarther: null == lookFarther ? _self.lookFarther : lookFarther // ignore: cast_nullable_to_non_nullable
as bool,lookingFor: freezed == lookingFor ? _self.lookingFor : lookingFor // ignore: cast_nullable_to_non_nullable
as String?,bio: null == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
