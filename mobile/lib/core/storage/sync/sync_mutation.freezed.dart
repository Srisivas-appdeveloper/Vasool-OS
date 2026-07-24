// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_mutation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SyncMutation {

 String get id; String get businessId; String get entityType; String get entityId; SyncOperation get operation; Map<String, Object?> get payload; DateTime get occurredAt; int get attemptCount;
/// Create a copy of SyncMutation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncMutationCopyWith<SyncMutation> get copyWith => _$SyncMutationCopyWithImpl<SyncMutation>(this as SyncMutation, _$identity);

  /// Serializes this SyncMutation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncMutation&&(identical(other.id, id) || other.id == id)&&(identical(other.businessId, businessId) || other.businessId == businessId)&&(identical(other.entityType, entityType) || other.entityType == entityType)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&(identical(other.operation, operation) || other.operation == operation)&&const DeepCollectionEquality().equals(other.payload, payload)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.attemptCount, attemptCount) || other.attemptCount == attemptCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,businessId,entityType,entityId,operation,const DeepCollectionEquality().hash(payload),occurredAt,attemptCount);

@override
String toString() {
  return 'SyncMutation(id: $id, businessId: $businessId, entityType: $entityType, entityId: $entityId, operation: $operation, payload: $payload, occurredAt: $occurredAt, attemptCount: $attemptCount)';
}


}

/// @nodoc
abstract mixin class $SyncMutationCopyWith<$Res>  {
  factory $SyncMutationCopyWith(SyncMutation value, $Res Function(SyncMutation) _then) = _$SyncMutationCopyWithImpl;
@useResult
$Res call({
 String id, String businessId, String entityType, String entityId, SyncOperation operation, Map<String, Object?> payload, DateTime occurredAt, int attemptCount
});




}
/// @nodoc
class _$SyncMutationCopyWithImpl<$Res>
    implements $SyncMutationCopyWith<$Res> {
  _$SyncMutationCopyWithImpl(this._self, this._then);

  final SyncMutation _self;
  final $Res Function(SyncMutation) _then;

/// Create a copy of SyncMutation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? businessId = null,Object? entityType = null,Object? entityId = null,Object? operation = null,Object? payload = null,Object? occurredAt = null,Object? attemptCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,businessId: null == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as String,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,operation: null == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as SyncOperation,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,attemptCount: null == attemptCount ? _self.attemptCount : attemptCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncMutation].
extension SyncMutationPatterns on SyncMutation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncMutation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncMutation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncMutation value)  $default,){
final _that = this;
switch (_that) {
case _SyncMutation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncMutation value)?  $default,){
final _that = this;
switch (_that) {
case _SyncMutation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String businessId,  String entityType,  String entityId,  SyncOperation operation,  Map<String, Object?> payload,  DateTime occurredAt,  int attemptCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncMutation() when $default != null:
return $default(_that.id,_that.businessId,_that.entityType,_that.entityId,_that.operation,_that.payload,_that.occurredAt,_that.attemptCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String businessId,  String entityType,  String entityId,  SyncOperation operation,  Map<String, Object?> payload,  DateTime occurredAt,  int attemptCount)  $default,) {final _that = this;
switch (_that) {
case _SyncMutation():
return $default(_that.id,_that.businessId,_that.entityType,_that.entityId,_that.operation,_that.payload,_that.occurredAt,_that.attemptCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String businessId,  String entityType,  String entityId,  SyncOperation operation,  Map<String, Object?> payload,  DateTime occurredAt,  int attemptCount)?  $default,) {final _that = this;
switch (_that) {
case _SyncMutation() when $default != null:
return $default(_that.id,_that.businessId,_that.entityType,_that.entityId,_that.operation,_that.payload,_that.occurredAt,_that.attemptCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SyncMutation implements SyncMutation {
  const _SyncMutation({required this.id, required this.businessId, required this.entityType, required this.entityId, required this.operation, required final  Map<String, Object?> payload, required this.occurredAt, this.attemptCount = 0}): _payload = payload;
  factory _SyncMutation.fromJson(Map<String, dynamic> json) => _$SyncMutationFromJson(json);

@override final  String id;
@override final  String businessId;
@override final  String entityType;
@override final  String entityId;
@override final  SyncOperation operation;
 final  Map<String, Object?> _payload;
@override Map<String, Object?> get payload {
  if (_payload is EqualUnmodifiableMapView) return _payload;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_payload);
}

@override final  DateTime occurredAt;
@override@JsonKey() final  int attemptCount;

/// Create a copy of SyncMutation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncMutationCopyWith<_SyncMutation> get copyWith => __$SyncMutationCopyWithImpl<_SyncMutation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SyncMutationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncMutation&&(identical(other.id, id) || other.id == id)&&(identical(other.businessId, businessId) || other.businessId == businessId)&&(identical(other.entityType, entityType) || other.entityType == entityType)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&(identical(other.operation, operation) || other.operation == operation)&&const DeepCollectionEquality().equals(other._payload, _payload)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.attemptCount, attemptCount) || other.attemptCount == attemptCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,businessId,entityType,entityId,operation,const DeepCollectionEquality().hash(_payload),occurredAt,attemptCount);

@override
String toString() {
  return 'SyncMutation(id: $id, businessId: $businessId, entityType: $entityType, entityId: $entityId, operation: $operation, payload: $payload, occurredAt: $occurredAt, attemptCount: $attemptCount)';
}


}

/// @nodoc
abstract mixin class _$SyncMutationCopyWith<$Res> implements $SyncMutationCopyWith<$Res> {
  factory _$SyncMutationCopyWith(_SyncMutation value, $Res Function(_SyncMutation) _then) = __$SyncMutationCopyWithImpl;
@override @useResult
$Res call({
 String id, String businessId, String entityType, String entityId, SyncOperation operation, Map<String, Object?> payload, DateTime occurredAt, int attemptCount
});




}
/// @nodoc
class __$SyncMutationCopyWithImpl<$Res>
    implements _$SyncMutationCopyWith<$Res> {
  __$SyncMutationCopyWithImpl(this._self, this._then);

  final _SyncMutation _self;
  final $Res Function(_SyncMutation) _then;

/// Create a copy of SyncMutation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? businessId = null,Object? entityType = null,Object? entityId = null,Object? operation = null,Object? payload = null,Object? occurredAt = null,Object? attemptCount = null,}) {
  return _then(_SyncMutation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,businessId: null == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as String,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,operation: null == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as SyncOperation,payload: null == payload ? _self._payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,attemptCount: null == attemptCount ? _self.attemptCount : attemptCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
