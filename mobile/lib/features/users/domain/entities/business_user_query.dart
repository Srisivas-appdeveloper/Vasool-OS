import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';

final class BusinessUserFilter extends Equatable {
  const BusinessUserFilter({
    this.roles = const <UserRole>{},
    this.statuses = const <UserAccountStatus>{},
  });

  final Set<UserRole> roles;
  final Set<UserAccountStatus> statuses;

  bool get isActive => roles.isNotEmpty || statuses.isNotEmpty;

  BusinessUserFilter copyWith({
    Set<UserRole>? roles,
    Set<UserAccountStatus>? statuses,
  }) => BusinessUserFilter(
    roles: roles ?? this.roles,
    statuses: statuses ?? this.statuses,
  );

  @override
  List<Object?> get props => <Object?>[roles, statuses];
}

final class BusinessUserQuery extends Equatable {
  const BusinessUserQuery({
    this.searchTerm = '',
    this.filter = const BusinessUserFilter(),
    this.page = 1,
    this.pageSize = 20,
  }) : assert(page > 0),
       assert(pageSize > 0);

  final BusinessUserFilter filter;
  final int page;
  final int pageSize;
  final String searchTerm;

  BusinessUserQuery copyWith({
    String? searchTerm,
    BusinessUserFilter? filter,
    int? page,
    int? pageSize,
  }) => BusinessUserQuery(
    searchTerm: searchTerm ?? this.searchTerm,
    filter: filter ?? this.filter,
    page: page ?? this.page,
    pageSize: pageSize ?? this.pageSize,
  );

  @override
  List<Object?> get props => <Object?>[searchTerm, filter, page, pageSize];
}

final class BusinessUserPage extends Equatable {
  const BusinessUserPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<BusinessUser> items;
  final int page;
  final int pageSize;
  final int total;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => <Object?>[items, total, page, pageSize];
}
