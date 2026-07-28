import 'package:equatable/equatable.dart';

/// Everything the backend needs to create a Business and its Primary
/// Administrator in one call. Kept in the authentication feature (rather
/// than onboarding) since it's fundamentally an auth-adjacent bootstrap
/// action — it authenticates the new administrator immediately, same as
/// [LoginCredentials].
final class RegisterBusinessCredentials extends Equatable {
  const RegisterBusinessCredentials({
    required this.businessName,
    required this.businessType,
    required this.businessMobile,
    required this.fullName,
    required this.adminMobile,
    required this.username,
    required this.password,
    this.businessEmail,
    this.gstNumber,
    this.address,
    this.city,
    this.state,
    this.country,
    this.pinCode,
    this.adminEmail,
  });

  final String? address;
  final String? adminEmail;
  final String adminMobile;
  final String? businessEmail;
  final String businessMobile;
  final String businessName;
  final String businessType;
  final String? city;
  final String? country;
  final String fullName;
  final String? gstNumber;
  final String password;
  final String? pinCode;
  final String? state;
  final String username;

  @override
  List<Object?> get props => <Object?>[
    businessName,
    businessType,
    businessMobile,
    businessEmail,
    gstNumber,
    address,
    city,
    state,
    country,
    pinCode,
    fullName,
    adminMobile,
    adminEmail,
    username,
    password,
  ];
}
