import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    required this.phone,
    required this.role,
    required this.companyName,
    required this.branch,
    required this.employeeId,
    this.avatarUrl,
  });

  factory UserProfile.fromJson(Map<String, Object?> json) => UserProfile(
        id: json['id'] as String? ?? 'usr_default',
        displayName: json['displayName'] as String? ?? json['display_name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        role: json['role'] as String? ?? '',
        companyName: json['companyName'] as String? ?? json['company_name'] as String? ?? '',
        branch: json['branch'] as String? ?? '',
        employeeId: json['employeeId'] as String? ?? json['employee_id'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String? ?? json['avatar_url'] as String?,
      );

  static const UserProfile defaultProfile = UserProfile(
    id: 'usr_default',
    displayName: 'Rajesh Kumar',
    email: 'rajesh.k@vasoolos.com',
    phone: '+91 98765 43210',
    role: 'Senior Field Collector',
    companyName: 'Vasool Financial Services',
    branch: 'Chennai Main Branch',
    employeeId: 'EMP-2024-884',
  );

  final String id;
  final String displayName;
  final String email;
  final String phone;
  final String role;
  final String companyName;
  final String branch;
  final String employeeId;
  final String? avatarUrl;

  Map<String, Object?> toJson() => <String, Object?>{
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

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? email,
    String? phone,
    String? role,
    String? companyName,
    String? branch,
    String? employeeId,
    String? avatarUrl,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      companyName: companyName ?? this.companyName,
      branch: branch ?? this.branch,
      employeeId: employeeId ?? this.employeeId,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        displayName,
        email,
        phone,
        role,
        companyName,
        branch,
        employeeId,
        avatarUrl,
      ];
}
