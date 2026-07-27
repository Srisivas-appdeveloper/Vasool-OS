// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'customer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LoanInformation {

 int get loanAmountMinor; InterestType get interestType; int get interestRateBasisPoints; DateTime get startDate; DateTime get endDate; CollectionType get collectionType; int get collectionAmountMinor; int get outstandingAmountMinor; int get totalPaidMinor; int get balanceMinor;
/// Create a copy of LoanInformation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoanInformationCopyWith<LoanInformation> get copyWith => _$LoanInformationCopyWithImpl<LoanInformation>(this as LoanInformation, _$identity);

  /// Serializes this LoanInformation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoanInformation&&(identical(other.loanAmountMinor, loanAmountMinor) || other.loanAmountMinor == loanAmountMinor)&&(identical(other.interestType, interestType) || other.interestType == interestType)&&(identical(other.interestRateBasisPoints, interestRateBasisPoints) || other.interestRateBasisPoints == interestRateBasisPoints)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.collectionType, collectionType) || other.collectionType == collectionType)&&(identical(other.collectionAmountMinor, collectionAmountMinor) || other.collectionAmountMinor == collectionAmountMinor)&&(identical(other.outstandingAmountMinor, outstandingAmountMinor) || other.outstandingAmountMinor == outstandingAmountMinor)&&(identical(other.totalPaidMinor, totalPaidMinor) || other.totalPaidMinor == totalPaidMinor)&&(identical(other.balanceMinor, balanceMinor) || other.balanceMinor == balanceMinor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,loanAmountMinor,interestType,interestRateBasisPoints,startDate,endDate,collectionType,collectionAmountMinor,outstandingAmountMinor,totalPaidMinor,balanceMinor);

@override
String toString() {
  return 'LoanInformation(loanAmountMinor: $loanAmountMinor, interestType: $interestType, interestRateBasisPoints: $interestRateBasisPoints, startDate: $startDate, endDate: $endDate, collectionType: $collectionType, collectionAmountMinor: $collectionAmountMinor, outstandingAmountMinor: $outstandingAmountMinor, totalPaidMinor: $totalPaidMinor, balanceMinor: $balanceMinor)';
}


}

/// @nodoc
abstract mixin class $LoanInformationCopyWith<$Res>  {
  factory $LoanInformationCopyWith(LoanInformation value, $Res Function(LoanInformation) _then) = _$LoanInformationCopyWithImpl;
@useResult
$Res call({
 int loanAmountMinor, InterestType interestType, int interestRateBasisPoints, DateTime startDate, DateTime endDate, CollectionType collectionType, int collectionAmountMinor, int outstandingAmountMinor, int totalPaidMinor, int balanceMinor
});




}
/// @nodoc
class _$LoanInformationCopyWithImpl<$Res>
    implements $LoanInformationCopyWith<$Res> {
  _$LoanInformationCopyWithImpl(this._self, this._then);

  final LoanInformation _self;
  final $Res Function(LoanInformation) _then;

/// Create a copy of LoanInformation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loanAmountMinor = null,Object? interestType = null,Object? interestRateBasisPoints = null,Object? startDate = null,Object? endDate = null,Object? collectionType = null,Object? collectionAmountMinor = null,Object? outstandingAmountMinor = null,Object? totalPaidMinor = null,Object? balanceMinor = null,}) {
  return _then(_self.copyWith(
loanAmountMinor: null == loanAmountMinor ? _self.loanAmountMinor : loanAmountMinor // ignore: cast_nullable_to_non_nullable
as int,interestType: null == interestType ? _self.interestType : interestType // ignore: cast_nullable_to_non_nullable
as InterestType,interestRateBasisPoints: null == interestRateBasisPoints ? _self.interestRateBasisPoints : interestRateBasisPoints // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,collectionType: null == collectionType ? _self.collectionType : collectionType // ignore: cast_nullable_to_non_nullable
as CollectionType,collectionAmountMinor: null == collectionAmountMinor ? _self.collectionAmountMinor : collectionAmountMinor // ignore: cast_nullable_to_non_nullable
as int,outstandingAmountMinor: null == outstandingAmountMinor ? _self.outstandingAmountMinor : outstandingAmountMinor // ignore: cast_nullable_to_non_nullable
as int,totalPaidMinor: null == totalPaidMinor ? _self.totalPaidMinor : totalPaidMinor // ignore: cast_nullable_to_non_nullable
as int,balanceMinor: null == balanceMinor ? _self.balanceMinor : balanceMinor // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [LoanInformation].
extension LoanInformationPatterns on LoanInformation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoanInformation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoanInformation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoanInformation value)  $default,){
final _that = this;
switch (_that) {
case _LoanInformation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoanInformation value)?  $default,){
final _that = this;
switch (_that) {
case _LoanInformation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int loanAmountMinor,  InterestType interestType,  int interestRateBasisPoints,  DateTime startDate,  DateTime endDate,  CollectionType collectionType,  int collectionAmountMinor,  int outstandingAmountMinor,  int totalPaidMinor,  int balanceMinor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoanInformation() when $default != null:
return $default(_that.loanAmountMinor,_that.interestType,_that.interestRateBasisPoints,_that.startDate,_that.endDate,_that.collectionType,_that.collectionAmountMinor,_that.outstandingAmountMinor,_that.totalPaidMinor,_that.balanceMinor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int loanAmountMinor,  InterestType interestType,  int interestRateBasisPoints,  DateTime startDate,  DateTime endDate,  CollectionType collectionType,  int collectionAmountMinor,  int outstandingAmountMinor,  int totalPaidMinor,  int balanceMinor)  $default,) {final _that = this;
switch (_that) {
case _LoanInformation():
return $default(_that.loanAmountMinor,_that.interestType,_that.interestRateBasisPoints,_that.startDate,_that.endDate,_that.collectionType,_that.collectionAmountMinor,_that.outstandingAmountMinor,_that.totalPaidMinor,_that.balanceMinor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int loanAmountMinor,  InterestType interestType,  int interestRateBasisPoints,  DateTime startDate,  DateTime endDate,  CollectionType collectionType,  int collectionAmountMinor,  int outstandingAmountMinor,  int totalPaidMinor,  int balanceMinor)?  $default,) {final _that = this;
switch (_that) {
case _LoanInformation() when $default != null:
return $default(_that.loanAmountMinor,_that.interestType,_that.interestRateBasisPoints,_that.startDate,_that.endDate,_that.collectionType,_that.collectionAmountMinor,_that.outstandingAmountMinor,_that.totalPaidMinor,_that.balanceMinor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LoanInformation extends LoanInformation {
  const _LoanInformation({required this.loanAmountMinor, required this.interestType, required this.interestRateBasisPoints, required this.startDate, required this.endDate, required this.collectionType, required this.collectionAmountMinor, required this.outstandingAmountMinor, required this.totalPaidMinor, required this.balanceMinor}): super._();
  factory _LoanInformation.fromJson(Map<String, dynamic> json) => _$LoanInformationFromJson(json);

@override final  int loanAmountMinor;
@override final  InterestType interestType;
@override final  int interestRateBasisPoints;
@override final  DateTime startDate;
@override final  DateTime endDate;
@override final  CollectionType collectionType;
@override final  int collectionAmountMinor;
@override final  int outstandingAmountMinor;
@override final  int totalPaidMinor;
@override final  int balanceMinor;

/// Create a copy of LoanInformation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoanInformationCopyWith<_LoanInformation> get copyWith => __$LoanInformationCopyWithImpl<_LoanInformation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LoanInformationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoanInformation&&(identical(other.loanAmountMinor, loanAmountMinor) || other.loanAmountMinor == loanAmountMinor)&&(identical(other.interestType, interestType) || other.interestType == interestType)&&(identical(other.interestRateBasisPoints, interestRateBasisPoints) || other.interestRateBasisPoints == interestRateBasisPoints)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.collectionType, collectionType) || other.collectionType == collectionType)&&(identical(other.collectionAmountMinor, collectionAmountMinor) || other.collectionAmountMinor == collectionAmountMinor)&&(identical(other.outstandingAmountMinor, outstandingAmountMinor) || other.outstandingAmountMinor == outstandingAmountMinor)&&(identical(other.totalPaidMinor, totalPaidMinor) || other.totalPaidMinor == totalPaidMinor)&&(identical(other.balanceMinor, balanceMinor) || other.balanceMinor == balanceMinor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,loanAmountMinor,interestType,interestRateBasisPoints,startDate,endDate,collectionType,collectionAmountMinor,outstandingAmountMinor,totalPaidMinor,balanceMinor);

@override
String toString() {
  return 'LoanInformation(loanAmountMinor: $loanAmountMinor, interestType: $interestType, interestRateBasisPoints: $interestRateBasisPoints, startDate: $startDate, endDate: $endDate, collectionType: $collectionType, collectionAmountMinor: $collectionAmountMinor, outstandingAmountMinor: $outstandingAmountMinor, totalPaidMinor: $totalPaidMinor, balanceMinor: $balanceMinor)';
}


}

/// @nodoc
abstract mixin class _$LoanInformationCopyWith<$Res> implements $LoanInformationCopyWith<$Res> {
  factory _$LoanInformationCopyWith(_LoanInformation value, $Res Function(_LoanInformation) _then) = __$LoanInformationCopyWithImpl;
@override @useResult
$Res call({
 int loanAmountMinor, InterestType interestType, int interestRateBasisPoints, DateTime startDate, DateTime endDate, CollectionType collectionType, int collectionAmountMinor, int outstandingAmountMinor, int totalPaidMinor, int balanceMinor
});




}
/// @nodoc
class __$LoanInformationCopyWithImpl<$Res>
    implements _$LoanInformationCopyWith<$Res> {
  __$LoanInformationCopyWithImpl(this._self, this._then);

  final _LoanInformation _self;
  final $Res Function(_LoanInformation) _then;

/// Create a copy of LoanInformation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loanAmountMinor = null,Object? interestType = null,Object? interestRateBasisPoints = null,Object? startDate = null,Object? endDate = null,Object? collectionType = null,Object? collectionAmountMinor = null,Object? outstandingAmountMinor = null,Object? totalPaidMinor = null,Object? balanceMinor = null,}) {
  return _then(_LoanInformation(
loanAmountMinor: null == loanAmountMinor ? _self.loanAmountMinor : loanAmountMinor // ignore: cast_nullable_to_non_nullable
as int,interestType: null == interestType ? _self.interestType : interestType // ignore: cast_nullable_to_non_nullable
as InterestType,interestRateBasisPoints: null == interestRateBasisPoints ? _self.interestRateBasisPoints : interestRateBasisPoints // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,collectionType: null == collectionType ? _self.collectionType : collectionType // ignore: cast_nullable_to_non_nullable
as CollectionType,collectionAmountMinor: null == collectionAmountMinor ? _self.collectionAmountMinor : collectionAmountMinor // ignore: cast_nullable_to_non_nullable
as int,outstandingAmountMinor: null == outstandingAmountMinor ? _self.outstandingAmountMinor : outstandingAmountMinor // ignore: cast_nullable_to_non_nullable
as int,totalPaidMinor: null == totalPaidMinor ? _self.totalPaidMinor : totalPaidMinor // ignore: cast_nullable_to_non_nullable
as int,balanceMinor: null == balanceMinor ? _self.balanceMinor : balanceMinor // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Customer {

 String get id; String get customerCode; String get fullName; String get mobileNumber; String get address; String get city; String get state; String get pinCode; CustomerStatus get status; String get notes; LoanInformation get loan; DateTime get createdAt; DateTime get updatedAt; String? get alternateNumber; String? get email; String? get aadhaarNumber; String? get panNumber; String? get photoPath; DateTime? get deletedAt; List<CollectionLocation> get collectionLocations;
/// Create a copy of Customer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerCopyWith<Customer> get copyWith => _$CustomerCopyWithImpl<Customer>(this as Customer, _$identity);

  /// Serializes this Customer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Customer&&(identical(other.id, id) || other.id == id)&&(identical(other.customerCode, customerCode) || other.customerCode == customerCode)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.mobileNumber, mobileNumber) || other.mobileNumber == mobileNumber)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.state, state) || other.state == state)&&(identical(other.pinCode, pinCode) || other.pinCode == pinCode)&&(identical(other.status, status) || other.status == status)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.loan, loan) || other.loan == loan)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.alternateNumber, alternateNumber) || other.alternateNumber == alternateNumber)&&(identical(other.email, email) || other.email == email)&&(identical(other.aadhaarNumber, aadhaarNumber) || other.aadhaarNumber == aadhaarNumber)&&(identical(other.panNumber, panNumber) || other.panNumber == panNumber)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&const DeepCollectionEquality().equals(other.collectionLocations, collectionLocations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,customerCode,fullName,mobileNumber,address,city,state,pinCode,status,notes,loan,createdAt,updatedAt,alternateNumber,email,aadhaarNumber,panNumber,photoPath,deletedAt,const DeepCollectionEquality().hash(collectionLocations)]);

@override
String toString() {
  return 'Customer(id: $id, customerCode: $customerCode, fullName: $fullName, mobileNumber: $mobileNumber, address: $address, city: $city, state: $state, pinCode: $pinCode, status: $status, notes: $notes, loan: $loan, createdAt: $createdAt, updatedAt: $updatedAt, alternateNumber: $alternateNumber, email: $email, aadhaarNumber: $aadhaarNumber, panNumber: $panNumber, photoPath: $photoPath, deletedAt: $deletedAt, collectionLocations: $collectionLocations)';
}


}

/// @nodoc
abstract mixin class $CustomerCopyWith<$Res>  {
  factory $CustomerCopyWith(Customer value, $Res Function(Customer) _then) = _$CustomerCopyWithImpl;
@useResult
$Res call({
 String id, String customerCode, String fullName, String mobileNumber, String address, String city, String state, String pinCode, CustomerStatus status, String notes, LoanInformation loan, DateTime createdAt, DateTime updatedAt, String? alternateNumber, String? email, String? aadhaarNumber, String? panNumber, String? photoPath, DateTime? deletedAt, List<CollectionLocation> collectionLocations
});


$LoanInformationCopyWith<$Res> get loan;

}
/// @nodoc
class _$CustomerCopyWithImpl<$Res>
    implements $CustomerCopyWith<$Res> {
  _$CustomerCopyWithImpl(this._self, this._then);

  final Customer _self;
  final $Res Function(Customer) _then;

/// Create a copy of Customer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? customerCode = null,Object? fullName = null,Object? mobileNumber = null,Object? address = null,Object? city = null,Object? state = null,Object? pinCode = null,Object? status = null,Object? notes = null,Object? loan = null,Object? createdAt = null,Object? updatedAt = null,Object? alternateNumber = freezed,Object? email = freezed,Object? aadhaarNumber = freezed,Object? panNumber = freezed,Object? photoPath = freezed,Object? deletedAt = freezed,Object? collectionLocations = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerCode: null == customerCode ? _self.customerCode : customerCode // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,mobileNumber: null == mobileNumber ? _self.mobileNumber : mobileNumber // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,pinCode: null == pinCode ? _self.pinCode : pinCode // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CustomerStatus,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,loan: null == loan ? _self.loan : loan // ignore: cast_nullable_to_non_nullable
as LoanInformation,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,alternateNumber: freezed == alternateNumber ? _self.alternateNumber : alternateNumber // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,aadhaarNumber: freezed == aadhaarNumber ? _self.aadhaarNumber : aadhaarNumber // ignore: cast_nullable_to_non_nullable
as String?,panNumber: freezed == panNumber ? _self.panNumber : panNumber // ignore: cast_nullable_to_non_nullable
as String?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,collectionLocations: null == collectionLocations ? _self.collectionLocations : collectionLocations // ignore: cast_nullable_to_non_nullable
as List<CollectionLocation>,
  ));
}
/// Create a copy of Customer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LoanInformationCopyWith<$Res> get loan {
  
  return $LoanInformationCopyWith<$Res>(_self.loan, (value) {
    return _then(_self.copyWith(loan: value));
  });
}
}


/// Adds pattern-matching-related methods to [Customer].
extension CustomerPatterns on Customer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Customer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Customer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Customer value)  $default,){
final _that = this;
switch (_that) {
case _Customer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Customer value)?  $default,){
final _that = this;
switch (_that) {
case _Customer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String customerCode,  String fullName,  String mobileNumber,  String address,  String city,  String state,  String pinCode,  CustomerStatus status,  String notes,  LoanInformation loan,  DateTime createdAt,  DateTime updatedAt,  String? alternateNumber,  String? email,  String? aadhaarNumber,  String? panNumber,  String? photoPath,  DateTime? deletedAt,  List<CollectionLocation> collectionLocations)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Customer() when $default != null:
return $default(_that.id,_that.customerCode,_that.fullName,_that.mobileNumber,_that.address,_that.city,_that.state,_that.pinCode,_that.status,_that.notes,_that.loan,_that.createdAt,_that.updatedAt,_that.alternateNumber,_that.email,_that.aadhaarNumber,_that.panNumber,_that.photoPath,_that.deletedAt,_that.collectionLocations);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String customerCode,  String fullName,  String mobileNumber,  String address,  String city,  String state,  String pinCode,  CustomerStatus status,  String notes,  LoanInformation loan,  DateTime createdAt,  DateTime updatedAt,  String? alternateNumber,  String? email,  String? aadhaarNumber,  String? panNumber,  String? photoPath,  DateTime? deletedAt,  List<CollectionLocation> collectionLocations)  $default,) {final _that = this;
switch (_that) {
case _Customer():
return $default(_that.id,_that.customerCode,_that.fullName,_that.mobileNumber,_that.address,_that.city,_that.state,_that.pinCode,_that.status,_that.notes,_that.loan,_that.createdAt,_that.updatedAt,_that.alternateNumber,_that.email,_that.aadhaarNumber,_that.panNumber,_that.photoPath,_that.deletedAt,_that.collectionLocations);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String customerCode,  String fullName,  String mobileNumber,  String address,  String city,  String state,  String pinCode,  CustomerStatus status,  String notes,  LoanInformation loan,  DateTime createdAt,  DateTime updatedAt,  String? alternateNumber,  String? email,  String? aadhaarNumber,  String? panNumber,  String? photoPath,  DateTime? deletedAt,  List<CollectionLocation> collectionLocations)?  $default,) {final _that = this;
switch (_that) {
case _Customer() when $default != null:
return $default(_that.id,_that.customerCode,_that.fullName,_that.mobileNumber,_that.address,_that.city,_that.state,_that.pinCode,_that.status,_that.notes,_that.loan,_that.createdAt,_that.updatedAt,_that.alternateNumber,_that.email,_that.aadhaarNumber,_that.panNumber,_that.photoPath,_that.deletedAt,_that.collectionLocations);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Customer extends Customer {
  const _Customer({required this.id, required this.customerCode, required this.fullName, required this.mobileNumber, required this.address, required this.city, required this.state, required this.pinCode, required this.status, required this.notes, required this.loan, required this.createdAt, required this.updatedAt, this.alternateNumber, this.email, this.aadhaarNumber, this.panNumber, this.photoPath, this.deletedAt, final  List<CollectionLocation> collectionLocations = const <CollectionLocation>[]}): _collectionLocations = collectionLocations,super._();
  factory _Customer.fromJson(Map<String, dynamic> json) => _$CustomerFromJson(json);

@override final  String id;
@override final  String customerCode;
@override final  String fullName;
@override final  String mobileNumber;
@override final  String address;
@override final  String city;
@override final  String state;
@override final  String pinCode;
@override final  CustomerStatus status;
@override final  String notes;
@override final  LoanInformation loan;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? alternateNumber;
@override final  String? email;
@override final  String? aadhaarNumber;
@override final  String? panNumber;
@override final  String? photoPath;
@override final  DateTime? deletedAt;
 final  List<CollectionLocation> _collectionLocations;
@override@JsonKey() List<CollectionLocation> get collectionLocations {
  if (_collectionLocations is EqualUnmodifiableListView) return _collectionLocations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_collectionLocations);
}


/// Create a copy of Customer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerCopyWith<_Customer> get copyWith => __$CustomerCopyWithImpl<_Customer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Customer&&(identical(other.id, id) || other.id == id)&&(identical(other.customerCode, customerCode) || other.customerCode == customerCode)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.mobileNumber, mobileNumber) || other.mobileNumber == mobileNumber)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.state, state) || other.state == state)&&(identical(other.pinCode, pinCode) || other.pinCode == pinCode)&&(identical(other.status, status) || other.status == status)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.loan, loan) || other.loan == loan)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.alternateNumber, alternateNumber) || other.alternateNumber == alternateNumber)&&(identical(other.email, email) || other.email == email)&&(identical(other.aadhaarNumber, aadhaarNumber) || other.aadhaarNumber == aadhaarNumber)&&(identical(other.panNumber, panNumber) || other.panNumber == panNumber)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&const DeepCollectionEquality().equals(other._collectionLocations, _collectionLocations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,customerCode,fullName,mobileNumber,address,city,state,pinCode,status,notes,loan,createdAt,updatedAt,alternateNumber,email,aadhaarNumber,panNumber,photoPath,deletedAt,const DeepCollectionEquality().hash(_collectionLocations)]);

@override
String toString() {
  return 'Customer(id: $id, customerCode: $customerCode, fullName: $fullName, mobileNumber: $mobileNumber, address: $address, city: $city, state: $state, pinCode: $pinCode, status: $status, notes: $notes, loan: $loan, createdAt: $createdAt, updatedAt: $updatedAt, alternateNumber: $alternateNumber, email: $email, aadhaarNumber: $aadhaarNumber, panNumber: $panNumber, photoPath: $photoPath, deletedAt: $deletedAt, collectionLocations: $collectionLocations)';
}


}

/// @nodoc
abstract mixin class _$CustomerCopyWith<$Res> implements $CustomerCopyWith<$Res> {
  factory _$CustomerCopyWith(_Customer value, $Res Function(_Customer) _then) = __$CustomerCopyWithImpl;
@override @useResult
$Res call({
 String id, String customerCode, String fullName, String mobileNumber, String address, String city, String state, String pinCode, CustomerStatus status, String notes, LoanInformation loan, DateTime createdAt, DateTime updatedAt, String? alternateNumber, String? email, String? aadhaarNumber, String? panNumber, String? photoPath, DateTime? deletedAt, List<CollectionLocation> collectionLocations
});


@override $LoanInformationCopyWith<$Res> get loan;

}
/// @nodoc
class __$CustomerCopyWithImpl<$Res>
    implements _$CustomerCopyWith<$Res> {
  __$CustomerCopyWithImpl(this._self, this._then);

  final _Customer _self;
  final $Res Function(_Customer) _then;

/// Create a copy of Customer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? customerCode = null,Object? fullName = null,Object? mobileNumber = null,Object? address = null,Object? city = null,Object? state = null,Object? pinCode = null,Object? status = null,Object? notes = null,Object? loan = null,Object? createdAt = null,Object? updatedAt = null,Object? alternateNumber = freezed,Object? email = freezed,Object? aadhaarNumber = freezed,Object? panNumber = freezed,Object? photoPath = freezed,Object? deletedAt = freezed,Object? collectionLocations = null,}) {
  return _then(_Customer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerCode: null == customerCode ? _self.customerCode : customerCode // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,mobileNumber: null == mobileNumber ? _self.mobileNumber : mobileNumber // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,pinCode: null == pinCode ? _self.pinCode : pinCode // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CustomerStatus,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,loan: null == loan ? _self.loan : loan // ignore: cast_nullable_to_non_nullable
as LoanInformation,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,alternateNumber: freezed == alternateNumber ? _self.alternateNumber : alternateNumber // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,aadhaarNumber: freezed == aadhaarNumber ? _self.aadhaarNumber : aadhaarNumber // ignore: cast_nullable_to_non_nullable
as String?,panNumber: freezed == panNumber ? _self.panNumber : panNumber // ignore: cast_nullable_to_non_nullable
as String?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,collectionLocations: null == collectionLocations ? _self._collectionLocations : collectionLocations // ignore: cast_nullable_to_non_nullable
as List<CollectionLocation>,
  ));
}

/// Create a copy of Customer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LoanInformationCopyWith<$Res> get loan {
  
  return $LoanInformationCopyWith<$Res>(_self.loan, (value) {
    return _then(_self.copyWith(loan: value));
  });
}
}

// dart format on
