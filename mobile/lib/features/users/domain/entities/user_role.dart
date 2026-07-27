enum UserRole { superAdmin, partner, manager, collector }

enum UserAccountStatus { active, inactive }

enum Permission {
  manageBusiness,
  addUsers,
  deleteUsers,
  viewReports,
  manageLoans,
  manageCollections,
  manageSettings,
  manageCustomers,
  viewAssignedCustomers,
  recordCollections,
  viewOwnCollectionHistory,
}

const Map<UserRole, Set<Permission>> rolePermissions = <UserRole, Set<Permission>>{
  UserRole.superAdmin: <Permission>{
    Permission.manageBusiness,
    Permission.addUsers,
    Permission.deleteUsers,
    Permission.viewReports,
    Permission.manageLoans,
    Permission.manageCollections,
    Permission.manageSettings,
  },
  UserRole.partner: <Permission>{
    Permission.viewReports,
    Permission.manageCustomers,
    Permission.manageLoans,
    Permission.manageCollections,
  },
  UserRole.manager: <Permission>{
    Permission.manageCustomers,
    Permission.manageCollections,
    Permission.viewReports,
  },
  UserRole.collector: <Permission>{
    Permission.viewAssignedCustomers,
    Permission.recordCollections,
    Permission.viewOwnCollectionHistory,
  },
};

extension UserRoleX on UserRole {
  Set<Permission> get permissions => rolePermissions[this] ?? const <Permission>{};

  bool hasPermission(Permission permission) => permissions.contains(permission);
}
