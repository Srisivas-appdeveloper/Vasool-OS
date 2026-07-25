import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    required super.displayName,
    required super.email,
    required super.phone,
    required super.role,
    required super.companyName,
    required super.branch,
    required super.employeeId,
    super.avatarUrl,
  });

  factory UserProfileModel.fromEntity(UserProfile entity) {
    return UserProfileModel(
      id: entity.id,
      displayName: entity.displayName,
      email: entity.email,
      phone: entity.phone,
      role: entity.role,
      companyName: entity.companyName,
      branch: entity.branch,
      employeeId: entity.employeeId,
      avatarUrl: entity.avatarUrl,
    );
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String? ?? UserProfile.defaultProfile.id,
      displayName:
          json['displayName'] as String? ?? UserProfile.defaultProfile.displayName,
      email: json['email'] as String? ?? UserProfile.defaultProfile.email,
      phone: json['phone'] as String? ?? UserProfile.defaultProfile.phone,
      role: json['role'] as String? ?? UserProfile.defaultProfile.role,
      companyName:
          json['companyName'] as String? ?? UserProfile.defaultProfile.companyName,
      branch: json['branch'] as String? ?? UserProfile.defaultProfile.branch,
      employeeId:
          json['employeeId'] as String? ?? UserProfile.defaultProfile.employeeId,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'displayName': displayName,
      'email': email,
      'phone': phone,
      'role': role,
      'companyName': companyName,
      'branch': branch,
      'employeeId': employeeId,
      'avatarUrl': avatarUrl,
    };
  }
}
