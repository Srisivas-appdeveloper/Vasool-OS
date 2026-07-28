// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authentication_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LoginRequestModel {

 String get identifier; String get password; String get deviceId;
/// Create a copy of LoginRequestModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginRequestModelCopyWith<LoginRequestModel> get copyWith => _$LoginRequestModelCopyWithImpl<LoginRequestModel>(this as LoginRequestModel, _$identity);

  /// Serializes this LoginRequestModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginRequestModel&&(identical(other.identifier, identifier) || other.identifier == identifier)&&(identical(other.password, password) || other.password == password)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,identifier,password,deviceId);

@override
String toString() {
  return 'LoginRequestModel(identifier: $identifier, password: $password, deviceId: $deviceId)';
}


}

/// @nodoc
abstract mixin class $LoginRequestModelCopyWith<$Res>  {
  factory $LoginRequestModelCopyWith(LoginRequestModel value, $Res Function(LoginRequestModel) _then) = _$LoginRequestModelCopyWithImpl;
@useResult
$Res call({
 String identifier, String password, String deviceId
});




}
/// @nodoc
class _$LoginRequestModelCopyWithImpl<$Res>
    implements $LoginRequestModelCopyWith<$Res> {
  _$LoginRequestModelCopyWithImpl(this._self, this._then);

  final LoginRequestModel _self;
  final $Res Function(LoginRequestModel) _then;

/// Create a copy of LoginRequestModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? identifier = null,Object? password = null,Object? deviceId = null,}) {
  return _then(_self.copyWith(
identifier: null == identifier ? _self.identifier : identifier // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LoginRequestModel].
extension LoginRequestModelPatterns on LoginRequestModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoginRequestModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoginRequestModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoginRequestModel value)  $default,){
final _that = this;
switch (_that) {
case _LoginRequestModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoginRequestModel value)?  $default,){
final _that = this;
switch (_that) {
case _LoginRequestModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String identifier,  String password,  String deviceId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoginRequestModel() when $default != null:
return $default(_that.identifier,_that.password,_that.deviceId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String identifier,  String password,  String deviceId)  $default,) {final _that = this;
switch (_that) {
case _LoginRequestModel():
return $default(_that.identifier,_that.password,_that.deviceId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String identifier,  String password,  String deviceId)?  $default,) {final _that = this;
switch (_that) {
case _LoginRequestModel() when $default != null:
return $default(_that.identifier,_that.password,_that.deviceId);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _LoginRequestModel implements LoginRequestModel {
  const _LoginRequestModel({required this.identifier, required this.password, required this.deviceId});
  factory _LoginRequestModel.fromJson(Map<String, dynamic> json) => _$LoginRequestModelFromJson(json);

@override final  String identifier;
@override final  String password;
@override final  String deviceId;

/// Create a copy of LoginRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoginRequestModelCopyWith<_LoginRequestModel> get copyWith => __$LoginRequestModelCopyWithImpl<_LoginRequestModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LoginRequestModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoginRequestModel&&(identical(other.identifier, identifier) || other.identifier == identifier)&&(identical(other.password, password) || other.password == password)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,identifier,password,deviceId);

@override
String toString() {
  return 'LoginRequestModel(identifier: $identifier, password: $password, deviceId: $deviceId)';
}


}

/// @nodoc
abstract mixin class _$LoginRequestModelCopyWith<$Res> implements $LoginRequestModelCopyWith<$Res> {
  factory _$LoginRequestModelCopyWith(_LoginRequestModel value, $Res Function(_LoginRequestModel) _then) = __$LoginRequestModelCopyWithImpl;
@override @useResult
$Res call({
 String identifier, String password, String deviceId
});




}
/// @nodoc
class __$LoginRequestModelCopyWithImpl<$Res>
    implements _$LoginRequestModelCopyWith<$Res> {
  __$LoginRequestModelCopyWithImpl(this._self, this._then);

  final _LoginRequestModel _self;
  final $Res Function(_LoginRequestModel) _then;

/// Create a copy of LoginRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? identifier = null,Object? password = null,Object? deviceId = null,}) {
  return _then(_LoginRequestModel(
identifier: null == identifier ? _self.identifier : identifier // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RegisterBusinessRequestModel {

 String get businessName; String get businessType; String get businessMobile; String get fullName; String get adminMobile; String get username; String get password; String get deviceId; String? get businessEmail; String? get gstNumber; String? get address; String? get city; String? get state; String? get country; String? get pinCode; String? get adminEmail;
/// Create a copy of RegisterBusinessRequestModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegisterBusinessRequestModelCopyWith<RegisterBusinessRequestModel> get copyWith => _$RegisterBusinessRequestModelCopyWithImpl<RegisterBusinessRequestModel>(this as RegisterBusinessRequestModel, _$identity);

  /// Serializes this RegisterBusinessRequestModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegisterBusinessRequestModel&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.businessType, businessType) || other.businessType == businessType)&&(identical(other.businessMobile, businessMobile) || other.businessMobile == businessMobile)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.adminMobile, adminMobile) || other.adminMobile == adminMobile)&&(identical(other.username, username) || other.username == username)&&(identical(other.password, password) || other.password == password)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.businessEmail, businessEmail) || other.businessEmail == businessEmail)&&(identical(other.gstNumber, gstNumber) || other.gstNumber == gstNumber)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.state, state) || other.state == state)&&(identical(other.country, country) || other.country == country)&&(identical(other.pinCode, pinCode) || other.pinCode == pinCode)&&(identical(other.adminEmail, adminEmail) || other.adminEmail == adminEmail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,businessName,businessType,businessMobile,fullName,adminMobile,username,password,deviceId,businessEmail,gstNumber,address,city,state,country,pinCode,adminEmail);

@override
String toString() {
  return 'RegisterBusinessRequestModel(businessName: $businessName, businessType: $businessType, businessMobile: $businessMobile, fullName: $fullName, adminMobile: $adminMobile, username: $username, password: $password, deviceId: $deviceId, businessEmail: $businessEmail, gstNumber: $gstNumber, address: $address, city: $city, state: $state, country: $country, pinCode: $pinCode, adminEmail: $adminEmail)';
}


}

/// @nodoc
abstract mixin class $RegisterBusinessRequestModelCopyWith<$Res>  {
  factory $RegisterBusinessRequestModelCopyWith(RegisterBusinessRequestModel value, $Res Function(RegisterBusinessRequestModel) _then) = _$RegisterBusinessRequestModelCopyWithImpl;
@useResult
$Res call({
 String businessName, String businessType, String businessMobile, String fullName, String adminMobile, String username, String password, String deviceId, String? businessEmail, String? gstNumber, String? address, String? city, String? state, String? country, String? pinCode, String? adminEmail
});




}
/// @nodoc
class _$RegisterBusinessRequestModelCopyWithImpl<$Res>
    implements $RegisterBusinessRequestModelCopyWith<$Res> {
  _$RegisterBusinessRequestModelCopyWithImpl(this._self, this._then);

  final RegisterBusinessRequestModel _self;
  final $Res Function(RegisterBusinessRequestModel) _then;

/// Create a copy of RegisterBusinessRequestModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? businessName = null,Object? businessType = null,Object? businessMobile = null,Object? fullName = null,Object? adminMobile = null,Object? username = null,Object? password = null,Object? deviceId = null,Object? businessEmail = freezed,Object? gstNumber = freezed,Object? address = freezed,Object? city = freezed,Object? state = freezed,Object? country = freezed,Object? pinCode = freezed,Object? adminEmail = freezed,}) {
  return _then(_self.copyWith(
businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,businessType: null == businessType ? _self.businessType : businessType // ignore: cast_nullable_to_non_nullable
as String,businessMobile: null == businessMobile ? _self.businessMobile : businessMobile // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,adminMobile: null == adminMobile ? _self.adminMobile : adminMobile // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,businessEmail: freezed == businessEmail ? _self.businessEmail : businessEmail // ignore: cast_nullable_to_non_nullable
as String?,gstNumber: freezed == gstNumber ? _self.gstNumber : gstNumber // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,pinCode: freezed == pinCode ? _self.pinCode : pinCode // ignore: cast_nullable_to_non_nullable
as String?,adminEmail: freezed == adminEmail ? _self.adminEmail : adminEmail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RegisterBusinessRequestModel].
extension RegisterBusinessRequestModelPatterns on RegisterBusinessRequestModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RegisterBusinessRequestModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RegisterBusinessRequestModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RegisterBusinessRequestModel value)  $default,){
final _that = this;
switch (_that) {
case _RegisterBusinessRequestModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RegisterBusinessRequestModel value)?  $default,){
final _that = this;
switch (_that) {
case _RegisterBusinessRequestModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String businessName,  String businessType,  String businessMobile,  String fullName,  String adminMobile,  String username,  String password,  String deviceId,  String? businessEmail,  String? gstNumber,  String? address,  String? city,  String? state,  String? country,  String? pinCode,  String? adminEmail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RegisterBusinessRequestModel() when $default != null:
return $default(_that.businessName,_that.businessType,_that.businessMobile,_that.fullName,_that.adminMobile,_that.username,_that.password,_that.deviceId,_that.businessEmail,_that.gstNumber,_that.address,_that.city,_that.state,_that.country,_that.pinCode,_that.adminEmail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String businessName,  String businessType,  String businessMobile,  String fullName,  String adminMobile,  String username,  String password,  String deviceId,  String? businessEmail,  String? gstNumber,  String? address,  String? city,  String? state,  String? country,  String? pinCode,  String? adminEmail)  $default,) {final _that = this;
switch (_that) {
case _RegisterBusinessRequestModel():
return $default(_that.businessName,_that.businessType,_that.businessMobile,_that.fullName,_that.adminMobile,_that.username,_that.password,_that.deviceId,_that.businessEmail,_that.gstNumber,_that.address,_that.city,_that.state,_that.country,_that.pinCode,_that.adminEmail);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String businessName,  String businessType,  String businessMobile,  String fullName,  String adminMobile,  String username,  String password,  String deviceId,  String? businessEmail,  String? gstNumber,  String? address,  String? city,  String? state,  String? country,  String? pinCode,  String? adminEmail)?  $default,) {final _that = this;
switch (_that) {
case _RegisterBusinessRequestModel() when $default != null:
return $default(_that.businessName,_that.businessType,_that.businessMobile,_that.fullName,_that.adminMobile,_that.username,_that.password,_that.deviceId,_that.businessEmail,_that.gstNumber,_that.address,_that.city,_that.state,_that.country,_that.pinCode,_that.adminEmail);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _RegisterBusinessRequestModel implements RegisterBusinessRequestModel {
  const _RegisterBusinessRequestModel({required this.businessName, required this.businessType, required this.businessMobile, required this.fullName, required this.adminMobile, required this.username, required this.password, required this.deviceId, this.businessEmail, this.gstNumber, this.address, this.city, this.state, this.country, this.pinCode, this.adminEmail});
  factory _RegisterBusinessRequestModel.fromJson(Map<String, dynamic> json) => _$RegisterBusinessRequestModelFromJson(json);

@override final  String businessName;
@override final  String businessType;
@override final  String businessMobile;
@override final  String fullName;
@override final  String adminMobile;
@override final  String username;
@override final  String password;
@override final  String deviceId;
@override final  String? businessEmail;
@override final  String? gstNumber;
@override final  String? address;
@override final  String? city;
@override final  String? state;
@override final  String? country;
@override final  String? pinCode;
@override final  String? adminEmail;

/// Create a copy of RegisterBusinessRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegisterBusinessRequestModelCopyWith<_RegisterBusinessRequestModel> get copyWith => __$RegisterBusinessRequestModelCopyWithImpl<_RegisterBusinessRequestModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegisterBusinessRequestModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegisterBusinessRequestModel&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.businessType, businessType) || other.businessType == businessType)&&(identical(other.businessMobile, businessMobile) || other.businessMobile == businessMobile)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.adminMobile, adminMobile) || other.adminMobile == adminMobile)&&(identical(other.username, username) || other.username == username)&&(identical(other.password, password) || other.password == password)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.businessEmail, businessEmail) || other.businessEmail == businessEmail)&&(identical(other.gstNumber, gstNumber) || other.gstNumber == gstNumber)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.state, state) || other.state == state)&&(identical(other.country, country) || other.country == country)&&(identical(other.pinCode, pinCode) || other.pinCode == pinCode)&&(identical(other.adminEmail, adminEmail) || other.adminEmail == adminEmail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,businessName,businessType,businessMobile,fullName,adminMobile,username,password,deviceId,businessEmail,gstNumber,address,city,state,country,pinCode,adminEmail);

@override
String toString() {
  return 'RegisterBusinessRequestModel(businessName: $businessName, businessType: $businessType, businessMobile: $businessMobile, fullName: $fullName, adminMobile: $adminMobile, username: $username, password: $password, deviceId: $deviceId, businessEmail: $businessEmail, gstNumber: $gstNumber, address: $address, city: $city, state: $state, country: $country, pinCode: $pinCode, adminEmail: $adminEmail)';
}


}

/// @nodoc
abstract mixin class _$RegisterBusinessRequestModelCopyWith<$Res> implements $RegisterBusinessRequestModelCopyWith<$Res> {
  factory _$RegisterBusinessRequestModelCopyWith(_RegisterBusinessRequestModel value, $Res Function(_RegisterBusinessRequestModel) _then) = __$RegisterBusinessRequestModelCopyWithImpl;
@override @useResult
$Res call({
 String businessName, String businessType, String businessMobile, String fullName, String adminMobile, String username, String password, String deviceId, String? businessEmail, String? gstNumber, String? address, String? city, String? state, String? country, String? pinCode, String? adminEmail
});




}
/// @nodoc
class __$RegisterBusinessRequestModelCopyWithImpl<$Res>
    implements _$RegisterBusinessRequestModelCopyWith<$Res> {
  __$RegisterBusinessRequestModelCopyWithImpl(this._self, this._then);

  final _RegisterBusinessRequestModel _self;
  final $Res Function(_RegisterBusinessRequestModel) _then;

/// Create a copy of RegisterBusinessRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? businessName = null,Object? businessType = null,Object? businessMobile = null,Object? fullName = null,Object? adminMobile = null,Object? username = null,Object? password = null,Object? deviceId = null,Object? businessEmail = freezed,Object? gstNumber = freezed,Object? address = freezed,Object? city = freezed,Object? state = freezed,Object? country = freezed,Object? pinCode = freezed,Object? adminEmail = freezed,}) {
  return _then(_RegisterBusinessRequestModel(
businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,businessType: null == businessType ? _self.businessType : businessType // ignore: cast_nullable_to_non_nullable
as String,businessMobile: null == businessMobile ? _self.businessMobile : businessMobile // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,adminMobile: null == adminMobile ? _self.adminMobile : adminMobile // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,businessEmail: freezed == businessEmail ? _self.businessEmail : businessEmail // ignore: cast_nullable_to_non_nullable
as String?,gstNumber: freezed == gstNumber ? _self.gstNumber : gstNumber // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,pinCode: freezed == pinCode ? _self.pinCode : pinCode // ignore: cast_nullable_to_non_nullable
as String?,adminEmail: freezed == adminEmail ? _self.adminEmail : adminEmail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RefreshTokenRequestModel {

 String get refreshToken; String get deviceId;
/// Create a copy of RefreshTokenRequestModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RefreshTokenRequestModelCopyWith<RefreshTokenRequestModel> get copyWith => _$RefreshTokenRequestModelCopyWithImpl<RefreshTokenRequestModel>(this as RefreshTokenRequestModel, _$identity);

  /// Serializes this RefreshTokenRequestModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RefreshTokenRequestModel&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,refreshToken,deviceId);

@override
String toString() {
  return 'RefreshTokenRequestModel(refreshToken: $refreshToken, deviceId: $deviceId)';
}


}

/// @nodoc
abstract mixin class $RefreshTokenRequestModelCopyWith<$Res>  {
  factory $RefreshTokenRequestModelCopyWith(RefreshTokenRequestModel value, $Res Function(RefreshTokenRequestModel) _then) = _$RefreshTokenRequestModelCopyWithImpl;
@useResult
$Res call({
 String refreshToken, String deviceId
});




}
/// @nodoc
class _$RefreshTokenRequestModelCopyWithImpl<$Res>
    implements $RefreshTokenRequestModelCopyWith<$Res> {
  _$RefreshTokenRequestModelCopyWithImpl(this._self, this._then);

  final RefreshTokenRequestModel _self;
  final $Res Function(RefreshTokenRequestModel) _then;

/// Create a copy of RefreshTokenRequestModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? refreshToken = null,Object? deviceId = null,}) {
  return _then(_self.copyWith(
refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RefreshTokenRequestModel].
extension RefreshTokenRequestModelPatterns on RefreshTokenRequestModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RefreshTokenRequestModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RefreshTokenRequestModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RefreshTokenRequestModel value)  $default,){
final _that = this;
switch (_that) {
case _RefreshTokenRequestModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RefreshTokenRequestModel value)?  $default,){
final _that = this;
switch (_that) {
case _RefreshTokenRequestModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String refreshToken,  String deviceId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RefreshTokenRequestModel() when $default != null:
return $default(_that.refreshToken,_that.deviceId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String refreshToken,  String deviceId)  $default,) {final _that = this;
switch (_that) {
case _RefreshTokenRequestModel():
return $default(_that.refreshToken,_that.deviceId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String refreshToken,  String deviceId)?  $default,) {final _that = this;
switch (_that) {
case _RefreshTokenRequestModel() when $default != null:
return $default(_that.refreshToken,_that.deviceId);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _RefreshTokenRequestModel implements RefreshTokenRequestModel {
  const _RefreshTokenRequestModel({required this.refreshToken, required this.deviceId});
  factory _RefreshTokenRequestModel.fromJson(Map<String, dynamic> json) => _$RefreshTokenRequestModelFromJson(json);

@override final  String refreshToken;
@override final  String deviceId;

/// Create a copy of RefreshTokenRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RefreshTokenRequestModelCopyWith<_RefreshTokenRequestModel> get copyWith => __$RefreshTokenRequestModelCopyWithImpl<_RefreshTokenRequestModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RefreshTokenRequestModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RefreshTokenRequestModel&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,refreshToken,deviceId);

@override
String toString() {
  return 'RefreshTokenRequestModel(refreshToken: $refreshToken, deviceId: $deviceId)';
}


}

/// @nodoc
abstract mixin class _$RefreshTokenRequestModelCopyWith<$Res> implements $RefreshTokenRequestModelCopyWith<$Res> {
  factory _$RefreshTokenRequestModelCopyWith(_RefreshTokenRequestModel value, $Res Function(_RefreshTokenRequestModel) _then) = __$RefreshTokenRequestModelCopyWithImpl;
@override @useResult
$Res call({
 String refreshToken, String deviceId
});




}
/// @nodoc
class __$RefreshTokenRequestModelCopyWithImpl<$Res>
    implements _$RefreshTokenRequestModelCopyWith<$Res> {
  __$RefreshTokenRequestModelCopyWithImpl(this._self, this._then);

  final _RefreshTokenRequestModel _self;
  final $Res Function(_RefreshTokenRequestModel) _then;

/// Create a copy of RefreshTokenRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? refreshToken = null,Object? deviceId = null,}) {
  return _then(_RefreshTokenRequestModel(
refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AuthUserModel {

 String get id; String get displayName; String get businessId; String? get phone; String? get email; List<String> get roles;
/// Create a copy of AuthUserModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthUserModelCopyWith<AuthUserModel> get copyWith => _$AuthUserModelCopyWithImpl<AuthUserModel>(this as AuthUserModel, _$identity);

  /// Serializes this AuthUserModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthUserModel&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.businessId, businessId) || other.businessId == businessId)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&const DeepCollectionEquality().equals(other.roles, roles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,displayName,businessId,phone,email,const DeepCollectionEquality().hash(roles));

@override
String toString() {
  return 'AuthUserModel(id: $id, displayName: $displayName, businessId: $businessId, phone: $phone, email: $email, roles: $roles)';
}


}

/// @nodoc
abstract mixin class $AuthUserModelCopyWith<$Res>  {
  factory $AuthUserModelCopyWith(AuthUserModel value, $Res Function(AuthUserModel) _then) = _$AuthUserModelCopyWithImpl;
@useResult
$Res call({
 String id, String displayName, String businessId, String? phone, String? email, List<String> roles
});




}
/// @nodoc
class _$AuthUserModelCopyWithImpl<$Res>
    implements $AuthUserModelCopyWith<$Res> {
  _$AuthUserModelCopyWithImpl(this._self, this._then);

  final AuthUserModel _self;
  final $Res Function(AuthUserModel) _then;

/// Create a copy of AuthUserModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = null,Object? businessId = null,Object? phone = freezed,Object? email = freezed,Object? roles = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,businessId: null == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,roles: null == roles ? _self.roles : roles // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthUserModel].
extension AuthUserModelPatterns on AuthUserModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthUserModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthUserModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthUserModel value)  $default,){
final _that = this;
switch (_that) {
case _AuthUserModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthUserModel value)?  $default,){
final _that = this;
switch (_that) {
case _AuthUserModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String displayName,  String businessId,  String? phone,  String? email,  List<String> roles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthUserModel() when $default != null:
return $default(_that.id,_that.displayName,_that.businessId,_that.phone,_that.email,_that.roles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String displayName,  String businessId,  String? phone,  String? email,  List<String> roles)  $default,) {final _that = this;
switch (_that) {
case _AuthUserModel():
return $default(_that.id,_that.displayName,_that.businessId,_that.phone,_that.email,_that.roles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String displayName,  String businessId,  String? phone,  String? email,  List<String> roles)?  $default,) {final _that = this;
switch (_that) {
case _AuthUserModel() when $default != null:
return $default(_that.id,_that.displayName,_that.businessId,_that.phone,_that.email,_that.roles);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _AuthUserModel extends AuthUserModel {
  const _AuthUserModel({required this.id, required this.displayName, required this.businessId, this.phone, this.email, final  List<String> roles = const <String>[]}): _roles = roles,super._();
  factory _AuthUserModel.fromJson(Map<String, dynamic> json) => _$AuthUserModelFromJson(json);

@override final  String id;
@override final  String displayName;
@override final  String businessId;
@override final  String? phone;
@override final  String? email;
 final  List<String> _roles;
@override@JsonKey() List<String> get roles {
  if (_roles is EqualUnmodifiableListView) return _roles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_roles);
}


/// Create a copy of AuthUserModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthUserModelCopyWith<_AuthUserModel> get copyWith => __$AuthUserModelCopyWithImpl<_AuthUserModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthUserModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthUserModel&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.businessId, businessId) || other.businessId == businessId)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&const DeepCollectionEquality().equals(other._roles, _roles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,displayName,businessId,phone,email,const DeepCollectionEquality().hash(_roles));

@override
String toString() {
  return 'AuthUserModel(id: $id, displayName: $displayName, businessId: $businessId, phone: $phone, email: $email, roles: $roles)';
}


}

/// @nodoc
abstract mixin class _$AuthUserModelCopyWith<$Res> implements $AuthUserModelCopyWith<$Res> {
  factory _$AuthUserModelCopyWith(_AuthUserModel value, $Res Function(_AuthUserModel) _then) = __$AuthUserModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String displayName, String businessId, String? phone, String? email, List<String> roles
});




}
/// @nodoc
class __$AuthUserModelCopyWithImpl<$Res>
    implements _$AuthUserModelCopyWith<$Res> {
  __$AuthUserModelCopyWithImpl(this._self, this._then);

  final _AuthUserModel _self;
  final $Res Function(_AuthUserModel) _then;

/// Create a copy of AuthUserModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? displayName = null,Object? businessId = null,Object? phone = freezed,Object? email = freezed,Object? roles = null,}) {
  return _then(_AuthUserModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,businessId: null == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,roles: null == roles ? _self._roles : roles // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$SessionTokensModel {

 String get accessToken; String get refreshToken; DateTime get accessTokenExpiresAt; DateTime? get refreshTokenExpiresAt; String? get businessId;
/// Create a copy of SessionTokensModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionTokensModelCopyWith<SessionTokensModel> get copyWith => _$SessionTokensModelCopyWithImpl<SessionTokensModel>(this as SessionTokensModel, _$identity);

  /// Serializes this SessionTokensModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionTokensModel&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.accessTokenExpiresAt, accessTokenExpiresAt) || other.accessTokenExpiresAt == accessTokenExpiresAt)&&(identical(other.refreshTokenExpiresAt, refreshTokenExpiresAt) || other.refreshTokenExpiresAt == refreshTokenExpiresAt)&&(identical(other.businessId, businessId) || other.businessId == businessId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,accessToken,refreshToken,accessTokenExpiresAt,refreshTokenExpiresAt,businessId);

@override
String toString() {
  return 'SessionTokensModel(accessToken: $accessToken, refreshToken: $refreshToken, accessTokenExpiresAt: $accessTokenExpiresAt, refreshTokenExpiresAt: $refreshTokenExpiresAt, businessId: $businessId)';
}


}

/// @nodoc
abstract mixin class $SessionTokensModelCopyWith<$Res>  {
  factory $SessionTokensModelCopyWith(SessionTokensModel value, $Res Function(SessionTokensModel) _then) = _$SessionTokensModelCopyWithImpl;
@useResult
$Res call({
 String accessToken, String refreshToken, DateTime accessTokenExpiresAt, DateTime? refreshTokenExpiresAt, String? businessId
});




}
/// @nodoc
class _$SessionTokensModelCopyWithImpl<$Res>
    implements $SessionTokensModelCopyWith<$Res> {
  _$SessionTokensModelCopyWithImpl(this._self, this._then);

  final SessionTokensModel _self;
  final $Res Function(SessionTokensModel) _then;

/// Create a copy of SessionTokensModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessToken = null,Object? refreshToken = null,Object? accessTokenExpiresAt = null,Object? refreshTokenExpiresAt = freezed,Object? businessId = freezed,}) {
  return _then(_self.copyWith(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,accessTokenExpiresAt: null == accessTokenExpiresAt ? _self.accessTokenExpiresAt : accessTokenExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,refreshTokenExpiresAt: freezed == refreshTokenExpiresAt ? _self.refreshTokenExpiresAt : refreshTokenExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,businessId: freezed == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SessionTokensModel].
extension SessionTokensModelPatterns on SessionTokensModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionTokensModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionTokensModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionTokensModel value)  $default,){
final _that = this;
switch (_that) {
case _SessionTokensModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionTokensModel value)?  $default,){
final _that = this;
switch (_that) {
case _SessionTokensModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accessToken,  String refreshToken,  DateTime accessTokenExpiresAt,  DateTime? refreshTokenExpiresAt,  String? businessId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionTokensModel() when $default != null:
return $default(_that.accessToken,_that.refreshToken,_that.accessTokenExpiresAt,_that.refreshTokenExpiresAt,_that.businessId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accessToken,  String refreshToken,  DateTime accessTokenExpiresAt,  DateTime? refreshTokenExpiresAt,  String? businessId)  $default,) {final _that = this;
switch (_that) {
case _SessionTokensModel():
return $default(_that.accessToken,_that.refreshToken,_that.accessTokenExpiresAt,_that.refreshTokenExpiresAt,_that.businessId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accessToken,  String refreshToken,  DateTime accessTokenExpiresAt,  DateTime? refreshTokenExpiresAt,  String? businessId)?  $default,) {final _that = this;
switch (_that) {
case _SessionTokensModel() when $default != null:
return $default(_that.accessToken,_that.refreshToken,_that.accessTokenExpiresAt,_that.refreshTokenExpiresAt,_that.businessId);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _SessionTokensModel extends SessionTokensModel {
  const _SessionTokensModel({required this.accessToken, required this.refreshToken, required this.accessTokenExpiresAt, this.refreshTokenExpiresAt, this.businessId}): super._();
  factory _SessionTokensModel.fromJson(Map<String, dynamic> json) => _$SessionTokensModelFromJson(json);

@override final  String accessToken;
@override final  String refreshToken;
@override final  DateTime accessTokenExpiresAt;
@override final  DateTime? refreshTokenExpiresAt;
@override final  String? businessId;

/// Create a copy of SessionTokensModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionTokensModelCopyWith<_SessionTokensModel> get copyWith => __$SessionTokensModelCopyWithImpl<_SessionTokensModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionTokensModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionTokensModel&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.accessTokenExpiresAt, accessTokenExpiresAt) || other.accessTokenExpiresAt == accessTokenExpiresAt)&&(identical(other.refreshTokenExpiresAt, refreshTokenExpiresAt) || other.refreshTokenExpiresAt == refreshTokenExpiresAt)&&(identical(other.businessId, businessId) || other.businessId == businessId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,accessToken,refreshToken,accessTokenExpiresAt,refreshTokenExpiresAt,businessId);

@override
String toString() {
  return 'SessionTokensModel(accessToken: $accessToken, refreshToken: $refreshToken, accessTokenExpiresAt: $accessTokenExpiresAt, refreshTokenExpiresAt: $refreshTokenExpiresAt, businessId: $businessId)';
}


}

/// @nodoc
abstract mixin class _$SessionTokensModelCopyWith<$Res> implements $SessionTokensModelCopyWith<$Res> {
  factory _$SessionTokensModelCopyWith(_SessionTokensModel value, $Res Function(_SessionTokensModel) _then) = __$SessionTokensModelCopyWithImpl;
@override @useResult
$Res call({
 String accessToken, String refreshToken, DateTime accessTokenExpiresAt, DateTime? refreshTokenExpiresAt, String? businessId
});




}
/// @nodoc
class __$SessionTokensModelCopyWithImpl<$Res>
    implements _$SessionTokensModelCopyWith<$Res> {
  __$SessionTokensModelCopyWithImpl(this._self, this._then);

  final _SessionTokensModel _self;
  final $Res Function(_SessionTokensModel) _then;

/// Create a copy of SessionTokensModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessToken = null,Object? refreshToken = null,Object? accessTokenExpiresAt = null,Object? refreshTokenExpiresAt = freezed,Object? businessId = freezed,}) {
  return _then(_SessionTokensModel(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,accessTokenExpiresAt: null == accessTokenExpiresAt ? _self.accessTokenExpiresAt : accessTokenExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,refreshTokenExpiresAt: freezed == refreshTokenExpiresAt ? _self.refreshTokenExpiresAt : refreshTokenExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,businessId: freezed == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AuthenticationResponseModel {

 AuthUserModel get user; SessionTokensModel get tokens;
/// Create a copy of AuthenticationResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticationResponseModelCopyWith<AuthenticationResponseModel> get copyWith => _$AuthenticationResponseModelCopyWithImpl<AuthenticationResponseModel>(this as AuthenticationResponseModel, _$identity);

  /// Serializes this AuthenticationResponseModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticationResponseModel&&(identical(other.user, user) || other.user == user)&&(identical(other.tokens, tokens) || other.tokens == tokens));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,user,tokens);

@override
String toString() {
  return 'AuthenticationResponseModel(user: $user, tokens: $tokens)';
}


}

/// @nodoc
abstract mixin class $AuthenticationResponseModelCopyWith<$Res>  {
  factory $AuthenticationResponseModelCopyWith(AuthenticationResponseModel value, $Res Function(AuthenticationResponseModel) _then) = _$AuthenticationResponseModelCopyWithImpl;
@useResult
$Res call({
 AuthUserModel user, SessionTokensModel tokens
});


$AuthUserModelCopyWith<$Res> get user;$SessionTokensModelCopyWith<$Res> get tokens;

}
/// @nodoc
class _$AuthenticationResponseModelCopyWithImpl<$Res>
    implements $AuthenticationResponseModelCopyWith<$Res> {
  _$AuthenticationResponseModelCopyWithImpl(this._self, this._then);

  final AuthenticationResponseModel _self;
  final $Res Function(AuthenticationResponseModel) _then;

/// Create a copy of AuthenticationResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? tokens = null,}) {
  return _then(_self.copyWith(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUserModel,tokens: null == tokens ? _self.tokens : tokens // ignore: cast_nullable_to_non_nullable
as SessionTokensModel,
  ));
}
/// Create a copy of AuthenticationResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserModelCopyWith<$Res> get user {
  
  return $AuthUserModelCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of AuthenticationResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SessionTokensModelCopyWith<$Res> get tokens {
  
  return $SessionTokensModelCopyWith<$Res>(_self.tokens, (value) {
    return _then(_self.copyWith(tokens: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthenticationResponseModel].
extension AuthenticationResponseModelPatterns on AuthenticationResponseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthenticationResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthenticationResponseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthenticationResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _AuthenticationResponseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthenticationResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _AuthenticationResponseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AuthUserModel user,  SessionTokensModel tokens)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthenticationResponseModel() when $default != null:
return $default(_that.user,_that.tokens);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AuthUserModel user,  SessionTokensModel tokens)  $default,) {final _that = this;
switch (_that) {
case _AuthenticationResponseModel():
return $default(_that.user,_that.tokens);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AuthUserModel user,  SessionTokensModel tokens)?  $default,) {final _that = this;
switch (_that) {
case _AuthenticationResponseModel() when $default != null:
return $default(_that.user,_that.tokens);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _AuthenticationResponseModel extends AuthenticationResponseModel {
  const _AuthenticationResponseModel({required this.user, required this.tokens}): super._();
  factory _AuthenticationResponseModel.fromJson(Map<String, dynamic> json) => _$AuthenticationResponseModelFromJson(json);

@override final  AuthUserModel user;
@override final  SessionTokensModel tokens;

/// Create a copy of AuthenticationResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthenticationResponseModelCopyWith<_AuthenticationResponseModel> get copyWith => __$AuthenticationResponseModelCopyWithImpl<_AuthenticationResponseModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthenticationResponseModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthenticationResponseModel&&(identical(other.user, user) || other.user == user)&&(identical(other.tokens, tokens) || other.tokens == tokens));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,user,tokens);

@override
String toString() {
  return 'AuthenticationResponseModel(user: $user, tokens: $tokens)';
}


}

/// @nodoc
abstract mixin class _$AuthenticationResponseModelCopyWith<$Res> implements $AuthenticationResponseModelCopyWith<$Res> {
  factory _$AuthenticationResponseModelCopyWith(_AuthenticationResponseModel value, $Res Function(_AuthenticationResponseModel) _then) = __$AuthenticationResponseModelCopyWithImpl;
@override @useResult
$Res call({
 AuthUserModel user, SessionTokensModel tokens
});


@override $AuthUserModelCopyWith<$Res> get user;@override $SessionTokensModelCopyWith<$Res> get tokens;

}
/// @nodoc
class __$AuthenticationResponseModelCopyWithImpl<$Res>
    implements _$AuthenticationResponseModelCopyWith<$Res> {
  __$AuthenticationResponseModelCopyWithImpl(this._self, this._then);

  final _AuthenticationResponseModel _self;
  final $Res Function(_AuthenticationResponseModel) _then;

/// Create a copy of AuthenticationResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? tokens = null,}) {
  return _then(_AuthenticationResponseModel(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUserModel,tokens: null == tokens ? _self.tokens : tokens // ignore: cast_nullable_to_non_nullable
as SessionTokensModel,
  ));
}

/// Create a copy of AuthenticationResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserModelCopyWith<$Res> get user {
  
  return $AuthUserModelCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of AuthenticationResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SessionTokensModelCopyWith<$Res> get tokens {
  
  return $SessionTokensModelCopyWith<$Res>(_self.tokens, (value) {
    return _then(_self.copyWith(tokens: value));
  });
}
}

// dart format on
