// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'my_photos_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MyPhotosState {

 List<Photo> get photos;/// A new photo is being prepared or uploaded into the next free slot.
 bool get uploading; Failure? get failure;
/// Create a copy of MyPhotosState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyPhotosStateCopyWith<MyPhotosState> get copyWith => _$MyPhotosStateCopyWithImpl<MyPhotosState>(this as MyPhotosState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyPhotosState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyPhotosState&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.uploading, _this.uploading) || other.uploading == _this.uploading)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as MyPhotosState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.photos),_this.uploading,_this.failure);
}

@override
String toString() {
  final _this = this as MyPhotosState;
  return 'MyPhotosState(photos: ${_this.photos}, uploading: ${_this.uploading}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $MyPhotosStateCopyWith<$Res>  {
  factory $MyPhotosStateCopyWith(MyPhotosState value, $Res Function(MyPhotosState) _then) = _$MyPhotosStateCopyWithImpl;
@useResult
$Res call({
 List<Photo> photos, bool uploading, Failure? failure
});




}
/// @nodoc
class _$MyPhotosStateCopyWithImpl<$Res>
    implements $MyPhotosStateCopyWith<$Res> {
  _$MyPhotosStateCopyWithImpl(this._self, this._then);

  final MyPhotosState _self;
  final $Res Function(MyPhotosState) _then;

/// Create a copy of MyPhotosState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? photos = null,Object? uploading = null,Object? failure = freezed,}) {
  return _then(MyPhotosState(
photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<Photo>,uploading: null == uploading ? _self.uploading : uploading // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [MyPhotosState].
extension MyPhotosStatePatterns on MyPhotosState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyPhotosState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyPhotosState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyPhotosState value)  $default,){
final _that = this;
switch (_that) {
case _MyPhotosState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyPhotosState value)?  $default,){
final _that = this;
switch (_that) {
case _MyPhotosState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Photo> photos,  bool uploading,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyPhotosState() when $default != null:
return $default(_that.photos,_that.uploading,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Photo> photos,  bool uploading,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _MyPhotosState():
return $default(_that.photos,_that.uploading,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Photo> photos,  bool uploading,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _MyPhotosState() when $default != null:
return $default(_that.photos,_that.uploading,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _MyPhotosState implements MyPhotosState {
  const _MyPhotosState({ List<Photo> photos = const <Photo>[], this.uploading = false, this.failure}): _photos = photos;
  

 final  List<Photo> _photos;
@override@JsonKey() List<Photo> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

/// A new photo is being prepared or uploaded into the next free slot.
@override@JsonKey() final  bool uploading;
@override final  Failure? failure;

/// Create a copy of MyPhotosState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyPhotosStateCopyWith<_MyPhotosState> get copyWith => __$MyPhotosStateCopyWithImpl<_MyPhotosState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyPhotosState&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.uploading, uploading) || other.uploading == uploading)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_photos),uploading,failure);
}

@override
String toString() {
    return 'MyPhotosState(photos: $photos, uploading: $uploading, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$MyPhotosStateCopyWith<$Res> implements $MyPhotosStateCopyWith<$Res> {
  factory _$MyPhotosStateCopyWith(_MyPhotosState value, $Res Function(_MyPhotosState) _then) = __$MyPhotosStateCopyWithImpl;
@override @useResult
$Res call({
 List<Photo> photos, bool uploading, Failure? failure
});




}
/// @nodoc
class __$MyPhotosStateCopyWithImpl<$Res>
    implements _$MyPhotosStateCopyWith<$Res> {
  __$MyPhotosStateCopyWithImpl(this._self, this._then);

  final _MyPhotosState _self;
  final $Res Function(_MyPhotosState) _then;

/// Create a copy of MyPhotosState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? photos = null,Object? uploading = null,Object? failure = freezed,}) {
  return _then(_MyPhotosState(
photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<Photo>,uploading: null == uploading ? _self.uploading : uploading // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
