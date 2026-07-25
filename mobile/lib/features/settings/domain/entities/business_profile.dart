import 'package:equatable/equatable.dart';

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
      );

  static const BusinessProfile defaultProfile = BusinessProfile(
    businessName: 'Vasool Financial Services Pvt Ltd',
    gstNumber: '33AAAAA0000A1Z5',
    address: '123 Mount Road, Anna Salai, Chennai, Tamil Nadu - 600002',
    phone: '+91 44 2815 0000',
    email: 'contact@vasoolfinance.com',
    currency: 'INR (₹)',
    timeZone: 'Asia/Kolkata (IST)',
    dateFormat: 'DD/MM/YYYY',
    branches: <String>[
      'Chennai Main Branch',
      'Coimbatore North Branch',
      'Madurai Central Branch',
      'Trichy Branch',
    ],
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
      ];
}
