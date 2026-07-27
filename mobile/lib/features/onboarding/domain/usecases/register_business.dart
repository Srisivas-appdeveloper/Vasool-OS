import 'package:vasool_os/core/services/app_metadata_service.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/repositories/settings_repository.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/features/users/domain/usecases/create_user.dart';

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

final class RegisterBusinessResult {
  const RegisterBusinessResult({
    required this.business,
    required this.administrator,
  });

  final BusinessUser administrator;
  final BusinessProfile business;
}

/// Creates the business profile and its first user — the Primary
/// Administrator (`UserRole.superAdmin`) — entirely on-device: no backend
/// call. There is no assumption that a business has only one owner; this
/// just bootstraps the first login, and more users (partners, managers,
/// collectors) are added afterwards through User Management. Does not log
/// the administrator in — the wizard controller does that separately via
/// the existing `Login` use case, right after this completes.
final class RegisterBusiness {
  const RegisterBusiness({
    required this.settings,
    required this.createUser,
    required this.appMetadata,
    required this.uuid,
  });

  final AppMetadataService appMetadata;
  final CreateUser createUser;
  final SettingsRepository settings;
  final UuidGenerator uuid;

  Future<RegisterBusinessResult> call(RegisterBusinessInput input) async {
    final DateTime now = DateTime.now().toUtc();
    final AppMetadata metadata = await appMetadata.load();

    final BusinessProfile business = BusinessProfile.defaultProfile.copyWith(
      id: uuid.generate(),
      businessName: input.businessName,
      gstNumber: input.gstNumber,
      address: input.address,
      city: input.city,
      state: input.state,
      country: input.country,
      pinCode: input.pinCode,
      phone: input.businessMobile,
      email: input.businessEmail,
      logoPath: input.logoPath,
      businessType: input.businessType,
      branches: const <String>[],
      createdAt: now,
      updatedAt: now,
      registeredAppVersion: metadata.version,
    );
    await settings.updateBusinessProfile(business);

    final BusinessUser administrator = await createUser.call(
      CreateUserInput(
        businessId: business.id,
        fullName: input.fullName,
        username: input.username,
        phone: input.adminMobile,
        email: input.adminEmail,
        password: input.password,
        mpin: input.mpin,
        role: UserRole.superAdmin,
      ),
      // No one is authenticated yet — this is the account that bootstraps
      // the very first login for this business.
      actorId: 'self-registration',
    );

    return RegisterBusinessResult(business: business, administrator: administrator);
  }
}
