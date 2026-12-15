// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'setup_photos_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SetupPhotosState {

/// Prepared JPEGs (resized, EXIF stripped), main photo first.
 List<Uint8List> get photos;/// A photo is being picked and prepared.
 bool get preparing; Failure? get failure;
/// Create a copy of SetupPhotosState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetupPhotosStateCopyWith<SetupPhotosState> get copyWith => _$SetupPhotosStateCopyWithImpl<SetupPhotosState>(this as SetupPhotosState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SetupPhotosState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetupPhotosState&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.preparing, _this.preparing) || other.preparing == _this.preparing)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as SetupPhotosState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.photos),_this.preparing,_this.failure);
}

@override
String toString() {
  final _this = this as SetupPhotosState;
  return 'SetupPhotosState(photos: ${_this.photos}, preparing: ${_this.preparing}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $SetupPhotosStateCopyWith<$Res>  {
  factory $SetupPhotosStateCopyWith(SetupPhotosState value, $Res Function(SetupPhotosState) _then) = _$SetupPhotosStateCopyWithImpl;
@useResult
$Res call({
 List<Uint8List> photos, bool preparing, Failure? failure
});




}
/// @nodoc
class _$SetupPhotosStateCopyWithImpl<$Res>
    implements $SetupPhotosStateCopyWith<$Res> {
  _$SetupPhotosStateCopyWithImpl(this._self, this._then);

  final SetupPhotosState _self;
  final $Res Function(SetupPhotosState) _then;

/// Create a copy of SetupPhotosState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? photos = null,Object? preparing = null,Object? failure = freezed,}) {
  return _then(SetupPhotosState(
photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<Uint8List>,preparing: null == preparing ? _self.preparing : preparing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [SetupPhotosState].
extension SetupPhotosStatePatterns on SetupPhotosState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetupPhotosState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetupPhotosState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetupPhotosState value)  $default,){
final _that = this;
switch (_that) {
case _SetupPhotosState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetupPhotosState value)?  $default,){
final _that = this;
switch (_that) {
case _SetupPhotosState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Uint8List> photos,  bool preparing,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetupPhotosState() when $default != null:
return $default(_that.photos,_that.preparing,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Uint8List> photos,  bool preparing,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _SetupPhotosState():
return $default(_that.photos,_that.preparing,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Uint8List> photos,  bool preparing,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _SetupPhotosState() when $default != null:
return $default(_that.photos,_that.preparing,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _SetupPhotosState implements SetupPhotosState {
  const _SetupPhotosState({ List<Uint8List> photos = const <Uint8List>[], this.preparing = false, this.failure}): _photos = photos;
  

/// Prepared JPEGs (resized, EXIF stripped), main photo first.
 final  List<Uint8List> _photos;
/// Prepared JPEGs (resized, EXIF stripped), main photo first.
@override@JsonKey() List<Uint8List> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

/// A photo is being picked and prepared.
@override@JsonKey() final  bool preparing;
@override final  Failure? failure;

/// Create a copy of SetupPhotosState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetupPhotosStateCopyWith<_SetupPhotosState> get copyWith => __$SetupPhotosStateCopyWithImpl<_SetupPhotosState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetupPhotosState&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.preparing, preparing) || other.preparing == preparing)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_photos),preparing,failure);
}

@override
String toString() {
    return 'SetupPhotosState(photos: $photos, preparing: $preparing, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$SetupPhotosStateCopyWith<$Res> implements $SetupPhotosStateCopyWith<$Res> {
  factory _$SetupPhotosStateCopyWith(_SetupPhotosState value, $Res Function(_SetupPhotosState) _then) = __$SetupPhotosStateCopyWithImpl;
@override @useResult
$Res call({
 List<Uint8List> photos, bool preparing, Failure? failure
});




}
/// @nodoc
class __$SetupPhotosStateCopyWithImpl<$Res>
    implements _$SetupPhotosStateCopyWith<$Res> {
  __$SetupPhotosStateCopyWithImpl(this._self, this._then);

  final _SetupPhotosState _self;
  final $Res Function(_SetupPhotosState) _then;

/// Create a copy of SetupPhotosState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? photos = null,Object? preparing = null,Object? failure = freezed,}) {
  return _then(_SetupPhotosState(
photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<Uint8List>,preparing: null == preparing ? _self.preparing : preparing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
