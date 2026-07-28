import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';

/// Everything the wizard collects across its four steps. Registration
/// itself is performed by the authentication feature's `Register` usecase
/// (business + admin fields → backend `/auth/register`), invoked directly
/// by `BusinessRegistrationSubmitController.submit` — the Business Profile
/// and primary `BusinessUser` are then hydrated back down from the backend
/// by `SyncAfterLogin`, so nothing here creates them locally. Only [mpin]
/// stays purely local: it's a device-local quick-unlock secret, unaffected
/// by the backend-auth migration.
final class RegisterBusinessInput {
  const RegisterBusinessInput({
    required this.businessName,
    required this.businessType,
    required this.businessMobile,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.pinCode,
    required this.fullName,
    required this.adminMobile,
    required this.username,
    required this.password,
    required this.mpin,
    this.businessEmail = '',
    this.gstNumber = '',
    this.adminEmail,
    this.logoPath,
  });

  final String address;
  final String? adminEmail;
  final String adminMobile;
  final String businessEmail;
  final String businessMobile;
  final String businessName;
  final BusinessType businessType;
  final String city;
  final String country;
  final String fullName;
  final String gstNumber;
  final String? logoPath;
  final String mpin;
  final String password;
  final String pinCode;
  final String state;
  final String username;
}
