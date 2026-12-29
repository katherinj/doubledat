// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'email_code_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EmailCodeState {

 EmailCodeStep get step; String get email; bool get busy; bool get codeResent;/// How many codes went out, so the resend wait starts over with each.
 int get codesSent; Failure? get failure;
/// Create a copy of EmailCodeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmailCodeStateCopyWith<EmailCodeState> get copyWith => _$EmailCodeStateCopyWithImpl<EmailCodeState>(this as EmailCodeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EmailCodeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmailCodeState&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.codeResent, _this.codeResent) || other.codeResent == _this.codeResent)&&(identical(other.codesSent, _this.codesSent) || other.codesSent == _this.codesSent)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as EmailCodeState;
  return Object.hash(runtimeType,_this.step,_this.email,_this.busy,_this.codeResent,_this.codesSent,_this.failure);
}

@override
String toString() {
  final _this = this as EmailCodeState;
  return 'EmailCodeState(step: ${_this.step}, email: ${_this.email}, busy: ${_this.busy}, codeResent: ${_this.codeResent}, codesSent: ${_this.codesSent}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $EmailCodeStateCopyWith<$Res>  {
  factory $EmailCodeStateCopyWith(EmailCodeState value, $Res Function(EmailCodeState) _then) = _$EmailCodeStateCopyWithImpl;
@useResult
$Res call({
 EmailCodeStep step, String email, bool busy, bool codeResent, int codesSent, Failure? failure
});




}
/// @nodoc
class _$EmailCodeStateCopyWithImpl<$Res>
    implements $EmailCodeStateCopyWith<$Res> {
  _$EmailCodeStateCopyWithImpl(this._self, this._then);

  final EmailCodeState _self;
  final $Res Function(EmailCodeState) _then;

/// Create a copy of EmailCodeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? email = null,Object? busy = null,Object? codeResent = null,Object? codesSent = null,Object? failure = freezed,}) {
  return _then(EmailCodeState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as EmailCodeStep,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,codeResent: null == codeResent ? _self.codeResent : codeResent // ignore: cast_nullable_to_non_nullable
as bool,codesSent: null == codesSent ? _self.codesSent : codesSent // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [EmailCodeState].
extension EmailCodeStatePatterns on EmailCodeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EmailCodeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EmailCodeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EmailCodeState value)  $default,){
final _that = this;
switch (_that) {
case _EmailCodeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EmailCodeState value)?  $default,){
final _that = this;
switch (_that) {
case _EmailCodeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( EmailCodeStep step,  String email,  bool busy,  bool codeResent,  int codesSent,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EmailCodeState() when $default != null:
return $default(_that.step,_that.email,_that.busy,_that.codeResent,_that.codesSent,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( EmailCodeStep step,  String email,  bool busy,  bool codeResent,  int codesSent,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _EmailCodeState():
return $default(_that.step,_that.email,_that.busy,_that.codeResent,_that.codesSent,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( EmailCodeStep step,  String email,  bool busy,  bool codeResent,  int codesSent,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _EmailCodeState() when $default != null:
return $default(_that.step,_that.email,_that.busy,_that.codeResent,_that.codesSent,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _EmailCodeState implements EmailCodeState {
  const _EmailCodeState({this.step = EmailCodeStep.email, this.email = '', this.busy = false, this.codeResent = false, this.codesSent = 0, this.failure});
  

@override@JsonKey() final  EmailCodeStep step;
@override@JsonKey() final  String email;
@override@JsonKey() final  bool busy;
@override@JsonKey() final  bool codeResent;
/// How many codes went out, so the resend wait starts over with each.
@override@JsonKey() final  int codesSent;
@override final  Failure? failure;

/// Create a copy of EmailCodeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmailCodeStateCopyWith<_EmailCodeState> get copyWith => __$EmailCodeStateCopyWithImpl<_EmailCodeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EmailCodeState&&(identical(other.step, step) || other.step == step)&&(identical(other.email, email) || other.email == email)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.codeResent, codeResent) || other.codeResent == codeResent)&&(identical(other.codesSent, codesSent) || other.codesSent == codesSent)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,step,email,busy,codeResent,codesSent,failure);
}

@override
String toString() {
    return 'EmailCodeState(step: $step, email: $email, busy: $busy, codeResent: $codeResent, codesSent: $codesSent, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$EmailCodeStateCopyWith<$Res> implements $EmailCodeStateCopyWith<$Res> {
  factory _$EmailCodeStateCopyWith(_EmailCodeState value, $Res Function(_EmailCodeState) _then) = __$EmailCodeStateCopyWithImpl;
@override @useResult
$Res call({
 EmailCodeStep step, String email, bool busy, bool codeResent, int codesSent, Failure? failure
});




}
/// @nodoc
class __$EmailCodeStateCopyWithImpl<$Res>
    implements _$EmailCodeStateCopyWith<$Res> {
  __$EmailCodeStateCopyWithImpl(this._self, this._then);

  final _EmailCodeState _self;
  final $Res Function(_EmailCodeState) _then;

/// Create a copy of EmailCodeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? email = null,Object? busy = null,Object? codeResent = null,Object? codesSent = null,Object? failure = freezed,}) {
  return _then(_EmailCodeState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as EmailCodeStep,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,codeResent: null == codeResent ? _self.codeResent : codeResent // ignore: cast_nullable_to_non_nullable
as bool,codesSent: null == codesSent ? _self.codesSent : codesSent // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
