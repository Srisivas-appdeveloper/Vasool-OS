import 'dart:convert';

import 'package:vasool_os/features/users/domain/entities/business_user.dart';

final class BusinessUserModel {
  const BusinessUserModel(this.user);

  factory BusinessUserModel.fromDomain(BusinessUser user) =>
      BusinessUserModel(user);

  factory BusinessUserModel.fromJson(Map<String, Object?> json) =>
      BusinessUserModel(BusinessUser.fromJson(json));

  factory BusinessUserModel.fromStorage(Object? value) {
    if (value is! String) {
      throw const FormatException('Expected an encrypted user JSON string.');
    }
    final Object? decoded = jsonDecode(value);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Expected a user JSON object.');
    }
    return BusinessUserModel.fromJson(decoded);
  }

  final BusinessUser user;

  BusinessUser toDomain() => user;

  Map<String, Object?> toJson() => user.toJson();

  String toStorage() => jsonEncode(toJson());
}
