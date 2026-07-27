// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'collection.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Collection {

 String get id; String get collectionCode; String get customerId; DateTime get scheduledDate; int get dueAmountMinor; int get paidAmountMinor; int get remainingAmountMinor; PaymentStatus get status; PaymentMethod get paymentMethod; String get collectorId; String get notes; CollectionSyncStatus get syncStatus; DateTime get createdAt; DateTime get updatedAt; DateTime? get paymentDate; double? get latitude; double? get longitude; String? get lastSyncError; int get syncAttemptCount; CollectionSkipReason? get skipReason;
/// Create a copy of Collection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CollectionCopyWith<Collection> get copyWith => _$CollectionCopyWithImpl<Collection>(this as Collection, _$identity);

  /// Serializes this Collection to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Collection&&(identical(other.id, id) || other.id == id)&&(identical(other.collectionCode, collectionCode) || other.collectionCode == collectionCode)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.scheduledDate, scheduledDate) || other.scheduledDate == scheduledDate)&&(identical(other.dueAmountMinor, dueAmountMinor) || other.dueAmountMinor == dueAmountMinor)&&(identical(other.paidAmountMinor, paidAmountMinor) || other.paidAmountMinor == paidAmountMinor)&&(identical(other.remainingAmountMinor, remainingAmountMinor) || other.remainingAmountMinor == remainingAmountMinor)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.collectorId, collectorId) || other.collectorId == collectorId)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.syncStatus, syncStatus) || other.syncStatus == syncStatus)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.paymentDate, paymentDate) || other.paymentDate == paymentDate)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.lastSyncError, lastSyncError) || other.lastSyncError == lastSyncError)&&(identical(other.syncAttemptCount, syncAttemptCount) || other.syncAttemptCount == syncAttemptCount)&&(identical(other.skipReason, skipReason) || other.skipReason == skipReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,collectionCode,customerId,scheduledDate,dueAmountMinor,paidAmountMinor,remainingAmountMinor,status,paymentMethod,collectorId,notes,syncStatus,createdAt,updatedAt,paymentDate,latitude,longitude,lastSyncError,syncAttemptCount,skipReason]);

@override
String toString() {
  return 'Collection(id: $id, collectionCode: $collectionCode, customerId: $customerId, scheduledDate: $scheduledDate, dueAmountMinor: $dueAmountMinor, paidAmountMinor: $paidAmountMinor, remainingAmountMinor: $remainingAmountMinor, status: $status, paymentMethod: $paymentMethod, collectorId: $collectorId, notes: $notes, syncStatus: $syncStatus, createdAt: $createdAt, updatedAt: $updatedAt, paymentDate: $paymentDate, latitude: $latitude, longitude: $longitude, lastSyncError: $lastSyncError, syncAttemptCount: $syncAttemptCount, skipReason: $skipReason)';
}


}

/// @nodoc
abstract mixin class $CollectionCopyWith<$Res>  {
  factory $CollectionCopyWith(Collection value, $Res Function(Collection) _then) = _$CollectionCopyWithImpl;
@useResult
$Res call({
 String id, String collectionCode, String customerId, DateTime scheduledDate, int dueAmountMinor, int paidAmountMinor, int remainingAmountMinor, PaymentStatus status, PaymentMethod paymentMethod, String collectorId, String notes, CollectionSyncStatus syncStatus, DateTime createdAt, DateTime updatedAt, DateTime? paymentDate, double? latitude, double? longitude, String? lastSyncError, int syncAttemptCount, CollectionSkipReason? skipReason
});




}
/// @nodoc
class _$CollectionCopyWithImpl<$Res>
    implements $CollectionCopyWith<$Res> {
  _$CollectionCopyWithImpl(this._self, this._then);

  final Collection _self;
  final $Res Function(Collection) _then;

/// Create a copy of Collection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? collectionCode = null,Object? customerId = null,Object? scheduledDate = null,Object? dueAmountMinor = null,Object? paidAmountMinor = null,Object? remainingAmountMinor = null,Object? status = null,Object? paymentMethod = null,Object? collectorId = null,Object? notes = null,Object? syncStatus = null,Object? createdAt = null,Object? updatedAt = null,Object? paymentDate = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? lastSyncError = freezed,Object? syncAttemptCount = null,Object? skipReason = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collectionCode: null == collectionCode ? _self.collectionCode : collectionCode // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,scheduledDate: null == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime,dueAmountMinor: null == dueAmountMinor ? _self.dueAmountMinor : dueAmountMinor // ignore: cast_nullable_to_non_nullable
as int,paidAmountMinor: null == paidAmountMinor ? _self.paidAmountMinor : paidAmountMinor // ignore: cast_nullable_to_non_nullable
as int,remainingAmountMinor: null == remainingAmountMinor ? _self.remainingAmountMinor : remainingAmountMinor // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PaymentStatus,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,collectorId: null == collectorId ? _self.collectorId : collectorId // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,syncStatus: null == syncStatus ? _self.syncStatus : syncStatus // ignore: cast_nullable_to_non_nullable
as CollectionSyncStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,paymentDate: freezed == paymentDate ? _self.paymentDate : paymentDate // ignore: cast_nullable_to_non_nullable
as DateTime?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,lastSyncError: freezed == lastSyncError ? _self.lastSyncError : lastSyncError // ignore: cast_nullable_to_non_nullable
as String?,syncAttemptCount: null == syncAttemptCount ? _self.syncAttemptCount : syncAttemptCount // ignore: cast_nullable_to_non_nullable
as int,skipReason: freezed == skipReason ? _self.skipReason : skipReason // ignore: cast_nullable_to_non_nullable
as CollectionSkipReason?,
  ));
}

}


/// Adds pattern-matching-related methods to [Collection].
extension CollectionPatterns on Collection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Collection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Collection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Collection value)  $default,){
final _that = this;
switch (_that) {
case _Collection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Collection value)?  $default,){
final _that = this;
switch (_that) {
case _Collection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String collectionCode,  String customerId,  DateTime scheduledDate,  int dueAmountMinor,  int paidAmountMinor,  int remainingAmountMinor,  PaymentStatus status,  PaymentMethod paymentMethod,  String collectorId,  String notes,  CollectionSyncStatus syncStatus,  DateTime createdAt,  DateTime updatedAt,  DateTime? paymentDate,  double? latitude,  double? longitude,  String? lastSyncError,  int syncAttemptCount,  CollectionSkipReason? skipReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Collection() when $default != null:
return $default(_that.id,_that.collectionCode,_that.customerId,_that.scheduledDate,_that.dueAmountMinor,_that.paidAmountMinor,_that.remainingAmountMinor,_that.status,_that.paymentMethod,_that.collectorId,_that.notes,_that.syncStatus,_that.createdAt,_that.updatedAt,_that.paymentDate,_that.latitude,_that.longitude,_that.lastSyncError,_that.syncAttemptCount,_that.skipReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String collectionCode,  String customerId,  DateTime scheduledDate,  int dueAmountMinor,  int paidAmountMinor,  int remainingAmountMinor,  PaymentStatus status,  PaymentMethod paymentMethod,  String collectorId,  String notes,  CollectionSyncStatus syncStatus,  DateTime createdAt,  DateTime updatedAt,  DateTime? paymentDate,  double? latitude,  double? longitude,  String? lastSyncError,  int syncAttemptCount,  CollectionSkipReason? skipReason)  $default,) {final _that = this;
switch (_that) {
case _Collection():
return $default(_that.id,_that.collectionCode,_that.customerId,_that.scheduledDate,_that.dueAmountMinor,_that.paidAmountMinor,_that.remainingAmountMinor,_that.status,_that.paymentMethod,_that.collectorId,_that.notes,_that.syncStatus,_that.createdAt,_that.updatedAt,_that.paymentDate,_that.latitude,_that.longitude,_that.lastSyncError,_that.syncAttemptCount,_that.skipReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String collectionCode,  String customerId,  DateTime scheduledDate,  int dueAmountMinor,  int paidAmountMinor,  int remainingAmountMinor,  PaymentStatus status,  PaymentMethod paymentMethod,  String collectorId,  String notes,  CollectionSyncStatus syncStatus,  DateTime createdAt,  DateTime updatedAt,  DateTime? paymentDate,  double? latitude,  double? longitude,  String? lastSyncError,  int syncAttemptCount,  CollectionSkipReason? skipReason)?  $default,) {final _that = this;
switch (_that) {
case _Collection() when $default != null:
return $default(_that.id,_that.collectionCode,_that.customerId,_that.scheduledDate,_that.dueAmountMinor,_that.paidAmountMinor,_that.remainingAmountMinor,_that.status,_that.paymentMethod,_that.collectorId,_that.notes,_that.syncStatus,_that.createdAt,_that.updatedAt,_that.paymentDate,_that.latitude,_that.longitude,_that.lastSyncError,_that.syncAttemptCount,_that.skipReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Collection extends Collection {
  const _Collection({required this.id, required this.collectionCode, required this.customerId, required this.scheduledDate, required this.dueAmountMinor, required this.paidAmountMinor, required this.remainingAmountMinor, required this.status, required this.paymentMethod, required this.collectorId, required this.notes, required this.syncStatus, required this.createdAt, required this.updatedAt, this.paymentDate, this.latitude, this.longitude, this.lastSyncError, this.syncAttemptCount = 0, this.skipReason}): super._();
  factory _Collection.fromJson(Map<String, dynamic> json) => _$CollectionFromJson(json);

@override final  String id;
@override final  String collectionCode;
@override final  String customerId;
@override final  DateTime scheduledDate;
@override final  int dueAmountMinor;
@override final  int paidAmountMinor;
@override final  int remainingAmountMinor;
@override final  PaymentStatus status;
@override final  PaymentMethod paymentMethod;
@override final  String collectorId;
@override final  String notes;
@override final  CollectionSyncStatus syncStatus;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? paymentDate;
@override final  double? latitude;
@override final  double? longitude;
@override final  String? lastSyncError;
@override@JsonKey() final  int syncAttemptCount;
@override final  CollectionSkipReason? skipReason;

/// Create a copy of Collection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CollectionCopyWith<_Collection> get copyWith => __$CollectionCopyWithImpl<_Collection>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CollectionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Collection&&(identical(other.id, id) || other.id == id)&&(identical(other.collectionCode, collectionCode) || other.collectionCode == collectionCode)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.scheduledDate, scheduledDate) || other.scheduledDate == scheduledDate)&&(identical(other.dueAmountMinor, dueAmountMinor) || other.dueAmountMinor == dueAmountMinor)&&(identical(other.paidAmountMinor, paidAmountMinor) || other.paidAmountMinor == paidAmountMinor)&&(identical(other.remainingAmountMinor, remainingAmountMinor) || other.remainingAmountMinor == remainingAmountMinor)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.collectorId, collectorId) || other.collectorId == collectorId)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.syncStatus, syncStatus) || other.syncStatus == syncStatus)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.paymentDate, paymentDate) || other.paymentDate == paymentDate)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.lastSyncError, lastSyncError) || other.lastSyncError == lastSyncError)&&(identical(other.syncAttemptCount, syncAttemptCount) || other.syncAttemptCount == syncAttemptCount)&&(identical(other.skipReason, skipReason) || other.skipReason == skipReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,collectionCode,customerId,scheduledDate,dueAmountMinor,paidAmountMinor,remainingAmountMinor,status,paymentMethod,collectorId,notes,syncStatus,createdAt,updatedAt,paymentDate,latitude,longitude,lastSyncError,syncAttemptCount,skipReason]);

@override
String toString() {
  return 'Collection(id: $id, collectionCode: $collectionCode, customerId: $customerId, scheduledDate: $scheduledDate, dueAmountMinor: $dueAmountMinor, paidAmountMinor: $paidAmountMinor, remainingAmountMinor: $remainingAmountMinor, status: $status, paymentMethod: $paymentMethod, collectorId: $collectorId, notes: $notes, syncStatus: $syncStatus, createdAt: $createdAt, updatedAt: $updatedAt, paymentDate: $paymentDate, latitude: $latitude, longitude: $longitude, lastSyncError: $lastSyncError, syncAttemptCount: $syncAttemptCount, skipReason: $skipReason)';
}


}

/// @nodoc
abstract mixin class _$CollectionCopyWith<$Res> implements $CollectionCopyWith<$Res> {
  factory _$CollectionCopyWith(_Collection value, $Res Function(_Collection) _then) = __$CollectionCopyWithImpl;
@override @useResult
$Res call({
 String id, String collectionCode, String customerId, DateTime scheduledDate, int dueAmountMinor, int paidAmountMinor, int remainingAmountMinor, PaymentStatus status, PaymentMethod paymentMethod, String collectorId, String notes, CollectionSyncStatus syncStatus, DateTime createdAt, DateTime updatedAt, DateTime? paymentDate, double? latitude, double? longitude, String? lastSyncError, int syncAttemptCount, CollectionSkipReason? skipReason
});




}
/// @nodoc
class __$CollectionCopyWithImpl<$Res>
    implements _$CollectionCopyWith<$Res> {
  __$CollectionCopyWithImpl(this._self, this._then);

  final _Collection _self;
  final $Res Function(_Collection) _then;

/// Create a copy of Collection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? collectionCode = null,Object? customerId = null,Object? scheduledDate = null,Object? dueAmountMinor = null,Object? paidAmountMinor = null,Object? remainingAmountMinor = null,Object? status = null,Object? paymentMethod = null,Object? collectorId = null,Object? notes = null,Object? syncStatus = null,Object? createdAt = null,Object? updatedAt = null,Object? paymentDate = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? lastSyncError = freezed,Object? syncAttemptCount = null,Object? skipReason = freezed,}) {
  return _then(_Collection(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collectionCode: null == collectionCode ? _self.collectionCode : collectionCode // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,scheduledDate: null == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime,dueAmountMinor: null == dueAmountMinor ? _self.dueAmountMinor : dueAmountMinor // ignore: cast_nullable_to_non_nullable
as int,paidAmountMinor: null == paidAmountMinor ? _self.paidAmountMinor : paidAmountMinor // ignore: cast_nullable_to_non_nullable
as int,remainingAmountMinor: null == remainingAmountMinor ? _self.remainingAmountMinor : remainingAmountMinor // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PaymentStatus,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,collectorId: null == collectorId ? _self.collectorId : collectorId // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,syncStatus: null == syncStatus ? _self.syncStatus : syncStatus // ignore: cast_nullable_to_non_nullable
as CollectionSyncStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,paymentDate: freezed == paymentDate ? _self.paymentDate : paymentDate // ignore: cast_nullable_to_non_nullable
as DateTime?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,lastSyncError: freezed == lastSyncError ? _self.lastSyncError : lastSyncError // ignore: cast_nullable_to_non_nullable
as String?,syncAttemptCount: null == syncAttemptCount ? _self.syncAttemptCount : syncAttemptCount // ignore: cast_nullable_to_non_nullable
as int,skipReason: freezed == skipReason ? _self.skipReason : skipReason // ignore: cast_nullable_to_non_nullable
as CollectionSkipReason?,
  ));
}


}

// dart format on
