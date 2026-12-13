// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_account_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeleteAccountState {

 DeleteStep get step; bool get busy; bool get codeResent;/// The code was accepted, so a retry after a dropped connection only repeats the deletion.
 bool get verified; Failure? get failure;
/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteAccountStateCopyWith<DeleteAccountState> get copyWith => _$DeleteAccountStateCopyWithImpl<DeleteAccountState>(this as DeleteAccountState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DeleteAccountState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountState&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.codeResent, _this.codeResent) || other.codeResent == _this.codeResent)&&(identical(other.verified, _this.verified) || other.verified == _this.verified)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as DeleteAccountState;
  return Object.hash(runtimeType,_this.step,_this.busy,_this.codeResent,_this.verified,_this.failure);
}

@override
String toString() {
  final _this = this as DeleteAccountState;
  return 'DeleteAccountState(step: ${_this.step}, busy: ${_this.busy}, codeResent: ${_this.codeResent}, verified: ${_this.verified}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $DeleteAccountStateCopyWith<$Res>  {
  factory $DeleteAccountStateCopyWith(DeleteAccountState value, $Res Function(DeleteAccountState) _then) = _$DeleteAccountStateCopyWithImpl;
@useResult
$Res call({
 DeleteStep step, bool busy, bool codeResent, bool verified, Failure? failure
});




}
/// @nodoc
class _$DeleteAccountStateCopyWithImpl<$Res>
    implements $DeleteAccountStateCopyWith<$Res> {
  _$DeleteAccountStateCopyWithImpl(this._self, this._then);

  final DeleteAccountState _self;
  final $Res Function(DeleteAccountState) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? busy = null,Object? codeResent = null,Object? verified = null,Object? failure = freezed,}) {
  return _then(DeleteAccountState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as DeleteStep,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,codeResent: null == codeResent ? _self.codeResent : codeResent // ignore: cast_nullable_to_non_nullable
as bool,verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeleteAccountState].
extension DeleteAccountStatePatterns on DeleteAccountState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeleteAccountState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeleteAccountState value)  $default,){
final _that = this;
switch (_that) {
case _DeleteAccountState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeleteAccountState value)?  $default,){
final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DeleteStep step,  bool busy,  bool codeResent,  bool verified,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
return $default(_that.step,_that.busy,_that.codeResent,_that.verified,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DeleteStep step,  bool busy,  bool codeResent,  bool verified,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _DeleteAccountState():
return $default(_that.step,_that.busy,_that.codeResent,_that.verified,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DeleteStep step,  bool busy,  bool codeResent,  bool verified,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
return $default(_that.step,_that.busy,_that.codeResent,_that.verified,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _DeleteAccountState implements DeleteAccountState {
  const _DeleteAccountState({this.step = DeleteStep.explain, this.busy = false, this.codeResent = false, this.verified = false, this.failure});
  

@override@JsonKey() final  DeleteStep step;
@override@JsonKey() final  bool busy;
@override@JsonKey() final  bool codeResent;
/// The code was accepted, so a retry after a dropped connection only repeats the deletion.
@override@JsonKey() final  bool verified;
@override final  Failure? failure;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeleteAccountStateCopyWith<_DeleteAccountState> get copyWith => __$DeleteAccountStateCopyWithImpl<_DeleteAccountState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeleteAccountState&&(identical(other.step, step) || other.step == step)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.codeResent, codeResent) || other.codeResent == codeResent)&&(identical(other.verified, verified) || other.verified == verified)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,step,busy,codeResent,verified,failure);
}

@override
String toString() {
    return 'DeleteAccountState(step: $step, busy: $busy, codeResent: $codeResent, verified: $verified, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$DeleteAccountStateCopyWith<$Res> implements $DeleteAccountStateCopyWith<$Res> {
  factory _$DeleteAccountStateCopyWith(_DeleteAccountState value, $Res Function(_DeleteAccountState) _then) = __$DeleteAccountStateCopyWithImpl;
@override @useResult
$Res call({
 DeleteStep step, bool busy, bool codeResent, bool verified, Failure? failure
});




}
/// @nodoc
class __$DeleteAccountStateCopyWithImpl<$Res>
    implements _$DeleteAccountStateCopyWith<$Res> {
  __$DeleteAccountStateCopyWithImpl(this._self, this._then);

  final _DeleteAccountState _self;
  final $Res Function(_DeleteAccountState) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? busy = null,Object? codeResent = null,Object? verified = null,Object? failure = freezed,}) {
  return _then(_DeleteAccountState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as DeleteStep,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,codeResent: null == codeResent ? _self.codeResent : codeResent // ignore: cast_nullable_to_non_nullable
as bool,verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
