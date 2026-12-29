// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_setup_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileSetupState {

 SetupStep get step;/// The height ruler starts at 5 ft 6 in.
 ProfileAnswers get answers; bool get busy;/// The birthday someone already said is theirs, so going back doesn't ask again.
 DateTime? get confirmedBirthdate;/// The profile exists and only photos are left, so the answers can't change here anymore.
 bool get saved; Failure? get failure;
/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileSetupStateCopyWith<ProfileSetupState> get copyWith => _$ProfileSetupStateCopyWithImpl<ProfileSetupState>(this as ProfileSetupState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileSetupState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileSetupState&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.answers, _this.answers) || other.answers == _this.answers)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.confirmedBirthdate, _this.confirmedBirthdate) || other.confirmedBirthdate == _this.confirmedBirthdate)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ProfileSetupState;
  return Object.hash(runtimeType,_this.step,_this.answers,_this.busy,_this.confirmedBirthdate,_this.saved,_this.failure);
}

@override
String toString() {
  final _this = this as ProfileSetupState;
  return 'ProfileSetupState(step: ${_this.step}, answers: ${_this.answers}, busy: ${_this.busy}, confirmedBirthdate: ${_this.confirmedBirthdate}, saved: ${_this.saved}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ProfileSetupStateCopyWith<$Res>  {
  factory $ProfileSetupStateCopyWith(ProfileSetupState value, $Res Function(ProfileSetupState) _then) = _$ProfileSetupStateCopyWithImpl;
@useResult
$Res call({
 SetupStep step, ProfileAnswers answers, bool busy, DateTime? confirmedBirthdate, bool saved, Failure? failure
});


$ProfileAnswersCopyWith<$Res> get answers;

}
/// @nodoc
class _$ProfileSetupStateCopyWithImpl<$Res>
    implements $ProfileSetupStateCopyWith<$Res> {
  _$ProfileSetupStateCopyWithImpl(this._self, this._then);

  final ProfileSetupState _self;
  final $Res Function(ProfileSetupState) _then;

/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? answers = null,Object? busy = null,Object? confirmedBirthdate = freezed,Object? saved = null,Object? failure = freezed,}) {
  return _then(ProfileSetupState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as SetupStep,answers: null == answers ? _self.answers : answers // ignore: cast_nullable_to_non_nullable
as ProfileAnswers,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,confirmedBirthdate: freezed == confirmedBirthdate ? _self.confirmedBirthdate : confirmedBirthdate // ignore: cast_nullable_to_non_nullable
as DateTime?,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileAnswersCopyWith<$Res> get answers {
  
  return $ProfileAnswersCopyWith<$Res>(_self.answers, (value) {
    return _then(_self.copyWith(answers: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProfileSetupState].
extension ProfileSetupStatePatterns on ProfileSetupState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileSetupState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileSetupState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileSetupState value)  $default,){
final _that = this;
switch (_that) {
case _ProfileSetupState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileSetupState value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileSetupState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SetupStep step,  ProfileAnswers answers,  bool busy,  DateTime? confirmedBirthdate,  bool saved,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileSetupState() when $default != null:
return $default(_that.step,_that.answers,_that.busy,_that.confirmedBirthdate,_that.saved,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SetupStep step,  ProfileAnswers answers,  bool busy,  DateTime? confirmedBirthdate,  bool saved,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _ProfileSetupState():
return $default(_that.step,_that.answers,_that.busy,_that.confirmedBirthdate,_that.saved,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SetupStep step,  ProfileAnswers answers,  bool busy,  DateTime? confirmedBirthdate,  bool saved,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ProfileSetupState() when $default != null:
return $default(_that.step,_that.answers,_that.busy,_that.confirmedBirthdate,_that.saved,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileSetupState implements ProfileSetupState {
  const _ProfileSetupState({this.step = SetupStep.about, this.answers = const ProfileAnswers(heightCm: 168), this.busy = false, this.confirmedBirthdate, this.saved = false, this.failure});
  

@override@JsonKey() final  SetupStep step;
/// The height ruler starts at 5 ft 6 in.
@override@JsonKey() final  ProfileAnswers answers;
@override@JsonKey() final  bool busy;
/// The birthday someone already said is theirs, so going back doesn't ask again.
@override final  DateTime? confirmedBirthdate;
/// The profile exists and only photos are left, so the answers can't change here anymore.
@override@JsonKey() final  bool saved;
@override final  Failure? failure;

/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileSetupStateCopyWith<_ProfileSetupState> get copyWith => __$ProfileSetupStateCopyWithImpl<_ProfileSetupState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileSetupState&&(identical(other.step, step) || other.step == step)&&(identical(other.answers, answers) || other.answers == answers)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.confirmedBirthdate, confirmedBirthdate) || other.confirmedBirthdate == confirmedBirthdate)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,step,answers,busy,confirmedBirthdate,saved,failure);
}

@override
String toString() {
    return 'ProfileSetupState(step: $step, answers: $answers, busy: $busy, confirmedBirthdate: $confirmedBirthdate, saved: $saved, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ProfileSetupStateCopyWith<$Res> implements $ProfileSetupStateCopyWith<$Res> {
  factory _$ProfileSetupStateCopyWith(_ProfileSetupState value, $Res Function(_ProfileSetupState) _then) = __$ProfileSetupStateCopyWithImpl;
@override @useResult
$Res call({
 SetupStep step, ProfileAnswers answers, bool busy, DateTime? confirmedBirthdate, bool saved, Failure? failure
});


@override $ProfileAnswersCopyWith<$Res> get answers;

}
/// @nodoc
class __$ProfileSetupStateCopyWithImpl<$Res>
    implements _$ProfileSetupStateCopyWith<$Res> {
  __$ProfileSetupStateCopyWithImpl(this._self, this._then);

  final _ProfileSetupState _self;
  final $Res Function(_ProfileSetupState) _then;

/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? answers = null,Object? busy = null,Object? confirmedBirthdate = freezed,Object? saved = null,Object? failure = freezed,}) {
  return _then(_ProfileSetupState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as SetupStep,answers: null == answers ? _self.answers : answers // ignore: cast_nullable_to_non_nullable
as ProfileAnswers,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,confirmedBirthdate: freezed == confirmedBirthdate ? _self.confirmedBirthdate : confirmedBirthdate // ignore: cast_nullable_to_non_nullable
as DateTime?,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileAnswersCopyWith<$Res> get answers {
  
  return $ProfileAnswersCopyWith<$Res>(_self.answers, (value) {
    return _then(_self.copyWith(answers: value));
  });
}
}

// dart format on
