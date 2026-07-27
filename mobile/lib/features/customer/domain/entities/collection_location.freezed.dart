// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'collection_location.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CollectionLocation {

 String get id; CollectionLocationType get type; String get label; String get address; String get city; String get state; String get pinCode; double? get latitude; double? get longitude; bool get isDefault;
/// Create a copy of CollectionLocation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CollectionLocationCopyWith<CollectionLocation> get copyWith => _$CollectionLocationCopyWithImpl<CollectionLocation>(this as CollectionLocation, _$identity);

  /// Serializes this CollectionLocation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CollectionLocation&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.label, label) || other.label == label)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.state, state) || other.state == state)&&(identical(other.pinCode, pinCode) || other.pinCode == pinCode)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,label,address,city,state,pinCode,latitude,longitude,isDefault);

@override
String toString() {
  return 'CollectionLocation(id: $id, type: $type, label: $label, address: $address, city: $city, state: $state, pinCode: $pinCode, latitude: $latitude, longitude: $longitude, isDefault: $isDefault)';
}


}

/// @nodoc
abstract mixin class $CollectionLocationCopyWith<$Res>  {
  factory $CollectionLocationCopyWith(CollectionLocation value, $Res Function(CollectionLocation) _then) = _$CollectionLocationCopyWithImpl;
@useResult
$Res call({
 String id, CollectionLocationType type, String label, String address, String city, String state, String pinCode, double? latitude, double? longitude, bool isDefault
});




}
/// @nodoc
class _$CollectionLocationCopyWithImpl<$Res>
    implements $CollectionLocationCopyWith<$Res> {
  _$CollectionLocationCopyWithImpl(this._self, this._then);

  final CollectionLocation _self;
  final $Res Function(CollectionLocation) _then;

/// Create a copy of CollectionLocation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? label = null,Object? address = null,Object? city = null,Object? state = null,Object? pinCode = null,Object? latitude = freezed,Object? longitude = freezed,Object? isDefault = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CollectionLocationType,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,pinCode: null == pinCode ? _self.pinCode : pinCode // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CollectionLocation].
extension CollectionLocationPatterns on CollectionLocation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CollectionLocation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CollectionLocation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CollectionLocation value)  $default,){
final _that = this;
switch (_that) {
case _CollectionLocation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CollectionLocation value)?  $default,){
final _that = this;
switch (_that) {
case _CollectionLocation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  CollectionLocationType type,  String label,  String address,  String city,  String state,  String pinCode,  double? latitude,  double? longitude,  bool isDefault)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CollectionLocation() when $default != null:
return $default(_that.id,_that.type,_that.label,_that.address,_that.city,_that.state,_that.pinCode,_that.latitude,_that.longitude,_that.isDefault);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  CollectionLocationType type,  String label,  String address,  String city,  String state,  String pinCode,  double? latitude,  double? longitude,  bool isDefault)  $default,) {final _that = this;
switch (_that) {
case _CollectionLocation():
return $default(_that.id,_that.type,_that.label,_that.address,_that.city,_that.state,_that.pinCode,_that.latitude,_that.longitude,_that.isDefault);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  CollectionLocationType type,  String label,  String address,  String city,  String state,  String pinCode,  double? latitude,  double? longitude,  bool isDefault)?  $default,) {final _that = this;
switch (_that) {
case _CollectionLocation() when $default != null:
return $default(_that.id,_that.type,_that.label,_that.address,_that.city,_that.state,_that.pinCode,_that.latitude,_that.longitude,_that.isDefault);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CollectionLocation extends CollectionLocation {
  const _CollectionLocation({required this.id, required this.type, required this.label, required this.address, required this.city, required this.state, required this.pinCode, this.latitude, this.longitude, this.isDefault = false}): super._();
  factory _CollectionLocation.fromJson(Map<String, dynamic> json) => _$CollectionLocationFromJson(json);

@override final  String id;
@override final  CollectionLocationType type;
@override final  String label;
@override final  String address;
@override final  String city;
@override final  String state;
@override final  String pinCode;
@override final  double? latitude;
@override final  double? longitude;
@override@JsonKey() final  bool isDefault;

/// Create a copy of CollectionLocation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CollectionLocationCopyWith<_CollectionLocation> get copyWith => __$CollectionLocationCopyWithImpl<_CollectionLocation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CollectionLocationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CollectionLocation&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.label, label) || other.label == label)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.state, state) || other.state == state)&&(identical(other.pinCode, pinCode) || other.pinCode == pinCode)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,label,address,city,state,pinCode,latitude,longitude,isDefault);

@override
String toString() {
  return 'CollectionLocation(id: $id, type: $type, label: $label, address: $address, city: $city, state: $state, pinCode: $pinCode, latitude: $latitude, longitude: $longitude, isDefault: $isDefault)';
}


}

/// @nodoc
abstract mixin class _$CollectionLocationCopyWith<$Res> implements $CollectionLocationCopyWith<$Res> {
  factory _$CollectionLocationCopyWith(_CollectionLocation value, $Res Function(_CollectionLocation) _then) = __$CollectionLocationCopyWithImpl;
@override @useResult
$Res call({
 String id, CollectionLocationType type, String label, String address, String city, String state, String pinCode, double? latitude, double? longitude, bool isDefault
});




}
/// @nodoc
class __$CollectionLocationCopyWithImpl<$Res>
    implements _$CollectionLocationCopyWith<$Res> {
  __$CollectionLocationCopyWithImpl(this._self, this._then);

  final _CollectionLocation _self;
  final $Res Function(_CollectionLocation) _then;

/// Create a copy of CollectionLocation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? label = null,Object? address = null,Object? city = null,Object? state = null,Object? pinCode = null,Object? latitude = freezed,Object? longitude = freezed,Object? isDefault = null,}) {
  return _then(_CollectionLocation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CollectionLocationType,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,pinCode: null == pinCode ? _self.pinCode : pinCode // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
