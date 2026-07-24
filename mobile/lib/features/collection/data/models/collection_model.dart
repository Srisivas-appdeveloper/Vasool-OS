import 'dart:convert';

import 'package:vasool_os/features/collection/domain/entities/collection.dart';

final class CollectionModel {
  const CollectionModel(this.collection);

  factory CollectionModel.fromDomain(Collection collection) =>
      CollectionModel(collection);

  factory CollectionModel.fromJson(Map<String, Object?> json) =>
      CollectionModel(Collection.fromJson(json));

  factory CollectionModel.fromStorage(Object? value) {
    if (value is! String) {
      throw const FormatException(
        'Expected an encrypted collection JSON string.',
      );
    }
    final Object? decoded = jsonDecode(value);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Expected a collection JSON object.');
    }
    return CollectionModel.fromJson(decoded);
  }

  final Collection collection;

  Collection toDomain() => collection;

  String toStorage() => jsonEncode(collection.toJson());
}
