import 'package:freezed_annotation/freezed_annotation.dart';

part 'collection_location.freezed.dart';
part 'collection_location.g.dart';

enum CollectionLocationType { shop, home, office, market, other }

@freezed
abstract class CollectionLocation with _$CollectionLocation {
  const factory CollectionLocation({
    required String id,
    required CollectionLocationType type,
    required String label,
    required String address,
    required String city,
    required String state,
    required String pinCode,
    double? latitude,
    double? longitude,
    @Default(false) bool isDefault,
  }) = _CollectionLocation;

  const CollectionLocation._();

  factory CollectionLocation.fromJson(Map<String, Object?> json) =>
      _$CollectionLocationFromJson(json);

  bool get hasCoordinates => latitude != null && longitude != null;
}
