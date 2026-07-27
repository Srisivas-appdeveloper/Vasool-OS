import 'package:vasool_os/features/customer/domain/entities/customer.dart';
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
    required super.id,
    required super.city,
    required super.state,
    required super.country,
    required super.pinCode,
    required super.businessType,
    required super.collectionFrequency,
    required super.workingDays,
    required super.createdAt,
    required super.updatedAt,
    required super.registeredAppVersion,
    super.logoPath,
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
      id: entity.id,
      city: entity.city,
      state: entity.state,
      country: entity.country,
      pinCode: entity.pinCode,
      logoPath: entity.logoPath,
      businessType: entity.businessType,
      collectionFrequency: entity.collectionFrequency,
      workingDays: entity.workingDays,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      registeredAppVersion: entity.registeredAppVersion,
    );
  }

  factory BusinessProfileModel.fromJson(Map<String, dynamic> json) {
    final BusinessProfile fallback = BusinessProfile.defaultProfile;
    return BusinessProfileModel(
      businessName: json['businessName'] as String? ?? fallback.businessName,
      gstNumber: json['gstNumber'] as String? ?? fallback.gstNumber,
      address: json['address'] as String? ?? fallback.address,
      phone: json['phone'] as String? ?? fallback.phone,
      email: json['email'] as String? ?? fallback.email,
      currency: json['currency'] as String? ?? fallback.currency,
      timeZone: json['timeZone'] as String? ?? fallback.timeZone,
      dateFormat: json['dateFormat'] as String? ?? fallback.dateFormat,
      branches: (json['branches'] as List<dynamic>?)
              ?.map((dynamic e) => e.toString())
              .toList() ??
          fallback.branches,
      id: json['id'] as String? ?? fallback.id,
      city: json['city'] as String? ?? fallback.city,
      state: json['state'] as String? ?? fallback.state,
      country: json['country'] as String? ?? fallback.country,
      pinCode: json['pinCode'] as String? ?? fallback.pinCode,
      logoPath: json['logoPath'] as String?,
      businessType: BusinessType.values.firstWhere(
        (BusinessType value) => value.name == json['businessType'],
        orElse: () => fallback.businessType,
      ),
      collectionFrequency: CollectionType.values.firstWhere(
        (CollectionType value) => value.name == json['collectionFrequency'],
        orElse: () => fallback.collectionFrequency,
      ),
      workingDays: (json['workingDays'] as List<dynamic>?)
              ?.map((dynamic e) => e as int)
              .toSet() ??
          fallback.workingDays,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ?? fallback.createdAt,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? fallback.updatedAt,
      registeredAppVersion:
          json['registeredAppVersion'] as String? ?? fallback.registeredAppVersion,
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
      'id': id,
      'city': city,
      'state': state,
      'country': country,
      'pinCode': pinCode,
      'logoPath': logoPath,
      'businessType': businessType.name,
      'collectionFrequency': collectionFrequency.name,
      'workingDays': workingDays.toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'registeredAppVersion': registeredAppVersion,
    };
  }
}
