import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';

/// A person who can log into this business with their own credentials.
/// Profile fields only — the login password is verified by the backend and
/// never stored on-device; only the local MPIN quick-unlock secret is kept
/// in secure storage, via `MpinService`, keyed by [id].
final class BusinessUser extends Equatable {
  const BusinessUser({
    required this.id,
    required this.businessId,
    required this.fullName,
    required this.username,
    required this.phone,
    required this.role,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.email,
  });

  factory BusinessUser.fromJson(Map<String, Object?> json) => BusinessUser(
        id: json['id'] as String,
        businessId: json['businessId'] as String,
        fullName: json['fullName'] as String,
        username: json['username'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String?,
        role: UserRole.values.firstWhere(
          (UserRole value) => value.name == json['role'],
          orElse: () => UserRole.collector,
        ),
        status: UserAccountStatus.values.firstWhere(
          (UserAccountStatus value) => value.name == json['status'],
          orElse: () => UserAccountStatus.active,
        ),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  final String id;
  final String businessId;
  final String fullName;
  final String username;
  final String phone;
  final String? email;
  final UserRole role;
  final UserAccountStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'businessId': businessId,
        'fullName': fullName,
        'username': username,
        'phone': phone,
        'email': email,
        'role': role.name,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  bool get isActive => status == UserAccountStatus.active;

  BusinessUser copyWith({
    String? fullName,
    String? username,
    String? phone,
    String? email,
    UserRole? role,
    UserAccountStatus? status,
    DateTime? updatedAt,
  }) =>
      BusinessUser(
        id: id,
        businessId: businessId,
        fullName: fullName ?? this.fullName,
        username: username ?? this.username,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        role: role ?? this.role,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  List<Object?> get props => <Object?>[
        id,
        businessId,
        fullName,
        username,
        phone,
        email,
        role,
        status,
        createdAt,
        updatedAt,
      ];
}
