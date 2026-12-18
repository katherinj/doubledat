// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discovery_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiscoverySettings {

 bool get hasLocation; int get maxDistanceMiles;
/// Create a copy of DiscoverySettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverySettingsCopyWith<DiscoverySettings> get copyWith => _$DiscoverySettingsCopyWithImpl<DiscoverySettings>(this as DiscoverySettings, _$identity);

  /// Serializes this DiscoverySettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiscoverySettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverySettings&&(identical(other.hasLocation, _this.hasLocation) || other.hasLocation == _this.hasLocation)&&(identical(other.maxDistanceMiles, _this.maxDistanceMiles) || other.maxDistanceMiles == _this.maxDistanceMiles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiscoverySettings;
  return Object.hash(runtimeType,_this.hasLocation,_this.maxDistanceMiles);
}

@override
String toString() {
  final _this = this as DiscoverySettings;
  return 'DiscoverySettings(hasLocation: ${_this.hasLocation}, maxDistanceMiles: ${_this.maxDistanceMiles})';
}


}

/// @nodoc
abstract mixin class $DiscoverySettingsCopyWith<$Res>  {
  factory $DiscoverySettingsCopyWith(DiscoverySettings value, $Res Function(DiscoverySettings) _then) = _$DiscoverySettingsCopyWithImpl;
@useResult
$Res call({
 bool hasLocation, int maxDistanceMiles
});




}
/// @nodoc
class _$DiscoverySettingsCopyWithImpl<$Res>
    implements $DiscoverySettingsCopyWith<$Res> {
  _$DiscoverySettingsCopyWithImpl(this._self, this._then);

  final DiscoverySettings _self;
  final $Res Function(DiscoverySettings) _then;

/// Create a copy of DiscoverySettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hasLocation = null,Object? maxDistanceMiles = null,}) {
  return _then(DiscoverySettings(
hasLocation: null == hasLocation ? _self.hasLocation : hasLocation // ignore: cast_nullable_to_non_nullable
as bool,maxDistanceMiles: null == maxDistanceMiles ? _self.maxDistanceMiles : maxDistanceMiles // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DiscoverySettings].
extension DiscoverySettingsPatterns on DiscoverySettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiscoverySettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiscoverySettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiscoverySettings value)  $default,){
final _that = this;
switch (_that) {
case _DiscoverySettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiscoverySettings value)?  $default,){
final _that = this;
switch (_that) {
case _DiscoverySettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool hasLocation,  int maxDistanceMiles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiscoverySettings() when $default != null:
return $default(_that.hasLocation,_that.maxDistanceMiles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool hasLocation,  int maxDistanceMiles)  $default,) {final _that = this;
switch (_that) {
case _DiscoverySettings():
return $default(_that.hasLocation,_that.maxDistanceMiles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool hasLocation,  int maxDistanceMiles)?  $default,) {final _that = this;
switch (_that) {
case _DiscoverySettings() when $default != null:
return $default(_that.hasLocation,_that.maxDistanceMiles);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiscoverySettings implements DiscoverySettings {
  const _DiscoverySettings({this.hasLocation = false, this.maxDistanceMiles = 25});
  factory _DiscoverySettings.fromJson(Map<String, dynamic> json) => _$DiscoverySettingsFromJson(json);

@override@JsonKey() final  bool hasLocation;
@override@JsonKey() final  int maxDistanceMiles;

/// Create a copy of DiscoverySettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiscoverySettingsCopyWith<_DiscoverySettings> get copyWith => __$DiscoverySettingsCopyWithImpl<_DiscoverySettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiscoverySettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiscoverySettings&&(identical(other.hasLocation, hasLocation) || other.hasLocation == hasLocation)&&(identical(other.maxDistanceMiles, maxDistanceMiles) || other.maxDistanceMiles == maxDistanceMiles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,hasLocation,maxDistanceMiles);
}

@override
String toString() {
    return 'DiscoverySettings(hasLocation: $hasLocation, maxDistanceMiles: $maxDistanceMiles)';
}


}

/// @nodoc
abstract mixin class _$DiscoverySettingsCopyWith<$Res> implements $DiscoverySettingsCopyWith<$Res> {
  factory _$DiscoverySettingsCopyWith(_DiscoverySettings value, $Res Function(_DiscoverySettings) _then) = __$DiscoverySettingsCopyWithImpl;
@override @useResult
$Res call({
 bool hasLocation, int maxDistanceMiles
});




}
/// @nodoc
class __$DiscoverySettingsCopyWithImpl<$Res>
    implements _$DiscoverySettingsCopyWith<$Res> {
  __$DiscoverySettingsCopyWithImpl(this._self, this._then);

  final _DiscoverySettings _self;
  final $Res Function(_DiscoverySettings) _then;

/// Create a copy of DiscoverySettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hasLocation = null,Object? maxDistanceMiles = null,}) {
  return _then(_DiscoverySettings(
hasLocation: null == hasLocation ? _self.hasLocation : hasLocation // ignore: cast_nullable_to_non_nullable
as bool,maxDistanceMiles: null == maxDistanceMiles ? _self.maxDistanceMiles : maxDistanceMiles // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
