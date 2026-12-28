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

 String get id; String get firstName; List<String> get pronouns; List<String> get genderIdentity; bool get showGender; List<String> get interestedIn; int get ageMin; int get ageMax; String? get bio; String? get city; int? get heightCm; String? get drinking; String? get smoking; String? get cannabis; String? get exercise; String? get kids; List<String> get interests; List<PromptAnswer> get prompts; String get backgroundColor; bool get showOrientation;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&const DeepCollectionEquality().equals(other.pronouns, _this.pronouns)&&const DeepCollectionEquality().equals(other.genderIdentity, _this.genderIdentity)&&(identical(other.showGender, _this.showGender) || other.showGender == _this.showGender)&&const DeepCollectionEquality().equals(other.interestedIn, _this.interestedIn)&&(identical(other.ageMin, _this.ageMin) || other.ageMin == _this.ageMin)&&(identical(other.ageMax, _this.ageMax) || other.ageMax == _this.ageMax)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.heightCm, _this.heightCm) || other.heightCm == _this.heightCm)&&(identical(other.drinking, _this.drinking) || other.drinking == _this.drinking)&&(identical(other.smoking, _this.smoking) || other.smoking == _this.smoking)&&(identical(other.cannabis, _this.cannabis) || other.cannabis == _this.cannabis)&&(identical(other.exercise, _this.exercise) || other.exercise == _this.exercise)&&(identical(other.kids, _this.kids) || other.kids == _this.kids)&&const DeepCollectionEquality().equals(other.interests, _this.interests)&&const DeepCollectionEquality().equals(other.prompts, _this.prompts)&&(identical(other.backgroundColor, _this.backgroundColor) || other.backgroundColor == _this.backgroundColor)&&(identical(other.showOrientation, _this.showOrientation) || other.showOrientation == _this.showOrientation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Profile;
  return Object.hashAll([runtimeType,_this.id,_this.firstName,const DeepCollectionEquality().hash(_this.pronouns),const DeepCollectionEquality().hash(_this.genderIdentity),_this.showGender,const DeepCollectionEquality().hash(_this.interestedIn),_this.ageMin,_this.ageMax,_this.bio,_this.city,_this.heightCm,_this.drinking,_this.smoking,_this.cannabis,_this.exercise,_this.kids,const DeepCollectionEquality().hash(_this.interests),const DeepCollectionEquality().hash(_this.prompts),_this.backgroundColor,_this.showOrientation]);
}

@override
String toString() {
  final _this = this as Profile;
  return 'Profile(id: ${_this.id}, firstName: ${_this.firstName}, pronouns: ${_this.pronouns}, genderIdentity: ${_this.genderIdentity}, showGender: ${_this.showGender}, interestedIn: ${_this.interestedIn}, ageMin: ${_this.ageMin}, ageMax: ${_this.ageMax}, bio: ${_this.bio}, city: ${_this.city}, heightCm: ${_this.heightCm}, drinking: ${_this.drinking}, smoking: ${_this.smoking}, cannabis: ${_this.cannabis}, exercise: ${_this.exercise}, kids: ${_this.kids}, interests: ${_this.interests}, prompts: ${_this.prompts}, backgroundColor: ${_this.backgroundColor}, showOrientation: ${_this.showOrientation})';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 String id, String firstName, List<String> pronouns, List<String> genderIdentity, bool showGender, List<String> interestedIn, int ageMin, int ageMax, String? bio, String? city, int? heightCm, String? drinking, String? smoking, String? cannabis, String? exercise, String? kids, List<String> interests, List<PromptAnswer> prompts, String backgroundColor, bool showOrientation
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? pronouns = null,Object? genderIdentity = null,Object? showGender = null,Object? interestedIn = null,Object? ageMin = null,Object? ageMax = null,Object? bio = freezed,Object? city = freezed,Object? heightCm = freezed,Object? drinking = freezed,Object? smoking = freezed,Object? cannabis = freezed,Object? exercise = freezed,Object? kids = freezed,Object? interests = null,Object? prompts = null,Object? backgroundColor = null,Object? showOrientation = null,}) {
  return _then(Profile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,pronouns: null == pronouns ? _self.pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,genderIdentity: null == genderIdentity ? _self.genderIdentity : genderIdentity // ignore: cast_nullable_to_non_nullable
as List<String>,showGender: null == showGender ? _self.showGender : showGender // ignore: cast_nullable_to_non_nullable
as bool,interestedIn: null == interestedIn ? _self.interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<String>,ageMin: null == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int,ageMax: null == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as int?,drinking: freezed == drinking ? _self.drinking : drinking // ignore: cast_nullable_to_non_nullable
as String?,smoking: freezed == smoking ? _self.smoking : smoking // ignore: cast_nullable_to_non_nullable
as String?,cannabis: freezed == cannabis ? _self.cannabis : cannabis // ignore: cast_nullable_to_non_nullable
as String?,exercise: freezed == exercise ? _self.exercise : exercise // ignore: cast_nullable_to_non_nullable
as String?,kids: freezed == kids ? _self.kids : kids // ignore: cast_nullable_to_non_nullable
as String?,interests: null == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,prompts: null == prompts ? _self.prompts : prompts // ignore: cast_nullable_to_non_nullable
as List<PromptAnswer>,backgroundColor: null == backgroundColor ? _self.backgroundColor : backgroundColor // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String firstName,  List<String> pronouns,  List<String> genderIdentity,  bool showGender,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio,  String? city,  int? heightCm,  String? drinking,  String? smoking,  String? cannabis,  String? exercise,  String? kids,  List<String> interests,  List<PromptAnswer> prompts,  String backgroundColor,  bool showOrientation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.id,_that.firstName,_that.pronouns,_that.genderIdentity,_that.showGender,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio,_that.city,_that.heightCm,_that.drinking,_that.smoking,_that.cannabis,_that.exercise,_that.kids,_that.interests,_that.prompts,_that.backgroundColor,_that.showOrientation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String firstName,  List<String> pronouns,  List<String> genderIdentity,  bool showGender,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio,  String? city,  int? heightCm,  String? drinking,  String? smoking,  String? cannabis,  String? exercise,  String? kids,  List<String> interests,  List<PromptAnswer> prompts,  String backgroundColor,  bool showOrientation)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.id,_that.firstName,_that.pronouns,_that.genderIdentity,_that.showGender,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio,_that.city,_that.heightCm,_that.drinking,_that.smoking,_that.cannabis,_that.exercise,_that.kids,_that.interests,_that.prompts,_that.backgroundColor,_that.showOrientation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String firstName,  List<String> pronouns,  List<String> genderIdentity,  bool showGender,  List<String> interestedIn,  int ageMin,  int ageMax,  String? bio,  String? city,  int? heightCm,  String? drinking,  String? smoking,  String? cannabis,  String? exercise,  String? kids,  List<String> interests,  List<PromptAnswer> prompts,  String backgroundColor,  bool showOrientation)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.id,_that.firstName,_that.pronouns,_that.genderIdentity,_that.showGender,_that.interestedIn,_that.ageMin,_that.ageMax,_that.bio,_that.city,_that.heightCm,_that.drinking,_that.smoking,_that.cannabis,_that.exercise,_that.kids,_that.interests,_that.prompts,_that.backgroundColor,_that.showOrientation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Profile implements Profile {
  const _Profile({required this.id, required this.firstName,  List<String> pronouns = const <String>[],  List<String> genderIdentity = const <String>[], this.showGender = true,  List<String> interestedIn = const <String>[], this.ageMin = 18, this.ageMax = 99, this.bio, this.city, this.heightCm, this.drinking, this.smoking, this.cannabis, this.exercise, this.kids,  List<String> interests = const <String>[],  List<PromptAnswer> prompts = const <PromptAnswer>[], this.backgroundColor = 'white', this.showOrientation = false}): _pronouns = pronouns,_genderIdentity = genderIdentity,_interestedIn = interestedIn,_interests = interests,_prompts = prompts;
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

@override@JsonKey() final  bool showGender;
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
@override final  int? heightCm;
@override final  String? drinking;
@override final  String? smoking;
@override final  String? cannabis;
@override final  String? exercise;
@override final  String? kids;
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&const DeepCollectionEquality().equals(other.pronouns, _pronouns)&&const DeepCollectionEquality().equals(other.genderIdentity, _genderIdentity)&&(identical(other.showGender, showGender) || other.showGender == showGender)&&const DeepCollectionEquality().equals(other.interestedIn, _interestedIn)&&(identical(other.ageMin, ageMin) || other.ageMin == ageMin)&&(identical(other.ageMax, ageMax) || other.ageMax == ageMax)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.city, city) || other.city == city)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.drinking, drinking) || other.drinking == drinking)&&(identical(other.smoking, smoking) || other.smoking == smoking)&&(identical(other.cannabis, cannabis) || other.cannabis == cannabis)&&(identical(other.exercise, exercise) || other.exercise == exercise)&&(identical(other.kids, kids) || other.kids == kids)&&const DeepCollectionEquality().equals(other.interests, _interests)&&const DeepCollectionEquality().equals(other.prompts, _prompts)&&(identical(other.backgroundColor, backgroundColor) || other.backgroundColor == backgroundColor)&&(identical(other.showOrientation, showOrientation) || other.showOrientation == showOrientation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,firstName,const DeepCollectionEquality().hash(_pronouns),const DeepCollectionEquality().hash(_genderIdentity),showGender,const DeepCollectionEquality().hash(_interestedIn),ageMin,ageMax,bio,city,heightCm,drinking,smoking,cannabis,exercise,kids,const DeepCollectionEquality().hash(_interests),const DeepCollectionEquality().hash(_prompts),backgroundColor,showOrientation]);
}

@override
String toString() {
    return 'Profile(id: $id, firstName: $firstName, pronouns: $pronouns, genderIdentity: $genderIdentity, showGender: $showGender, interestedIn: $interestedIn, ageMin: $ageMin, ageMax: $ageMax, bio: $bio, city: $city, heightCm: $heightCm, drinking: $drinking, smoking: $smoking, cannabis: $cannabis, exercise: $exercise, kids: $kids, interests: $interests, prompts: $prompts, backgroundColor: $backgroundColor, showOrientation: $showOrientation)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String firstName, List<String> pronouns, List<String> genderIdentity, bool showGender, List<String> interestedIn, int ageMin, int ageMax, String? bio, String? city, int? heightCm, String? drinking, String? smoking, String? cannabis, String? exercise, String? kids, List<String> interests, List<PromptAnswer> prompts, String backgroundColor, bool showOrientation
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? pronouns = null,Object? genderIdentity = null,Object? showGender = null,Object? interestedIn = null,Object? ageMin = null,Object? ageMax = null,Object? bio = freezed,Object? city = freezed,Object? heightCm = freezed,Object? drinking = freezed,Object? smoking = freezed,Object? cannabis = freezed,Object? exercise = freezed,Object? kids = freezed,Object? interests = null,Object? prompts = null,Object? backgroundColor = null,Object? showOrientation = null,}) {
  return _then(_Profile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,pronouns: null == pronouns ? _self._pronouns : pronouns // ignore: cast_nullable_to_non_nullable
as List<String>,genderIdentity: null == genderIdentity ? _self._genderIdentity : genderIdentity // ignore: cast_nullable_to_non_nullable
as List<String>,showGender: null == showGender ? _self.showGender : showGender // ignore: cast_nullable_to_non_nullable
as bool,interestedIn: null == interestedIn ? _self._interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<String>,ageMin: null == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int,ageMax: null == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as int?,drinking: freezed == drinking ? _self.drinking : drinking // ignore: cast_nullable_to_non_nullable
as String?,smoking: freezed == smoking ? _self.smoking : smoking // ignore: cast_nullable_to_non_nullable
as String?,cannabis: freezed == cannabis ? _self.cannabis : cannabis // ignore: cast_nullable_to_non_nullable
as String?,exercise: freezed == exercise ? _self.exercise : exercise // ignore: cast_nullable_to_non_nullable
as String?,kids: freezed == kids ? _self.kids : kids // ignore: cast_nullable_to_non_nullable
as String?,interests: null == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,prompts: null == prompts ? _self._prompts : prompts // ignore: cast_nullable_to_non_nullable
as List<PromptAnswer>,backgroundColor: null == backgroundColor ? _self.backgroundColor : backgroundColor // ignore: cast_nullable_to_non_nullable
as String,showOrientation: null == showOrientation ? _self.showOrientation : showOrientation // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PromptAnswer {

 String get prompt; String get answer;
/// Create a copy of PromptAnswer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PromptAnswerCopyWith<PromptAnswer> get copyWith => _$PromptAnswerCopyWithImpl<PromptAnswer>(this as PromptAnswer, _$identity);

  /// Serializes this PromptAnswer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PromptAnswer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PromptAnswer&&(identical(other.prompt, _this.prompt) || other.prompt == _this.prompt)&&(identical(other.answer, _this.answer) || other.answer == _this.answer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PromptAnswer;
  return Object.hash(runtimeType,_this.prompt,_this.answer);
}

@override
String toString() {
  final _this = this as PromptAnswer;
  return 'PromptAnswer(prompt: ${_this.prompt}, answer: ${_this.answer})';
}


}

/// @nodoc
abstract mixin class $PromptAnswerCopyWith<$Res>  {
  factory $PromptAnswerCopyWith(PromptAnswer value, $Res Function(PromptAnswer) _then) = _$PromptAnswerCopyWithImpl;
@useResult
$Res call({
 String prompt, String answer
});




}
/// @nodoc
class _$PromptAnswerCopyWithImpl<$Res>
    implements $PromptAnswerCopyWith<$Res> {
  _$PromptAnswerCopyWithImpl(this._self, this._then);

  final PromptAnswer _self;
  final $Res Function(PromptAnswer) _then;

/// Create a copy of PromptAnswer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? prompt = null,Object? answer = null,}) {
  return _then(PromptAnswer(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PromptAnswer].
extension PromptAnswerPatterns on PromptAnswer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PromptAnswer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PromptAnswer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PromptAnswer value)  $default,){
final _that = this;
switch (_that) {
case _PromptAnswer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PromptAnswer value)?  $default,){
final _that = this;
switch (_that) {
case _PromptAnswer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String prompt,  String answer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PromptAnswer() when $default != null:
return $default(_that.prompt,_that.answer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String prompt,  String answer)  $default,) {final _that = this;
switch (_that) {
case _PromptAnswer():
return $default(_that.prompt,_that.answer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String prompt,  String answer)?  $default,) {final _that = this;
switch (_that) {
case _PromptAnswer() when $default != null:
return $default(_that.prompt,_that.answer);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PromptAnswer implements PromptAnswer {
  const _PromptAnswer({required this.prompt, required this.answer});
  factory _PromptAnswer.fromJson(Map<String, dynamic> json) => _$PromptAnswerFromJson(json);

@override final  String prompt;
@override final  String answer;

/// Create a copy of PromptAnswer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromptAnswerCopyWith<_PromptAnswer> get copyWith => __$PromptAnswerCopyWithImpl<_PromptAnswer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PromptAnswerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PromptAnswer&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.answer, answer) || other.answer == answer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,prompt,answer);
}

@override
String toString() {
    return 'PromptAnswer(prompt: $prompt, answer: $answer)';
}


}

/// @nodoc
abstract mixin class _$PromptAnswerCopyWith<$Res> implements $PromptAnswerCopyWith<$Res> {
  factory _$PromptAnswerCopyWith(_PromptAnswer value, $Res Function(_PromptAnswer) _then) = __$PromptAnswerCopyWithImpl;
@override @useResult
$Res call({
 String prompt, String answer
});




}
/// @nodoc
class __$PromptAnswerCopyWithImpl<$Res>
    implements _$PromptAnswerCopyWith<$Res> {
  __$PromptAnswerCopyWithImpl(this._self, this._then);

  final _PromptAnswer _self;
  final $Res Function(_PromptAnswer) _then;

/// Create a copy of PromptAnswer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? prompt = null,Object? answer = null,}) {
  return _then(_PromptAnswer(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
