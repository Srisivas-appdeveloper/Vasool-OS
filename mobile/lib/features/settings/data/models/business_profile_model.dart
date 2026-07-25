import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';

class BusinessProfileModel extends BusinessProfile {
  const BusinessProfileModel({
    required super.businessName,
    required super.gstNumber,
    required super.address,
    required super.phone,
    required super.email,
    required super.currency,
    required super.timeZone,
    required super.dateFormat,
    required super.branches,
  });

  factory BusinessProfileModel.fromEntity(BusinessProfile entity) {
    return BusinessProfileModel(
      businessName: entity.businessName,
      gstNumber: entity.gstNumber,
      address: entity.address,
      phone: entity.phone,
      email: entity.email,
      currency: entity.currency,
      timeZone: entity.timeZone,
      dateFormat: entity.dateFormat,
      branches: entity.branches,
    );
  }

  factory BusinessProfileModel.fromJson(Map<String, dynamic> json) {
    return BusinessProfileModel(
      businessName: json['businessName'] as String? ??
          BusinessProfile.defaultProfile.businessName,
      gstNumber: json['gstNumber'] as String? ??
          BusinessProfile.defaultProfile.gstNumber,
      address:
          json['address'] as String? ?? BusinessProfile.defaultProfile.address,
      phone: json['phone'] as String? ?? BusinessProfile.defaultProfile.phone,
      email: json['email'] as String? ?? BusinessProfile.defaultProfile.email,
      currency:
          json['currency'] as String? ?? BusinessProfile.defaultProfile.currency,
      timeZone:
          json['timeZone'] as String? ?? BusinessProfile.defaultProfile.timeZone,
      dateFormat: json['dateFormat'] as String? ??
          BusinessProfile.defaultProfile.dateFormat,
      branches: (json['branches'] as List<dynamic>?)
              ?.map((dynamic e) => e.toString())
              .toList() ??
          BusinessProfile.defaultProfile.branches,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'businessName': businessName,
      'gstNumber': gstNumber,
      'address': address,
      'phone': phone,
      'email': email,
      'currency': currency,
      'timeZone': timeZone,
      'dateFormat': dateFormat,
      'branches': branches,
    };
  }
}
