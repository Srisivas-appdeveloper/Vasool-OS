import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';

enum BusinessType {
  financeCompany,
  moneyLending,
  chitFund,
  collectionAgency,
  partnershipFirm,
  privateLimited,
  llp,
  soleProprietorship,
  other,
}

class BusinessProfile extends Equatable {
  const BusinessProfile({
    required this.businessName,
    required this.gstNumber,
    required this.address,
    required this.phone,
    required this.email,
    required this.currency,
    required this.timeZone,
    required this.dateFormat,
    required this.branches,
    required this.id,
    required this.city,
    required this.state,
    required this.country,
    required this.pinCode,
    required this.businessType,
    required this.collectionFrequency,
    required this.workingDays,
    required this.createdAt,
    required this.updatedAt,
    required this.registeredAppVersion,
    this.logoPath,
  });

  factory BusinessProfile.fromJson(Map<String, Object?> json) => BusinessProfile(
        businessName: json['businessName'] as String? ?? json['business_name'] as String? ?? '',
        gstNumber: json['gstNumber'] as String? ?? json['gst_number'] as String? ?? '',
        address: json['address'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        email: json['email'] as String? ?? '',
        currency: json['currency'] as String? ?? 'INR (₹)',
        timeZone: json['timeZone'] as String? ?? json['time_zone'] as String? ?? 'Asia/Kolkata (IST)',
        dateFormat: json['dateFormat'] as String? ?? json['date_format'] as String? ?? 'DD/MM/YYYY',
        branches: (json['branches'] as List<Object?>?)?.map((e) => e.toString()).toList() ?? const <String>[],
        id: json['id'] as String? ?? defaultProfile.id,
        city: json['city'] as String? ?? defaultProfile.city,
        state: json['state'] as String? ?? defaultProfile.state,
        country: json['country'] as String? ?? defaultProfile.country,
        pinCode: json['pinCode'] as String? ?? defaultProfile.pinCode,
        logoPath: json['logoPath'] as String?,
        businessType: BusinessType.values.firstWhere(
          (BusinessType value) => value.name == json['businessType'],
          orElse: () => defaultProfile.businessType,
        ),
        collectionFrequency: CollectionType.values.firstWhere(
          (CollectionType value) => value.name == json['collectionFrequency'],
          orElse: () => defaultProfile.collectionFrequency,
        ),
        workingDays: (json['workingDays'] as List<Object?>?)
                ?.map((Object? e) => e as int)
                .toSet() ??
            defaultProfile.workingDays,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            defaultProfile.createdAt,
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            defaultProfile.updatedAt,
        registeredAppVersion:
            json['registeredAppVersion'] as String? ?? defaultProfile.registeredAppVersion,
      );

  static final DateTime _defaultTimestamp = DateTime.utc(2026);

  static final BusinessProfile defaultProfile = BusinessProfile(
    businessName: 'Vasool Financial Services Pvt Ltd',
    gstNumber: '33AAAAA0000A1Z5',
    address: '123 Mount Road, Anna Salai',
    city: 'Chennai',
    state: 'Tamil Nadu',
    country: 'India',
    pinCode: '600002',
    phone: '+91 44 2815 0000',
    email: 'contact@vasoolfinance.com',
    currency: 'INR (₹)',
    timeZone: 'Asia/Kolkata (IST)',
    dateFormat: 'DD/MM/YYYY',
    branches: const <String>[
      'Chennai Main Branch',
      'Coimbatore North Branch',
      'Madurai Central Branch',
      'Trichy Branch',
    ],
    id: 'default-business',
    businessType: BusinessType.financeCompany,
    collectionFrequency: CollectionType.daily,
    workingDays: const <int>{
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
    },
    createdAt: _defaultTimestamp,
    updatedAt: _defaultTimestamp,
    registeredAppVersion: '0.0.0',
  );

  final String businessName;
  final String gstNumber;
  final String address;
  final String phone;
  final String email;
  final String currency;
  final String timeZone;
  final String dateFormat;
  final List<String> branches;
  final String id;
  final String city;
  final String state;
  final String country;
  final String pinCode;
  final String? logoPath;
  final BusinessType businessType;
  final CollectionType collectionFrequency;
  final Set<int> workingDays;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String registeredAppVersion;

  Map<String, Object?> toJson() => <String, Object?>{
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

  BusinessProfile copyWith({
    String? businessName,
    String? gstNumber,
    String? address,
    String? phone,
    String? email,
    String? currency,
    String? timeZone,
    String? dateFormat,
    List<String>? branches,
    String? id,
    String? city,
    String? state,
    String? country,
    String? pinCode,
    String? logoPath,
    BusinessType? businessType,
    CollectionType? collectionFrequency,
    Set<int>? workingDays,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? registeredAppVersion,
  }) {
    return BusinessProfile(
      businessName: businessName ?? this.businessName,
      gstNumber: gstNumber ?? this.gstNumber,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      currency: currency ?? this.currency,
      timeZone: timeZone ?? this.timeZone,
      dateFormat: dateFormat ?? this.dateFormat,
      branches: branches ?? this.branches,
      id: id ?? this.id,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      pinCode: pinCode ?? this.pinCode,
      logoPath: logoPath ?? this.logoPath,
      businessType: businessType ?? this.businessType,
      collectionFrequency: collectionFrequency ?? this.collectionFrequency,
      workingDays: workingDays ?? this.workingDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      registeredAppVersion: registeredAppVersion ?? this.registeredAppVersion,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        businessName,
        gstNumber,
        address,
        phone,
        email,
        currency,
        timeZone,
        dateFormat,
        branches,
        id,
        city,
        state,
        country,
        pinCode,
        logoPath,
        businessType,
        collectionFrequency,
        workingDays,
        createdAt,
        updatedAt,
        registeredAppVersion,
      ];
}
