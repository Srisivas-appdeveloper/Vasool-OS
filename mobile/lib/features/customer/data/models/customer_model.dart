import 'dart:convert';

import 'package:vasool_os/features/customer/domain/entities/customer.dart';

final class CustomerModel {
  const CustomerModel(this.customer);

  factory CustomerModel.fromDomain(Customer customer) =>
      CustomerModel(customer);

  factory CustomerModel.fromJson(Map<String, Object?> json) =>
      CustomerModel(Customer.fromJson(json));

  factory CustomerModel.fromStorage(Object? value) {
    if (value is! String) {
      throw const FormatException(
        'Expected an encrypted customer JSON string.',
      );
    }
    final Object? decoded = jsonDecode(value);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Expected a customer JSON object.');
    }
    return CustomerModel.fromJson(decoded);
  }

  final Customer customer;

  Customer toDomain() => customer;

  Map<String, Object?> toJson() {
    final Map<String, Object?> json = Map<String, Object?>.from(customer.toJson());
    json['loan'] = customer.loan.toJson();
    json['collectionLocations'] =
        customer.collectionLocations.map((e) => e.toJson()).toList();
    return json;
  }

  String toStorage() => jsonEncode(toJson());
}
